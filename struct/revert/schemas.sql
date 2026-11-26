-- Revert struct:schemas from pg

BEGIN;

DROP SCHEMA core;
DROP SCHEMA report;
DROP SCHEMA account;

COMMIT;
