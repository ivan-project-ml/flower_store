-- Revert struct:customer_orders from pg

BEGIN;

DROP TABLE core.customer_orders;

COMMIT;
