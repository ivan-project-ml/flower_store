-- Verify struct:employee on pg

BEGIN;

DO $$
DECLARE
  v_pos integer;
BEGIN
  IF to_regclass('core.employees') IS NULL THEN
    RAISE EXCEPTION 'verify: таблица core.employees не найдена';
  END IF;

  INSERT INTO core.emp_positions (emp_position_name) VALUES ('Тестдолжность')
  RETURNING emp_position_id INTO v_pos;

  INSERT INTO core.employees
    (emp_position_id, last_name, first_name, employee_phone, employee_email, birth_date, hire_date, salary)
  VALUES (v_pos, 'Иванов', 'Иван', '+79990000001', 'a@b.ru', '1990-01-01', '2020-01-01', 50000);

  -- дубль телефона
  BEGIN
    INSERT INTO core.employees
      (emp_position_id, last_name, first_name, employee_phone, birth_date, hire_date, salary)
    VALUES (v_pos, 'Петров', 'Пётр', '+79990000001', '1990-01-01', '2020-01-01', 50000);
    RAISE EXCEPTION 'verify: дубль телефона принят';
  EXCEPTION WHEN unique_violation THEN NULL;
  END;

  -- дубль email в другом регистре
  BEGIN
    INSERT INTO core.employees
      (emp_position_id, last_name, first_name, employee_phone, employee_email, birth_date, hire_date, salary)
    VALUES (v_pos, 'Петров', 'Пётр', '+79990000002', 'A@B.RU', '1990-01-01', '2020-01-01', 50000);
    RAISE EXCEPTION 'verify: дубль email принят';
  EXCEPTION WHEN unique_violation THEN NULL;
  END;

  -- два сотрудника без email допустимы (частичный индекс)
  INSERT INTO core.employees
    (emp_position_id, last_name, first_name, employee_phone, birth_date, hire_date, salary)
  VALUES (v_pos, 'Сидоров', 'Сидор', '+79990000003', '1990-01-01', '2020-01-01', 50000),
         (v_pos, 'Орлов',   'Олег',  '+79990000004', '1990-01-01', '2020-01-01', 50000);

  -- неверный email
  BEGIN
    INSERT INTO core.employees
      (emp_position_id, last_name, first_name, employee_phone, employee_email, birth_date, hire_date, salary)
    VALUES (v_pos, 'Яковлев', 'Яков', '+79990000005', 'без-собаки', '1990-01-01', '2020-01-01', 50000);
    RAISE EXCEPTION 'verify: неверный email принят';
  EXCEPTION WHEN check_violation THEN NULL;
  END;

  -- увольнение раньше приёма
  BEGIN
    INSERT INTO core.employees
      (emp_position_id, last_name, first_name, employee_phone, birth_date, hire_date, fire_date, salary)
    VALUES (v_pos, 'Громов', 'Глеб', '+79990000006', '1990-01-01', '2020-01-01', '2019-12-31', 50000);
    RAISE EXCEPTION 'verify: увольнение раньше приёма принято';
  EXCEPTION WHEN check_violation THEN NULL;
  END;

  -- граница 16 лет: за день до шестнадцатилетия нельзя, в день можно
  BEGIN
    INSERT INTO core.employees
      (emp_position_id, last_name, first_name, employee_phone, birth_date, hire_date, salary)
    VALUES (v_pos, 'Юнов', 'Юрий', '+79990000007', '2010-06-15', '2026-06-14', 50000);
    RAISE EXCEPTION 'verify: приём в 15 лет принят';
  EXCEPTION WHEN check_violation THEN NULL;
  END;
  INSERT INTO core.employees
    (emp_position_id, last_name, first_name, employee_phone, birth_date, hire_date, salary)
  VALUES (v_pos, 'Юнов', 'Юрий', '+79990000008', '2010-06-15', '2026-06-15', 50000);

  -- зарплата: ноль и отрицательная
  BEGIN
    INSERT INTO core.employees
      (emp_position_id, last_name, first_name, employee_phone, birth_date, hire_date, salary)
    VALUES (v_pos, 'Нулёв', 'Ноль', '+79990000009', '1990-01-01', '2020-01-01', 0);
    RAISE EXCEPTION 'verify: нулевая зарплата принята';
  EXCEPTION WHEN check_violation THEN NULL;
  END;
  BEGIN
    INSERT INTO core.employees
      (emp_position_id, last_name, first_name, employee_phone, birth_date, hire_date, salary)
    VALUES (v_pos, 'Минусов', 'Минус', '+79990000010', '1990-01-01', '2020-01-01', -1);
    RAISE EXCEPTION 'verify: отрицательная зарплата принята';
  EXCEPTION WHEN check_violation THEN NULL;
  END;

  -- пустая фамилия
  BEGIN
    INSERT INTO core.employees
      (emp_position_id, last_name, first_name, employee_phone, birth_date, hire_date, salary)
    VALUES (v_pos, '   ', 'Имя', '+79990000011', '1990-01-01', '2020-01-01', 50000);
    RAISE EXCEPTION 'verify: пустая фамилия принята';
  EXCEPTION WHEN check_violation THEN NULL;
  END;

  -- отчество: пробелы нельзя, NULL можно (Сидоров и Орлов выше уже с NULL)
  BEGIN
    INSERT INTO core.employees
      (emp_position_id, last_name, first_name, middle_name, employee_phone, birth_date, hire_date, salary)
    VALUES (v_pos, 'Фёдоров', 'Фёдор', '   ', '+79990000012', '1990-01-01', '2020-01-01', 50000);
    RAISE EXCEPTION 'verify: пустое отчество принято';
  EXCEPTION WHEN check_violation THEN NULL;
  END;
END;
$$;

ROLLBACK;
