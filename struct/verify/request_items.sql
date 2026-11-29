
BEGIN;

SELECT request_id, material_id, quantity
FROM core.request_items
WHERE false;

DO $$
DECLARE
    v_city   int;
    v_pos    int;
    v_store  int;
    v_emp    int;
    v_req    int;
    v_mat    int;
    v_mat2   int;
BEGIN
    INSERT INTO core.cities (city_name) VALUES ('verify_city')
        RETURNING city_id INTO v_city;

    INSERT INTO core.stores (city_id, store_name, address, postal_code,
                             store_phone, store_format)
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

    INSERT INTO core.requests (store_id, request_by)
    VALUES (v_store, v_emp)
    RETURNING request_id INTO v_req;

    INSERT INTO core.materials (material_name, material_type, material_unit)
    VALUES ('verify_mat_1',
            (enum_range(NULL::core.material_type))[1],
            (enum_range(NULL::core.unit))[1])
    RETURNING material_id INTO v_mat;

    INSERT INTO core.materials (material_name, material_type, material_unit)
    VALUES ('verify_mat_2',
            (enum_range(NULL::core.material_type))[1],
            (enum_range(NULL::core.unit))[1])
    RETURNING material_id INTO v_mat2;

    INSERT INTO core.request_items (request_id, material_id, quantity)
    VALUES (v_req, v_mat, 10);
    INSERT INTO core.request_items (request_id, material_id, quantity)
    VALUES (v_req, v_mat2, 5);

    BEGIN
        INSERT INTO core.request_items (request_id, material_id, quantity)
        VALUES (v_req, v_mat, 1);
        RAISE EXCEPTION 'expected unique_violation: duplicate item';
    EXCEPTION WHEN unique_violation THEN NULL;
    END;

    BEGIN
        INSERT INTO core.request_items (request_id, material_id, quantity)
        VALUES (-1, v_mat, 1);
        RAISE EXCEPTION 'expected foreign_key_violation: request';
    EXCEPTION WHEN foreign_key_violation THEN NULL;
    END;

    BEGIN
        INSERT INTO core.request_items (request_id, material_id, quantity)
        VALUES (v_req, -1, 1);
        RAISE EXCEPTION 'expected foreign_key_violation: material';
    EXCEPTION WHEN foreign_key_violation THEN NULL;
    END;

    BEGIN
        DELETE FROM core.requests WHERE request_id = v_req;
        RAISE EXCEPTION 'expected foreign_key_violation: restrict on request';
    EXCEPTION WHEN restrict_violation THEN NULL;
    END;

    BEGIN
        DELETE FROM core.materials WHERE material_id = v_mat;
        RAISE EXCEPTION 'expected foreign_key_violation: restrict on material';
    EXCEPTION WHEN restrict_violation THEN NULL;
    END;
END
$$;

ROLLBACK;
