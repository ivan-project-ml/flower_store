-- Revert struct:requests from pg

BEGIN;

DROP TABLE core.requests;

COMMIT;
