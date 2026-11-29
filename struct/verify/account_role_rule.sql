
BEGIN;

SELECT 1/count(*) FROM pg_trigger
WHERE tgname = 'trg_user_accounts_role_employee'
  AND tgrelid = 'account.user_accounts'::regclass;

DO $$
DECLARE
    v_mgr   int;
    v_an    int;
    v_pos   int;
    v_emp   int;
    v_acc   int;
    v_hash  text := crypt('secret', gen_salt('bf'));
BEGIN
    INSERT INTO account.roles (role_name) VALUES ('manager') RETURNING role_id INTO v_mgr;
    INSERT INTO account.roles (role_name) VALUES ('analyst') RETURNING role_id INTO v_an;

    INSERT INTO core.emp_positions (emp_position_name) VALUES ('verify_pos')
        RETURNING emp_position_id INTO v_pos;
    INSERT INTO core.employees (last_name, first_name, emp_position_id,
                                employee_phone, birth_date, hire_date, salary)
    VALUES ('Verify', 'One', v_pos, '+79990000002',
            DATE '1990-01-01', DATE '2020-01-01', 50000)
    RETURNING employee_id INTO v_emp;

    INSERT INTO account.user_accounts (role_id, login, password_hash)
    VALUES (v_an, 'verify_an', v_hash)
    RETURNING account_id INTO v_acc;

    INSERT INTO account.user_accounts (employee_id, role_id, login, password_hash)
    VALUES (v_emp, v_mgr, 'verify_mgr', v_hash);

    BEGIN
        INSERT INTO account.user_accounts (role_id, login, password_hash)
        VALUES (v_mgr, 'verify_mgr2', v_hash);
        RAISE EXCEPTION 'expected check_violation: manager without employee';
    EXCEPTION WHEN check_violation THEN NULL;
    END;

    BEGIN
        UPDATE account.user_accounts SET role_id = v_mgr WHERE account_id = v_acc;
        RAISE EXCEPTION 'expected check_violation: role change without employee';
    EXCEPTION WHEN check_violation THEN NULL;
    END;

    BEGIN
        UPDATE account.user_accounts SET employee_id = NULL WHERE login = 'verify_mgr';
        RAISE EXCEPTION 'expected check_violation: detach employee';
    EXCEPTION WHEN check_violation THEN NULL;
    END;
END
$$;

ROLLBACK;
