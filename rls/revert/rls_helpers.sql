-- Revert rls:rls_helpers from pg

BEGIN;

DROP FUNCTION account.fn_my_stores();
DROP FUNCTION account.fn_current_employee_id();

COMMIT;
