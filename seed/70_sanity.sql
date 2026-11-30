\set ON_ERROR_STOP on

DO $$
DECLARE
    n int;
BEGIN
    SELECT count(*) INTO n FROM core.v_batch_balance WHERE balance < 0;
    IF n > 0 THEN
        RAISE EXCEPTION 'Отрицательный остаток у % партий', n;
    END IF;

    SELECT count(*) INTO n
    FROM core.stock_movements sm
    JOIN core.customer_orders o ON o.order_id = sm.order_id
    JOIN core.supply_items si   ON si.supply_item_id = sm.supply_item_id
    JOIN core.supplies su       ON su.supply_id = si.supply_id
    WHERE su.store_id <> o.store_id;
    IF n > 0 THEN
        RAISE EXCEPTION 'Движений с несовпадающим магазином партии и заказа: %', n;
    END IF;

    SELECT count(*) INTO n
    FROM core.stock_movements sm
    JOIN core.supply_items si ON si.supply_item_id = sm.supply_item_id
    JOIN core.supplies su     ON su.supply_id = si.supply_id
    WHERE NOT EXISTS (
        SELECT 1 FROM core.employee_stores es
        WHERE es.employee_id = sm.employee_id AND es.store_id = su.store_id
    );
    IF n > 0 THEN
        RAISE EXCEPTION 'Движений, сделанных сотрудником не из магазина партии: %', n;
    END IF;

    SELECT count(*) INTO n
    FROM core.customer_orders o
    WHERE NOT EXISTS (SELECT 1 FROM core.employee_stores es
                      WHERE es.employee_id = o.created_by AND es.store_id = o.store_id)
       OR (o.picker_id IS NOT NULL AND NOT EXISTS (
              SELECT 1 FROM core.employee_stores es
              WHERE es.employee_id = o.picker_id AND es.store_id = o.store_id));
    IF n > 0 THEN
        RAISE EXCEPTION 'Заказов с создателем или сборщиком не из магазина заказа: %', n;
    END IF;

    SELECT count(*) INTO n
    FROM core.supplies su
    WHERE NOT EXISTS (SELECT 1 FROM core.employee_stores es
                      WHERE es.employee_id = su.received_by AND es.store_id = su.store_id);
    IF n > 0 THEN
        RAISE EXCEPTION 'Поставок, принятых сотрудником не из магазина: %', n;
    END IF;

    SELECT count(*) INTO n
    FROM core.customer_order_items i
    JOIN core.customer_orders o ON o.order_id = i.order_id
    WHERE NOT EXISTS (SELECT 1 FROM core.store_products sp
                      WHERE sp.store_id = o.store_id AND sp.product_id = i.product_id);
    IF n > 0 THEN
        RAISE EXCEPTION 'Позиций заказов вне ассортимента магазина: %', n;
    END IF;

    -- исключаемые материалы: только цветы из состава позиции
    SELECT count(*) INTO n
    FROM core.order_item_exclusions x
    JOIN core.customer_order_items i ON i.order_item_id = x.order_item_id
    JOIN core.materials m            ON m.material_id = x.material_id
    WHERE m.material_type <> 'flower'::core.material_type
       OR NOT EXISTS (SELECT 1 FROM core.product_components pc
                      WHERE pc.product_id = i.product_id AND pc.material_id = x.material_id);
    IF n > 0 THEN
        RAISE EXCEPTION 'Некорректных исключений материалов: %', n;
    END IF;
END
$$;

-- 2. Пароли тестовых аккаунтов совпадают с переданным seed_password
SELECT (count(*) FILTER (WHERE password_hash <> crypt(:'seed_password', password_hash)) = 0) AS hashes_ok
FROM account.user_accounts \gset

\if :hashes_ok
    \echo 'Хеши паролей: ок'
\else
    DO $$ BEGIN RAISE EXCEPTION 'Хеш пароля не совпадает с seed_password у части аккаунтов'; END $$;
\endif

\echo 'Жёсткие проверки пройдены'

-- 3. Сводные выборки (для глаз и для отчёта)

