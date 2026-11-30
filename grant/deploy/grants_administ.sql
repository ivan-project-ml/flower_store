-- Deploy grant:grants_administ to pg
-- requires: base_privileges

BEGIN;

GRANT USAGE ON SCHEMA core, account, report TO administ;

GRANT SELECT, INSERT, UPDATE, DELETE ON
    account.roles,
    core.categories,
    core.cities,
    core.emp_positions,
    core.employee_stores,
    core.materials,
    core.product_components,
    core.products,
    core.store_products,
    core.stores,
    core.suppliers
TO administ;

GRANT SELECT, INSERT, UPDATE ON
    core.customers,
    core.employees,
    core.request_items,
    core.requests,
    core.supplies,
    core.supply_items
TO administ;

GRANT SELECT ON
    core.customer_order_items,
    core.customer_orders,
    core.order_item_exclusions,
    core.stock_movements,
    core.v_batch_balance,
    core.v_product_availability
TO administ;

GRANT SELECT (account_id, employee_id, role_id, login, is_active, created_at)
    ON account.user_accounts TO administ;

COMMIT;
