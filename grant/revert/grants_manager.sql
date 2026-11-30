-- Revert grant:grants_manager from pg

BEGIN;

REVOKE ALL ON ALL TABLES IN SCHEMA core, account, report FROM manager;
REVOKE ALL ON SCHEMA core, account, report FROM manager;

COMMIT;
