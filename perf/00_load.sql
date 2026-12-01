\set ON_ERROR_STOP on
\set orders   200000
\set supplies 5000

SET session_replication_role = replica;

CREATE TEMP TABLE perf_pool AS
SELECT row_number() OVER (ORDER BY store_id, employee_id) AS n, store_id, employee_id
FROM core.employee_stores;

CREATE TEMP TABLE perf_products AS
SELECT row_number() OVER (ORDER BY product_id) AS n, product_id, price FROM core.products;

CREATE TEMP TABLE perf_materials AS
SELECT row_number() OVER (ORDER BY material_id) AS n, material_id FROM core.materials;

CREATE TEMP TABLE perf_customers AS
SELECT row_number() OVER (ORDER BY customer_id) AS n, customer_id FROM core.customers;

SELECT coalesce(max(order_id), 0)  AS first_order  FROM core.customer_orders \gset
SELECT coalesce(max(supply_id), 0) AS first_supply FROM core.supplies \gset

INSERT INTO core.supplies (supplier_id, store_id, received_by, supply_date)
SELECT (SELECT min(supplier_id) FROM core.suppliers),
       p.store_id, p.employee_id, current_date - (g % 60)
FROM generate_series(1, :supplies) AS g
JOIN perf_pool AS p ON p.n = 1 + g % (SELECT count(*) FROM perf_pool);

INSERT INTO core.supply_items
    (supply_id, material_id, delivered_quantity, accepted_quantity, expires_at, unit_price)
SELECT s.supply_id, m.material_id, 1000000, 1000000,
       CASE WHEN k = 4 THEN NULL ELSE s.supply_date + (30 + 10 * k) END,
       10 + k
FROM core.supplies AS s
CROSS JOIN generate_series(1, 4) AS k
JOIN perf_materials AS m ON m.n = 1 + (s.supply_id * 4 + k) % (SELECT count(*) FROM perf_materials)
WHERE s.supply_id > :first_supply;

CREATE TEMP TABLE perf_batches AS
SELECT row_number() OVER (ORDER BY supply_item_id) AS n, supply_item_id
FROM core.supply_items WHERE supply_id > :first_supply;

INSERT INTO core.customer_orders
    (store_id, created_by, picker_id, customer_id, order_type, order_status,
     created_at, end_at, delivery_address)
SELECT p.store_id, p.employee_id, p.employee_id, c.customer_id,
       t.order_type, t.status, t.created,
       CASE WHEN t.status IN ('done', 'cancelled')
            THEN t.created + interval '40 minutes' + (g % 60) * interval '1 minute' END,
       CASE WHEN t.order_type = 'delivery' THEN 'ул. Тестовая, ' || g END
FROM generate_series(1, :orders) AS g
CROSS JOIN LATERAL (
    SELECT (CASE WHEN g % 3 = 0 THEN 'delivery' ELSE 'in_store' END)::core.order_type AS order_type,
           (CASE g % 20 WHEN 16 THEN 'cancelled' WHEN 17 THEN 'created'
                        WHEN 18 THEN 'in_progress' WHEN 19 THEN 'assembled'
                        ELSE 'done' END)::core.order_status AS status,
           now() - (g % 365) * interval '1 day' - (g % 1440) * interval '1 minute' AS created
) AS t
JOIN perf_pool AS p ON p.n = 1 + g % (SELECT count(*) FROM perf_pool)
LEFT JOIN perf_customers AS c ON c.n = 1 + g % (SELECT greatest(count(*), 1) FROM perf_customers);

INSERT INTO core.customer_order_items (order_id, product_id, quantity, unit_price)
SELECT o.order_id, pr.product_id, 1 + (o.order_id + k) % 5, pr.price
FROM core.customer_orders AS o
CROSS JOIN LATERAL generate_series(1, 1 + o.order_id % 3) AS k
JOIN perf_products AS pr ON pr.n = 1 + (o.order_id * 7 + k) % (SELECT count(*) FROM perf_products)
WHERE o.order_id > :first_order;

INSERT INTO core.stock_movements
    (supply_item_id, order_id, employee_id, movement_type, quantity, moved_at)
SELECT b.supply_item_id, o.order_id, o.created_by, 'order_issue'::core.movement,
       1 + o.order_id % 3, o.created_at
FROM core.customer_orders AS o
CROSS JOIN generate_series(1, 2) AS k
JOIN perf_batches AS b ON b.n = 1 + (o.order_id * 3 + k) % (SELECT count(*) FROM perf_batches)
WHERE o.order_id > :first_order;

RESET session_replication_role;
VACUUM (ANALYZE);  
