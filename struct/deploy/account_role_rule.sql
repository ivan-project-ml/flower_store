-- Deploy struct:account_role_rule to pg
-- requires: user_accounts

BEGIN;

CREATE FUNCTION account.fn_user_accounts_role_employee()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog
AS $$
DECLARE
  v_role_name text;
BEGIN
  SELECT r.role_name INTO v_role_name
  FROM account.roles AS r
  WHERE r.role_id = NEW.role_id;

  IF v_role_name IN ('manager', 'florist', 'salesperson') AND NEW.employee_id IS NULL THEN
    RAISE EXCEPTION 'Для роли % аккаунт должен быть привязан к сотруднику', v_role_name
      USING ERRCODE = 'check_violation';
  END IF;

  RETURN NEW;
END
$$;


CREATE TRIGGER trg_user_accounts_role_employee
  BEFORE INSERT OR UPDATE OF role_id, employee_id
  ON account.user_accounts
  FOR EACH ROW
  EXECUTE FUNCTION account.fn_user_accounts_role_employee();

COMMIT;
