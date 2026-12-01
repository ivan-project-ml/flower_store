-- Revert index:idx_stock from pg

BEGIN;

DROP INDEX core.idx_stock_movements_order;
DROP INDEX core.idx_stock_movements_batch;
DROP INDEX core.idx_supply_items_material_expires;
DROP INDEX core.idx_supply_items_supply;
DROP INDEX core.idx_supplies_store_date;

COMMIT;
