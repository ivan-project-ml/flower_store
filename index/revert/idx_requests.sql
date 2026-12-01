-- Revert index:idx_requests from pg

BEGIN;

DROP INDEX core.idx_requests_store_status;

COMMIT;
