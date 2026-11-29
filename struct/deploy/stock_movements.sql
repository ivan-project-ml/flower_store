-- Deploy struct:stock_movements to pg
-- requires: type
-- requires: employee
-- requires: customer_orders
-- requires: supply_items

BEGIN;

CREATE TABLE core.stock_movements (
  movement_id int GENERATED ALWAYS AS IDENTITY,
  supply_item_id int NOT NULL,
  order_id int,
  employee_id int NOT NULL,
  movement_type core.movement NOT NULL,
  quantity int NOT NULL,
  moved_at timestamptz NOT NULL DEFAULT now(),
  movement_comment text,

  CONSTRAINT pk_stock_movements PRIMARY KEY (movement_id),
  CONSTRAINT fk_stock_movements_supply_item FOREIGN KEY (supply_item_id)
      REFERENCES core.supply_items (supply_item_id) ON DELETE RESTRICT,
  CONSTRAINT fk_stock_movements_order FOREIGN KEY (order_id)
      REFERENCES core.customer_orders (order_id) ON DELETE RESTRICT,
  CONSTRAINT fk_stock_movements_employee FOREIGN KEY (employee_id)
      REFERENCES core.employees (employee_id) ON DELETE RESTRICT,
  CONSTRAINT ck_stock_movements_quantity CHECK (quantity > 0),
  CONSTRAINT ck_stock_movements_order CHECK ((movement_type IN ('order_issue', 'return')) = (order_id IS NOT NULL)),
  CONSTRAINT ck_stock_movements_comment CHECK (movement_comment IS NULL OR TRIM(movement_comment) <> ''),
  CONSTRAINT ck_stock_movements_comment_required CHECK (movement_type IN ('order_issue', 'return') OR movement_comment IS NOT NULL)
);

COMMIT;
