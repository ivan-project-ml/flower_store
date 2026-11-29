-- Verify struct:one_city_rule on pg

BEGIN;

DO $$
DECLARE
    v_city1 int;
    v_city2 int;
    v_pos   int;
    v_a1    int;
    v_a2    int;
    v_b1    int;
    v_free  int;
    v_emp   int;
BEGIN
    INSERT INTO core.cities (city_name) VALUES ('verify_c1') RETURNING city_id INTO v_city1;
    INSERT INTO core.cities (city_name) VALUES ('verify_c2') RETURNING city_id INTO v_city2;
    INSERT INTO core.emp_positions (emp_position_name) VALUES ('verify_pos')
        RETURNING emp_position_id INTO v_pos;

    INSERT INTO core.stores (city_id, store_name, address, postal_code, store_phone, store_format)
    VALUES (v_city1, 'v_a1', 'addr a1', '123456', '+79000000001', (enum_range(NULL::core.type_store))[1])
        RETURNING store_id INTO v_a1;
    INSERT INTO core.stores (city_id, store_name, address, postal_code, store_phone, store_format)
    VALUES (v_city1, 'v_a2', 'addr a2', '123456', '+79000000001', (enum_range(NULL::core.type_store))[1])
        RETURNING store_id INTO v_a2;
    INSERT INTO core.stores (city_id, store_name, address, postal_code, store_phone, store_format)
    VALUES (v_city2, 'v_b1', 'addr b1', '123456', '+79000000001', (enum_range(NULL::core.type_store))[1])
        RETURNING store_id INTO v_b1;
    INSERT INTO core.stores (city_id, store_name, address, postal_code, store_phone, store_format)
    VALUES (v_city1, 'v_free', 'addr free', '123456', '+79000000001', (enum_range(NULL::core.type_store))[1])
        RETURNING store_id INTO v_free;

    INSERT INTO core.employees (last_name, first_name, employee_phone, birth_date, hire_date, salary, emp_position_id)
    VALUES ('Verify', 'Verify', '+79000000002', DATE '1990-01-01', DATE '2020-01-01', 1000, v_pos)
        RETURNING employee_id INTO v_emp;

    INSERT INTO core.employee_stores (employee_id, store_id) VALUES (v_emp, v_a1);
    INSERT INTO core.employee_stores (employee_id, store_id) VALUES (v_emp, v_a2);

    BEGIN
        INSERT INTO core.employee_stores (employee_id, store_id) VALUES (v_emp, v_b1);
        RAISE EXCEPTION 'verify: принят магазин другого города';
    EXCEPTION WHEN check_violation THEN NULL;
    END;

    BEGIN
        UPDATE core.employee_stores SET store_id = v_b1
        WHERE employee_id = v_emp AND store_id = v_a2;
        RAISE EXCEPTION 'verify: UPDATE на другой город принят';
    EXCEPTION WHEN check_violation THEN NULL;
    END;

    UPDATE core.employee_stores SET store_id = v_free
    WHERE employee_id = v_emp AND store_id = v_a2;

    BEGIN
        UPDATE core.stores SET city_id = v_city2 WHERE store_id = v_a1;
        RAISE EXCEPTION 'verify: смена города магазина со связями принята';
    EXCEPTION WHEN restrict_violation THEN NULL;
    END;

    DELETE FROM core.employee_stores WHERE employee_id = v_emp AND store_id = v_free;
    UPDATE core.stores SET city_id = v_city2 WHERE store_id = v_free;

    DELETE FROM core.employee_stores WHERE employee_id = v_emp;
    INSERT INTO core.employee_stores (employee_id, store_id) VALUES (v_emp, v_a1);
    UPDATE core.employee_stores SET store_id = v_b1
    WHERE employee_id = v_emp AND store_id = v_a1;

    UPDATE core.stores SET store_name = 'v_a1_renamed' WHERE store_id = v_a2;
END
$$;

ROLLBACK;
