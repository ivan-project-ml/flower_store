-- Deploy struct:employee to pg
-- requires: schemas
-- requires: domain
-- requires: directory

BEGIN;

CREATE TABLE core.employees (
  employee_id     integer GENERATED ALWAYS AS IDENTITY,
  emp_position_id integer NOT NULL,
  last_name       text NOT NULL,
  first_name      text NOT NULL,
  middle_name     text,
  employee_phone  core.phone NOT NULL,
  employee_email  core.email,
  birth_date      date NOT NULL,
  hire_date       date NOT NULL,
  fire_date       date,
  salary          numeric(10, 2) NOT NULL,
  employee_info   text,

  CONSTRAINT pk_employees PRIMARY KEY (employee_id),
  CONSTRAINT fk_employees_position FOREIGN KEY (emp_position_id)
    REFERENCES core.emp_positions (emp_position_id) ON DELETE RESTRICT,
  CONSTRAINT uq_employees_phone UNIQUE (employee_phone),
  CONSTRAINT ck_employees_last_name CHECK (TRIM(last_name) <> ''),
  CONSTRAINT ck_employees_first_name CHECK (TRIM(first_name) <> ''),
  CONSTRAINT ck_employees_middle_name
    CHECK (middle_name IS NULL OR TRIM(middle_name) <> ''),
  CONSTRAINT ck_employees_hire_age
    CHECK ((birth_date + INTERVAL '16 years')::date <= hire_date),
  CONSTRAINT ck_employees_fire_date
    CHECK (fire_date IS NULL OR fire_date >= hire_date),
  CONSTRAINT ck_employees_salary CHECK (salary > 0)
);

CREATE UNIQUE INDEX idx_uq_employees_email
  ON core.employees (LOWER(employee_email))
  WHERE employee_email IS NOT NULL;

COMMIT;
