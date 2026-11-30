-- Verify trigger:fn_create_order on pg

BEGIN;

DO $$
BEGIN
    PERFORM 'core.fn_create_order(integer, core.order_type, jsonb, integer, text, text, text)'::regprocedure;
    IF has_function_privilege('public',
        'core.fn_create_order(integer, core.order_type, jsonb, integer, text, text, text)', 'EXECUTE') THEN
        RAISE EXCEPTION 'EXECUTE у PUBLIC не отозван';
    END IF;
END $$;

ROLLBACK;
