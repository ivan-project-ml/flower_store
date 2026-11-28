-- Verify struct:domain on pg

BEGIN;

DO $$
BEGIN
    PERFORM '+79991234567'::core.phone;
    BEGIN
        PERFORM '678567'::core.phone;
        RAISE EXCEPTION 'Ожидалась ошибка валидации домена phone, но значение прошло';
    EXCEPTION
        WHEN check_violation THEN
    END;
END;
$$;

DO $$
BEGIN
    PERFORM 'example@true.com'::core.email;
    BEGIN
        PERFORM 'treu672@..'::core.email;
        RAISE EXCEPTION 'Ожидалась ошибка валидации домена phone, но значение прошло';
    EXCEPTION
        WHEN check_violation THEN
    END;
END;
$$;
ROLLBACK;
