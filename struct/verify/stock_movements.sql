-- Verify struct:stock_movements on pg

BEGIN;

SELECT movement_id, supply_item_id, order_id, employee_id, movement_type,
       quantity, moved_at, movement_comment
FROM core.stock_movements WHERE false;

DO $$
DECLARE
    v_city   int;
    v_store  int;
    v_pos    int;
    v_emp    int;
    v_sup    int;
    v_supply int;
    v_mat    int;
    v_item   int;
    v_ord    int;
BEGIN
    INSERT INTO core.cities (city_name) VALUES ('verify_city') RETURNING city_id INTO v_city;
    INSERT INTO core.stores (city_id, store_name, address, postal_code, store_phone, store_format)
    VALUES (v_city, 'verify_store', 'verify_addr', '123456', '+79990000011',
            (enum_range(NULL::core.type_store))[1])
    RETURNING store_id INTO v_store;
    INSERT INTO core.emp_positions (emp_position_name) VALUES ('verify_pos')
    RETURNING emp_position_id INTO v_pos;
    INSERT INTO core.employees (emp_position_id, last_name, first_name, employee_phone,
                                birth_date, hire_date, salary)
    VALUES (v_pos, 'Verify', 'Verify', '+79990000012', DATE '1990-01-01', DATE '2020-01-01', 1000)
    RETURNING employee_id INTO v_emp;
    INSERT INTO core.suppliers (supplier_name, supplier_phone)
    VALUES ('verify_supplier', '+79990000013')
    RETURNING supplier_id INTO v_sup;
    INSERT INTO core.supplies (supplier_id, store_id, received_by)
    VALUES (v_sup, v_store, v_emp)
    RETURNING supply_id INTO v_supply;
    INSERT INTO core.materials (material_name, material_type, material_unit)
    VALUES ('verify_material',
            (enum_range(NULL::core.material_type))[1],
            (enum_range(NULL::core.unit))[1])
    RETURNING material_id INTO v_mat;
    INSERT INTO core.supply_items (supply_id, material_id, delivered_quantity, accepted_quantity,
                                   expires_at, unit_price)
    VALUES (v_supply, v_mat, 100, 100, DATE '2030-01-01', 50)
    RETURNING supply_item_id INTO v_item;
    INSERT INTO core.customer_orders (store_id, created_by, order_type, order_status)
    VALUES (v_store, v_emp, 'in_store', 'created')
    RETURNING order_id INTO v_ord;

    INSERT INTO core.stock_movements (supply_item_id, order_id, employee_id, movement_type, quantity)
    VALUES (v_item, v_ord, v_emp, 'order_issue', 5);
    INSERT INTO core.stock_movements (supply_item_id, order_id, employee_id, movement_type, quantity)
    VALUES (v_item, v_ord, v_emp, 'return', 2);
    INSERT INTO core.stock_movements (supply_item_id, employee_id, movement_type, quantity, movement_comment)
    VALUES (v_item, v_emp, 'write_off', 1, 'verify: порча');
    INSERT INTO core.stock_movements (supply_item_id, employee_id, movement_type, quantity, movement_comment)
    VALUES (v_item, v_emp, 'correct_up', 1, 'verify: пересчёт');
    INSERT INTO core.stock_movements (supply_item_id, employee_id, movement_type, quantity, movement_comment)
    VALUES (v_item, v_emp, 'correct_down', 1, 'verify: пересчёт');

    BEGIN
        INSERT INTO core.stock_movements (supply_item_id, employee_id, movement_type, quantity)
        VALUES (v_item, v_emp, 'order_issue', 1);
        RAISE EXCEPTION 'ожидали check_violation: расход без заказа';
    EXCEPTION WHEN check_violation THEN NULL;
    END;
    BEGIN
        INSERT INTO core.stock_movements (supply_item_id, employee_id, movement_type, quantity)
        VALUES (v_item, v_emp, 'return', 1);
        RAISE EXCEPTION 'ожидали check_violation: возврат без заказа';
    EXCEPTION WHEN check_violation THEN NULL;
    END;
    BEGIN
        INSERT INTO core.stock_movements (supply_item_id, order_id, employee_id, movement_type,
                                          quantity, movement_comment)
        VALUES (v_item, v_ord, v_emp, 'write_off', 1, 'verify');
        RAISE EXCEPTION 'ожидали check_violation: списание с заказом';
    EXCEPTION WHEN check_violation THEN NULL;
    END;
    BEGIN
        INSERT INTO core.stock_movements (supply_item_id, order_id, employee_id, movement_type,
                                          quantity, movement_comment)
        VALUES (v_item, v_ord, v_emp, 'correct_up', 1, 'verify');
        RAISE EXCEPTION 'ожидали check_violation: корректировка с заказом';
    EXCEPTION WHEN check_violation THEN NULL;
    END;

    BEGIN
        INSERT INTO core.stock_movements (supply_item_id, employee_id, movement_type, quantity)
        VALUES (v_item, v_emp, 'write_off', 1);
        RAISE EXCEPTION 'ожидали check_violation: списание без причины';
    EXCEPTION WHEN check_violation THEN NULL;
    END;
    BEGIN
        INSERT INTO core.stock_movements (supply_item_id, employee_id, movement_type, quantity, movement_comment)
        VALUES (v_item, v_emp, 'correct_down', 1, '   ');
        RAISE EXCEPTION 'ожидали check_violation: пустая причина';
    EXCEPTION WHEN check_violation THEN NULL;
    END;

    BEGIN
        INSERT INTO core.stock_movements (supply_item_id, order_id, employee_id, movement_type, quantity)
        VALUES (v_item, v_ord, v_emp, 'order_issue', 0);
        RAISE EXCEPTION 'ожидали check_violation: количество 0';
    EXCEPTION WHEN check_violation THEN NULL;
    END;

    BEGIN
        INSERT INTO core.stock_movements (supply_item_id, order_id, employee_id, movement_type, quantity)
        VALUES (-1, v_ord, v_emp, 'order_issue', 1);
        RAISE EXCEPTION 'ожидали foreign_key_violation: партия';
    EXCEPTION WHEN foreign_key_violation THEN NULL;
    END;
    BEGIN
        INSERT INTO core.stock_movements (supply_item_id, order_id, employee_id, movement_type, quantity)
        VALUES (v_item, -1, v_emp, 'order_issue', 1);
        RAISE EXCEPTION 'ожидали foreign_key_violation: заказ';
    EXCEPTION WHEN foreign_key_violation THEN NULL;
    END;
    BEGIN
        INSERT INTO core.stock_movements (supply_item_id, order_id, employee_id, movement_type, quantity)
        VALUES (v_item, v_ord, -1, 'order_issue', 1);
        RAISE EXCEPTION 'ожидали foreign_key_violation: сотрудник';
    EXCEPTION WHEN foreign_key_violation THEN NULL;
    END;

    BEGIN
        DELETE FROM core.supply_items WHERE supply_item_id = v_item;
        RAISE EXCEPTION 'ожидали foreign_key_violation: удаление партии с движениями';
    EXCEPTION WHEN restrict_violation THEN NULL;
    END;
    BEGIN
        DELETE FROM core.customer_orders WHERE order_id = v_ord;
        RAISE EXCEPTION 'ожидали foreign_key_violation: удаление заказа с движениями';
    EXCEPTION WHEN restrict_violation THEN NULL;
    END;
END $$;

ROLLBACK;
