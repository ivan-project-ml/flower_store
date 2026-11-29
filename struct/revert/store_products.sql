-- Revert struct:store_products from pg

BEGIN;

DROP TABLE core.store_products;

COMMIT;
