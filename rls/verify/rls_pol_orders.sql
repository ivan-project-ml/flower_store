-- Verify rls:rls_pol_orders on pg

BEGIN;

DO $$
DECLARE missing text;
BEGIN
    SELECT string_agg(n, ', ') INTO missing
    FROM unnest(ARRAY[
        'pol_orders_manager', 'pol_orders_select_staff', 'pol_orders_florist_update',
        'pol_orders_salesperson_insert', 'pol_order_items_select', 'pol_order_items_manager',
        'pol_order_items_salesperson_ins', 'pol_order_excl_select', 'pol_order_excl_manager',
        'pol_order_excl_salesperson_ins']) AS n
    WHERE NOT EXISTS (SELECT 1 FROM pg_policies p WHERE p.policyname = n);
    IF missing IS NOT NULL THEN RAISE EXCEPTION 'нет политик: %', missing; END IF;
END $$;

ROLLBACK;
