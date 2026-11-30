-- Revert trigger:trg_supplies from pg

BEGIN;

DROP TRIGGER trg_supply_items_guard ON core.supply_items;
DROP TRIGGER trg_supplies_guard     ON core.supplies;
DROP FUNCTION core.fn_supply_items_guard();
DROP FUNCTION core.fn_supplies_guard();

COMMIT;
