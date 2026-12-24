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
CREATE TABLE "assistant_conversation" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "appUserId" bigint NOT NULL,
    "familyGroupId" uuid NOT NULL,
    "title" text NOT NULL,
    "createdAt" timestamp without time zone NOT NULL,
    "updatedAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE INDEX "assistant_conversation_user_updated_idx" ON "assistant_conversation" USING btree ("appUserId", "updatedAt");
CREATE INDEX "assistant_conversation_updated_idx" ON "assistant_conversation" USING btree ("updatedAt");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "assistant_conversation_message" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "conversationId" uuid NOT NULL,
    "role" text NOT NULL,
    "text" text NOT NULL,
    "suggestions" json NOT NULL,
    "allergyApplied" boolean NOT NULL,
    "createdAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE INDEX "assistant_conversation_message_conv_created_idx" ON "assistant_conversation_message" USING btree ("conversationId", "createdAt");

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "assistant_conversation"
    ADD CONSTRAINT "assistant_conversation_fk_0"
    FOREIGN KEY("appUserId")
    REFERENCES "app_user"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "assistant_conversation"
    ADD CONSTRAINT "assistant_conversation_fk_1"
    FOREIGN KEY("familyGroupId")
    REFERENCES "family_group"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "assistant_conversation_message"
    ADD CONSTRAINT "assistant_conversation_message_fk_0"
    FOREIGN KEY("conversationId")
    REFERENCES "assistant_conversation"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR intelli_homemaker
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('intelli_homemaker', '20261207164531174', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261207164531174', "timestamp" = now();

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
