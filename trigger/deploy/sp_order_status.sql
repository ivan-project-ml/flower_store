-- Deploy trigger:sp_order_status to pg

BEGIN;

-- взять заказ в работу
CREATE PROCEDURE core.sp_take_order(p_order_id integer)
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = pg_catalog
AS $$
DECLARE
    v_store  integer;
    v_status core.order_status;
    v_emp    integer;
BEGIN
    SELECT o.store_id, o.order_status INTO v_store, v_status
    FROM core.customer_orders AS o WHERE o.order_id = p_order_id FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Заказ % не найден', p_order_id USING ERRCODE = 'no_data_found';
    END IF;

    v_emp := account.fn_require_store(v_store);

    IF v_status <> 'created' THEN
        RAISE EXCEPTION 'В работу можно взять только новый заказ (сейчас: %)', v_status
            USING ERRCODE = 'check_violation';
    END IF;
    UPDATE core.customer_orders
       SET picker_id = v_emp, order_status = 'in_progress'
     WHERE order_id = p_order_id;
END
$$;

-- собран / выдан (переход проверяет триггер)
CREATE PROCEDURE core.sp_set_order_status(p_order_id integer, p_status core.order_status)
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = pg_catalog
AS $$
DECLARE
    v_store integer;
BEGIN
    IF p_status NOT IN ('assembled', 'done') THEN
        RAISE EXCEPTION 'Процедура меняет только статусы assembled и done'
            USING ERRCODE = 'invalid_parameter_value',
                  HINT = 'Взять в работу: sp_take_order; отменить: sp_cancel_order';
    END IF;

    SELECT o.store_id INTO v_store
    FROM core.customer_orders AS o WHERE o.order_id = p_order_id FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Заказ % не найден', p_order_id USING ERRCODE = 'no_data_found';
    END IF;

    PERFORM account.fn_require_store(v_store);
    UPDATE core.customer_orders SET order_status = p_status WHERE order_id = p_order_id;
END
$$;

-- отмена: возвраты по каждой партии, затем статус cancelled
CREATE PROCEDURE core.sp_cancel_order(p_order_id integer)
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = pg_catalog
AS $$
DECLARE
    v_store  integer;
    v_status core.order_status;
    v_emp    integer;
BEGIN
    SELECT o.store_id, o.order_status INTO v_store, v_status
    FROM core.customer_orders AS o WHERE o.order_id = p_order_id FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Заказ % не найден', p_order_id USING ERRCODE = 'no_data_found';
    END IF;

    v_emp := account.fn_require_store(v_store);

    IF v_status IN ('done', 'cancelled') THEN
        RAISE EXCEPTION 'Заказ % уже завершён или отменён (%)', p_order_id, v_status
            USING ERRCODE = 'check_violation';
    END IF;

    INSERT INTO core.stock_movements (supply_item_id, order_id, employee_id, movement_type, quantity)
    SELECT t.supply_item_id, p_order_id, v_emp, 'return', t.qty
    FROM (
        SELECT m.supply_item_id,
               sum(CASE m.movement_type WHEN 'order_issue' THEN m.quantity
                                        WHEN 'return'      THEN -m.quantity END)::integer AS qty
        FROM core.stock_movements AS m
        WHERE m.order_id = p_order_id AND m.movement_type IN ('order_issue', 'return')
        GROUP BY m.supply_item_id
    ) AS t
    WHERE t.qty > 0
    ORDER BY t.supply_item_id;

    UPDATE core.customer_orders SET order_status = 'cancelled' WHERE order_id = p_order_id;
END
$$;

REVOKE ALL ON PROCEDURE core.sp_take_order(integer) FROM PUBLIC;
REVOKE ALL ON PROCEDURE core.sp_set_order_status(integer, core.order_status) FROM PUBLIC;
REVOKE ALL ON PROCEDURE core.sp_cancel_order(integer) FROM PUBLIC;

COMMIT;
