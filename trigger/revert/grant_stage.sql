-- Revert trigger:grant_stage from pg

BEGIN;

REVOKE UPDATE (color_scheme) ON core.customer_order_items FROM manager;
REVOKE UPDATE (customer_id, order_wish, card_text, delivery_address) ON core.customer_orders FROM manager;
REVOKE EXECUTE ON PROCEDURE account.sp_create_account(text, text, text, integer),
                            account.sp_set_password(integer, text) FROM administ;
REVOKE EXECUTE ON FUNCTION account.fn_login(text, text)
    FROM administ, analyst, manager, florist, salesperson;
REVOKE EXECUTE ON PROCEDURE core.sp_cancel_order(integer),
                            core.sp_stock_adjust(integer, core.movement, integer, text)
    FROM administ, manager;
REVOKE EXECUTE ON PROCEDURE core.sp_take_order(integer),
                            core.sp_set_order_status(integer, core.order_status)
    FROM administ, manager, florist;
REVOKE EXECUTE ON FUNCTION core.fn_create_order(integer, core.order_type, jsonb, integer, text, text, text)
    FROM administ, manager, salesperson;

COMMIT;
