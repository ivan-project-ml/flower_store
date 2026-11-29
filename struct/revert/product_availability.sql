-- Revert struct:product_availability from pg

BEGIN;

DROP VIEW core.v_product_availability;

COMMIT;
