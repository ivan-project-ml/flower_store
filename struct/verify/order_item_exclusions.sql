-- Verify struct:order_item_exclusions on pg

BEGIN;

SELECT order_item_id, material_id FROM core.order_item_exclusions WHERE false;

DO $$
DECLARE
    v_city  int;
    v_store int;
    v_pos   int;
    v_emp   int;
    v_cat   int;
    v_prod  int;
    v_ord   int;
    v_item  int;
    v_mat   int;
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
    INSERT INTO core.categories (category_name) VALUES ('verify_cat')
    RETURNING category_id INTO v_cat;
    INSERT INTO core.products (category_id, product_name, price, assembly_minutes)
    VALUES (v_cat, 'verify_product', 1500, 20)
    RETURNING product_id INTO v_prod;
    INSERT INTO core.materials (material_name, material_type, material_unit)
    VALUES ('verify_material',
            (enum_range(NULL::core.material_type))[1],
            (enum_range(NULL::core.unit))[1])
    RETURNING material_id INTO v_mat;
    INSERT INTO core.customer_orders (store_id, created_by, order_type, order_status)
    VALUES (v_store, v_emp, 'in_store', 'created')
    RETURNING order_id INTO v_ord;
    INSERT INTO core.customer_order_items (order_id, product_id, quantity, unit_price)
    VALUES (v_ord, v_prod, 1, 1500)
    RETURNING order_item_id INTO v_item;

    INSERT INTO core.order_item_exclusions (order_item_id, material_id) VALUES (v_item, v_mat);

    BEGIN
        INSERT INTO core.order_item_exclusions (order_item_id, material_id) VALUES (v_item, v_mat);
        RAISE EXCEPTION 'ожидали unique_violation: дубликат пары';
    EXCEPTION WHEN unique_violation THEN NULL;
    END;
    BEGIN
        INSERT INTO core.order_item_exclusions (order_item_id, material_id) VALUES (-1, v_mat);
        RAISE EXCEPTION 'ожидали foreign_key_violation: строка заказа';
    EXCEPTION WHEN foreign_key_violation THEN NULL;
    END;
    BEGIN
        INSERT INTO core.order_item_exclusions (order_item_id, material_id) VALUES (v_item, -1);
        RAISE EXCEPTION 'ожидали foreign_key_violation: материал';
    EXCEPTION WHEN foreign_key_violation THEN NULL;
    END;
    BEGIN
        DELETE FROM core.materials WHERE material_id = v_mat;
        RAISE EXCEPTION 'ожидали foreign_key_violation: удаление исключённого материала';
    EXCEPTION WHEN restrict_violation THEN NULL;
    END;
END $$;

ROLLBACK;
