-- Revert struct:one_city_rule from pg

BEGIN;

DROP TRIGGER trg_stores_city_change_guard ON core.stores;
DROP FUNCTION core.fn_stores_city_change_guard();

DROP TRIGGER trg_employee_stores_one_city ON core.employee_stores;
DROP FUNCTION core.fn_employee_stores_one_city();

COMMIT;
