-- Apply after the sales migration on both new and upgraded databases.
DO $sales$
BEGIN
  IF NOT EXISTS (SELECT FROM pg_constraint WHERE conrelid='sale'::regclass
                 AND conname='sale_amounts') THEN
    ALTER TABLE sale
      ADD CONSTRAINT sale_amounts CHECK (
        "currencyCode"='INR' AND "totalMinor" BETWEEN 0 AND 1000000000000
        AND "lineCount" BETWEEN 1 AND 50 AND "requestFingerprint" <> ''),
      ADD CONSTRAINT sale_actor_scope FOREIGN KEY ("workspaceId","createdByMembershipId")
        REFERENCES membership ("workspaceId",id) ON DELETE RESTRICT;
    ALTER TABLE sale_line
      ADD CONSTRAINT sale_line_amounts CHECK (
        quantity BETWEEN 1 AND 100000 AND "unitPriceMinor" BETWEEN 0 AND 100000000
        AND "lineTotalMinor" BETWEEN 0 AND 1000000000000
        AND "lineTotalMinor" = quantity * "unitPriceMinor"
        AND "skuSnapshot" COLLATE "C" ~ '^[A-Z0-9_.-]{1,40}$'
        AND "productNameSnapshot" ~ '[^[:space:]]' AND char_length("productNameSnapshot") <= 120),
      ADD CONSTRAINT line_sale_scope FOREIGN KEY ("workspaceId","saleId")
        REFERENCES sale ("workspaceId",id) ON DELETE RESTRICT,
      ADD CONSTRAINT line_product_scope FOREIGN KEY ("workspaceId","productId")
        REFERENCES product ("workspaceId",id) ON DELETE RESTRICT;
    ALTER TABLE stock_movement ADD CONSTRAINT movement_sale_line
      FOREIGN KEY ("saleId","productId") REFERENCES sale_line ("saleId","productId")
      ON DELETE RESTRICT;
  END IF;

  CREATE OR REPLACE FUNCTION reject_sale_change() RETURNS trigger LANGUAGE plpgsql AS $fn$
  BEGIN
    RAISE EXCEPTION 'Sales are append-only' USING ERRCODE='23514';
  END $fn$;
  CREATE OR REPLACE TRIGGER sale_immutable BEFORE UPDATE OR DELETE OR TRUNCATE
    ON sale FOR EACH STATEMENT EXECUTE FUNCTION reject_sale_change();
  CREATE OR REPLACE TRIGGER sale_line_immutable BEFORE UPDATE OR DELETE OR TRUNCATE
    ON sale_line FOR EACH STATEMENT EXECUTE FUNCTION reject_sale_change();

  -- Check at commit, once all lines and movements exist. Recheck line
  -- inserts too, so an existing receipt cannot be extended later.
  CREATE OR REPLACE FUNCTION verify_sale_receipt() RETURNS trigger LANGUAGE plpgsql AS $fn$
  DECLARE
    receipt sale%ROWTYPE;
  BEGIN
    IF TG_TABLE_NAME='sale' THEN
      receipt := NEW;
    ELSE
      SELECT * INTO STRICT receipt FROM sale WHERE id=NEW."saleId";
    END IF;
    IF (SELECT count(*) <> receipt."lineCount"
            OR sum(l."lineTotalMinor") <> receipt."totalMinor"
            OR count(m.id) <> receipt."lineCount"
        FROM sale_line l LEFT JOIN stock_movement m
          ON m."saleId"=l."saleId" AND m."productId"=l."productId"
          AND m."actorMembershipId"=receipt."createdByMembershipId"
          AND m."quantityDelta" = -l.quantity
        WHERE l."saleId"=receipt.id) THEN
      RAISE EXCEPTION 'Inconsistent sale receipt' USING ERRCODE='23514';
    END IF;
    RETURN NULL;
  END $fn$;
  IF NOT EXISTS (SELECT FROM pg_trigger WHERE tgrelid='sale'::regclass AND tgname='sale_complete') THEN
    CREATE CONSTRAINT TRIGGER sale_complete AFTER INSERT ON sale
      DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION verify_sale_receipt();
    CREATE CONSTRAINT TRIGGER sale_line_complete AFTER INSERT ON sale_line
      DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION verify_sale_receipt();
  END IF;
END
$sales$;
