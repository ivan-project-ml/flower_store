-- Deploy struct:requests to pg
-- requires: store
-- requires: employee
-- requires: type

BEGIN;

CREATE TABLE core.requests (
  request_id int GENERATED ALWAYS AS IDENTITY,
  store_id int NOT NULL,
  request_by int NOT NULL,
  decided_by int,
  request_status core.request_status NOT NULL DEFAULT 'created',
  created_at timestamptz NOT NULL DEFAULT now(),
  decided_at timestamptz,

  CONSTRAINT pk_requests PRIMARY KEY (request_id),
  CONSTRAINT fk_requests_store FOREIGN KEY (store_id)
    REFERENCES core.stores (store_id) ON DELETE RESTRICT,
  CONSTRAINT fk_requests_request_by FOREIGN KEY (request_by)
    REFERENCES core.employees (employee_id) ON DELETE RESTRICT,
  CONSTRAINT fk_requests_decided_by FOREIGN KEY (decided_by)
    REFERENCES core.employees (employee_id) ON DELETE RESTRICT,
  CONSTRAINT ck_requests_decision CHECK (
        (request_status IN ('approved', 'cancelled')) = (decided_by IS NOT NULL)
        AND
        (request_status IN ('approved', 'cancelled')) = (decided_at IS NOT NULL)
    ),
  CONSTRAINT ck_requests_decided_after_created CHECK (
      decided_at IS NULL OR decided_at >= created_at
  )
);

COMMIT;
