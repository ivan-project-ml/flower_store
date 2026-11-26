-- Revert struct:type from pg

BEGIN;

DROP TYPE core.type_store;
DROP TYPE core.order_status;
DROP TYPE core.order_type;
DROP TYPE core.material_type;
DROP TYPE core.movement;
DROP TYPE core.request_status;
DROP TYPE core.unit;

COMMIT;
