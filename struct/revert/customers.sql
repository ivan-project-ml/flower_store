-- Revert struct:customers from pg

BEGIN;

DROP TABLE core.customers;

COMMIT;
