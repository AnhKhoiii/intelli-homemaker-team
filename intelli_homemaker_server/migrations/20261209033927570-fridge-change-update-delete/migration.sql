BEGIN;

--
-- ACTION ALTER TABLE
--
ALTER TABLE "fridge_chat_apply" ADD COLUMN "updatedCount" bigint NOT NULL DEFAULT 0;

--
-- MIGRATION VERSION FOR intelli_homemaker
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('intelli_homemaker', '20261209033927570-fridge-change-update-delete', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261209033927570-fridge-change-update-delete', "timestamp" = now();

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
