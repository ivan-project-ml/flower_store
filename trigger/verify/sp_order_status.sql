-- Verify trigger:sp_order_status on pg

BEGIN;

DO $$
BEGIN
    PERFORM 'core.sp_take_order(integer)'::regprocedure;
    PERFORM 'core.sp_set_order_status(integer, core.order_status)'::regprocedure;
    PERFORM 'core.sp_cancel_order(integer)'::regprocedure;
END $$;

ROLLBACK;
