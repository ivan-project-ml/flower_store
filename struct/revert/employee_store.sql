-- Revert struct:employee_store from pg

BEGIN;

DROP TABLE core.employee_stores;

COMMIT;
