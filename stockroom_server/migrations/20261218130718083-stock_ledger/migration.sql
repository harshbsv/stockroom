BEGIN;

--
-- ACTION ALTER TABLE
--
CREATE UNIQUE INDEX "membership_workspace_id" ON "membership" USING btree ("workspaceId", "id");
--
-- ACTION ALTER TABLE
--
CREATE UNIQUE INDEX "product_workspace_id" ON "product" USING btree ("workspaceId", "id");
--
-- ACTION CREATE TABLE
--
CREATE TABLE "sale" (
    "id" bigserial PRIMARY KEY,
    "workspaceId" bigint NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "sale_workspace_id" ON "sale" USING btree ("workspaceId", "id");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "stock_movement" (
    "id" bigserial PRIMARY KEY,
    "workspaceId" bigint NOT NULL,
    "productId" bigint NOT NULL,
    "actorMembershipId" bigint NOT NULL,
    "type" text NOT NULL,
    "quantityDelta" bigint NOT NULL,
    "quantityBefore" bigint NOT NULL,
    "quantityAfter" bigint NOT NULL,
    "reason" text,
    "saleId" bigint,
    "manualRequestId" uuid,
    "requestFingerprint" text,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE UNIQUE INDEX "movement_manual_request" ON "stock_movement" USING btree ("workspaceId", "manualRequestId");
CREATE UNIQUE INDEX "movement_sale_product" ON "stock_movement" USING btree ("saleId", "productId");
CREATE INDEX "movement_product_history" ON "stock_movement" USING btree ("workspaceId", "productId", "createdAt", "id");
CREATE INDEX "movement_workspace_history" ON "stock_movement" USING btree ("workspaceId", "createdAt", "id");

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "sale"
    ADD CONSTRAINT "sale_fk_0"
    FOREIGN KEY("workspaceId")
    REFERENCES "workspace"("id")
    ON DELETE RESTRICT
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "stock_movement"
    ADD CONSTRAINT "stock_movement_fk_0"
    FOREIGN KEY("workspaceId")
    REFERENCES "workspace"("id")
    ON DELETE RESTRICT
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "stock_movement"
    ADD CONSTRAINT "stock_movement_fk_1"
    FOREIGN KEY("productId")
    REFERENCES "product"("id")
    ON DELETE RESTRICT
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "stock_movement"
    ADD CONSTRAINT "stock_movement_fk_2"
    FOREIGN KEY("actorMembershipId")
    REFERENCES "membership"("id")
    ON DELETE RESTRICT
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "stock_movement"
    ADD CONSTRAINT "stock_movement_fk_3"
    FOREIGN KEY("saleId")
    REFERENCES "sale"("id")
    ON DELETE RESTRICT
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR stockroom
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('stockroom', '20261218130718083-stock_ledger', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261218130718083-stock_ledger', "timestamp" = now();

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
