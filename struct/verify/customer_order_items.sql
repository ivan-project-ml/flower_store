-- Verify struct:customer_order_items on pg

BEGIN;

SELECT order_item_id, order_id, product_id, quantity, unit_price, color_scheme
FROM core.customer_order_items WHERE false;

DO $$
DECLARE
    v_city  int;
    v_store int;
    v_pos   int;
    v_emp   int;
    v_cat   int;
    v_prod  int;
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
    INSERT INTO core.categories (category_name) VALUES ('verify_cat')
    RETURNING category_id INTO v_cat;
    INSERT INTO core.products (category_id, product_name, price, assembly_minutes)
    VALUES (v_cat, 'verify_product', 1500, 20)
    RETURNING product_id INTO v_prod;
    INSERT INTO core.customer_orders (store_id, created_by, order_type, order_status)
    VALUES (v_store, v_emp, 'in_store', 'created')
    RETURNING order_id INTO v_ord;

    INSERT INTO core.customer_order_items (order_id, product_id, quantity, unit_price, color_scheme)
    VALUES (v_ord, v_prod, 1, 1500, 'white');
    INSERT INTO core.customer_order_items (order_id, product_id, quantity, unit_price)
    VALUES (v_ord, v_prod, 2, 1500);

    BEGIN
        INSERT INTO core.customer_order_items (order_id, product_id, quantity, unit_price)
        VALUES (v_ord, v_prod, 0, 1500);
        RAISE EXCEPTION 'ожидали check_violation: количество 0';
    EXCEPTION WHEN check_violation THEN NULL;
    END;
    BEGIN
        INSERT INTO core.customer_order_items (order_id, product_id, quantity, unit_price)
        VALUES (v_ord, v_prod, 1, 0);
        RAISE EXCEPTION 'ожидали check_violation: цена 0';
    EXCEPTION WHEN check_violation THEN NULL;
    END;
    BEGIN
        INSERT INTO core.customer_order_items (order_id, product_id, quantity, unit_price, color_scheme)
        VALUES (v_ord, v_prod, 1, 1500, '  ');
        RAISE EXCEPTION 'ожидали check_violation: пустая гамма';
    EXCEPTION WHEN check_violation THEN NULL;
    END;
    BEGIN
        INSERT INTO core.customer_order_items (order_id, product_id, quantity, unit_price)
        VALUES (-1, v_prod, 1, 1500);
        RAISE EXCEPTION 'ожидали foreign_key_violation: заказ';
    EXCEPTION WHEN foreign_key_violation THEN NULL;
    END;
    BEGIN
        INSERT INTO core.customer_order_items (order_id, product_id, quantity, unit_price)
        VALUES (v_ord, -1, 1, 1500);
        RAISE EXCEPTION 'ожидали foreign_key_violation: позиция';
    EXCEPTION WHEN foreign_key_violation THEN NULL;
    END;
    BEGIN
        DELETE FROM core.customer_orders WHERE order_id = v_ord;
        RAISE EXCEPTION 'ожидали foreign_key_violation: удаление заказа со строками';
    EXCEPTION WHEN restrict_violation THEN NULL;
    END;
    BEGIN
        DELETE FROM core.products WHERE product_id = v_prod;
        RAISE EXCEPTION 'ожидали foreign_key_violation: удаление позиции в заказах';
    EXCEPTION WHEN restrict_violation THEN NULL;
    END;
END $$;

ROLLBACK;
