-- Verify struct:products on pg

BEGIN;

SELECT product_id, category_id, product_name, price, assembly_minutes, product_description
FROM core.products WHERE false;

ROLLBACK;
