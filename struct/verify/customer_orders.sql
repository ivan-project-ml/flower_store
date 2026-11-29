-- Verify struct:customer_orders on pg

BEGIN;

SELECT order_id, customer_id, store_id, created_by, picker_id, order_type,
       order_status, created_at, end_at, order_wish, card_text, delivery_address
FROM core.customer_orders WHERE false;

DO $$
DECLARE
    v_city  int;
    v_store int;
    v_pos   int;
    v_emp   int;
    v_ord   int;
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

    INSERT INTO core.customer_orders (store_id, created_by, order_type, order_status)
    VALUES (v_store, v_emp, 'in_store', 'created');
    INSERT INTO core.customer_orders (store_id, created_by, order_type, order_status, delivery_address)
    VALUES (v_store, v_emp, 'delivery', 'created', 'verify street 1');
    INSERT INTO core.customer_orders (store_id, created_by, picker_id, order_type, order_status, end_at)
    VALUES (v_store, v_emp, v_emp, 'in_store', 'done', now());
    INSERT INTO core.customer_orders (store_id, created_by, order_type, order_status, end_at)
    VALUES (v_store, v_emp, 'in_store', 'cancelled', now());

    BEGIN
        INSERT INTO core.customer_orders (store_id, created_by, order_type, order_status)
        VALUES (v_store, v_emp, 'delivery', 'created');
        RAISE EXCEPTION 'ожидали check_violation: доставка без адреса';
    EXCEPTION WHEN check_violation THEN NULL;
    END;
    BEGIN
        INSERT INTO core.customer_orders (store_id, created_by, order_type, order_status, delivery_address)
        VALUES (v_store, v_emp, 'in_store', 'created', 'verify street 1');
        RAISE EXCEPTION 'ожидали check_violation: адрес у заказа в магазине';
    EXCEPTION WHEN check_violation THEN NULL;
    END;
    BEGIN
        INSERT INTO core.customer_orders (store_id, created_by, order_type, order_status, delivery_address)
        VALUES (v_store, v_emp, 'delivery', 'created', '   ');
        RAISE EXCEPTION 'ожидали check_violation: пустой адрес';
    EXCEPTION WHEN check_violation THEN NULL;
    END;

    BEGIN
        INSERT INTO core.customer_orders (store_id, created_by, picker_id, order_type, order_status)
        VALUES (v_store, v_emp, v_emp, 'in_store', 'done');
        RAISE EXCEPTION 'ожидали check_violation: done без end_at';
    EXCEPTION WHEN check_violation THEN NULL;
    END;
    BEGIN
        INSERT INTO core.customer_orders (store_id, created_by, order_type, order_status, end_at)
        VALUES (v_store, v_emp, 'in_store', 'created', now());
        RAISE EXCEPTION 'ожидали check_violation: end_at у нового';
    EXCEPTION WHEN check_violation THEN NULL;
    END;
    BEGIN
        INSERT INTO core.customer_orders (store_id, created_by, picker_id, order_type, order_status,
                                          created_at, end_at)
        VALUES (v_store, v_emp, v_emp, 'in_store', 'done', now(), now() - interval '1 hour');
        RAISE EXCEPTION 'ожидали check_violation: end_at раньше created_at';
    EXCEPTION WHEN check_violation THEN NULL;
    END;

    BEGIN
        INSERT INTO core.customer_orders (store_id, created_by, order_type, order_status)
        VALUES (v_store, v_emp, 'in_store', 'in_progress');
        RAISE EXCEPTION 'ожидали check_violation: in_progress без сборщика';
    EXCEPTION WHEN check_violation THEN NULL;
    END;

    BEGIN
        INSERT INTO core.customer_orders (store_id, created_by, order_type, order_status, order_wish)
        VALUES (v_store, v_emp, 'in_store', 'created', '  ');
        RAISE EXCEPTION 'ожидали check_violation: пустое пожелание';
    EXCEPTION WHEN check_violation THEN NULL;
    END;
    BEGIN
        INSERT INTO core.customer_orders (store_id, created_by, order_type, order_status, card_text)
        VALUES (v_store, v_emp, 'in_store', 'created', '  ');
        RAISE EXCEPTION 'ожидали check_violation: пустая открытка';
    EXCEPTION WHEN check_violation THEN NULL;
    END;

    BEGIN
        INSERT INTO core.customer_orders (customer_id, store_id, created_by, order_type, order_status)
        VALUES (-1, v_store, v_emp, 'in_store', 'created');
        RAISE EXCEPTION 'ожидали foreign_key_violation: клиент';
    EXCEPTION WHEN foreign_key_violation THEN NULL;
    END;
    BEGIN
        INSERT INTO core.customer_orders (store_id, created_by, order_type, order_status)
        VALUES (-1, v_emp, 'in_store', 'created');
        RAISE EXCEPTION 'ожидали foreign_key_violation: магазин';
    EXCEPTION WHEN foreign_key_violation THEN NULL;
    END;
    BEGIN
        INSERT INTO core.customer_orders (store_id, created_by, order_type, order_status)
        VALUES (v_store, -1, 'in_store', 'created');
        RAISE EXCEPTION 'ожидали foreign_key_violation: создатель';
    EXCEPTION WHEN foreign_key_violation THEN NULL;
    END;

    BEGIN
        DELETE FROM core.employees WHERE employee_id = v_emp;
        RAISE EXCEPTION 'ожидали foreign_key_violation: удаление сотрудника с заказами';
    EXCEPTION WHEN restrict_violation THEN NULL;
    END;
END $$;

ROLLBACK;
