-- Deploy struct:supply_items to pg
-- requires: supplies

BEGIN;

CREATE TABLE core.supply_items (
  supply_item_id int GENERATED ALWAYS AS IDENTITY,
  supply_id int NOT NULL,
  material_id int NOT NULL,
  delivered_quantity int NOT NULL,
  accepted_quantity int NOT NULL,
  expires_at date,
  unit_price numeric(10,2) NOT NULL,

  CONSTRAINT pk_supply_items PRIMARY KEY (supply_item_id),
  CONSTRAINT fk_supply_items_supply FOREIGN KEY (supply_id)
      REFERENCES core.supplies (supply_id) ON DELETE RESTRICT,
  CONSTRAINT fk_supply_items_material FOREIGN KEY (material_id)
      REFERENCES core.materials (material_id) ON DELETE RESTRICT,
  CONSTRAINT ck_supply_items_delivered CHECK (delivered_quantity > 0),
  CONSTRAINT ck_supply_items_accepted CHECK (accepted_quantity >= 0 AND accepted_quantity <= delivered_quantity),
  CONSTRAINT ck_supply_items_price CHECK (unit_price > 0)
);

COMMIT;
