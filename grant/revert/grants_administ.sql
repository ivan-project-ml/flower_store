-- Revert grant:grants_administ from pg

BEGIN;

REVOKE ALL ON ALL TABLES IN SCHEMA core, account, report FROM administ;
REVOKE ALL ON SCHEMA core, account, report FROM administ;

COMMIT;
