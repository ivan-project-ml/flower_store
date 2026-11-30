-- Deploy trigger:logic_helpers to pg

BEGIN;

CREATE FUNCTION core.fn_movement_delta(p_type core.movement, p_quantity integer)
RETURNS integer
LANGUAGE sql STABLE
SET search_path = pg_catalog
AS $$
    SELECT CASE p_type
               WHEN 'order_issue'  THEN -p_quantity
               WHEN 'write_off'    THEN -p_quantity
               WHEN 'correct_down' THEN -p_quantity
               ELSE p_quantity          
           END
$$;

CREATE FUNCTION core.fn_batch_net(p_supply_item_id integer)
RETURNS bigint
LANGUAGE sql STABLE
SET search_path = pg_catalog
AS $$
    SELECT COALESCE(sum(core.fn_movement_delta(m.movement_type, m.quantity)), 0)
    FROM core.stock_movements AS m
    WHERE m.supply_item_id = p_supply_item_id
$$;

CREATE FUNCTION core.fn_works_in_store(p_employee_id integer, p_store_id integer)
RETURNS boolean
LANGUAGE sql STABLE
SET search_path = pg_catalog
AS $$
    SELECT EXISTS (SELECT 1 FROM core.employee_stores
                   WHERE employee_id = p_employee_id AND store_id = p_store_id)
$$;

CREATE FUNCTION core.fn_forbid_dml()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = pg_catalog
AS $$
BEGIN
    RAISE EXCEPTION 'Операция % над %.% запрещена', TG_OP, TG_TABLE_SCHEMA, TG_TABLE_NAME
        USING ERRCODE = 'restrict_violation',
              HINT = 'Используйте статус, возврат или корректировку вместо прямой правки';
END
$$;

CREATE FUNCTION account.fn_require_store(p_store_id integer)
RETURNS integer
LANGUAGE plpgsql STABLE SECURITY DEFINER
SET search_path = pg_catalog
AS $$
DECLARE
    v_emp integer := account.fn_current_employee_id();
BEGIN
    IF v_emp IS NULL THEN
        RAISE EXCEPTION 'Не задан app.employee_id: сначала выполните вход'
            USING ERRCODE = 'insufficient_privilege';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM account.fn_my_stores() AS s WHERE s = p_store_id) THEN
        RAISE EXCEPTION 'Нет доступа к магазину %', p_store_id
            USING ERRCODE = 'insufficient_privilege';
    END IF;
    RETURN v_emp;
END
$$;

COMMENT ON FUNCTION core.fn_batch_net(integer) IS
    'Сумма движений партии со знаком; остаток партии = принятое количество + это значение';
COMMENT ON FUNCTION account.fn_require_store(integer) IS
    'Проверяет, что сотрудник из app.employee_id работает в магазине; возвращает его id';

REVOKE ALL ON FUNCTION core.fn_movement_delta(core.movement, integer) FROM PUBLIC;
REVOKE ALL ON FUNCTION core.fn_batch_net(integer) FROM PUBLIC;
REVOKE ALL ON FUNCTION core.fn_works_in_store(integer, integer) FROM PUBLIC;
REVOKE ALL ON FUNCTION account.fn_require_store(integer) FROM PUBLIC;

COMMIT;
