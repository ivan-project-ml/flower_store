-- Deploy struct:product_components to pg
-- requires: products

BEGIN;

CREATE TABLE core.product_components (
    product_id  int NOT NULL,
    material_id int NOT NULL,
    quantity    int NOT NULL,

    CONSTRAINT pk_product_components PRIMARY KEY (product_id, material_id),
    CONSTRAINT fk_product_components_product FOREIGN KEY (product_id)
        REFERENCES core.products (product_id) ON DELETE RESTRICT,
    CONSTRAINT fk_product_components_material FOREIGN KEY (material_id)
        REFERENCES core.materials (material_id) ON DELETE RESTRICT,
    CONSTRAINT ck_product_components_quantity_positive CHECK (quantity > 0)
);

COMMIT;
