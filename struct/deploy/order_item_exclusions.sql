-- Deploy struct:order_item_exclusions to pg
-- requires: customer_order_items
-- requires: materials

BEGIN;

CREATE TABLE core.order_item_exclusions (
  order_item_id int NOT NULL,
  material_id int NOT NULL,

  CONSTRAINT pk_order_item_exclusions PRIMARY KEY (order_item_id, material_id),
  CONSTRAINT fk_order_item_exclusions_item FOREIGN KEY (order_item_id)
      REFERENCES core.customer_order_items (order_item_id) ON DELETE RESTRICT,
  CONSTRAINT fk_order_item_exclusions_material FOREIGN KEY (material_id)
      REFERENCES core.materials (material_id) ON DELETE RESTRICT
);

COMMIT;
