-- Revert struct:customer_order_items from pg

BEGIN;

DROP TABLE core.customer_order_items;

COMMIT;
