-- Revert rls:rls_pol_stores from pg

BEGIN;

DROP POLICY pol_employees_own_stores ON core.employees;
DROP POLICY pol_store_products_own ON core.store_products;
DROP POLICY pol_employee_stores_own ON core.employee_stores;
DROP POLICY pol_stores_own ON core.stores;

COMMIT;
