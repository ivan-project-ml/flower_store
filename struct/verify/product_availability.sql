
BEGIN;

SELECT store_id, product_id, is_available
FROM core.v_product_availability
WHERE false;

DO $$
DECLARE
    v_city int; v_store int; v_pos int; v_emp int; v_sup int; v_supply int;
    v_cat int; v_mat int; v_mat_old int;
    v_p_ok int; v_p_many int; v_p_old int;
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
    INSERT INTO core.categories (category_name) VALUES ('verify_cat') RETURNING category_id INTO v_cat;

    INSERT INTO core.materials (material_name, material_type, material_unit)
    VALUES ('verify_mat', (enum_range(NULL::core.material_type))[1],
            (enum_range(NULL::core.unit))[1]) RETURNING material_id INTO v_mat;
    INSERT INTO core.materials (material_name, material_type, material_unit)
    VALUES ('verify_mat_old', (enum_range(NULL::core.material_type))[1],
            (enum_range(NULL::core.unit))[1]) RETURNING material_id INTO v_mat_old;

    INSERT INTO core.supply_items (supply_id, material_id, delivered_quantity, accepted_quantity, unit_price)
    VALUES (v_supply, v_mat, 10, 10, 5);
    INSERT INTO core.supply_items (supply_id, material_id, delivered_quantity, accepted_quantity, expires_at, unit_price)
    VALUES (v_supply, v_mat_old, 100, 100, current_date - 1, 5);

    INSERT INTO core.products (category_id, product_name, price, assembly_minutes)
    VALUES (v_cat, 'verify_p_ok', 100, 10) RETURNING product_id INTO v_p_ok;
    INSERT INTO core.products (category_id, product_name, price, assembly_minutes)
    VALUES (v_cat, 'verify_p_many', 100, 10) RETURNING product_id INTO v_p_many;
    INSERT INTO core.products (category_id, product_name, price, assembly_minutes)
    VALUES (v_cat, 'verify_p_old', 100, 10) RETURNING product_id INTO v_p_old;

    INSERT INTO core.product_components (product_id, material_id, quantity)
    VALUES (v_p_ok, v_mat, 5), (v_p_many, v_mat, 11), (v_p_old, v_mat_old, 5);

    INSERT INTO core.store_products (store_id, product_id)
    VALUES (v_store, v_p_ok), (v_store, v_p_many), (v_store, v_p_old);

    IF NOT (SELECT is_available FROM core.v_product_availability
            WHERE store_id = v_store AND product_id = v_p_ok) THEN
        RAISE EXCEPTION 'p_ok must be available';
    END IF;
    IF (SELECT is_available FROM core.v_product_availability
        WHERE store_id = v_store AND product_id = v_p_many) THEN
        RAISE EXCEPTION 'p_many must be unavailable (not enough stock)';
    END IF;
    IF (SELECT is_available FROM core.v_product_availability
        WHERE store_id = v_store AND product_id = v_p_old) THEN
        RAISE EXCEPTION 'p_old must be unavailable (expired batch)';
    END IF;
END
$$;

ROLLBACK;
