-- Verify struct:product_components on pg

BEGIN;

SELECT product_id, material_id, quantity FROM core.product_components WHERE false;

ROLLBACK;
