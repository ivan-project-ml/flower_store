-- Verify trigger:account_auth on pg

BEGIN;

SET LOCAL search_path = pg_catalog, public;
DO $$
DECLARE
    h text := crypt('verify-pass', gen_salt('bf', 4));
BEGIN
    IF h <> crypt('verify-pass', h) THEN
        RAISE EXCEPTION 'pgcrypto: хеш не сходится';
    END IF;
    PERFORM 'account.fn_login(text, text)'::regprocedure;
    PERFORM 'account.sp_create_account(text, text, text, integer)'::regprocedure;
    PERFORM 'account.sp_set_password(integer, text)'::regprocedure;
END $$;

ROLLBACK;
