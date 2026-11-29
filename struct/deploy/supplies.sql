-- Deploy struct:supplies to pg
-- requires: directory
-- requires: store
-- requires: employee

BEGIN;

CREATE TABLE core.supplies (
  supply_id int GENERATED ALWAYS AS IDENTITY,
  supplier_id int NOT NULL,
  store_id int NOT NULL,
  received_by int NOT NULL,
  supply_date date NOT NULL DEFAULT current_date,

  CONSTRAINT pk_supplies PRIMARY KEY (supply_id),
  CONSTRAINT fk_supplies_supplier FOREIGN KEY (supplier_id)
      REFERENCES core.suppliers (supplier_id) ON DELETE RESTRICT,
  CONSTRAINT fk_supplies_store FOREIGN KEY (store_id)
      REFERENCES core.stores (store_id) ON DELETE RESTRICT,
  CONSTRAINT fk_supplies_receiver FOREIGN KEY (received_by)
      REFERENCES core.employees (employee_id) ON DELETE RESTRICT
);

COMMIT;
