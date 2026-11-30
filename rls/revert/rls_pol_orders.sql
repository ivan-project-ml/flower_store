-- Revert rls:rls_pol_orders from pg

BEGIN;

DROP POLICY pol_order_excl_salesperson_ins ON core.order_item_exclusions;
DROP POLICY pol_order_excl_manager         ON core.order_item_exclusions;
DROP POLICY pol_order_excl_select          ON core.order_item_exclusions;
DROP POLICY pol_order_items_salesperson_ins ON core.customer_order_items;
DROP POLICY pol_order_items_manager         ON core.customer_order_items;
DROP POLICY pol_order_items_select          ON core.customer_order_items;
DROP POLICY pol_orders_salesperson_insert ON core.customer_orders;
DROP POLICY pol_orders_florist_update     ON core.customer_orders;
DROP POLICY pol_orders_select_staff       ON core.customer_orders;
DROP POLICY pol_orders_manager            ON core.customer_orders;

COMMIT;
