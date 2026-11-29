-- Deploy struct:request_items to pg
-- requires: requests

BEGIN;

CREATE TABLE core.request_items (
  request_id int NOT NULL,
  material_id int NOT NULL,
  quantity int NOT NULL,

  CONSTRAINT pk_request_items PRIMARY KEY(request_id, material_id),
  CONSTRAINT fk_request_items_request FOREIGN KEY (request_id)
    REFERENCES core.requests (request_id) ON DELETE RESTRICT,
  CONSTRAINT fk_request_items_material FOREIGN KEY (material_id)
    REFERENCES core.materials (material_id) ON DELETE RESTRICT,
  CONSTRAINT ck_request_items_quantity CHECK (quantity > 0)
);

COMMIT;
