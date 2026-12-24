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
-- ACTION DROP TABLE
--
DROP TABLE "meal_recipe" CASCADE;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "meal_recipe" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "name" text NOT NULL DEFAULT ''::text,
    "description" text DEFAULT ''::text,
    "mealType" text DEFAULT 'dinner'::text,
    "prepTimeMinutes" bigint DEFAULT 30,
    "servings" bigint DEFAULT 2,
    "creatorId" bigint NOT NULL,
    "familyGroupId" uuid NOT NULL,
    "isPublic" boolean NOT NULL DEFAULT false,
    "ingredients" json NOT NULL,
    "step" json NOT NULL,
    "createdAt" timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE INDEX "meal_recipe_is_public_idx" ON "meal_recipe" USING btree ("isPublic");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "meal_recipe_bookmark" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "recipeId" uuid NOT NULL,
    "appUserId" bigint NOT NULL,
    "createdAt" timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE UNIQUE INDEX "meal_recipe_bookmark_user_recipe_unique_idx" ON "meal_recipe_bookmark" USING btree ("appUserId", "recipeId");

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "meal_recipe"
    ADD CONSTRAINT "meal_recipe_fk_0"
    FOREIGN KEY("creatorId")
    REFERENCES "app_user"("id")
    ON DELETE SET NULL
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "meal_recipe"
    ADD CONSTRAINT "meal_recipe_fk_1"
    FOREIGN KEY("familyGroupId")
    REFERENCES "family_group"("id")
    ON DELETE SET NULL
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "meal_recipe_bookmark"
    ADD CONSTRAINT "meal_recipe_bookmark_fk_0"
    FOREIGN KEY("recipeId")
    REFERENCES "meal_recipe"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "meal_recipe_bookmark"
    ADD CONSTRAINT "meal_recipe_bookmark_fk_1"
    FOREIGN KEY("appUserId")
    REFERENCES "app_user"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR intelli_homemaker
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('intelli_homemaker', '20261124164844587', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261124164844587', "timestamp" = now();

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
