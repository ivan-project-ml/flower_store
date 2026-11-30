-- Deploy trigger:trg_movements to pg

BEGIN;

CREATE FUNCTION core.fn_stock_movements_guard()
RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = pg_catalog
AS $$
DECLARE
    v_store    integer;
    v_material integer;
    v_expires  date;
    v_accepted integer;
    v_issued   bigint;
    v_returned bigint;
BEGIN
    SELECT s.store_id, si.material_id, si.expires_at, si.accepted_quantity
      INTO v_store, v_material, v_expires, v_accepted
    FROM core.supply_items AS si
    JOIN core.supplies AS s ON s.supply_id = si.supply_id
    WHERE si.supply_item_id = NEW.supply_item_id
    FOR UPDATE OF si;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Партия % не найдена', NEW.supply_item_id
            USING ERRCODE = 'foreign_key_violation';
    END IF;

    IF NOT core.fn_works_in_store(NEW.employee_id, v_store) THEN
        RAISE EXCEPTION 'Сотрудник % не работает в магазине партии', NEW.employee_id
            USING ERRCODE = 'check_violation';
    END IF;

    IF NEW.order_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM core.customer_orders AS o
        WHERE o.order_id = NEW.order_id AND o.store_id = v_store
    ) THEN
        RAISE EXCEPTION 'Магазин заказа % не совпадает с магазином партии', NEW.order_id
            USING ERRCODE = 'check_violation';
    END IF;

    IF NEW.movement_type = 'order_issue' THEN
        IF v_expires IS NOT NULL AND v_expires < current_date THEN
            RAISE EXCEPTION 'Партия % просрочена, расход под заказ невозможен', NEW.supply_item_id
                USING ERRCODE = 'check_violation';
        END IF;
        IF NOT EXISTS (
            SELECT 1
            FROM core.customer_order_items AS oi
            JOIN core.product_components AS pc ON pc.product_id = oi.product_id
            WHERE oi.order_id = NEW.order_id
              AND pc.material_id = v_material
              AND NOT EXISTS (SELECT 1 FROM core.order_item_exclusions AS ex
                              WHERE ex.order_item_id = oi.order_item_id
                                AND ex.material_id = pc.material_id)
        ) THEN
            RAISE EXCEPTION 'Материал партии % не нужен для заказа %', NEW.supply_item_id, NEW.order_id
                USING ERRCODE = 'check_violation';
        END IF;

    ELSIF NEW.movement_type = 'return' THEN
        SELECT COALESCE(sum(m.quantity) FILTER (WHERE m.movement_type = 'order_issue'), 0),
               COALESCE(sum(m.quantity) FILTER (WHERE m.movement_type = 'return'), 0)
          INTO v_issued, v_returned
        FROM core.stock_movements AS m
        WHERE m.order_id = NEW.order_id AND m.supply_item_id = NEW.supply_item_id;

        IF v_returned + NEW.quantity > v_issued THEN
            RAISE EXCEPTION 'Возврат (%) больше списанного под заказ % из партии %',
                NEW.quantity, NEW.order_id, NEW.supply_item_id
                USING ERRCODE = 'check_violation';
        END IF;
    END IF;

    IF v_accepted + core.fn_batch_net(NEW.supply_item_id)
       + core.fn_movement_delta(NEW.movement_type, NEW.quantity) < 0 THEN
        RAISE EXCEPTION 'Остаток партии % не может стать отрицательным', NEW.supply_item_id
            USING ERRCODE = 'check_violation';
    END IF;

    RETURN NEW;
END
$$;

CREATE TRIGGER trg_stock_movements_guard
    BEFORE INSERT ON core.stock_movements
    FOR EACH ROW EXECUTE FUNCTION core.fn_stock_movements_guard();

CREATE TRIGGER trg_stock_movements_immutable
    BEFORE UPDATE OR DELETE ON core.stock_movements
    FOR EACH ROW EXECUTE FUNCTION core.fn_forbid_dml();

COMMIT;
