-- Revert grant:grants_florist from pg

BEGIN;

REVOKE ALL ON ALL TABLES IN SCHEMA core, account, report FROM florist;
REVOKE ALL ON SCHEMA core, account, report FROM florist;

COMMIT;
