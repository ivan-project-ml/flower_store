-- Verify struct:supplies on pg

BEGIN;

SELECT supply_id, supplier_id, store_id, received_by, supply_date
FROM core.supplies WHERE false;

DO $$
DECLARE
    v_city  int;
    v_store int;
    v_pos   int;
    v_emp   int;
    v_sup   int;
BEGIN
    -- окружение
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

    -- допустимая поставка (дата по умолчанию)
    INSERT INTO core.supplies (supplier_id, store_id, received_by)
    VALUES (v_sup, v_store, v_emp);

    BEGIN
        INSERT INTO core.supplies (supplier_id, store_id, received_by) VALUES (-1, v_store, v_emp);
        RAISE EXCEPTION 'ожидали foreign_key_violation: поставщик';
    EXCEPTION WHEN foreign_key_violation THEN NULL;
    END;
    BEGIN
        INSERT INTO core.supplies (supplier_id, store_id, received_by) VALUES (v_sup, -1, v_emp);
        RAISE EXCEPTION 'ожидали foreign_key_violation: магазин';
    EXCEPTION WHEN foreign_key_violation THEN NULL;
    END;
    BEGIN
        INSERT INTO core.supplies (supplier_id, store_id, received_by) VALUES (v_sup, v_store, -1);
        RAISE EXCEPTION 'ожидали foreign_key_violation: принявший';
    EXCEPTION WHEN foreign_key_violation THEN NULL;
    END;
    BEGIN
        DELETE FROM core.suppliers WHERE supplier_id = v_sup;
        RAISE EXCEPTION 'ожидали foreign_key_violation: удаление поставщика с поставками';
    EXCEPTION WHEN restrict_violation THEN NULL;
    END;
END $$;

ROLLBACK;
