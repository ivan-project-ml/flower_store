-- Revert grant:grants_salesperson from pg

BEGIN;

REVOKE ALL ON ALL TABLES IN SCHEMA core, account, report FROM salesperson;
REVOKE ALL ON SCHEMA core, account, report FROM salesperson;

COMMIT;
