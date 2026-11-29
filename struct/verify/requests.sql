
BEGIN;

SELECT request_id, store_id, request_by, decided_by,
       request_status, created_at, decided_at
FROM core.requests
WHERE false;

DO $$
DECLARE
    v_city   int;
    v_pos    int;
    v_store  int;
    v_emp    int;
    v_emp2   int;
    v_req    int;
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

    INSERT INTO core.employees (last_name, first_name, emp_position_id,
                                employee_phone, birth_date, hire_date, salary)
    VALUES ('Verify', 'Two', v_pos, '+79990000003',
            DATE '1990-01-01', DATE '2020-01-01', 50000)
    RETURNING employee_id INTO v_emp2;

    INSERT INTO core.requests (store_id, request_by)
    VALUES (v_store, v_emp)
    RETURNING request_id INTO v_req;

    INSERT INTO core.requests (store_id, request_by, decided_by,
                               request_status, decided_at)
    VALUES (v_store, v_emp, v_emp2, 'approved', now());

    BEGIN
        INSERT INTO core.requests (store_id, request_by, request_status, decided_at)
        VALUES (v_store, v_emp, 'approved', now());
        RAISE EXCEPTION 'expected check_violation: approved without decided_by';
    EXCEPTION WHEN check_violation THEN NULL;
    END;

    BEGIN
        INSERT INTO core.requests (store_id, request_by, decided_by, request_status)
        VALUES (v_store, v_emp, v_emp2, 'approved');
        RAISE EXCEPTION 'expected check_violation: approved without decided_at';
    EXCEPTION WHEN check_violation THEN NULL;
    END;

    BEGIN
        INSERT INTO core.requests (store_id, request_by, decided_by)
        VALUES (v_store, v_emp, v_emp2);
        RAISE EXCEPTION 'expected check_violation: created with decided_by';
    EXCEPTION WHEN check_violation THEN NULL;
    END;

    BEGIN
        INSERT INTO core.requests (store_id, request_by, decided_by,
                                   request_status, created_at, decided_at)
        VALUES (v_store, v_emp, v_emp2, 'cancelled',
                now(), now() - interval '1 day');
        RAISE EXCEPTION 'expected check_violation: decided_at before created_at';
    EXCEPTION WHEN check_violation THEN NULL;
    END;

    BEGIN
        INSERT INTO core.requests (store_id, request_by)
        VALUES (-1, v_emp);
        RAISE EXCEPTION 'expected foreign_key_violation: store';
    EXCEPTION WHEN foreign_key_violation THEN NULL;
    END;

    BEGIN
        INSERT INTO core.requests (store_id, request_by)
        VALUES (v_store, -1);
        RAISE EXCEPTION 'expected foreign_key_violation: request_by';
    EXCEPTION WHEN foreign_key_violation THEN NULL;
    END;

    BEGIN
        DELETE FROM core.employees WHERE employee_id = v_emp;
        RAISE EXCEPTION 'expected foreign_key_violation: restrict on employee';
    EXCEPTION WHEN restrict_violation THEN NULL;
    END;
END
$$;

ROLLBACK;
