-- Deploy index:idx_stock to pg

BEGIN;

CREATE INDEX idx_supplies_store_date
    ON core.supplies (store_id, supply_date);

CREATE INDEX idx_supply_items_supply
    ON core.supply_items (supply_id);

CREATE INDEX idx_supply_items_material_expires
    ON core.supply_items (material_id, expires_at, supply_item_id)
    WHERE accepted_quantity > 0;

CREATE INDEX idx_stock_movements_batch
    ON core.stock_movements (supply_item_id)
    INCLUDE (movement_type, quantity);

CREATE INDEX idx_stock_movements_order
    ON core.stock_movements (order_id, supply_item_id)
    INCLUDE (movement_type, quantity)
    WHERE order_id IS NOT NULL;

COMMIT;
