BEGIN;

CREATE FUNCTION core.fn_employee_stores_one_city()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog
AS $$
DECLARE
    v_city int;
BEGIN
    PERFORM 1
    FROM core.employees
    WHERE employee_id = NEW.employee_id
    FOR NO KEY UPDATE;

    SELECT city_id INTO v_city
    FROM core.stores
    WHERE store_id = NEW.store_id
    FOR SHARE;

    IF EXISTS (
        SELECT 1
        FROM core.employee_stores es
        JOIN core.stores s ON s.store_id = es.store_id
        WHERE es.employee_id = NEW.employee_id
          AND s.city_id <> v_city
          AND NOT (TG_OP = 'UPDATE'
                   AND es.employee_id = OLD.employee_id
                   AND es.store_id    = OLD.store_id)
    ) THEN
        RAISE EXCEPTION
            'Сотрудник % уже работает в магазинах другого города', NEW.employee_id
            USING ERRCODE = 'check_violation',
                  CONSTRAINT = 'trg_employee_stores_one_city';
    END IF;

    RETURN NEW;
END
$$;

COMMENT ON FUNCTION core.fn_employee_stores_one_city() IS
    'Правило "один город": все магазины сотрудника в одном городе. Блокирует сотрудника и магазин от гонок.';

CREATE TRIGGER trg_employee_stores_one_city
    BEFORE INSERT OR UPDATE OF employee_id, store_id
    ON core.employee_stores
    FOR EACH ROW
    EXECUTE FUNCTION core.fn_employee_stores_one_city();


CREATE FUNCTION core.fn_stores_city_change_guard()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog
AS $$
BEGIN
    IF EXISTS (
        SELECT 1
        FROM core.employee_stores
        WHERE store_id = NEW.store_id
    ) THEN
        RAISE EXCEPTION
            'Нельзя сменить город магазина %: к нему привязаны сотрудники', NEW.store_id
            USING ERRCODE = 'restrict_violation',
                  CONSTRAINT = 'trg_stores_city_change_guard';
    END IF;

    RETURN NEW;
END
$$;


CREATE TRIGGER trg_stores_city_change_guard
    BEFORE UPDATE OF city_id
    ON core.stores
    FOR EACH ROW
    WHEN (OLD.city_id IS DISTINCT FROM NEW.city_id)
    EXECUTE FUNCTION core.fn_stores_city_change_guard();

COMMIT;
