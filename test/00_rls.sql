\set mgr 1
\set foreign_store 4

SET ROLE manager;

-- 1. без параметра ничего не видно
SELECT count(*) AS orders_no_param FROM core.customer_orders;      -- ожидается 0

-- 2. с параметром только свои магазины
SELECT set_config('app.employee_id', :'mgr', false);
SELECT DISTINCT store_id FROM core.customer_orders;                -- только магазины менеджера
SELECT count(*) FROM core.v_my_batch_balance;                      -- только свои партии

-- 3. ожидаемые отказы
SELECT * FROM core.v_batch_balance;                                -- permission denied
INSERT INTO core.requests (store_id, request_by)
VALUES (:foreign_store, :mgr);                                     -- new row violates row-level security policy

RESET ROLE;
