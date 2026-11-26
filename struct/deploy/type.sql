-- Deploy struct:type to pg
-- requires: schemas

BEGIN;

CREATE TYPE core.type_store AS ENUM(
  'salon', 
  'pavilion',
  'floral_studio'
);

CREATE TYPE core.order_status AS ENUM(
  'created',
  'in_progress',
  'assembled',
  'done',
  'cancelled'
);

CREATE TYPE core.order_type AS ENUM(
  'in_store',
  'delivery'
);

CREATE TYPE core.material_type AS ENUM(
  'flowers',
  'greenery',
  'packaging',
  'ribbons',
  'floral_foam'
);

CREATE TYPE core.request_status AS ENUM(
  'created',
  'approved',
  'cancelled',
  'done'
);

CREATE TYPE core.movement AS ENUM(
  'order_issue',
  'write_off',
  'return',
  'correct_up',
  'correct_down'
);

CREATE TYPE core.unit AS ENUM(
  'items',
  'meters',
  'grams'
);

COMMIT;
