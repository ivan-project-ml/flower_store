-- Deploy trigger:trg_requests to pg

BEGIN;

CREATE FUNCTION core.fn_request_is_open(p_request_id integer)
RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = pg_catalog
AS $$
    SELECT EXISTS (SELECT 1 FROM core.requests
                   WHERE request_id = p_request_id AND request_status = 'created')
$$;
REVOKE ALL ON FUNCTION core.fn_request_is_open(integer) FROM PUBLIC;

CREATE FUNCTION core.fn_requests_guard()
RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = pg_catalog
AS $$
BEGIN
    IF TG_OP = 'UPDATE' THEN
        IF NEW.store_id <> OLD.store_id THEN
            RAISE EXCEPTION 'Магазин заявки менять нельзя' USING ERRCODE = 'restrict_violation';
        END IF;
        IF NEW.request_status <> OLD.request_status
           AND NOT (OLD.request_status = 'created'
                    AND NEW.request_status IN ('approved', 'rejected', 'cancelled')) THEN
            RAISE EXCEPTION 'Недопустимый переход статуса заявки: % -> %',
                OLD.request_status, NEW.request_status
                USING ERRCODE = 'check_violation';
        END IF;
    END IF;

    IF NOT core.fn_works_in_store(NEW.request_by, NEW.store_id) THEN
        RAISE EXCEPTION 'Автор заявки (%) не работает в магазине %', NEW.request_by, NEW.store_id
            USING ERRCODE = 'check_violation';
    END IF;
    IF NEW.decided_by IS NOT NULL AND NOT core.fn_works_in_store(NEW.decided_by, NEW.store_id) THEN
        RAISE EXCEPTION 'Решающий (%) не работает в магазине %', NEW.decided_by, NEW.store_id
            USING ERRCODE = 'check_violation';
    END IF;

    IF NEW.request_status IN ('approved', 'rejected') THEN
        NEW.decided_at := COALESCE(NEW.decided_at, now());
    END IF;
    RETURN NEW;
END
$$;

-- строки заявки меняются, только пока заявка открыта
CREATE FUNCTION core.fn_request_items_guard()
RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = pg_catalog
AS $$
BEGIN
    IF TG_OP IN ('UPDATE', 'DELETE') AND NOT core.fn_request_is_open(OLD.request_id) THEN
        RAISE EXCEPTION 'Заявка % закрыта, строки менять нельзя', OLD.request_id
            USING ERRCODE = 'restrict_violation';
    END IF;
    IF TG_OP IN ('INSERT', 'UPDATE') THEN
        IF NOT core.fn_request_is_open(NEW.request_id) THEN
            RAISE EXCEPTION 'Заявка % закрыта, строки менять нельзя', NEW.request_id
                USING ERRCODE = 'restrict_violation';
        END IF;
        RETURN NEW;
    END IF;
    RETURN OLD;
END
$$;

CREATE TRIGGER trg_requests_guard
    BEFORE INSERT OR UPDATE OF store_id, request_by, decided_by, request_status
    ON core.requests
    FOR EACH ROW EXECUTE FUNCTION core.fn_requests_guard();

CREATE TRIGGER trg_requests_no_delete
    BEFORE DELETE ON core.requests
    FOR EACH ROW EXECUTE FUNCTION core.fn_forbid_dml();

CREATE TRIGGER trg_request_items_guard
    BEFORE INSERT OR UPDATE OR DELETE ON core.request_items
    FOR EACH ROW EXECUTE FUNCTION core.fn_request_items_guard();

COMMIT;
