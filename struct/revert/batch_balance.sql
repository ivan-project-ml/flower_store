-- Revert struct:batch_balance from pg

BEGIN;

DROP VIEW core.v_batch_balance;

COMMIT;
