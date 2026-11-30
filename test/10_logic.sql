\set mgr 1
\set store 2
\set product 1

SET ROLE manager;
SELECT set_config('app.employee_id', :'mgr', false);

SELECT sum(balance) AS before FROM core.v_my_batch_balance;
SELECT core.fn_create_order(:store, 'delivery',
       jsonb_build_array(jsonb_build_object('product_id', :product, 'quantity', 2)),
       NULL, 'ул. Тестовая, 1') AS order_id \gset
SELECT sum(balance) AS after FROM core.v_my_batch_balance;
SELECT movement_type, quantity, supply_item_id FROM core.stock_movements WHERE order_id = :order_id;

SELECT core.fn_create_order(:store, 'delivery',
       jsonb_build_array(jsonb_build_object('product_id', :product, 'quantity', 100000)),
       NULL, 'ул. Тестовая, 1');

CALL core.sp_cancel_order(:order_id);
SELECT sum(balance) AS after_cancel FROM core.v_my_batch_balance;

CALL core.sp_cancel_order(:order_id);

DELETE FROM core.customer_orders WHERE order_id = :order_id;
UPDATE core.customer_orders SET order_status = 'done' WHERE order_id = :order_id;
INSERT INTO core.stock_movements (supply_item_id, employee_id, movement_type, quantity, movement_comment)
VALUES (1, :mgr, 'correct_up', 1000, 'обход');

CALL core.sp_stock_adjust(1, 'write_off', 1, 'порча при хранении');
CALL core.sp_stock_adjust(1, 'write_off', 1000000, 'слишком много');

RESET ROLE;