\echo '-- Число строк по таблицам'
SELECT 'cities' AS tbl, count(*) FROM core.cities
UNION ALL SELECT 'stores',                count(*) FROM core.stores
UNION ALL SELECT 'employees',             count(*) FROM core.employees
UNION ALL SELECT 'employee_stores',       count(*) FROM core.employee_stores
UNION ALL SELECT 'categories',            count(*) FROM core.categories
UNION ALL SELECT 'products',              count(*) FROM core.products
UNION ALL SELECT 'materials',             count(*) FROM core.materials
UNION ALL SELECT 'product_components',    count(*) FROM core.product_components
UNION ALL SELECT 'store_products',        count(*) FROM core.store_products
UNION ALL SELECT 'suppliers',             count(*) FROM core.suppliers
UNION ALL SELECT 'supplies',              count(*) FROM core.supplies
UNION ALL SELECT 'supply_items',          count(*) FROM core.supply_items
UNION ALL SELECT 'customers',             count(*) FROM core.customers
UNION ALL SELECT 'customer_orders',       count(*) FROM core.customer_orders
UNION ALL SELECT 'customer_order_items',  count(*) FROM core.customer_order_items
UNION ALL SELECT 'order_item_exclusions', count(*) FROM core.order_item_exclusions
UNION ALL SELECT 'stock_movements',       count(*) FROM core.stock_movements
UNION ALL SELECT 'requests',              count(*) FROM core.requests
UNION ALL SELECT 'request_items',         count(*) FROM core.request_items
UNION ALL SELECT 'user_accounts',         count(*) FROM account.user_accounts
ORDER BY 1;

\echo '-- Типы движений'
SELECT movement_type, count(*) AS movements, sum(quantity) AS total_qty
FROM core.stock_movements
GROUP BY movement_type
ORDER BY movement_type;

\echo '-- Выручка по магазинам (только завершённые заказы)'
SELECT s.store_name,
       count(DISTINCT o.order_id)          AS done_orders,
       sum(i.quantity * i.unit_price)      AS revenue
FROM core.customer_orders o
JOIN core.stores s               ON s.store_id = o.store_id
JOIN core.customer_order_items i ON i.order_id = o.order_id
WHERE o.order_status = 'done'
GROUP BY s.store_name
ORDER BY revenue DESC;

\echo '-- Партии: просроченные и с нулевым остатком'
SELECT s.store_name, m.material_name, vb.expires_at, vb.accepted_quantity, vb.balance, vb.is_expired
FROM core.v_batch_balance vb
JOIN core.stores s    ON s.store_id = vb.store_id
JOIN core.materials m ON m.material_id = vb.material_id
WHERE vb.is_expired OR vb.balance = 0
ORDER BY s.store_name, m.material_name;

\echo '-- Доступность позиций по магазинам'
SELECT s.store_name,
       count(*) FILTER (WHERE pa.is_available)     AS available,
       count(*) FILTER (WHERE NOT pa.is_available) AS unavailable
FROM core.v_product_availability pa
JOIN core.stores s ON s.store_id = pa.store_id
GROUP BY s.store_name
ORDER BY s.store_name;

\echo '-- Недоступные позиции (в ассортименте магазина)'
SELECT s.store_name, p.product_name
FROM core.v_product_availability pa
JOIN core.stores s    ON s.store_id = pa.store_id
JOIN core.products p  ON p.product_id = pa.product_id
JOIN core.store_products sp ON sp.store_id = pa.store_id AND sp.product_id = pa.product_id
WHERE NOT pa.is_available
ORDER BY s.store_name, p.product_name;

\echo '-- Сотрудники в нескольких магазинах'
SELECT e.last_name, count(*) AS stores, string_agg(s.store_name, ', ' ORDER BY s.store_name) AS store_list
FROM core.employee_stores es
JOIN core.employees e ON e.employee_id = es.employee_id
JOIN core.stores s    ON s.store_id = es.store_id
GROUP BY e.last_name
HAVING count(*) > 1
ORDER BY e.last_name;

\echo '-- Заявки на закупку по статусам'
SELECT request_status, count(*) AS requests
FROM core.requests
GROUP BY request_status
ORDER BY request_status;
