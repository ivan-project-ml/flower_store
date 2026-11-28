-- Deploy struct:directory to pg
-- requires: schemas
-- requires: domain

BEGIN;

CREATE TABLE core.cities (
  city_id integer GENERATED ALWAYS AS IDENTITY,
  city_name text NOT NULL,

  CONSTRAINT pk_cities PRIMARY KEY (city_id),
  CONSTRAINT ck_cities_name CHECK (TRIM(city_name) <> '')
);

CREATE TABLE core.categories (
  category_id integer GENERATED ALWAYS AS IDENTITY,
  category_name text NOT NULL,
  category_description text,

  CONSTRAINT pk_categories PRIMARY KEY (category_id),
  CONSTRAINT ck_categories_name CHECK (TRIM(category_name) <> '')
);

CREATE TABLE core.emp_positions (
  emp_position_id integer GENERATED ALWAYS AS IDENTITY,
  emp_position_name text NOT NULL,

  CONSTRAINT pk_emp_positions PRIMARY KEY (emp_position_id),
  CONSTRAINT ck_positions_name CHECK(TRIM(emp_position_name) <> '')
);

CREATE TABLE core.suppliers (
  supplier_id integer GENERATED ALWAYS AS IDENTITY,
  supplier_name text NOT NULL,
  supplier_phone core.phone NOT NULL,
  supplier_email core.email,

  CONSTRAINT pk_suppliers PRIMARY KEY (supplier_id),
  CONSTRAINT ck_suppliers_name CHECK(TRIM(supplier_name) <> '')
);

CREATE TABLE account.roles (
  role_id integer GENERATED ALWAYS AS IDENTITY,
  role_name text NOT NULL,
  role_description text,

  CONSTRAINT pk_roles PRIMARY KEY (role_id),
  CONSTRAINT uq_roles_name UNIQUE(role_name),
  CONSTRAINT ck_roles_name_form CHECK(role_name ~ '^[a-z]+')
);

CREATE UNIQUE INDEX idx_uq_cities_name ON core.cities (LOWER(city_name));
CREATE UNIQUE INDEX idx_uq_categories_name ON core.categories (LOWER(category_name));
CREATE UNIQUE INDEX idx_uq_emp_positions_name ON core.emp_positions (LOWER(emp_position_name));
CREATE UNIQUE INDEX idx_uq_suppliers_name ON core.suppliers (LOWER(supplier_name));

COMMIT;
