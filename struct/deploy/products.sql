-- Deploy struct:products to pg
-- requires: directory

BEGIN;

CREATE TABLE core.products (
    product_id          int GENERATED ALWAYS AS IDENTITY,
    category_id         int           NOT NULL,
    product_name        varchar(50)   NOT NULL,
    price               numeric(10,2) NOT NULL,
    assembly_minutes    int           NOT NULL,
    product_description text,

    CONSTRAINT pk_products PRIMARY KEY (product_id),
    CONSTRAINT fk_products_category FOREIGN KEY (category_id)
        REFERENCES core.categories (category_id) ON DELETE RESTRICT,
    CONSTRAINT ck_products_name_not_blank CHECK (btrim(product_name) <> ''),
    CONSTRAINT ck_products_price_positive CHECK (price > 0),
    CONSTRAINT ck_products_assembly_positive CHECK (assembly_minutes > 0),
    CONSTRAINT ck_products_description_not_blank
        CHECK (product_description IS NULL OR btrim(product_description) <> '')
);

CREATE UNIQUE INDEX idx_uq_products_name
    ON core.products (lower(product_name));

COMMIT;
