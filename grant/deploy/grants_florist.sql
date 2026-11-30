-- Deploy grant:grants_florist to pg
-- requires: base_privileges

BEGIN;

GRANT USAGE ON SCHEMA core TO florist;

GRANT SELECT, INSERT ON
    core.request_items
TO florist;

GRANT SELECT ON
    core.categories,
    core.customer_order_items,
    core.customer_orders,
    core.materials,
    core.order_item_exclusions,
    core.product_components,
    core.products,
    core.requests,
    core.store_products,
    core.v_batch_balance,
    core.v_product_availability
TO florist;

GRANT UPDATE (order_status, picker_id, end_at)
    ON core.customer_orders TO florist;

GRANT INSERT (store_id, request_by)
    ON core.requests TO florist;

COMMIT;
