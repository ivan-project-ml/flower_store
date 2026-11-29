-- Revert struct:supply_items from pg

BEGIN;

DROP TABLE core.supply_items;

COMMIT;
