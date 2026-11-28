-- Verify struct:directory on pg

BEGIN;

DO $$
DECLARE
  t text;
BEGIN
  -- 1. Таблицы существуют
  FOREACH t IN ARRAY ARRAY[
    'core.cities', 'core.categories', 'core.emp_positions',
    'core.suppliers', 'account.roles'
  ] LOOP
    IF to_regclass(t) IS NULL THEN
      RAISE EXCEPTION 'verify: таблица % не найдена', t;
    END IF;
  END LOOP;

  -- 2. Уникальность без учёта регистра (индексы по lower())
  INSERT INTO core.cities (city_name) VALUES ('Москва');
  BEGIN
    INSERT INTO core.cities (city_name) VALUES ('МОСКВА');
    RAISE EXCEPTION 'verify: дубль города принят';
  EXCEPTION WHEN unique_violation THEN NULL;
  END;

  INSERT INTO core.categories (category_name) VALUES ('Свадебные');
  BEGIN
    INSERT INTO core.categories (category_name) VALUES ('свадебные');
    RAISE EXCEPTION 'verify: дубль категории принят';
  EXCEPTION WHEN unique_violation THEN NULL;
  END;

  INSERT INTO core.emp_positions (emp_position_name) VALUES ('Флорист');
  BEGIN
    INSERT INTO core.emp_positions (emp_position_name) VALUES ('ФЛОРИСТ');
    RAISE EXCEPTION 'verify: дубль должности принят';
  EXCEPTION WHEN unique_violation THEN NULL;
  END;

  INSERT INTO core.suppliers (supplier_name, supplier_phone)
  VALUES ('Флора', '+79991234567');
  BEGIN
    INSERT INTO core.suppliers (supplier_name, supplier_phone)
    VALUES ('ФЛОРА', '+79991234568');
    RAISE EXCEPTION 'verify: дубль поставщика принят';
  EXCEPTION WHEN unique_violation THEN NULL;
  END;

  -- 3. CHECK: пустое название (по одному примеру на таблицу)
  BEGIN
    INSERT INTO core.cities (city_name) VALUES ('   ');
    RAISE EXCEPTION 'verify: пустой город принят';
  EXCEPTION WHEN check_violation THEN NULL;
  END;

  BEGIN
    INSERT INTO core.categories (category_name) VALUES ('   ');
    RAISE EXCEPTION 'verify: пустая категория принята';
  EXCEPTION WHEN check_violation THEN NULL;
  END;

  BEGIN
    INSERT INTO core.emp_positions (emp_position_name) VALUES ('   ');
    RAISE EXCEPTION 'verify: пустая должность принята';
  EXCEPTION WHEN check_violation THEN NULL;
  END;

  BEGIN
    INSERT INTO core.suppliers (supplier_name, supplier_phone)
    VALUES ('   ', '+79991234560');
    RAISE EXCEPTION 'verify: пустой поставщик принят';
  EXCEPTION WHEN check_violation THEN NULL;
  END;

  -- 4. Домены и обязательность у поставщика
  BEGIN
    INSERT INTO core.suppliers (supplier_name, supplier_phone)
    VALUES ('Роза', '89991234567');
    RAISE EXCEPTION 'verify: неверный телефон принят';
  EXCEPTION WHEN check_violation THEN NULL;
  END;

  BEGIN
    INSERT INTO core.suppliers (supplier_name, supplier_phone)
    VALUES ('Тюльпан', NULL);
    RAISE EXCEPTION 'verify: пустой телефон принят';
  EXCEPTION WHEN not_null_violation THEN NULL;
  END;

  BEGIN
    INSERT INTO core.suppliers (supplier_name, supplier_phone, supplier_email)
    VALUES ('Лилия', '+79991234569', 'без-собаки');
    RAISE EXCEPTION 'verify: неверный email принят';
  EXCEPTION WHEN check_violation THEN NULL;
  END;

  -- пустой email допустим
  INSERT INTO core.suppliers (supplier_name, supplier_phone, supplier_email)
  VALUES ('Без почты', '+79990000001', NULL);

  -- 5. Роли: формат и уникальность
  BEGIN
    INSERT INTO account.roles (role_name) VALUES ('Manager 1');
    RAISE EXCEPTION 'verify: неверное имя роли принято';
  EXCEPTION WHEN check_violation THEN NULL;
  END;

  INSERT INTO account.roles (role_name) VALUES ('manager');
  BEGIN
    INSERT INTO account.roles (role_name) VALUES ('manager');
    RAISE EXCEPTION 'verify: дубль роли принят';
  EXCEPTION WHEN unique_violation THEN NULL;
  END;
END $$;

ROLLBACK;
