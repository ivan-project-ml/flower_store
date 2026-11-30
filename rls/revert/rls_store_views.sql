-- Revert rls:rls_store_views from pg

BEGIN;

DROP VIEW core.v_my_product_availability;
DROP VIEW core.v_my_batch_balance;

COMMIT;
