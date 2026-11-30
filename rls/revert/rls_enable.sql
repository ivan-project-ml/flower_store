-- Revert rls:rls_enable from pg

BEGIN;

ALTER TABLE core.stores                DISABLE ROW LEVEL SECURITY;
ALTER TABLE core.employees             DISABLE ROW LEVEL SECURITY;
ALTER TABLE core.employee_stores       DISABLE ROW LEVEL SECURITY;
ALTER TABLE core.store_products        DISABLE ROW LEVEL SECURITY;
ALTER TABLE core.customer_orders       DISABLE ROW LEVEL SECURITY;
ALTER TABLE core.customer_order_items  DISABLE ROW LEVEL SECURITY;
ALTER TABLE core.order_item_exclusions DISABLE ROW LEVEL SECURITY;
ALTER TABLE core.supplies              DISABLE ROW LEVEL SECURITY;
ALTER TABLE core.supply_items          DISABLE ROW LEVEL SECURITY;
ALTER TABLE core.stock_movements       DISABLE ROW LEVEL SECURITY;
ALTER TABLE core.requests              DISABLE ROW LEVEL SECURITY;
ALTER TABLE core.request_items         DISABLE ROW LEVEL SECURITY;
ALTER TABLE account.user_accounts      DISABLE ROW LEVEL SECURITY;

COMMIT;
