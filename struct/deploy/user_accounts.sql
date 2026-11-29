-- Deploy struct:user_accounts to pg
-- requires: directory
-- requires: employee

BEGIN;

CREATE EXTENSION pgcrypto; 

CREATE TABLE account.user_accounts (
  account_id int GENERATED ALWAYS AS IDENTITY,
  employee_id int,
  role_id int NOT NULL,
  login varchar(20) NOT NULL,
  password_hash text NOT NULL,
  is_active boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now(),

  CONSTRAINT pk_user_accounts PRIMARY KEY (account_id),
  CONSTRAINT uq_user_accounts_employee UNIQUE (employee_id),
  CONSTRAINT uq_user_accounts_login UNIQUE (login),
  CONSTRAINT fk_user_accounts_employee FOREIGN KEY (employee_id)
    REFERENCES core.employees (employee_id) ON DELETE RESTRICT,
  CONSTRAINT fk_user_accounts_role FOREIGN KEY (role_id)
    REFERENCES account.roles (role_id) ON DELETE RESTRICT,

  CONSTRAINT ck_user_accounts_login CHECK (login ~ '^[a-z][a-z0-9_.-]{2,19}$'),
  CONSTRAINT ck_user_accounts_hash CHECK (password_hash ~ '^\$2[abxy]\$[0-9]{2}\$.{53}$')
);

COMMIT;
