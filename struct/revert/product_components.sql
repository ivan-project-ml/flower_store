-- Revert struct:product_components from pg

BEGIN;

DROP TABLE core.product_components;

COMMIT;
