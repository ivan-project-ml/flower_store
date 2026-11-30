-- Revert trigger:sp_order_status from pg

BEGIN;

DROP PROCEDURE core.sp_cancel_order(integer);
DROP PROCEDURE core.sp_set_order_status(integer, core.order_status);
DROP PROCEDURE core.sp_take_order(integer);

COMMIT;
