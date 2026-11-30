-- Deploy rls:rls_pol_orders to pg
-- requires: rls_pol_stores

BEGIN;

CREATE POLICY pol_orders_manager ON core.customer_orders
    FOR ALL TO manager
    USING      (store_id IN (SELECT s FROM account.fn_my_stores() AS s))
    WITH CHECK (store_id IN (SELECT s FROM account.fn_my_stores() AS s));

CREATE POLICY pol_orders_select_staff ON core.customer_orders
    FOR SELECT TO florist, salesperson
    USING (store_id IN (SELECT s FROM account.fn_my_stores() AS s));

CREATE POLICY pol_orders_florist_update ON core.customer_orders
    FOR UPDATE TO florist
    USING      (store_id IN (SELECT s FROM account.fn_my_stores() AS s))
    WITH CHECK (store_id IN (SELECT s FROM account.fn_my_stores() AS s));

CREATE POLICY pol_orders_salesperson_insert ON core.customer_orders
    FOR INSERT TO salesperson
    WITH CHECK (store_id IN (SELECT s FROM account.fn_my_stores() AS s)
                AND created_by = account.fn_current_employee_id());

CREATE POLICY pol_order_items_select ON core.customer_order_items
    FOR SELECT TO manager, florist, salesperson
    USING (EXISTS (SELECT 1 FROM core.customer_orders AS o
                   WHERE o.order_id = customer_order_items.order_id));

CREATE POLICY pol_order_items_manager ON core.customer_order_items
    FOR ALL TO manager
    USING      (EXISTS (SELECT 1 FROM core.customer_orders AS o
                        WHERE o.order_id = customer_order_items.order_id))
    WITH CHECK (EXISTS (SELECT 1 FROM core.customer_orders AS o
                        WHERE o.order_id = customer_order_items.order_id));

CREATE POLICY pol_order_items_salesperson_ins ON core.customer_order_items
    FOR INSERT TO salesperson
    WITH CHECK (EXISTS (SELECT 1 FROM core.customer_orders AS o
                        WHERE o.order_id = customer_order_items.order_id));

CREATE POLICY pol_order_excl_select ON core.order_item_exclusions
    FOR SELECT TO manager, florist, salesperson
    USING (EXISTS (SELECT 1 FROM core.customer_order_items AS i
                   WHERE i.order_item_id = order_item_exclusions.order_item_id));

CREATE POLICY pol_order_excl_manager ON core.order_item_exclusions
    FOR ALL TO manager
    USING      (EXISTS (SELECT 1 FROM core.customer_order_items AS i
                        WHERE i.order_item_id = order_item_exclusions.order_item_id))
    WITH CHECK (EXISTS (SELECT 1 FROM core.customer_order_items AS i
                        WHERE i.order_item_id = order_item_exclusions.order_item_id));

CREATE POLICY pol_order_excl_salesperson_ins ON core.order_item_exclusions
    FOR INSERT TO salesperson
    WITH CHECK (EXISTS (SELECT 1 FROM core.customer_order_items AS i
                        WHERE i.order_item_id = order_item_exclusions.order_item_id));

COMMIT;
