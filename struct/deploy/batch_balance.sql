-- Deploy struct:batch_balance to pg
-- requires: stock_movements

BEGIN;

CREATE VIEW core.v_batch_balance AS
SELECT si.supply_item_id,
  s.store_id,
  si.material_id,
  si.expires_at,
  si.accepted_quantity,
  si.accepted_quantity
    - COALESCE(SUM(m.quantity) FILTER (WHERE m.movement_type = 'order_issue'),    0)
    + COALESCE(SUM(m.quantity) FILTER (WHERE m.movement_type = 'return'),     0)
    - COALESCE(SUM(m.quantity) FILTER (WHERE m.movement_type = 'write_off'),  0)
    + COALESCE(SUM(m.quantity) FILTER (WHERE m.movement_type = 'correct_up'),   0)
    - COALESCE(SUM(m.quantity) FILTER (WHERE m.movement_type = 'correct_down'), 0)
     AS balance,
  (si.expires_at IS NOT NULL AND si.expires_at < current_date) AS is_expired
FROM core.supply_items AS si
JOIN core.supplies AS s
  ON s.supply_id = si.supply_id
LEFT JOIN core.stock_movements AS m 
  ON m.supply_item_id = si.supply_item_id
GROUP BY si.supply_item_id,
  s.store_id,
  si.material_id,
  si.expires_at,
  si.accepted_quantity;

COMMIT;
