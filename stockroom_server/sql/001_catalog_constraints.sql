-- Apply after catalog_foundation on upgrades and fresh databases alike.
-- Serverpod 4.2 models cannot declare CHECKs or partial unique indexes.
DO $catalog$
BEGIN
  IF NOT EXISTS (SELECT FROM pg_constraint WHERE conrelid = 'workspace'::regclass
                 AND conname = 'workspace_details') THEN
    ALTER TABLE workspace ADD CONSTRAINT workspace_details CHECK (
      name ~ '[^[:space:]]' AND char_length(name) <= 100
      AND "currencyCode" = 'INR' AND "timeZone" = 'Asia/Kolkata'
    );
  END IF;

  IF NOT EXISTS (SELECT FROM pg_constraint WHERE conrelid = 'membership'::regclass
                 AND conname = 'membership_role') THEN
    ALTER TABLE membership ADD CONSTRAINT membership_role
      CHECK (role IN ('manager', 'staff'));
  END IF;
  CREATE UNIQUE INDEX IF NOT EXISTS membership_one_active
    ON membership ("authUserId") WHERE active;

  IF NOT EXISTS (SELECT FROM pg_constraint WHERE conrelid = 'product'::regclass
                 AND conname = 'product_details') THEN
    ALTER TABLE product ADD CONSTRAINT product_details CHECK (
      sku COLLATE "C" ~ '^[A-Z0-9_.-]{1,40}$'
      AND name ~ '[^[:space:]]' AND char_length(name) <= 120
      AND char_length(description) <= 500
      AND "unitCostMinor" BETWEEN 0 AND 100000000
      AND "sellingPriceMinor" BETWEEN 0 AND 100000000
      AND "onHand" BETWEEN 0 AND 1000000
      AND "reorderThreshold" BETWEEN 0 AND 9007199254740991
      AND ("isActive" OR "onHand" = 0)
    );
  END IF;
END
$catalog$;
