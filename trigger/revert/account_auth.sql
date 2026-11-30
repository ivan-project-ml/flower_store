-- Revert trigger:account_auth from pg

BEGIN;

DROP PROCEDURE account.sp_set_password(integer, text);
DROP PROCEDURE account.sp_create_account(text, text, text, integer);
DROP FUNCTION account.fn_login(text, text);

COMMIT;
