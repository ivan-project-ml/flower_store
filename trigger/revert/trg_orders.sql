-- Revert trigger:trg_orders from pg

BEGIN;

DROP TRIGGER trg_order_excl_guard        ON core.order_item_exclusions;
DROP TRIGGER trg_order_items_no_delete   ON core.customer_order_items;
DROP TRIGGER trg_order_items_immutable   ON core.customer_order_items;
DROP TRIGGER trg_order_items_insert      ON core.customer_order_items;
DROP TRIGGER trg_customer_orders_no_delete ON core.customer_orders;
DROP TRIGGER trg_customer_orders_guard   ON core.customer_orders;
DROP FUNCTION core.fn_order_exclusions_guard();
DROP FUNCTION core.fn_order_items_immutable();
DROP FUNCTION core.fn_order_items_insert();
DROP FUNCTION core.fn_customer_orders_guard();

COMMIT;
