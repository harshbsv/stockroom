-- Apply after stock_ledger to both new and upgraded PostgreSQL databases.
-- These checks, composite references and trigger are outside Serverpod 4.2 YAML.
DO $ledger$
BEGIN
  IF NOT EXISTS (SELECT FROM pg_constraint WHERE conrelid = 'stock_movement'::regclass
                 AND conname = 'movement_balance') THEN
    ALTER TABLE stock_movement
      ADD CONSTRAINT movement_balance CHECK (
        "quantityDelta" BETWEEN -100000 AND 100000 AND "quantityDelta" <> 0
        AND "quantityBefore" BETWEEN 0 AND 1000000
        AND "quantityAfter" BETWEEN 0 AND 1000000
        AND "quantityAfter" = "quantityBefore" + "quantityDelta"
      ),
      ADD CONSTRAINT movement_source CHECK (
        (reason IS NULL OR (char_length(reason) <= 500 AND reason ~ '[^[:space:]]'))
        AND (
          (type IN ('receipt', 'adjustment') AND "manualRequestId" IS NOT NULL
            AND "requestFingerprint" IS NOT NULL AND "requestFingerprint" <> ''
            AND "saleId" IS NULL
            AND ((type = 'receipt' AND "quantityDelta" > 0)
              OR (type = 'adjustment' AND reason IS NOT NULL)))
          OR (type = 'sale' AND "quantityDelta" < 0 AND "saleId" IS NOT NULL
            AND "manualRequestId" IS NULL AND "requestFingerprint" IS NULL)
        )
      ),
      ADD CONSTRAINT movement_product_scope FOREIGN KEY ("workspaceId", "productId")
        REFERENCES product ("workspaceId", id) ON DELETE RESTRICT,
      ADD CONSTRAINT movement_actor_scope FOREIGN KEY ("workspaceId", "actorMembershipId")
        REFERENCES membership ("workspaceId", id) ON DELETE RESTRICT,
      ADD CONSTRAINT movement_sale_scope FOREIGN KEY ("workspaceId", "saleId")
        REFERENCES sale ("workspaceId", id) ON DELETE RESTRICT;
  END IF;

  CREATE OR REPLACE FUNCTION reject_stock_movement_change() RETURNS trigger
  LANGUAGE plpgsql AS $fn$
  BEGIN
    RAISE EXCEPTION 'Stock movements are append-only' USING ERRCODE = '23514';
  END
  $fn$;

  CREATE OR REPLACE TRIGGER stock_movement_immutable
    BEFORE UPDATE OR DELETE OR TRUNCATE ON stock_movement
    FOR EACH STATEMENT EXECUTE FUNCTION reject_stock_movement_change();
END
$ledger$;
