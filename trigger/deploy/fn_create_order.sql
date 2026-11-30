-- Deploy trigger:fn_create_order to pg

BEGIN;

CREATE FUNCTION core.fn_create_order(
    p_store_id         integer,
    p_order_type       core.order_type,
    p_items            jsonb,
    p_customer_id      integer DEFAULT NULL,
    p_delivery_address text    DEFAULT NULL,
    p_order_wish       text    DEFAULT NULL,
    p_card_text        text    DEFAULT NULL
)
RETURNS integer
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = pg_catalog
AS $$
DECLARE
    v_emp      integer;
    v_order_id integer;
    v_item     jsonb;
    v_item_id  integer;
    v_mat      integer;
    v_name     text;
    v_left     bigint;
    v_bal      bigint;
    v_take     integer;
    v_batch    record;
BEGIN
    v_emp := account.fn_require_store(p_store_id);

    IF p_items IS NULL OR jsonb_typeof(p_items) <> 'array' THEN
        RAISE EXCEPTION 'p_items должен быть JSON-массивом позиций'
            USING ERRCODE = 'invalid_parameter_value';
    END IF;
    IF jsonb_array_length(p_items) = 0 THEN
        RAISE EXCEPTION 'Заказ без позиций создать нельзя'
            USING ERRCODE = 'invalid_parameter_value';
    END IF;

    INSERT INTO core.customer_orders
        (store_id, created_by, customer_id, order_type, order_status,
         delivery_address, order_wish, card_text)
    VALUES
        (p_store_id, v_emp, p_customer_id, p_order_type, 'created',
         p_delivery_address, p_order_wish, p_card_text)
    RETURNING order_id INTO v_order_id;

    -- позиции и исключения
    FOR v_item IN SELECT jsonb_array_elements(p_items) LOOP
        INSERT INTO core.customer_order_items (order_id, product_id, quantity, unit_price, color_scheme)
        SELECT v_order_id, (v_item->>'product_id')::integer, (v_item->>'quantity')::integer,
               p.price, NULLIF(v_item->>'color_scheme', '')
        FROM core.products AS p
        WHERE p.product_id = (v_item->>'product_id')::integer
        RETURNING order_item_id INTO v_item_id;

        IF NOT FOUND THEN
            RAISE EXCEPTION 'Позиция % не найдена', v_item->>'product_id'
                USING ERRCODE = 'no_data_found';
        END IF;

        INSERT INTO core.order_item_exclusions (order_item_id, material_id)
        SELECT v_item_id, x::integer
        FROM jsonb_array_elements_text(COALESCE(v_item->'exclude_materials', '[]'::jsonb)) AS x;
    END LOOP;

    -- резерв: материалы в порядке id (единый порядок блокировок), партии по ближайшему сроку годности
    FOR v_mat, v_left IN
        SELECT pc.material_id, sum(pc.quantity * oi.quantity)
        FROM core.customer_order_items AS oi
        JOIN core.product_components AS pc ON pc.product_id = oi.product_id
        WHERE oi.order_id = v_order_id
          AND NOT EXISTS (SELECT 1 FROM core.order_item_exclusions AS ex
                          WHERE ex.order_item_id = oi.order_item_id
                            AND ex.material_id = pc.material_id)
        GROUP BY pc.material_id
        ORDER BY pc.material_id
    LOOP
        FOR v_batch IN
            SELECT si.supply_item_id, si.accepted_quantity
            FROM core.supply_items AS si
            JOIN core.supplies AS s ON s.supply_id = si.supply_id
            WHERE s.store_id = p_store_id
              AND si.material_id = v_mat
              AND si.accepted_quantity > 0
              AND (si.expires_at IS NULL OR si.expires_at >= current_date)
            ORDER BY si.expires_at NULLS LAST, si.supply_item_id
            FOR UPDATE OF si
        LOOP
            v_bal := v_batch.accepted_quantity + core.fn_batch_net(v_batch.supply_item_id);
            CONTINUE WHEN v_bal <= 0;

            v_take := least(v_bal, v_left)::integer;
            INSERT INTO core.stock_movements (supply_item_id, order_id, employee_id, movement_type, quantity)
            VALUES (v_batch.supply_item_id, v_order_id, v_emp, 'order_issue', v_take);

            v_left := v_left - v_take;
            EXIT WHEN v_left = 0;
        END LOOP;

        IF v_left > 0 THEN
            SELECT m.material_name INTO v_name FROM core.materials AS m WHERE m.material_id = v_mat;
            RAISE EXCEPTION 'Не хватает материала "%": недостаёт % ед.', v_name, v_left
                USING ERRCODE = 'check_violation';
        END IF;
    END LOOP;

    RETURN v_order_id;
END
$$;

REVOKE ALL ON FUNCTION core.fn_create_order(integer, core.order_type, jsonb, integer, text, text, text)
    FROM PUBLIC;

COMMIT;
