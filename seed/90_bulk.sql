\set ON_ERROR_STOP on

-- Только заказы и позиции: движения запасов не создаются (остатки не рассчитаны
-- на такой объём). Запускать ДО триггеров этапа 5 либо понимать, что данные
-- нужны только для планов запросов. Запуск: scripts/seed.sh --bulk

\if :{?bulk_customers}
\else
    \set bulk_customers 5000
\endif
\if :{?bulk_orders}
\else
    \set bulk_orders 50000
\endif

SELECT setseed(0.42);

SELECT coalesce(max(customer_id), 0) AS first_cust  FROM core.customers       \gset
SELECT coalesce(max(order_id), 0)    AS first_order FROM core.customer_orders \gset

BEGIN;

INSERT INTO core.customers (customer_name, customer_phone, customer_email)
SELECT 'Клиент ' || g,
       '+79001' || lpad(g::text, 6, '0'),
       'bulk' || g || '@example.com'
FROM generate_series(1, :bulk_customers) AS g;

-- Заказы: сотрудники берутся из работающих в магазине, статусы только done и cancelled
WITH staff AS (
    SELECT es.store_id, array_agg(es.employee_id ORDER BY es.employee_id) AS ids
    FROM core.employee_stores es
    JOIN core.employees e ON e.employee_id = es.employee_id
    WHERE e.fire_date IS NULL
    GROUP BY es.store_id
), st AS (
    SELECT s.store_id, staff.ids, row_number() OVER (ORDER BY s.store_id) AS rn
    FROM core.stores s
    JOIN staff ON staff.store_id = s.store_id
), n AS (
    SELECT count(*) AS cnt FROM st
), gen AS (
    SELECT g,
           random() AS r1, random() AS r2, random() AS r3, random() AS r4, random() AS r5,
           now() - random() * interval '180 days' AS created_at
    FROM generate_series(1, :bulk_orders) AS g
), x AS (
    SELECT gen.*, st.store_id, st.ids, (gen.r4 < 0.9) AS is_done
    FROM gen
    CROSS JOIN n
    JOIN st ON st.rn = 1 + (gen.g % n.cnt)
)
INSERT INTO core.customer_orders (
    customer_id, store_id, created_by, picker_id,
    order_type, order_status, created_at, end_at, delivery_address
)
SELECT CASE WHEN x.r1 < 0.1 THEN NULL
            ELSE :first_cust + 1 + floor(x.r2 * :bulk_customers)::int END,
       x.store_id,
       x.ids[1 + floor(x.r3 * cardinality(x.ids))::int],
       CASE WHEN x.is_done THEN x.ids[1 + floor(x.r5 * cardinality(x.ids))::int] END,
       CASE WHEN x.g % 4 = 0 THEN 'delivery' ELSE 'in_store' END::core.order_type,
       CASE WHEN x.is_done THEN 'done' ELSE 'cancelled' END::core.order_status,
       x.created_at,
       x.created_at + make_interval(mins => 10 + floor(x.r1 * 90)::int),
       CASE WHEN x.g % 4 = 0 THEN 'Адрес доставки ' || x.g END
FROM x;

-- Позиции: от одной до трёх из ассортимента магазина
INSERT INTO core.customer_order_items (order_id, product_id, quantity, unit_price)
SELECT o.order_id, p.product_id, 1 + floor(random() * 3)::int, p.price
FROM core.customer_orders o
CROSS JOIN LATERAL (
    SELECT pr.product_id, pr.price
    FROM core.store_products sp
    JOIN core.products pr ON pr.product_id = sp.product_id
    WHERE sp.store_id = o.store_id
    ORDER BY random()
    LIMIT 1 + (random() * 2)::int
) p
WHERE o.order_id > :first_order;

COMMIT;

ANALYZE core.customers;
ANALYZE core.customer_orders;
ANALYZE core.customer_order_items;

SELECT 'customers' AS tbl, count(*) FROM core.customers
UNION ALL SELECT 'customer_orders',      count(*) FROM core.customer_orders
UNION ALL SELECT 'customer_order_items', count(*) FROM core.customer_order_items;
