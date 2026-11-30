-- Deploy grant:grants_salesperson to pg
-- requires: base_privileges

BEGIN;

GRANT USAGE ON SCHEMA core TO salesperson;

GRANT SELECT, INSERT ON
    core.customers
TO salesperson;

GRANT SELECT ON
    core.categories,
    core.cities,
    core.customer_order_items,
    core.customer_orders,
    core.order_item_exclusions,
    core.products,
    core.store_products,
    core.stores,
    core.v_product_availability
TO salesperson;

COMMIT;
