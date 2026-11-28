-- Revert struct:store from pg

BEGIN;

DROP TABLE core.stores;

COMMIT;
