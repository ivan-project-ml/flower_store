-- Verify grant:grants_manager on pg

BEGIN;

DO $$
DECLARE
    r record;
BEGIN
    FOR r IN
        WITH want(obj, privs) AS (
            VALUES
                ('core.categories', 'S'),
                ('core.cities', 'S'),
                ('core.customer_order_items', 'S'),
                ('core.customer_orders', 'S'),
                ('core.customers', 'SIU'),
                ('core.emp_positions', 'S'),
                ('core.employee_stores', 'S'),
                ('core.materials', 'S'),
                ('core.order_item_exclusions', 'S'),
                ('core.product_components', 'S'),
                ('core.products', 'S'),
                ('core.request_items', 'SIU'),
                ('core.requests', 'SIU'),
                ('core.stock_movements', 'S'),
                ('core.store_products', 'S'),
                ('core.stores', 'S'),
                ('core.suppliers', 'S'),
                ('core.supplies', 'SIU'),
                ('core.supply_items', 'SIU'),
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
               has_table_privilege('manager', o.oid, p.priv) AS actual,
               (position(p.code IN COALESCE(w.privs, '')) > 0) AS wanted
        FROM objs o
        CROSS JOIN p
        LEFT JOIN want w ON w.obj = o.obj
    LOOP
        IF r.actual IS DISTINCT FROM r.wanted THEN
            RAISE EXCEPTION 'manager: % на %: ожидалось %, фактически %',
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
               has_schema_privilege('manager', t.sch, 'USAGE')  AS usage_actual,
               has_schema_privilege('manager', t.sch, 'CREATE') AS create_actual
        FROM (VALUES ('core', true), ('account', false), ('report', false)) AS t(sch, usage_wanted)
    LOOP
        IF r.usage_actual <> r.usage_wanted THEN
            RAISE EXCEPTION 'manager: USAGE на схему %: ожидалось %, фактически %',
                r.sch, r.usage_wanted, r.usage_actual;
        END IF;
        IF r.create_actual THEN
            RAISE EXCEPTION 'manager: неожиданное CREATE на схему %', r.sch;
        END IF;
    END LOOP;
END
$$;

-- 3. Колонки: SELECT на core.employees
DO $$
DECLARE
    r record;
BEGIN
    FOR r IN
        SELECT a.attname,
               has_column_privilege('manager', 'core.employees'::regclass, a.attnum, 'SELECT') AS actual,
               (a.attname IN ('employee_id', 'emp_position_id', 'last_name', 'first_name', 'middle_name', 'employee_phone', 'employee_email', 'birth_date', 'hire_date', 'fire_date', 'employee_info')) AS wanted
        FROM pg_attribute a
        WHERE a.attrelid = 'core.employees'::regclass AND a.attnum > 0 AND NOT a.attisdropped
    LOOP
        IF r.actual <> r.wanted THEN
            RAISE EXCEPTION 'manager: SELECT на core.employees.%: ожидалось %, фактически %',
                r.attname, r.wanted, r.actual;
        END IF;
    END LOOP;
END
$$;

ROLLBACK;
