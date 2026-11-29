
BEGIN;

SELECT supply_item_id, store_id, material_id, expires_at,
       accepted_quantity, balance, is_expired
FROM core.v_batch_balance
WHERE false;

DO $$
DECLARE
    v_city int; v_store int; v_pos int; v_emp int;
    v_sup int; v_supply int; v_mat int; v_item int;
    v_bal int;
BEGIN
    INSERT INTO core.cities (city_name) VALUES ('verify_city') RETURNING city_id INTO v_city;
    INSERT INTO core.stores (city_id, store_name, address, postal_code, store_phone, store_format)
    VALUES (v_city, 'verify_store', 'verify addr', '123456', '+79990000001',
            (enum_range(NULL::core.type_store))[1])
    RETURNING store_id INTO v_store;
    INSERT INTO core.emp_positions (emp_position_name) VALUES ('verify_pos')
        RETURNING emp_position_id INTO v_pos;
    INSERT INTO core.employees (last_name, first_name, emp_position_id,
                                employee_phone, birth_date, hire_date, salary)
    VALUES ('Verify', 'One', v_pos, '+79990000002',
            DATE '1990-01-01', DATE '2020-01-01', 50000)
    RETURNING employee_id INTO v_emp;
    INSERT INTO core.suppliers (supplier_name, supplier_phone)
    VALUES ('verify_sup', '+79990000004') RETURNING supplier_id INTO v_sup;
    INSERT INTO core.supplies (supplier_id, store_id, received_by)
    VALUES (v_sup, v_store, v_emp) RETURNING supply_id INTO v_supply;
    INSERT INTO core.materials (material_name, material_type, material_unit)
    VALUES ('verify_mat', (enum_range(NULL::core.material_type))[1],
            (enum_range(NULL::core.unit))[1])
    RETURNING material_id INTO v_mat;
    INSERT INTO core.supply_items (supply_id, material_id, delivered_quantity,
                                   accepted_quantity, unit_price)
    VALUES (v_supply, v_mat, 12, 10, 5)
    RETURNING supply_item_id INTO v_item;

    SELECT balance INTO v_bal FROM core.v_batch_balance WHERE supply_item_id = v_item;
    IF v_bal <> 10 THEN RAISE EXCEPTION 'expected balance 10, got %', v_bal; END IF;

    INSERT INTO core.stock_movements (supply_item_id, employee_id, movement_type, quantity, movement_comment)
    VALUES (v_item, v_emp, 'write_off', 3, 'verify'),
           (v_item, v_emp, 'correct_up', 2, 'verify'),
           (v_item, v_emp, 'correct_down', 1, 'verify');

    SELECT balance INTO v_bal FROM core.v_batch_balance WHERE supply_item_id = v_item;
    IF v_bal <> 8 THEN RAISE EXCEPTION 'expected balance 8, got %', v_bal; END IF;
END
$$;

ROLLBACK;
