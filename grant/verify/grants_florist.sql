-- Verify grant:grants_florist on pg

BEGIN;

DO $$
DECLARE
    r record;
BEGIN
    FOR r IN
        WITH want(obj, privs) AS (
            VALUES
                ('core.categories', 'S'),
                ('core.customer_order_items', 'S'),
                ('core.customer_orders', 'S'),
                ('core.materials', 'S'),
                ('core.order_item_exclusions', 'S'),
                ('core.product_components', 'S'),
                ('core.products', 'S'),
                ('core.request_items', 'SI'),
                ('core.requests', 'S'),
                ('core.store_products', 'S'),
                ('core.v_batch_balance', 'S'),
                ('core.v_product_availability', 'S')
        ), objs AS (
            SELECT c.oid, n.nspname || '.' || c.relname AS obj
            FROM pg_class c
            JOIN pg_namespace n ON n.oid = c.relnamespace
            WHERE n.nspname IN ('core', 'account', 'report')
              AND c.relkind IN ('r', 'p', 'v', 'm', 'f')
        ), p(code, priv) AS (
            VALUES ('S', 'SELECT'), ('I', 'INSERT'), ('U', 'UPDATE'), ('D', 'DELETE'),
                   ('T', 'TRUNCATE'), ('R', 'REFERENCES'), ('G', 'TRIGGER'), ('M', 'MAINTAIN')
        )
        SELECT o.obj, p.priv,
               has_table_privilege('florist', o.oid, p.priv) AS actual,
               (position(p.code IN COALESCE(w.privs, '')) > 0) AS wanted
        FROM objs o
        CROSS JOIN p
        LEFT JOIN want w ON w.obj = o.obj
    LOOP
        IF r.actual IS DISTINCT FROM r.wanted THEN
            RAISE EXCEPTION 'florist: % на %: ожидалось %, фактически %',
                r.priv, r.obj, r.wanted, r.actual;
        END IF;
    END LOOP;
END
$$;

-- 2. Схемы: USAGE только где нужно, CREATE нигде
DO $$
DECLARE
    r record;
BEGIN
    FOR r IN
        SELECT t.sch, t.usage_wanted,
               has_schema_privilege('florist', t.sch, 'USAGE')  AS usage_actual,
               has_schema_privilege('florist', t.sch, 'CREATE') AS create_actual
        FROM (VALUES ('core', true), ('account', false), ('report', false)) AS t(sch, usage_wanted)
    LOOP
        IF r.usage_actual <> r.usage_wanted THEN
            RAISE EXCEPTION 'florist: USAGE на схему %: ожидалось %, фактически %',
                r.sch, r.usage_wanted, r.usage_actual;
        END IF;
        IF r.create_actual THEN
            RAISE EXCEPTION 'florist: неожиданное CREATE на схему %', r.sch;
        END IF;
    END LOOP;
END
$$;

-- 3. Колонки: UPDATE на core.customer_orders
DO $$
DECLARE
    r record;
BEGIN
    FOR r IN
        SELECT a.attname,
               has_column_privilege('florist', 'core.customer_orders'::regclass, a.attnum, 'UPDATE') AS actual,
               (a.attname IN ('order_status', 'picker_id', 'end_at')) AS wanted
        FROM pg_attribute a
        WHERE a.attrelid = 'core.customer_orders'::regclass AND a.attnum > 0 AND NOT a.attisdropped
    LOOP
        IF r.actual <> r.wanted THEN
            RAISE EXCEPTION 'florist: UPDATE на core.customer_orders.%: ожидалось %, фактически %',
                r.attname, r.wanted, r.actual;
        END IF;
    END LOOP;
END
$$;

-- 4. Колонки: INSERT на core.requests
DO $$
DECLARE
    r record;
BEGIN
    FOR r IN
        SELECT a.attname,
               has_column_privilege('florist', 'core.requests'::regclass, a.attnum, 'INSERT') AS actual,
               (a.attname IN ('store_id', 'request_by')) AS wanted
        FROM pg_attribute a
        WHERE a.attrelid = 'core.requests'::regclass AND a.attnum > 0 AND NOT a.attisdropped
    LOOP
        IF r.actual <> r.wanted THEN
            RAISE EXCEPTION 'florist: INSERT на core.requests.%: ожидалось %, фактически %',
                r.attname, r.wanted, r.actual;
        END IF;
    END LOOP;
END
$$;

ROLLBACK;
