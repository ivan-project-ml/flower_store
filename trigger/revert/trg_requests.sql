-- Revert trigger:trg_requests from pg

BEGIN;

DROP TRIGGER trg_request_items_guard ON core.request_items;
DROP TRIGGER trg_requests_no_delete  ON core.requests;
DROP TRIGGER trg_requests_guard      ON core.requests;
DROP FUNCTION core.fn_request_items_guard();
DROP FUNCTION core.fn_requests_guard();
DROP FUNCTION core.fn_request_is_open(integer);

COMMIT;
