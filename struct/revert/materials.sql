-- Revert struct:materials from pg

BEGIN;

DROP TABLE core.materials;

COMMIT;
