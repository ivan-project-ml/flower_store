-- Verify trigger:sp_stock_adjust on pg

BEGIN;

DO $$
BEGIN
    PERFORM 'core.sp_stock_adjust(integer, core.movement, integer, text)'::regprocedure;
END $$;

ROLLBACK;
