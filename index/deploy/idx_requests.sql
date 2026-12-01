-- Deploy index:idx_requests to pg

BEGIN;

CREATE INDEX idx_requests_store_status
    ON core.requests (store_id, request_status, created_at);

COMMIT;
