-- Revert index:idx_lookups from pg

BEGIN;

DROP INDEX core.idx_products_category;
DROP INDEX core.idx_employee_stores_store;

COMMIT;
