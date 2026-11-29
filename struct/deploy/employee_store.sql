-- Deploy struct:employee_store to pg
-- requires: employee
-- requires: store

BEGIN;

CREATE TABLE core.employee_stores (
    employee_id int NOT NULL,
    store_id    int NOT NULL,
    CONSTRAINT pk_employee_stores
        PRIMARY KEY (employee_id, store_id),
    CONSTRAINT fk_employee_stores_employee
        FOREIGN KEY (employee_id) REFERENCES core.employees (employee_id)
        ON DELETE RESTRICT,
    CONSTRAINT fk_employee_stores_store
        FOREIGN KEY (store_id) REFERENCES core.stores (store_id)
        ON DELETE RESTRICT
);

COMMIT;
