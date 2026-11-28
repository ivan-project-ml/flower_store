-- Deploy struct:domain to pg
-- requires: schemas

BEGIN;

CREATE DOMAIN core.phone AS text
  CONSTRAINT phone_check CHECK (VALUE ~* '^\+7\d{10}$');

CREATE DOMAIN core.email AS text
  CONSTRAINT email_check CHECK (VALUE ~* '^[A-Z0-9+-_.]+@[A-Z0-9]+\.[A-Z0-9]+$');

COMMIT;
