BEGIN;

--
-- Function: gen_random_uuid_v7()
-- Source: https://gist.github.com/kjmph/5bd772b2c2df145aa645b837da7eca74
-- License: MIT (copyright notice included on the generator source code).
--
create or replace function gen_random_uuid_v7()
returns uuid
as $$
begin
  -- use random v4 uuid as starting point (which has the same variant we need)
  -- then overlay timestamp
  -- then set version 7 by flipping the 2 and 1 bit in the version 4 string
  return encode(
    set_bit(
      set_bit(
        overlay(uuid_send(gen_random_uuid())
                placing substring(int8send(floor(extract(epoch from clock_timestamp()) * 1000)::bigint) from 3)
                from 1 for 6
        ),
        52, 1
      ),
      53, 1
    ),
    'hex')::uuid;
end
$$
language plpgsql
volatile;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "app_user" (
    "id" bigserial PRIMARY KEY,
    "authUserId" uuid NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "app_user_auth_user_id_unique_idx" ON "app_user" USING btree ("authUserId");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "category_food_item" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "categoryId" uuid NOT NULL,
    "foodItemId" uuid NOT NULL,
    "createdAt" timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);

--
-- ACTION CREATE TABLE
--
CREATE TABLE "family_group" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "name" text DEFAULT ''::text,
    "createById" bigint NOT NULL,
    "createdAt" timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);

--
-- ACTION CREATE TABLE
--
CREATE TABLE "family_group_app_user" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "familyGroupId" uuid NOT NULL,
    "appUserId" bigint NOT NULL,
    "createdAt" timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);

--
-- ACTION ALTER TABLE
--
ALTER TABLE "food_item" DROP CONSTRAINT IF EXISTS "food_item_fk_0";
ALTER TABLE "food_item" DROP COLUMN "measuringunitId";
ALTER TABLE "food_item" ALTER COLUMN "description" SET DEFAULT ''::text;
--
-- ACTION CREATE TABLE
--
CREATE TABLE "fridge_item" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "familyId" uuid NOT NULL,
    "foodItemId" uuid NOT NULL,
    "quantity" double precision DEFAULT 0,
    "measuringUnitId" uuid NOT NULL,
    "expiry" timestamp without time zone,
    "createdAt" timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);

--
-- ACTION CREATE TABLE
--
CREATE TABLE "meal_recipe" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "ingredients" json NOT NULL,
    "step" json NOT NULL,
    "createdAt" timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);

--
-- ACTION DROP TABLE
--
DROP TABLE "measuring_unit" CASCADE;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "measuring_unit" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "name" text NOT NULL,
    "baseUnitId" uuid NOT NULL,
    "scaleFactor" double precision DEFAULT 1,
    "createdAt" timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "app_user"
    ADD CONSTRAINT "app_user_fk_0"
    FOREIGN KEY("authUserId")
    REFERENCES "serverpod_auth_core_user"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "category_food_item"
    ADD CONSTRAINT "category_food_item_fk_0"
    FOREIGN KEY("categoryId")
    REFERENCES "category"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "category_food_item"
    ADD CONSTRAINT "category_food_item_fk_1"
    FOREIGN KEY("foodItemId")
    REFERENCES "food_item"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "family_group"
    ADD CONSTRAINT "family_group_fk_0"
    FOREIGN KEY("createById")
    REFERENCES "app_user"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "family_group_app_user"
    ADD CONSTRAINT "family_group_app_user_fk_0"
    FOREIGN KEY("familyGroupId")
    REFERENCES "family_group"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "family_group_app_user"
    ADD CONSTRAINT "family_group_app_user_fk_1"
    FOREIGN KEY("appUserId")
    REFERENCES "app_user"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "fridge_item"
    ADD CONSTRAINT "fridge_item_fk_0"
    FOREIGN KEY("familyId")
    REFERENCES "family_group"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "fridge_item"
    ADD CONSTRAINT "fridge_item_fk_1"
    FOREIGN KEY("foodItemId")
    REFERENCES "food_item"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "fridge_item"
    ADD CONSTRAINT "fridge_item_fk_2"
    FOREIGN KEY("measuringUnitId")
    REFERENCES "measuring_unit"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "measuring_unit"
    ADD CONSTRAINT "measuring_unit_fk_0"
    FOREIGN KEY("baseUnitId")
    REFERENCES "measuring_unit"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR intelli_homemaker
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('intelli_homemaker', '20261110134211992-update-schema', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261110134211992-update-schema', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20260824182259319', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20260824182259319', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_idp
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_idp', '20260910193913364-string-rate-limit-keys', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20260910193913364-string-rate-limit-keys', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_core
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_core', '20260824182354731', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20260824182354731', "timestamp" = now();


COMMIT;
