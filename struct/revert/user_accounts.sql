-- Revert struct:user_accounts from pg

BEGIN;

DROP EXTENSION pgcrypto;
DROP TABLE account.user_accounts;

COMMIT;
