\set ON_ERROR_STOP on
SET max_parallel_workers_per_gather = 0;
SET jit = off;

SELECT store_id AS store, employee_id AS emp
FROM core.employee_stores ORDER BY store_id, employee_id LIMIT 1 \gset
SELECT supply_item_id AS batch FROM core.supply_items ORDER BY supply_item_id DESC LIMIT 1 \gset
SELECT si.material_id AS mat, s.store_id AS bstore
FROM core.supply_items si JOIN core.supplies s USING (supply_id)
WHERE si.supply_item_id = :batch \gset

\echo '--- Q1: открытые заказы магазина'
EXPLAIN (ANALYZE, BUFFERS)
SELECT order_id, created_at, order_status
FROM core.customer_orders
WHERE store_id = :store AND order_status IN ('created', 'in_progress', 'assembled')
ORDER BY created_at;

\echo '--- Q2: выручка по магазинам за месяц (отчёт аналитика)'
EXPLAIN (ANALYZE, BUFFERS)
SELECT o.store_id, sum(i.quantity * i.unit_price) AS revenue
FROM core.customer_orders AS o
JOIN core.customer_order_items AS i ON i.order_id = o.order_id
WHERE o.order_status = 'done'
  AND o.created_at >= now() - interval '60 days' AND o.created_at < now() - interval '30 days'
GROUP BY o.store_id;

\echo '--- Q3: остаток одной партии (как fn_batch_net)'
EXPLAIN (ANALYZE, BUFFERS)
SELECT COALESCE(sum(core.fn_movement_delta(movement_type, quantity)), 0)
FROM core.stock_movements WHERE supply_item_id = :batch;

\echo '--- Q4: выбор партий под резерв (как fn_create_order)'
EXPLAIN (ANALYZE, BUFFERS)
SELECT si.supply_item_id, si.accepted_quantity
FROM core.supply_items AS si
JOIN core.supplies AS s ON s.supply_id = si.supply_id
WHERE s.store_id = :bstore AND si.material_id = :mat AND si.accepted_quantity > 0
  AND (si.expires_at IS NULL OR si.expires_at >= current_date)
ORDER BY si.expires_at NULLS LAST, si.supply_item_id;

\echo '--- Q5: работа сборщика за 90 дней (отчёт по сотрудникам)'
EXPLAIN (ANALYZE, BUFFERS)
SELECT count(*) AS done_orders, avg(end_at - created_at) AS avg_assembly
FROM core.customer_orders
WHERE picker_id = :emp AND order_status = 'done' AND created_at >= now() - interval '90 days';

\echo '--- Q6: заказы под RLS менеджера'
SET ROLE manager;
SELECT set_config('app.employee_id', :'emp', false);
EXPLAIN (ANALYZE, BUFFERS)
SELECT order_id FROM core.customer_orders
WHERE order_status = 'created' ORDER BY created_at LIMIT 20;
RESET ROLE;
