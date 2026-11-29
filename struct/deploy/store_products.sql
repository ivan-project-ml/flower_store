-- Deploy struct:store_products to pg
-- requires: store
-- requires: products

BEGIN;

CREATE TABLE core.store_products (
    store_id   int NOT NULL,
    product_id int NOT NULL,

    CONSTRAINT pk_store_products PRIMARY KEY (store_id, product_id),
    CONSTRAINT fk_store_products_store FOREIGN KEY (store_id)
        REFERENCES core.stores (store_id) ON DELETE RESTRICT,
    CONSTRAINT fk_store_products_product FOREIGN KEY (product_id)
        REFERENCES core.products (product_id) ON DELETE RESTRICT
);

COMMIT;
