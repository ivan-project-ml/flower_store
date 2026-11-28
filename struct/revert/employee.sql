-- Revert struct:employee from pg

BEGIN;

DROP TABLE core.employees;

COMMIT;
