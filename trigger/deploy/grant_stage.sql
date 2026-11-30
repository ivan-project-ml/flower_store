-- Deploy trigger:grant_stage to pg

BEGIN;

GRANT USAGE ON SCHEMA core, account TO administ, analyst, manager, florist, salesperson;

GRANT EXECUTE ON FUNCTION core.fn_create_order(integer, core.order_type, jsonb, integer, text, text, text)
    TO administ, manager, salesperson;
GRANT EXECUTE ON PROCEDURE core.sp_take_order(integer),
                           core.sp_set_order_status(integer, core.order_status)
    TO administ, manager, florist;
GRANT EXECUTE ON PROCEDURE core.sp_cancel_order(integer),
                           core.sp_stock_adjust(integer, core.movement, integer, text)
    TO administ, manager;
GRANT EXECUTE ON FUNCTION account.fn_login(text, text)
    TO administ, analyst, manager, florist, salesperson;
GRANT EXECUTE ON PROCEDURE account.sp_create_account(text, text, text, integer),
                           account.sp_set_password(integer, text)
    TO administ;

REVOKE INSERT, UPDATE, DELETE ON core.customer_orders       FROM manager, florist, salesperson;
REVOKE INSERT, UPDATE, DELETE ON core.customer_order_items  FROM manager, florist, salesperson;
REVOKE INSERT, UPDATE, DELETE ON core.order_item_exclusions FROM manager, florist, salesperson;
REVOKE INSERT, UPDATE, DELETE ON core.stock_movements       FROM manager, florist, salesperson;

GRANT UPDATE (customer_id, order_wish, card_text, delivery_address)
    ON core.customer_orders TO manager;
GRANT UPDATE (color_scheme) ON core.customer_order_items TO manager;

COMMIT;
