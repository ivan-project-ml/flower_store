-- Revert struct:products from pg

BEGIN;

DROP TABLE core.products;

COMMIT;
