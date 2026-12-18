BEGIN;

-- Preserve the M2.1 table, sequence, workspace index and inbound FKs,
-- including movement_sale_scope. Required columns deliberately fail on
-- unexpected placeholder rows rather than inventing historical sale data.
ALTER TABLE "sale"
    ADD COLUMN "requestId" uuid NOT NULL,
    ADD COLUMN "requestFingerprint" text NOT NULL,
    ADD COLUMN "createdByMembershipId" bigint NOT NULL,
    ADD COLUMN "soldAt" timestamp without time zone NOT NULL,
    ADD COLUMN "currencyCode" text NOT NULL,
    ADD COLUMN "totalMinor" bigint NOT NULL,
    ADD COLUMN "lineCount" bigint NOT NULL;

-- Indexes
CREATE UNIQUE INDEX "sale_workspace_request" ON "sale" USING btree ("workspaceId", "requestId");
CREATE INDEX "sale_history" ON "sale" USING btree ("workspaceId", "soldAt", "id");


--
-- ACTION CREATE TABLE
--
CREATE TABLE "sale_line" (
    "id" bigserial PRIMARY KEY,
    "workspaceId" bigint NOT NULL,
    "saleId" bigint NOT NULL,
    "productId" bigint NOT NULL,
    "skuSnapshot" text NOT NULL,
    "productNameSnapshot" text NOT NULL,
    "quantity" bigint NOT NULL,
    "unitPriceMinor" bigint NOT NULL,
    "lineTotalMinor" bigint NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "sale_line_product" ON "sale_line" USING btree ("saleId", "productId");
CREATE INDEX "sale_line_workspace_product" ON "sale_line" USING btree ("workspaceId", "productId");

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "sale"
    ADD CONSTRAINT "sale_fk_1"
    FOREIGN KEY("createdByMembershipId")
    REFERENCES "membership"("id")
    ON DELETE RESTRICT
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "sale_line"
    ADD CONSTRAINT "sale_line_fk_0"
    FOREIGN KEY("workspaceId")
    REFERENCES "workspace"("id")
    ON DELETE RESTRICT
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "sale_line"
    ADD CONSTRAINT "sale_line_fk_1"
    FOREIGN KEY("saleId")
    REFERENCES "sale"("id")
    ON DELETE RESTRICT
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "sale_line"
    ADD CONSTRAINT "sale_line_fk_2"
    FOREIGN KEY("productId")
    REFERENCES "product"("id")
    ON DELETE RESTRICT
    ON UPDATE NO ACTION;

--
-- MIGRATION VERSION FOR stockroom
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('stockroom', '20261218144556982-sales', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261218144556982-sales', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20261016112037532', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112037532', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_idp
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_idp', '20261125164232178', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261125164232178', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_core
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_core', '20261016112140362', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112140362', "timestamp" = now();


COMMIT;
