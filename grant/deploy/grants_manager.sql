-- Deploy grant:grants_manager to pg
-- requires: base_privileges

BEGIN;

GRANT USAGE ON SCHEMA core TO manager;

GRANT SELECT, INSERT, UPDATE ON
    core.customers,
    core.request_items,
    core.requests,
    core.supplies,
    core.supply_items
TO manager;

GRANT SELECT ON
    core.categories,
    core.cities,
    core.customer_order_items,
    core.customer_orders,
    core.emp_positions,
    core.employee_stores,
    core.materials,
    core.order_item_exclusions,
    core.product_components,
    core.products,
    core.stock_movements,
    core.store_products,
    core.stores,
    core.suppliers,
    core.v_batch_balance,
    core.v_product_availability
TO manager;

GRANT SELECT (employee_id, emp_position_id, last_name, first_name, middle_name, employee_phone, employee_email, birth_date, hire_date, fire_date, employee_info)
    ON core.employees TO manager;

COMMIT;
