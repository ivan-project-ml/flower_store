-- Verify grant:grants_analyst on pg

BEGIN;

DO $$
DECLARE
    r record;
BEGIN
    FOR r IN
        WITH want(obj, privs) AS (
            VALUES
                ('account.roles', 'S'),
                ('core.categories', 'S'),
                ('core.cities', 'S'),
                ('core.customer_order_items', 'S'),
                ('core.customer_orders', 'S'),
                ('core.customers', 'S'),
                ('core.emp_positions', 'S'),
                ('core.employee_stores', 'S'),
                ('core.employees', 'S'),
                ('core.materials', 'S'),
                ('core.order_item_exclusions', 'S'),
                ('core.product_components', 'S'),
                ('core.products', 'S'),
                ('core.request_items', 'S'),
                ('core.requests', 'S'),
                ('core.stock_movements', 'S'),
                ('core.store_products', 'S'),
                ('core.stores', 'S'),
                ('core.suppliers', 'S'),
                ('core.supplies', 'S'),
                ('core.supply_items', 'S'),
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
               has_table_privilege('analyst', o.oid, p.priv) AS actual,
               (position(p.code IN COALESCE(w.privs, '')) > 0) AS wanted
        FROM objs o
        CROSS JOIN p
        LEFT JOIN want w ON w.obj = o.obj
    LOOP
        IF r.actual IS DISTINCT FROM r.wanted THEN
            RAISE EXCEPTION 'analyst: % на %: ожидалось %, фактически %',
                r.priv, r.obj, r.wanted, r.actual;
        END IF;
    END LOOP;
END
$$;

DO $$
DECLARE
    r record;
BEGIN
    FOR r IN
        SELECT t.sch, t.usage_wanted,
               has_schema_privilege('analyst', t.sch, 'USAGE')  AS usage_actual,
               has_schema_privilege('analyst', t.sch, 'CREATE') AS create_actual
        FROM (VALUES ('core', true), ('account', true), ('report', true)) AS t(sch, usage_wanted)
    LOOP
        IF r.usage_actual <> r.usage_wanted THEN
            RAISE EXCEPTION 'analyst: USAGE на схему %: ожидалось %, фактически %',
                r.sch, r.usage_wanted, r.usage_actual;
        END IF;
        IF r.create_actual THEN
            RAISE EXCEPTION 'analyst: неожиданное CREATE на схему %', r.sch;
        END IF;
    END LOOP;
END
$$;

DO $$
DECLARE
    r record;
BEGIN
    FOR r IN
        SELECT a.attname,
               has_column_privilege('analyst', 'account.user_accounts'::regclass, a.attnum, 'SELECT') AS actual,
               (a.attname IN ('account_id', 'employee_id', 'role_id', 'login', 'is_active', 'created_at')) AS wanted
        FROM pg_attribute a
        WHERE a.attrelid = 'account.user_accounts'::regclass AND a.attnum > 0 AND NOT a.attisdropped
    LOOP
        IF r.actual <> r.wanted THEN
            RAISE EXCEPTION 'analyst: SELECT на account.user_accounts.%: ожидалось %, фактически %',
                r.attname, r.wanted, r.actual;
        END IF;
    END LOOP;
END
$$;

ROLLBACK;
