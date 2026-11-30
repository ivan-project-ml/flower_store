-- Verify rls:rls_helpers on pg

BEGIN;

DO $$
BEGIN
    PERFORM 'account.fn_current_employee_id()'::regprocedure;
    IF NOT (SELECT prosecdef FROM pg_proc WHERE oid = 'account.fn_my_stores()'::regprocedure) THEN
        RAISE EXCEPTION 'fn_my_stores должна быть SECURITY DEFINER';
    END IF;
    IF has_function_privilege('public', 'account.fn_my_stores()', 'EXECUTE') THEN
        RAISE EXCEPTION 'EXECUTE у PUBLIC не отозван';
    END IF;
    IF account.fn_current_employee_id() IS NOT NULL THEN
        RAISE EXCEPTION 'без параметра функция должна вернуть NULL';
    END IF;
END $$;

ROLLBACK;
