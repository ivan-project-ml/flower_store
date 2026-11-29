-- Revert struct:supplies from pg

BEGIN;

DROP TABLE core.supplies;

COMMIT;
