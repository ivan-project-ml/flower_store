-- Verify struct:requests_decision_fix on pg

BEGIN;

DO $$
DECLARE
    v_city  int;
    v_store int;
    v_pos   int;
    v_emp   int;
    rec     record;
BEGIN
    INSERT INTO core.cities (city_name) VALUES ('verify_city_rq') RETURNING city_id INTO v_city;

    INSERT INTO core.stores (city_id, store_name, address, postal_code, store_phone, store_format)
    VALUES (v_city, 'verify_store_rq', 'verify addr', '123456', '+79000009001',
            (enum_range(NULL::core.type_store))[1])
    RETURNING store_id INTO v_store;

    INSERT INTO core.emp_positions (emp_position_name) VALUES ('verify_pos_rq')
    RETURNING emp_position_id INTO v_pos;

    INSERT INTO core.employees (emp_position_id, last_name, first_name, employee_phone,
                                birth_date, hire_date, salary)
    VALUES (v_pos, 'Verify', 'Rq', '+79000009002', DATE '1990-01-01', DATE '2020-01-01', 1000)
    RETURNING employee_id INTO v_emp;

    FOR rec IN
        SELECT * FROM (VALUES
            ('created',   false, false, true),
            ('approved',  true,  true,  true),
            ('rejected',  true,  true,  true),
            ('cancelled', false, false, true),
            ('approved',  false, false, false),
            ('rejected',  false, true,  false),
            ('rejected',  true,  false, false),
            ('cancelled', true,  true,  false),
            ('created',   true,  true,  false)
        ) AS t(st, has_by, has_at, ok)
    LOOP
        BEGIN
            INSERT INTO core.requests (store_id, request_by, decided_by, request_status, decided_at)
            VALUES (v_store, v_emp,
                    CASE WHEN rec.has_by THEN v_emp END,
                    rec.st::core.request_status,
                    CASE WHEN rec.has_at THEN now() END);

            IF NOT rec.ok THEN
                RAISE EXCEPTION 'verify: ожидался отказ (status=%, by=%, at=%)',
                    rec.st, rec.has_by, rec.has_at;
            END IF;
        EXCEPTION WHEN check_violation THEN
            IF rec.ok THEN
                RAISE EXCEPTION 'verify: неожиданный отказ (status=%, by=%, at=%)',
                    rec.st, rec.has_by, rec.has_at;
            END IF;
        END;
    END LOOP;
END
$$;

ROLLBACK;
