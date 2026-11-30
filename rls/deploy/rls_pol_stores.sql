-- Deploy rls:rls_pol_stores to pg
-- requires: rls_helpers

BEGIN;

CREATE POLICY pol_stores_own ON core.stores
    FOR SELECT TO manager, florist, salesperson
    USING (store_id IN (SELECT s FROM account.fn_my_stores() AS s));

CREATE POLICY pol_employee_stores_own ON core.employee_stores
    FOR SELECT TO manager, florist, salesperson
    USING (store_id IN (SELECT s FROM account.fn_my_stores() AS s));

CREATE POLICY pol_store_products_own ON core.store_products
    FOR SELECT TO manager, florist, salesperson
    USING (store_id IN (SELECT s FROM account.fn_my_stores() AS s));

CREATE POLICY pol_employees_own_stores ON core.employees
    FOR SELECT TO manager, florist, salesperson
    USING (employee_id IN (
        SELECT es.employee_id
        FROM core.employee_stores AS es
        WHERE es.store_id IN (SELECT s FROM account.fn_my_stores() AS s)));

COMMIT;
