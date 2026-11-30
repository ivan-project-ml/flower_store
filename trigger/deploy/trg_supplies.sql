-- Deploy trigger:trg_supplies to pg

BEGIN;

CREATE FUNCTION core.fn_supplies_guard()
RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = pg_catalog
AS $$
BEGIN
    IF TG_OP = 'UPDATE' THEN
        IF NEW.store_id <> OLD.store_id THEN
            RAISE EXCEPTION 'Магазин поставки менять нельзя' USING ERRCODE = 'restrict_violation';
        END IF;
        IF NEW.supply_date <> OLD.supply_date AND EXISTS (
            SELECT 1 FROM core.supply_items AS si
            WHERE si.supply_id = NEW.supply_id AND si.expires_at < NEW.supply_date
        ) THEN
            RAISE EXCEPTION 'Новая дата поставки позже срока годности одной из партий'
                USING ERRCODE = 'check_violation';
        END IF;
    END IF;

    IF NOT core.fn_works_in_store(NEW.received_by, NEW.store_id) THEN
        RAISE EXCEPTION 'Принявший поставку (%) не работает в магазине %', NEW.received_by, NEW.store_id
            USING ERRCODE = 'check_violation';
    END IF;
    RETURN NEW;
END
$$;

CREATE FUNCTION core.fn_supply_items_guard()
RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = pg_catalog
AS $$
DECLARE
    v_date date;
BEGIN
    SELECT s.supply_date INTO v_date FROM core.supplies AS s WHERE s.supply_id = NEW.supply_id;

    IF NEW.expires_at IS NOT NULL AND v_date IS NOT NULL AND NEW.expires_at < v_date THEN
        RAISE EXCEPTION 'Срок годности (%) раньше даты поставки (%)', NEW.expires_at, v_date
            USING ERRCODE = 'check_violation';
    END IF;

    IF TG_OP = 'UPDATE' THEN
        IF (NEW.material_id <> OLD.material_id OR NEW.supply_id <> OLD.supply_id)
           AND EXISTS (SELECT 1 FROM core.stock_movements AS m
                       WHERE m.supply_item_id = OLD.supply_item_id) THEN
            RAISE EXCEPTION 'У партии % есть движения: материал и поставку менять нельзя', OLD.supply_item_id
                USING ERRCODE = 'restrict_violation';
        END IF;
        IF NEW.accepted_quantity + core.fn_batch_net(OLD.supply_item_id) < 0 THEN
            RAISE EXCEPTION 'Принятое количество меньше уже использованного из партии %', OLD.supply_item_id
                USING ERRCODE = 'check_violation';
        END IF;
    END IF;
    RETURN NEW;
END
$$;

CREATE TRIGGER trg_supplies_guard
    BEFORE INSERT OR UPDATE OF received_by, store_id, supply_date ON core.supplies
    FOR EACH ROW EXECUTE FUNCTION core.fn_supplies_guard();

CREATE TRIGGER trg_supply_items_guard
    BEFORE INSERT OR UPDATE OF supply_id, material_id, accepted_quantity, expires_at
    ON core.supply_items
    FOR EACH ROW EXECUTE FUNCTION core.fn_supply_items_guard();

COMMIT;
