-- Revert index:idx_orders from pg

BEGIN;

DROP INDEX core.idx_customer_orders_customer;
DROP INDEX core.idx_customer_orders_picker;
DROP INDEX core.idx_customer_orders_created_at;
DROP INDEX core.idx_customer_orders_open;
DROP INDEX core.idx_customer_orders_store_created;

COMMIT;
