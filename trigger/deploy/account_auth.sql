-- Deploy trigger:account_auth to pg

BEGIN;

-- проверка логина и пароля, установка параметра сессии
CREATE FUNCTION account.fn_login(p_login text, p_password text)
RETURNS TABLE (out_account_id integer, out_role_name text, out_employee_id integer)
LANGUAGE plpgsql VOLATILE SECURITY DEFINER
SET search_path = pg_catalog, public
AS $$
DECLARE
    v_acc record;
    v_ok  boolean := false;
BEGIN
    SELECT ua.account_id, ua.employee_id, ua.password_hash, ua.is_active, r.role_name
      INTO v_acc
    FROM account.user_accounts AS ua
    JOIN account.roles AS r ON r.role_id = ua.role_id
    WHERE ua.login = lower(p_login);

    IF FOUND THEN
        v_ok := COALESCE(
                    v_acc.is_active
                    AND v_acc.password_hash = crypt(p_password, v_acc.password_hash)
                    AND (v_acc.employee_id IS NULL OR NOT EXISTS (
                            SELECT 1 FROM core.employees AS e
                            WHERE e.employee_id = v_acc.employee_id
                              AND e.fire_date < current_date)),
                    false);
    END IF;

    IF NOT v_ok THEN
        PERFORM set_config('app.employee_id', '', false);
        RAISE EXCEPTION 'Неверный логин или пароль' USING ERRCODE = 'invalid_password';
    END IF;

    PERFORM set_config('app.employee_id', COALESCE(v_acc.employee_id::text, ''), false);
    RETURN QUERY SELECT v_acc.account_id, v_acc.role_name, v_acc.employee_id;
END
$$;

-- создание аккаунта (пароль хранится только в виде bcrypt-хеша)
CREATE PROCEDURE account.sp_create_account(
    p_login       text,
    p_password    text,
    p_role_name   text,
    p_employee_id integer DEFAULT NULL
)
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = pg_catalog, public
AS $$
DECLARE
    v_role integer;
BEGIN
    IF p_password IS NULL OR length(p_password) < 8 THEN
        RAISE EXCEPTION 'Пароль должен быть не короче 8 символов'
            USING ERRCODE = 'invalid_parameter_value';
    END IF;

    SELECT r.role_id INTO v_role FROM account.roles AS r WHERE r.role_name = p_role_name;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Роль % не найдена', p_role_name USING ERRCODE = 'no_data_found';
    END IF;

    INSERT INTO account.user_accounts (employee_id, role_id, login, password_hash, is_active, created_at)
    VALUES (p_employee_id, v_role, lower(p_login), crypt(p_password, gen_salt('bf', 10)), true, now());
END
$$;

CREATE PROCEDURE account.sp_set_password(p_account_id integer, p_new_password text)
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = pg_catalog, public
AS $$
BEGIN
    IF p_new_password IS NULL OR length(p_new_password) < 8 THEN
        RAISE EXCEPTION 'Пароль должен быть не короче 8 символов'
            USING ERRCODE = 'invalid_parameter_value';
    END IF;

    UPDATE account.user_accounts
       SET password_hash = crypt(p_new_password, gen_salt('bf', 10))
     WHERE account_id = p_account_id;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Аккаунт % не найден', p_account_id USING ERRCODE = 'no_data_found';
    END IF;
END
$$;

REVOKE ALL ON FUNCTION account.fn_login(text, text) FROM PUBLIC;
REVOKE ALL ON PROCEDURE account.sp_create_account(text, text, text, integer) FROM PUBLIC;
REVOKE ALL ON PROCEDURE account.sp_set_password(integer, text) FROM PUBLIC;

COMMIT;
