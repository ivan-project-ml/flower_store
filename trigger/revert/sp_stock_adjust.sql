-- Revert trigger:sp_stock_adjust from pg

BEGIN;

DROP PROCEDURE core.sp_stock_adjust(integer, core.movement, integer, text);

COMMIT;
