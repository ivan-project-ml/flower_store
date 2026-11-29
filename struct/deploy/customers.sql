-- Deploy struct:customers to pg
-- requires: domain

BEGIN;

CREATE TABLE core.customers (
  customer_id int GENERATED ALWAYS AS IDENTITY,
  customer_name text NOT NULL,
  customer_phone core.phone NOT NULL,
  customer_email core.email,

  CONSTRAINT pk_customers PRIMARY KEY(customer_id),
  CONSTRAINT uq_customers_phone UNIQUE(customer_phone),
  CONSTRAINT ck_customers_name CHECK ( TRIM(customer_name) <> '' )

);

CREATE UNIQUE INDEX idx_uq_customers_email
  ON core.customers (lower(customer_email::text))
  WHERE customer_email IS NOT NULL;

COMMIT;
