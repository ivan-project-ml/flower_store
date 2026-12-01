-- Revert index:idx_order_items from pg

BEGIN;

DROP INDEX core.idx_customer_order_items_product;
DROP INDEX core.idx_customer_order_items_order;

COMMIT;
