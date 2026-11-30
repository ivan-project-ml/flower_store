-- Deploy rls:rls_pol_full to pg
-- requires: rls_helpers

BEGIN;

DO $$
DECLARE
    t text;
BEGIN
    FOREACH t IN ARRAY ARRAY[
        'core.stores', 'core.employees', 'core.employee_stores', 'core.store_products',
        'core.customer_orders', 'core.customer_order_items', 'core.order_item_exclusions',
        'core.supplies', 'core.supply_items', 'core.stock_movements',
        'core.requests', 'core.request_items', 'account.user_accounts'
    ] LOOP
        EXECUTE format(
            'CREATE POLICY %I ON %I.%I FOR ALL TO administ USING (true) WITH CHECK (true)',
            'pol_' || split_part(t, '.', 2) || '_administ', split_part(t, '.', 1), split_part(t, '.', 2));
        EXECUTE format(
            'CREATE POLICY %I ON %I.%I FOR SELECT TO analyst USING (true)',
            'pol_' || split_part(t, '.', 2) || '_analyst', split_part(t, '.', 1), split_part(t, '.', 2));
    END LOOP;
END $$;

COMMIT;
