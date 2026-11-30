-- Deploy trigger:trg_orders to pg
-- requires: logic_helpers

BEGIN;

CREATE FUNCTION core.fn_customer_orders_guard()
RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = pg_catalog
AS $$
DECLARE
    v_check_creator boolean := (TG_OP = 'INSERT');
    v_check_picker  boolean := (TG_OP = 'INSERT');
BEGIN
    IF TG_OP = 'UPDATE' THEN
        IF NEW.store_id <> OLD.store_id THEN
            RAISE EXCEPTION 'Магазин заказа % менять нельзя', OLD.order_id
                USING ERRCODE = 'restrict_violation';
        END IF;

        IF NEW.order_status <> OLD.order_status THEN
            IF NOT (
                   (OLD.order_status = 'created'     AND NEW.order_status IN ('in_progress', 'cancelled'))
                OR (OLD.order_status = 'in_progress' AND NEW.order_status IN ('assembled', 'cancelled'))
                OR (OLD.order_status = 'assembled'   AND NEW.order_status IN ('done', 'cancelled'))
            ) THEN
                RAISE EXCEPTION 'Недопустимый переход статуса заказа: % -> %',
                    OLD.order_status, NEW.order_status
                    USING ERRCODE = 'check_violation';
            END IF;
            IF NEW.order_status IN ('done', 'cancelled') THEN
                NEW.end_at := COALESCE(NEW.end_at, now());
            END IF;
        END IF;

        v_check_creator := NEW.created_by IS DISTINCT FROM OLD.created_by;
        v_check_picker  := NEW.picker_id  IS DISTINCT FROM OLD.picker_id;
    END IF;

    IF v_check_creator AND NOT core.fn_works_in_store(NEW.created_by, NEW.store_id) THEN
        RAISE EXCEPTION 'Создатель заказа (%) не работает в магазине %', NEW.created_by, NEW.store_id
            USING ERRCODE = 'check_violation';
    END IF;
    IF v_check_picker AND NEW.picker_id IS NOT NULL
       AND NOT core.fn_works_in_store(NEW.picker_id, NEW.store_id) THEN
        RAISE EXCEPTION 'Сборщик (%) не работает в магазине %', NEW.picker_id, NEW.store_id
            USING ERRCODE = 'check_violation';
    END IF;
    RETURN NEW;
END
$$;

CREATE FUNCTION core.fn_order_items_insert()
RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = pg_catalog
AS $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM core.customer_orders AS o
        JOIN core.store_products AS sp ON sp.store_id = o.store_id
        WHERE o.order_id = NEW.order_id AND sp.product_id = NEW.product_id
    ) THEN
        RAISE EXCEPTION 'Позиция % не входит в ассортимент магазина заказа %',
            NEW.product_id, NEW.order_id
            USING ERRCODE = 'check_violation';
    END IF;

    IF NEW.unit_price IS NULL THEN
        SELECT p.price INTO NEW.unit_price
        FROM core.products AS p WHERE p.product_id = NEW.product_id;
    END IF;
    RETURN NEW;
END
$$;

CREATE FUNCTION core.fn_order_items_immutable()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = pg_catalog
AS $$
BEGIN
    IF NEW.order_id <> OLD.order_id OR NEW.product_id <> OLD.product_id
       OR NEW.quantity <> OLD.quantity OR NEW.unit_price <> OLD.unit_price THEN
        RAISE EXCEPTION 'Позицию заказа нельзя изменить (кроме цветовой гаммы)'
            USING ERRCODE = 'restrict_violation',
                  HINT = 'Отмените заказ и создайте новый: резерв материалов привязан к составу';
    END IF;
    RETURN NEW;
END
$$;

CREATE FUNCTION core.fn_order_exclusions_guard()
RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = pg_catalog
AS $$
DECLARE
    v_type core.material_type;
BEGIN
    SELECT m.material_type INTO v_type
    FROM core.materials AS m WHERE m.material_id = NEW.material_id;

    IF v_type IS DISTINCT FROM 'flower' THEN
        RAISE EXCEPTION 'Исключать можно только цветы (материал %)', NEW.material_id
            USING ERRCODE = 'check_violation';
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM core.customer_order_items AS i
        JOIN core.product_components AS pc ON pc.product_id = i.product_id
        WHERE i.order_item_id = NEW.order_item_id AND pc.material_id = NEW.material_id
    ) THEN
        RAISE EXCEPTION 'Материал % не входит в состав позиции %', NEW.material_id, NEW.order_item_id
            USING ERRCODE = 'check_violation';
    END IF;
    RETURN NEW;
END
$$;

CREATE TRIGGER trg_customer_orders_guard
    BEFORE INSERT OR UPDATE OF store_id, created_by, picker_id, order_status
    ON core.customer_orders
    FOR EACH ROW EXECUTE FUNCTION core.fn_customer_orders_guard();

CREATE TRIGGER trg_customer_orders_no_delete
    BEFORE DELETE ON core.customer_orders
    FOR EACH ROW EXECUTE FUNCTION core.fn_forbid_dml();

CREATE TRIGGER trg_order_items_insert
    BEFORE INSERT ON core.customer_order_items
    FOR EACH ROW EXECUTE FUNCTION core.fn_order_items_insert();

CREATE TRIGGER trg_order_items_immutable
    BEFORE UPDATE ON core.customer_order_items
    FOR EACH ROW EXECUTE FUNCTION core.fn_order_items_immutable();

CREATE TRIGGER trg_order_items_no_delete
    BEFORE DELETE ON core.customer_order_items
    FOR EACH ROW EXECUTE FUNCTION core.fn_forbid_dml();

CREATE TRIGGER trg_order_excl_guard
    BEFORE INSERT OR UPDATE ON core.order_item_exclusions
    FOR EACH ROW EXECUTE FUNCTION core.fn_order_exclusions_guard();

COMMIT;
