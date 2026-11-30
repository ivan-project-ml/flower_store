-- Verify trigger:logic_helpers on pg

BEGIN;

DO $$
BEGIN
    IF core.fn_movement_delta('order_issue', 5) <> -5
       OR core.fn_movement_delta('return', 5) <> 5
       OR core.fn_movement_delta('correct_up', 5) <> 5 THEN
        RAISE EXCEPTION 'fn_movement_delta считает неверно';
    END IF;
    PERFORM 'core.fn_batch_net(integer)'::regprocedure;
    PERFORM 'core.fn_works_in_store(integer, integer)'::regprocedure;
    PERFORM 'core.fn_forbid_dml()'::regprocedure;
    PERFORM 'account.fn_require_store(integer)'::regprocedure;
    IF has_function_privilege('public', 'account.fn_require_store(integer)', 'EXECUTE') THEN
        RAISE EXCEPTION 'EXECUTE у PUBLIC не отозван';
    END IF;
END $$;

ROLLBACK;
