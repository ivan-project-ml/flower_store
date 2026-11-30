-- Deploy rls:rls_pol_stock to pg
-- requires: rls_pol_orders

BEGIN;

CREATE POLICY pol_supplies_manager ON core.supplies
    FOR ALL TO manager
    USING      (store_id IN (SELECT s FROM account.fn_my_stores() AS s))
    WITH CHECK (store_id IN (SELECT s FROM account.fn_my_stores() AS s));

CREATE POLICY pol_supply_items_manager ON core.supply_items
    FOR ALL TO manager
    USING      (EXISTS (SELECT 1 FROM core.supplies AS s
                        WHERE s.supply_id = supply_items.supply_id))
    WITH CHECK (EXISTS (SELECT 1 FROM core.supplies AS s
                        WHERE s.supply_id = supply_items.supply_id));
CREATE POLICY pol_movements_select_manager ON core.stock_movements
    FOR SELECT TO manager
    USING (EXISTS (SELECT 1 FROM core.supply_items AS si
                   WHERE si.supply_item_id = stock_movements.supply_item_id));

CREATE POLICY pol_movements_insert_manager ON core.stock_movements
    FOR INSERT TO manager
    WITH CHECK (EXISTS (SELECT 1 FROM core.supply_items AS si
                        WHERE si.supply_item_id = stock_movements.supply_item_id));
CREATE POLICY pol_requests_manager ON core.requests
    FOR ALL TO manager
    USING      (store_id IN (SELECT s FROM account.fn_my_stores() AS s))
    WITH CHECK (store_id IN (SELECT s FROM account.fn_my_stores() AS s));

CREATE POLICY pol_requests_select_florist ON core.requests
    FOR SELECT TO florist
    USING (store_id IN (SELECT s FROM account.fn_my_stores() AS s));

CREATE POLICY pol_requests_insert_florist ON core.requests
    FOR INSERT TO florist
    WITH CHECK (store_id IN (SELECT s FROM account.fn_my_stores() AS s)
                AND request_by = account.fn_current_employee_id());

CREATE POLICY pol_request_items_select ON core.request_items
    FOR SELECT TO manager, florist
    USING (EXISTS (SELECT 1 FROM core.requests AS r
                   WHERE r.request_id = request_items.request_id));

CREATE POLICY pol_request_items_manager ON core.request_items
    FOR ALL TO manager
    USING      (EXISTS (SELECT 1 FROM core.requests AS r
                        WHERE r.request_id = request_items.request_id))
    WITH CHECK (EXISTS (SELECT 1 FROM core.requests AS r
                        WHERE r.request_id = request_items.request_id));

CREATE POLICY pol_request_items_insert_florist ON core.request_items
    FOR INSERT TO florist
    WITH CHECK (EXISTS (SELECT 1 FROM core.requests AS r
                        WHERE r.request_id = request_items.request_id));

COMMIT;
