-- Verify rls:rls_enable on pg

BEGIN;

DO $$
DECLARE bad text;
BEGIN
    SELECT string_agg(t, ', ') INTO bad
    FROM unnest(ARRAY[
        'core.stores', 'core.employees', 'core.employee_stores', 'core.store_products',
        'core.customer_orders', 'core.customer_order_items', 'core.order_item_exclusions',
        'core.supplies', 'core.supply_items', 'core.stock_movements',
        'core.requests', 'core.request_items', 'account.user_accounts']) AS t
    WHERE NOT (SELECT relrowsecurity FROM pg_class WHERE oid = t::regclass);
    IF bad IS NOT NULL THEN RAISE EXCEPTION 'RLS не включён: %', bad; END IF;
END $$;

ROLLBACK;
