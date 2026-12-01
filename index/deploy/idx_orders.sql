-- Deploy index:idx_orders to pg

BEGIN;

CREATE INDEX idx_customer_orders_store_created
    ON core.customer_orders (store_id, created_at);

CREATE INDEX idx_customer_orders_open
    ON core.customer_orders (store_id, created_at)
    WHERE order_status IN ('created', 'in_progress', 'assembled');

CREATE INDEX idx_customer_orders_created_at
    ON core.customer_orders (created_at);

CREATE INDEX idx_customer_orders_picker
    ON core.customer_orders (picker_id, created_at)
    WHERE picker_id IS NOT NULL;

CREATE INDEX idx_customer_orders_customer
    ON core.customer_orders (customer_id)
    WHERE customer_id IS NOT NULL;

COMMIT;
