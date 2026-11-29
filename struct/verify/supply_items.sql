-- Verify struct:supply_items on pg

BEGIN;

SELECT supply_item_id, supply_id, material_id, delivered_quantity,
       accepted_quantity, expires_at, unit_price
FROM core.supply_items WHERE false;

DO $$
DECLARE
    v_city   int;
    v_store  int;
    v_pos    int;
    v_emp    int;
    v_sup    int;
    v_supply int;
    v_mat    int;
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
    VALUES (v_supply, v_mat, 10, 10, DATE '2030-01-01', 50);
    INSERT INTO core.supply_items (supply_id, material_id, delivered_quantity, accepted_quantity,
                                   expires_at, unit_price)
    VALUES (v_supply, v_mat, 10, 8, DATE '2030-02-01', 50);
    INSERT INTO core.supply_items (supply_id, material_id, delivered_quantity, accepted_quantity, unit_price)
    VALUES (v_supply, v_mat, 5, 0, 50);

    BEGIN
        INSERT INTO core.supply_items (supply_id, material_id, delivered_quantity, accepted_quantity, unit_price)
        VALUES (v_supply, v_mat, 0, 0, 50);
        RAISE EXCEPTION 'ожидали check_violation: привезено 0';
    EXCEPTION WHEN check_violation THEN NULL;
    END;
    BEGIN
        INSERT INTO core.supply_items (supply_id, material_id, delivered_quantity, accepted_quantity, unit_price)
        VALUES (v_supply, v_mat, 5, -1, 50);
        RAISE EXCEPTION 'ожидали check_violation: принято меньше нуля';
    EXCEPTION WHEN check_violation THEN NULL;
    END;
    BEGIN
        INSERT INTO core.supply_items (supply_id, material_id, delivered_quantity, accepted_quantity, unit_price)
        VALUES (v_supply, v_mat, 5, 6, 50);
        RAISE EXCEPTION 'ожидали check_violation: принято больше привезённого';
    EXCEPTION WHEN check_violation THEN NULL;
    END;
    BEGIN
        INSERT INTO core.supply_items (supply_id, material_id, delivered_quantity, accepted_quantity, unit_price)
        VALUES (v_supply, v_mat, 5, 5, 0);
        RAISE EXCEPTION 'ожидали check_violation: цена 0';
    EXCEPTION WHEN check_violation THEN NULL;
    END;
    BEGIN
        INSERT INTO core.supply_items (supply_id, material_id, delivered_quantity, accepted_quantity, unit_price)
        VALUES (v_supply, v_mat, 5, 5, NULL);
        RAISE EXCEPTION 'ожидали not_null_violation: цена обязательна';
    EXCEPTION WHEN not_null_violation THEN NULL;
    END;
    BEGIN
        INSERT INTO core.supply_items (supply_id, material_id, delivered_quantity, accepted_quantity, unit_price)
        VALUES (-1, v_mat, 5, 5, 50);
        RAISE EXCEPTION 'ожидали foreign_key_violation: поставка';
    EXCEPTION WHEN foreign_key_violation THEN NULL;
    END;
    BEGIN
        INSERT INTO core.supply_items (supply_id, material_id, delivered_quantity, accepted_quantity, unit_price)
        VALUES (v_supply, -1, 5, 5, 50);
        RAISE EXCEPTION 'ожидали foreign_key_violation: материал';
    EXCEPTION WHEN foreign_key_violation THEN NULL;
    END;
    BEGIN
        DELETE FROM core.supplies WHERE supply_id = v_supply;
        RAISE EXCEPTION 'ожидали foreign_key_violation: удаление поставки со строками';
    EXCEPTION WHEN restrict_violation THEN NULL;
    END;
END $$;

ROLLBACK;
