\set ON_ERROR_STOP on

BEGIN;

DO $$
BEGIN
    IF current_database() NOT LIKE 'flower\_%' THEN
        RAISE EXCEPTION 'Очистка запрещена: БД "%" не подходит под шаблон flower_*',
            current_database();
    END IF;

    IF inet_server_addr() IS NOT NULL
       AND host(inet_server_addr()) NOT IN ('127.0.0.1', '::1') THEN
        RAISE EXCEPTION 'Очистка запрещена: сервер не локальный (%)',
            inet_server_addr();
    END IF;
END
$$;

TRUNCATE TABLE
    core.order_item_exclusions,
    core.customer_order_items,
    core.stock_movements,
    core.customer_orders,
    core.customers,
    core.request_items,
    core.requests,
    core.supply_items,
    core.supplies,
    core.suppliers,
    core.product_components,
    core.store_products,
    core.products,
    core.categories,
    core.materials,
    core.employee_stores,
    core.employees,
    core.emp_positions,
    core.stores,
    core.cities,
    account.user_accounts,
    account.roles
RESTART IDENTITY CASCADE;

COMMIT;
\echo 'Данные удалены, счётчики id сброшены'
