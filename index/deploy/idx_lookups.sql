-- Deploy index:idx_lookups to pg

BEGIN;

CREATE INDEX idx_employee_stores_store
    ON core.employee_stores (store_id);

CREATE INDEX idx_products_category
    ON core.products (category_id);

COMMIT;
