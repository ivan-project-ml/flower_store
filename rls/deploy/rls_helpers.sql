-- Deploy rls:rls_helpers to pg

BEGIN;

CREATE FUNCTION account.fn_current_employee_id()
RETURNS integer
LANGUAGE sql STABLE
SET search_path = pg_catalog
AS $$
    SELECT NULLIF(pg_catalog.current_setting('app.employee_id', true), '')::integer
$$;

-- магазины текущего сотрудника (неуволенного)
CREATE FUNCTION account.fn_my_stores()
RETURNS SETOF integer
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = pg_catalog
AS $$
    SELECT es.store_id
    FROM core.employee_stores AS es
    JOIN core.employees AS e ON e.employee_id = es.employee_id
    WHERE es.employee_id = account.fn_current_employee_id()
      AND (e.fire_date IS NULL OR e.fire_date >= current_date)
$$;

REVOKE ALL ON FUNCTION account.fn_current_employee_id() FROM PUBLIC;
REVOKE ALL ON FUNCTION account.fn_my_stores() FROM PUBLIC;

GRANT USAGE ON SCHEMA account TO administ, analyst, manager, florist, salesperson;
GRANT EXECUTE ON FUNCTION account.fn_current_employee_id(), account.fn_my_stores()
    TO administ, analyst, manager, florist, salesperson;

COMMIT;
