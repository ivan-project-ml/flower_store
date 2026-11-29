-- Verify struct:customers on pg

BEGIN;

SELECT customer_id, customer_name, customer_phone, customer_email
FROM core.customers WHERE false;

DO $$
BEGIN
    INSERT INTO core.customers (customer_name, customer_phone, customer_email)
    VALUES ('verify_a', '+79990000001', 'Verify@Example.ru');
    INSERT INTO core.customers (customer_name, customer_phone)
    VALUES ('verify_b', '+79990000002');

    BEGIN
        INSERT INTO core.customers (customer_name, customer_phone) VALUES ('   ', '+79990000003');
        RAISE EXCEPTION 'ожидали check_violation: пустое имя';
    EXCEPTION WHEN check_violation THEN NULL;
    END;

    BEGIN
        INSERT INTO core.customers (customer_name, customer_phone) VALUES ('verify_c', '89990000003');
        RAISE EXCEPTION 'ожидали check_violation: формат телефона';
    EXCEPTION WHEN check_violation THEN NULL;
    END;

    BEGIN
        INSERT INTO core.customers (customer_name, customer_phone) VALUES ('verify_c', '+79990000001');
        RAISE EXCEPTION 'ожидали unique_violation: телефон';
    EXCEPTION WHEN unique_violation THEN NULL;
    END;

    BEGIN
        INSERT INTO core.customers (customer_name, customer_phone, customer_email)
        VALUES ('verify_c', '+79990000004', 'verify@example.RU');
        RAISE EXCEPTION 'ожидали unique_violation: почта без учёта регистра';
    EXCEPTION WHEN unique_violation THEN NULL;
    END;
END $$;

ROLLBACK;
