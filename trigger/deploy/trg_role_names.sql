-- Deploy trigger:trg_role_names to pg

BEGIN;

CREATE FUNCTION account.fn_roles_name_immutable()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = pg_catalog
AS $$
BEGIN
    RAISE EXCEPTION 'Имя роли % менять нельзя: оно совпадает с группой БД', OLD.role_name
        USING ERRCODE = 'restrict_violation';
END
$$;

CREATE TRIGGER trg_roles_name_immutable
    BEFORE UPDATE OF role_name ON account.roles
    FOR EACH ROW WHEN (OLD.role_name IS DISTINCT FROM NEW.role_name)
    EXECUTE FUNCTION account.fn_roles_name_immutable();

COMMIT;
