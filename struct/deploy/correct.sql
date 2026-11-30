-- Deploy struct:correct to pg

BEGIN;

ALTER TYPE core.request_status ADD VALUE IF NOT EXISTS 'rejected';

COMMIT;
