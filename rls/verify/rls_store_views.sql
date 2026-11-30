-- Verify rls:rls_store_views on pg

BEGIN;

DO $$
BEGIN
    PERFORM 'core.v_my_batch_balance'::regclass;
    PERFORM 'core.v_my_product_availability'::regclass;
    IF has_table_privilege('manager', 'core.v_batch_balance', 'SELECT')
       OR has_table_privilege('salesperson', 'core.v_product_availability', 'SELECT') THEN
        RAISE EXCEPTION 'базовые представления не должны быть доступны магазинным ролям';
    END IF;
END $$;

ROLLBACK;
