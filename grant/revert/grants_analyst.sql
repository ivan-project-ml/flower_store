-- Revert grant:grants_analyst from pg

BEGIN;

REVOKE ALL ON ALL TABLES IN SCHEMA core, account, report FROM analyst;
REVOKE ALL ON SCHEMA core, account, report FROM analyst;

COMMIT;
