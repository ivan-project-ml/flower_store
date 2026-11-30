-- Deploy rls:rls_enable to pg
-- requires: rls_pol_full
-- requires: rls_pol_stores
-- requires: rls_pol_orders
-- requires: rls_pol_stock

BEGIN;

ALTER TABLE core.stores                ENABLE ROW LEVEL SECURITY;
ALTER TABLE core.employees             ENABLE ROW LEVEL SECURITY;
ALTER TABLE core.employee_stores       ENABLE ROW LEVEL SECURITY;
ALTER TABLE core.store_products        ENABLE ROW LEVEL SECURITY;
ALTER TABLE core.customer_orders       ENABLE ROW LEVEL SECURITY;
ALTER TABLE core.customer_order_items  ENABLE ROW LEVEL SECURITY;
ALTER TABLE core.order_item_exclusions ENABLE ROW LEVEL SECURITY;
ALTER TABLE core.supplies              ENABLE ROW LEVEL SECURITY;
ALTER TABLE core.supply_items          ENABLE ROW LEVEL SECURITY;
ALTER TABLE core.stock_movements       ENABLE ROW LEVEL SECURITY;
ALTER TABLE core.requests              ENABLE ROW LEVEL SECURITY;
ALTER TABLE core.request_items         ENABLE ROW LEVEL SECURITY;
ALTER TABLE account.user_accounts      ENABLE ROW LEVEL SECURITY;

COMMIT;
