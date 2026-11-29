-- Revert struct:stock_movements from pg

BEGIN;

DROP TABLE core.stock_movements;

COMMIT;
