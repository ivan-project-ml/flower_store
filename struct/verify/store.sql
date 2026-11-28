-- Verify struct:store on pg

BEGIN;

DO $$

DECLARE
  v_city1 integer;
  v_city2 integer;
  v_fmt   core.type_store := (enum_range(NULL::core.type_store))[1];
BEGIN
  IF to_regclass('core.stores') IS NULL THEN
    RAISE EXCEPTION 'verify: таблица core.stores не найдена';
  END IF;

  INSERT INTO core.cities (city_name) VALUES ('Тестгород1') RETURNING city_id INTO v_city1;
  INSERT INTO core.cities (city_name) VALUES ('Тестгород2') RETURNING city_id INTO v_city2;

  INSERT INTO core.stores (city_id, store_name, address, postal_code, store_phone, store_format)
  VALUES (v_city1, 'Роза', 'ул. Ленина, 1', '123456', '+79991234567', v_fmt);

  BEGIN
    INSERT INTO core.stores (city_id, store_name, address, postal_code, store_phone, store_format)
    VALUES (v_city1, 'РОЗА', 'ул. Мира, 2', '123456', '+79991234567', v_fmt);
    RAISE EXCEPTION 'verify: дубль названия магазина принят';
  EXCEPTION WHEN unique_violation THEN NULL;
  END;

  BEGIN
    INSERT INTO core.stores (city_id, store_name, address, postal_code, store_phone, store_format)
    VALUES (v_city1, 'Тюльпан', 'УЛ. ЛЕНИНА, 1', '123456', '+79991234567', v_fmt);
    RAISE EXCEPTION 'verify: дубль адреса в городе принят';
  EXCEPTION WHEN unique_violation THEN NULL;
  END;

  INSERT INTO core.stores (city_id, store_name, address, postal_code, store_phone, store_format)
  VALUES (v_city2, 'Лилия', 'ул. Ленина, 1', '654321', '+79991234567', v_fmt);

END;
$$;

ROLLBACK;
