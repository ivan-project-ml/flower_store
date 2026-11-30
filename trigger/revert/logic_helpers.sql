-- Revert trigger:logic_helpers from pg

BEGIN;

DROP FUNCTION account.fn_require_store(integer);
DROP FUNCTION core.fn_forbid_dml();
DROP FUNCTION core.fn_works_in_store(integer, integer);
DROP FUNCTION core.fn_batch_net(integer);
DROP FUNCTION core.fn_movement_delta(core.movement, integer);

COMMIT;
