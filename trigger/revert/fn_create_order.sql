-- Revert trigger:fn_create_order from pg

BEGIN;

DROP FUNCTION core.fn_create_order(integer, core.order_type, jsonb, integer, text, text, text);

COMMIT;
