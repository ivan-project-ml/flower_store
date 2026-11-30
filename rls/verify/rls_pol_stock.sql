-- Verify rls:rls_pol_stock on pg

BEGIN;

DO $$
DECLARE missing text;
BEGIN
    SELECT string_agg(n, ', ') INTO missing
    FROM unnest(ARRAY[
        'pol_supplies_manager', 'pol_supply_items_manager',
        'pol_movements_select_manager', 'pol_movements_insert_manager',
        'pol_requests_manager', 'pol_requests_select_florist', 'pol_requests_insert_florist',
        'pol_request_items_select', 'pol_request_items_manager',
        'pol_request_items_insert_florist']) AS n
    WHERE NOT EXISTS (SELECT 1 FROM pg_policies p WHERE p.policyname = n);
    IF missing IS NOT NULL THEN RAISE EXCEPTION 'нет политик: %', missing; END IF;
END $$;

ROLLBACK;
