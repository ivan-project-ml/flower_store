-- Revert trigger:trg_movements from pg

BEGIN;

DROP TRIGGER trg_stock_movements_immutable ON core.stock_movements;
DROP TRIGGER trg_stock_movements_guard     ON core.stock_movements;
DROP FUNCTION core.fn_stock_movements_guard();

COMMIT;
