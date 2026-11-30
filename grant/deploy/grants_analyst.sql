-- Deploy grant:grants_analyst to pg
-- requires: base_privileges

BEGIN;

GRANT USAGE ON SCHEMA core, account, report TO analyst;

GRANT SELECT ON
    account.roles,
    core.categories,
    core.cities,
    core.customer_order_items,
    core.customer_orders,
    core.customers,
    core.emp_positions,
    core.employee_stores,
    core.employees,
    core.materials,
    core.order_item_exclusions,
    core.product_components,
    core.products,
    core.request_items,
    core.requests,
    core.stock_movements,
    core.store_products,
    core.stores,
    core.suppliers,
    core.supplies,
    core.supply_items,
    core.v_batch_balance,
    core.v_product_availability
TO analyst;

GRANT SELECT (account_id, employee_id, role_id, login, is_active, created_at)
    ON account.user_accounts TO analyst;

COMMIT;
