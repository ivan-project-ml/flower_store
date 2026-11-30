-- Revert rls:rls_pol_stock from pg

BEGIN;

DROP POLICY pol_request_items_insert_florist ON core.request_items;
DROP POLICY pol_request_items_manager        ON core.request_items;
DROP POLICY pol_request_items_select         ON core.request_items;
DROP POLICY pol_requests_insert_florist ON core.requests;
DROP POLICY pol_requests_select_florist ON core.requests;
DROP POLICY pol_requests_manager        ON core.requests;
DROP POLICY pol_movements_insert_manager ON core.stock_movements;
DROP POLICY pol_movements_select_manager ON core.stock_movements;
DROP POLICY pol_supply_items_manager ON core.supply_items;
DROP POLICY pol_supplies_manager     ON core.supplies;

COMMIT;
