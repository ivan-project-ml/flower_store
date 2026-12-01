-- Deploy index:idx_order_items to pg

BEGIN;

CREATE INDEX idx_customer_order_items_order
    ON core.customer_order_items (order_id)
    INCLUDE (product_id, quantity, unit_price);

CREATE INDEX idx_customer_order_items_product
    ON core.customer_order_items (product_id)
    INCLUDE (quantity);

COMMIT;
