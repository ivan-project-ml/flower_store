-- Verify struct:type on pg

BEGIN;

SELECT 'core.type_store'::regtype,
  'core.order_status'::regtype,
  'core.request_status'::regtype,
  'core.movement'::regtype,
  'core.unit'::regtype,
  'core.material_type'::regtype,
  'core.order_type'::regtype;

ROLLBACK;
