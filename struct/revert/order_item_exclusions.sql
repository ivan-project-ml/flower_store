-- Revert struct:order_item_exclusions from pg

BEGIN;

DROP TABLE core.order_item_exclusions;

COMMIT;
