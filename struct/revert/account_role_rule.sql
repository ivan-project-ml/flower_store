-- Revert struct:account_role_rule from pg

BEGIN;

DROP TRIGGER trg_user_accounts_role_employee ON account.user_accounts;
DROP FUNCTION account.fn_user_accounts_role_employee();

COMMIT;
