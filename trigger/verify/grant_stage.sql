-- Verify trigger:grant_stage on pg

BEGIN;

DO $$
BEGIN
    IF NOT has_function_privilege('manager',
        'core.fn_create_order(integer, core.order_type, jsonb, integer, text, text, text)', 'EXECUTE') THEN
        RAISE EXCEPTION 'manager не может вызвать fn_create_order';
    END IF;
    IF has_function_privilege('florist',
        'core.fn_create_order(integer, core.order_type, jsonb, integer, text, text, text)', 'EXECUTE') THEN
        RAISE EXCEPTION 'florist не должен вызывать fn_create_order';
    END IF;
    IF has_table_privilege('manager', 'core.stock_movements', 'INSERT')
       OR has_table_privilege('salesperson', 'core.customer_orders', 'INSERT')
       OR has_table_privilege('manager', 'core.customer_orders', 'DELETE') THEN
        RAISE EXCEPTION 'прямые DML-права не отозваны';
    END IF;
END $$;

ROLLBACK;
