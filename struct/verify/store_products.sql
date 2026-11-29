-- Verify struct:store_products on pg

BEGIN;

SELECT store_id, product_id FROM core.store_products WHERE false;

ROLLBACK;
