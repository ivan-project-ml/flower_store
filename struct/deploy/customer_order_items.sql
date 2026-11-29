-- Deploy struct:customer_order_items to pg
-- requires: customer_orders

BEGIN;

CREATE TABLE core.customer_order_items (
  order_item_id int GENERATED ALWAYS AS IDENTITY,
  order_id int NOT NULL,
  product_id int NOT NULL,
  quantity int NOT NULL,
  unit_price numeric(10,2) NOT NULL,
  color_scheme text,

  CONSTRAINT pk_customer_order_items PRIMARY KEY (order_item_id),
  CONSTRAINT fk_customer_order_items_order FOREIGN KEY (order_id)
    REFERENCES core.customer_orders (order_id) ON DELETE RESTRICT,
  CONSTRAINT fk_customer_order_items_product FOREIGN KEY (product_id)
    REFERENCES core.products (product_id) ON DELETE RESTRICT,
  CONSTRAINT ck_customer_order_items_quantity CHECK (quantity > 0),
  CONSTRAINT ck_customer_order_items_price CHECK (unit_price > 0),
  CONSTRAINT ck_customer_order_items_color CHECK (color_scheme IS NULL OR TRIM(color_scheme) <> '')
);

COMMIT;
