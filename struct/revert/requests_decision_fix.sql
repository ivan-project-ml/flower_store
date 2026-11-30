-- Revert struct:requests_decision_fix from pg

BEGIN;

ALTER TABLE core.requests DROP CONSTRAINT ck_requests_decision;

ALTER TABLE core.requests ADD CONSTRAINT ck_requests_decision CHECK (
    (request_status IN ('approved', 'cancelled')) = (decided_by IS NOT NULL)
    AND
    (request_status IN ('approved', 'cancelled')) = (decided_at IS NOT NULL)
) NOT VALID;

COMMIT;
