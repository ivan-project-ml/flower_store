-- Verify struct:employee_store on pg

BEGIN;

DO $$
DECLARE
    v_city  int;
    v_pos   int;
    v_store int;
    v_emp   int;
BEGIN
    INSERT INTO core.cities (city_name) VALUES ('verify_city')
        RETURNING city_id INTO v_city;

    INSERT INTO core.emp_positions (emp_position_name) VALUES ('verify_pos')
        RETURNING emp_position_id INTO v_pos;

    INSERT INTO core.stores (city_id, store_name, address, postal_code, store_phone, store_format)
    VALUES (v_city, 'verify_store', 'verify addr', '123456', '+79000000001',
            (enum_range(NULL::core.type_store))[1])
        RETURNING store_id INTO v_store;

    INSERT INTO core.employees (last_name, first_name, employee_phone, birth_date, hire_date, salary, emp_position_id)
    VALUES ('Verify', 'Verify', '+79000000002', DATE '1990-01-01', DATE '2020-01-01', 1000, v_pos)
        RETURNING employee_id INTO v_emp;

    IF EXISTS (SELECT 1 FROM core.employee_stores WHERE employee_id = v_emp) THEN
        RAISE EXCEPTION 'verify: у нового сотрудника не должно быть связей';
    END IF;

    INSERT INTO core.employee_stores (employee_id, store_id) VALUES (v_emp, v_store);

    BEGIN
        INSERT INTO core.employee_stores (employee_id, store_id) VALUES (v_emp, v_store);
        RAISE EXCEPTION 'verify: дубликат пары принят';
    EXCEPTION WHEN unique_violation THEN NULL;
    END;

    BEGIN
        INSERT INTO core.employee_stores (employee_id, store_id) VALUES (-1, v_store);
        RAISE EXCEPTION 'verify: связь с несуществующим сотрудником принята';
    EXCEPTION WHEN foreign_key_violation THEN NULL;
    END;

    BEGIN
        INSERT INTO core.employee_stores (employee_id, store_id) VALUES (v_emp, -1);
        RAISE EXCEPTION 'verify: связь с несуществующим магазином принята';
    EXCEPTION WHEN foreign_key_violation THEN NULL;
    END;

    BEGIN
        DELETE FROM core.stores WHERE store_id = v_store;
        RAISE EXCEPTION 'verify: удалён магазин со связями';
    EXCEPTION WHEN restrict_violation THEN NULL;
    END;
END;
$$;

ROLLBACK;
