-- Revert struct:request_items from pg

BEGIN;

DROP TABLE core.request_items;

COMMIT;
