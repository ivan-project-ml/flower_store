-- Deploy struct:store to pg
-- requires: schemas
-- requires: type
-- requires: domain
-- requires: directory

BEGIN;

CREATE TABLE core.stores (
  store_id     integer GENERATED ALWAYS AS IDENTITY,
  city_id      integer NOT NULL,
  store_name   text NOT NULL,
  address      text NOT NULL,
  postal_code  text NOT NULL,
  store_phone  core.phone NOT NULL,
  store_format core.type_store NOT NULL,

  CONSTRAINT pk_stores PRIMARY KEY (store_id),
  CONSTRAINT fk_stores_city FOREIGN KEY (city_id)
    REFERENCES core.cities (city_id) ON DELETE RESTRICT,
  CONSTRAINT ck_stores_name CHECK (TRIM(store_name) <> ''),
  CONSTRAINT ck_stores_address CHECK (TRIM(address) <> ''),
  CONSTRAINT ck_stores_postal_code CHECK (postal_code ~ '^[0-9]{6}$')
);

CREATE UNIQUE INDEX idx_uq_stores_name
  ON core.stores (LOWER(store_name));
CREATE UNIQUE INDEX idx_uq_stores_city_address
  ON core.stores (city_id, LOWER(address));

COMMIT;
