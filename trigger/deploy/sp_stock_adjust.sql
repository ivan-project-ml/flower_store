-- Deploy trigger:sp_stock_adjust to pg

BEGIN;

CREATE PROCEDURE core.sp_stock_adjust(
    p_supply_item_id integer,
    p_type           core.movement,
    p_quantity       integer,
    p_reason         text
)
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = pg_catalog
AS $$
DECLARE
    v_store integer;
    v_emp   integer;
BEGIN
    IF p_type NOT IN ('write_off', 'correct_up', 'correct_down') THEN
        RAISE EXCEPTION 'Допустимые типы: write_off, correct_up, correct_down'
            USING ERRCODE = 'invalid_parameter_value';
    END IF;

    SELECT s.store_id INTO v_store
    FROM core.supply_items AS si
    JOIN core.supplies AS s ON s.supply_id = si.supply_id
    WHERE si.supply_item_id = p_supply_item_id;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Партия % не найдена', p_supply_item_id USING ERRCODE = 'no_data_found';
    END IF;

    v_emp := account.fn_require_store(v_store);

    INSERT INTO core.stock_movements (supply_item_id, employee_id, movement_type, quantity, movement_comment)
    VALUES (p_supply_item_id, v_emp, p_type, p_quantity, p_reason);
END
$$;

REVOKE ALL ON PROCEDURE core.sp_stock_adjust(integer, core.movement, integer, text) FROM PUBLIC;

COMMIT;
