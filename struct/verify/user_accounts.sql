
BEGIN;

SELECT account_id, employee_id, role_id, login, password_hash, is_active, created_at
FROM account.user_accounts
WHERE false;

DO $$
DECLARE
    v_role_a  int;
    v_role_b  int;
    v_city    int;
    v_pos     int;
    v_emp     int;
    v_emp2    int;
    v_acc     int;
    v_hash    text := crypt('secret', gen_salt('bf'));
BEGIN
    INSERT INTO account.roles (role_name) VALUES ('verify_role_a')
        RETURNING role_id INTO v_role_a;
    INSERT INTO account.roles (role_name) VALUES ('verify_role_b')
        RETURNING role_id INTO v_role_b;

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

    INSERT INTO account.user_accounts (role_id, login, password_hash)
    VALUES (v_role_a, 'verify_one', v_hash)
    RETURNING account_id INTO v_acc;

    IF NOT (SELECT is_active FROM account.user_accounts WHERE account_id = v_acc) THEN
        RAISE EXCEPTION 'is_active default must be true';
    END IF;

    INSERT INTO account.user_accounts (employee_id, role_id, login, password_hash)
    VALUES (v_emp, v_role_b, 'verify_two', v_hash);

    BEGIN
        INSERT INTO account.user_accounts (role_id, login, password_hash)
        VALUES (v_role_a, 'verify_one', v_hash);
        RAISE EXCEPTION 'expected unique_violation: login';
    EXCEPTION WHEN unique_violation THEN NULL;
    END;

    BEGIN
        INSERT INTO account.user_accounts (employee_id, role_id, login, password_hash)
        VALUES (v_emp, v_role_a, 'verify_three', v_hash);
        RAISE EXCEPTION 'expected unique_violation: employee';
    EXCEPTION WHEN unique_violation THEN NULL;
    END;

    BEGIN
        INSERT INTO account.user_accounts (role_id, login, password_hash)
        VALUES (v_role_a, 'Verify_Up', v_hash);
        RAISE EXCEPTION 'expected check_violation: login format';
    EXCEPTION WHEN check_violation THEN NULL;
    END;

    BEGIN
        INSERT INTO account.user_accounts (role_id, login, password_hash)
        VALUES (v_role_a, 'verify_plain', 'secret');
        RAISE EXCEPTION 'expected check_violation: plain password';
    EXCEPTION WHEN check_violation THEN NULL;
    END;

    BEGIN
        INSERT INTO account.user_accounts (role_id, login, password_hash)
        VALUES (-1, 'verify_norole', v_hash);
        RAISE EXCEPTION 'expected foreign_key_violation: role';
    EXCEPTION WHEN foreign_key_violation THEN NULL;
    END;

    BEGIN
        INSERT INTO account.user_accounts (employee_id, role_id, login, password_hash)
        VALUES (-1, v_role_a, 'verify_noemp', v_hash);
        RAISE EXCEPTION 'expected foreign_key_violation: employee';
    EXCEPTION WHEN foreign_key_violation THEN NULL;
    END;

    BEGIN
        DELETE FROM account.roles WHERE role_id = v_role_a;
        RAISE EXCEPTION 'expected foreign_key_violation: restrict on role';
    EXCEPTION WHEN restrict_violation THEN NULL;
    END;
END
$$;

ROLLBACK;
