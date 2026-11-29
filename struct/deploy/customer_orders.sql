-- Deploy struct:customer_orders to pg
-- requires: customers
-- requires: store
-- requires: employee
-- requires: type

BEGIN;

CREATE TABLE core.customer_orders (
  order_id int GENERATED ALWAYS AS IDENTITY,
  customer_id int,
  store_id int NOT NULL,
  created_by int NOT NULL,
  picker_id int,
  order_type core.order_type NOT NULL,
  order_status core.order_status NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  end_at timestamptz,
  order_wish text,
  card_text text,
  delivery_address text,

  CONSTRAINT pk_customer_orders PRIMARY KEY (order_id),
  CONSTRAINT fk_customer_orders_customer FOREIGN KEY (customer_id)
    REFERENCES core.customers (customer_id) ON DELETE RESTRICT,
  CONSTRAINT fk_customer_orders_store FOREIGN KEY (store_id)
    REFERENCES core.stores (store_id) ON DELETE RESTRICT,
  CONSTRAINT fk_customer_orders_creator FOREIGN KEY (created_by)
    REFERENCES core.employees (employee_id) ON DELETE RESTRICT,
  CONSTRAINT fk_customer_orders_picker FOREIGN KEY (picker_id)
    REFERENCES core.employees (employee_id) ON DELETE RESTRICT,
  CONSTRAINT ck_customer_orders_address CHECK ((order_type = 'delivery') = (delivery_address IS NOT NULL)),
  CONSTRAINT ck_customer_orders_address_empty CHECK (delivery_address IS NULL OR TRIM(delivery_address) <> ''),
  CONSTRAINT ck_customer_orders_end_time CHECK ((order_status IN ('done', 'cancelled')) = (end_at IS NOT NULL)),
  CONSTRAINT ck_customer_orders_end_order CHECK (end_at IS NULL OR end_at >= created_at),
  CONSTRAINT ck_customer_orders_picker CHECK (order_status IN ('created', 'cancelled') OR picker_id IS NOT NULL),
  CONSTRAINT ck_customer_orders_wish CHECK (order_wish IS NULL OR TRIM(order_wish) <> ''),
  CONSTRAINT ck_customer_orders_card CHECK (card_text IS NULL OR TRIM(card_text) <> '')
);

COMMIT;
