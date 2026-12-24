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
DROP TABLE "family_task" CASCADE;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "family_task" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "scheduledNotifyInstanceId" uuid NOT NULL,
    "name" text DEFAULT ''::text,
    "description" text DEFAULT ''::text,
    "items" json NOT NULL,
    "familyGroupId" uuid NOT NULL,
    "assignedToId" bigint NOT NULL,
    "createById" bigint NOT NULL,
    "dueDate" timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    "createdAt" timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);

--
-- ACTION CREATE TABLE
--
CREATE TABLE "fridge_transaction" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "familyId" uuid NOT NULL,
    "foodItemId" uuid NOT NULL,
    "measuringUnitId" uuid NOT NULL,
    "quantityChange" double precision NOT NULL,
    "createdAt" timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "family_task"
    ADD CONSTRAINT "family_task_fk_0"
    FOREIGN KEY("scheduledNotifyInstanceId")
    REFERENCES "scheduled_notify_instance"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "family_task"
    ADD CONSTRAINT "family_task_fk_1"
    FOREIGN KEY("familyGroupId")
    REFERENCES "family_group"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "family_task"
    ADD CONSTRAINT "family_task_fk_2"
    FOREIGN KEY("assignedToId")
    REFERENCES "app_user"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "family_task"
    ADD CONSTRAINT "family_task_fk_3"
    FOREIGN KEY("createById")
    REFERENCES "app_user"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "fridge_transaction"
    ADD CONSTRAINT "fridge_transaction_fk_0"
    FOREIGN KEY("familyId")
    REFERENCES "family_group"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "fridge_transaction"
    ADD CONSTRAINT "fridge_transaction_fk_1"
    FOREIGN KEY("foodItemId")
    REFERENCES "food_item"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "fridge_transaction"
    ADD CONSTRAINT "fridge_transaction_fk_2"
    FOREIGN KEY("measuringUnitId")
    REFERENCES "measuring_unit"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR intelli_homemaker
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('intelli_homemaker', '20261201161216680-noti-tracing-n-monthly-stat-n-addtional-property', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261201161216680-noti-tracing-n-monthly-stat-n-addtional-property', "timestamp" = now();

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
