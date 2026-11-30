\set ON_ERROR_STOP on

BEGIN;

INSERT INTO core.stores (city_id, store_name, address, postal_code, store_phone, store_format)
SELECT c.city_id, v.store_name, v.address, v.postal_code, v.phone, v.fmt::core.type_store
FROM (VALUES
    ('Москва',          'Флора на Арбате',        'ул. Арбат, д. 187',             '119019', '+79000001001', 'salon'),
    ('Москва',          'Бутон на Чистых прудах', 'Чистопрудный бульвар, д. 143',  '101000', '+79000001002', 'pavilion'),
    ('Москва',          'Студия «Лепесток»',      'ул. Большая Никитская, д. 215', '125009', '+79000001003', 'studio'),
    ('Санкт-Петербург', 'Невский букет',          'Невский проспект, д. 312',      '191025', '+79000001004', 'salon'),
    ('Санкт-Петербург', 'Пикколо Фиори',          'Лиговский проспект, д. 188',    '191036', '+79000001005', 'pavilion'),
    ('Казань',          'Казанская роза',         'ул. Баумана, д. 94',            '420111', '+79000001006', 'salon')
) AS v(city_name, store_name, address, postal_code, phone, fmt)
JOIN core.cities c ON c.city_name = v.city_name;

DO $$
BEGIN
    IF (SELECT count(*) FROM core.stores) <> 6 THEN
        RAISE EXCEPTION 'Ожидалось 6 магазинов, вставлено %', (SELECT count(*) FROM core.stores);
    END IF;
END
$$;

INSERT INTO core.employees (
    emp_position_id, last_name, first_name, middle_name,
    employee_phone, employee_email, birth_date, hire_date, fire_date,
    salary, employee_info
)
SELECT p.emp_position_id, v.last_name, v.first_name, v.middle_name,
       v.phone, v.email, v.birth::date, v.hire::date, v.fire::date,
       v.salary::numeric, v.info
FROM (VALUES
    ('Управляющий магазином',   'Соколова',  'Марина',  'Игоревна',     '+79000002001', 'sokolova@floranetexample.com',  '1986-04-12', '2018-03-01', NULL,         '95000',  'Ведёт две точки: на Арбате и на Чистых прудах'),
    ('Менеджер',                'Крылов',    'Денис',   'Олегович',     '+79000002002', 'krylov@floranetexample.com',    '1991-09-03', '2020-06-15', NULL,         '78000',  NULL),
    ('Старший флорист',         'Белова',    'Алиса',   'Сергеевна',    '+79000002003', 'belova@floranetexample.com',    '1993-01-20', '2019-09-02', NULL,         '82000',  'Специализация: свадебная флористика'),
    ('Флорист',                 'Орлов',     'Никита',  'Андреевич',    '+79000002004', 'orlov@floranetexample.com',     '1998-07-14', '2022-02-10', NULL,         '62000',  'Работает на Арбате и в студии «Лепесток»'),
    ('Флорист',                 'Зайцева',   'Полина',  'Викторовна',   '+79000002005', NULL,                              '2000-11-30', '2023-04-03', NULL,         '58000',  NULL),
    ('Продавец-консультант',    'Громов',    'Артём',   'Ильич',        '+79000002006', NULL,                              '1999-05-25', '2023-08-21', NULL,         '48000',  NULL),
    ('Продавец-консультант',    'Лебедева',  'Ксения',  'Романовна',    '+79000002007', 'lebedeva@floranetexample.com',  '1997-12-02', '2021-05-17', NULL,         '52000',  'Замещает в двух московских точках'),
    ('Флорист',                 'Фролов',    'Матвей',  'Юрьевич',      '+79000002008', NULL,                              '1995-03-08', '2020-01-13', '2025-09-30', '60000',  'Работал в студии «Лепесток», уволен'),
    ('Менеджер',                'Воронцова', 'Елена',   'Дмитриевна',   '+79000002009', 'vorontsova@floranetexample.com','1989-08-17', '2019-11-11', NULL,         '88000',  'Ведёт две точки в Санкт-Петербурге'),
    ('Флорист',                 'Макаров',   'Илья',    'Тимурович',    '+79000002010', NULL,                              '1996-02-28', '2021-10-04', NULL,         '63000',  NULL),
    ('Старший флорист',         'Наумова',   'Дарья',   'Алексеевна',   '+79000002011', 'naumova@floranetexample.com',   '1992-06-09', '2020-03-23', NULL,         '80000',  NULL),
    ('Продавец-консультант',    'Егоров',    'Кирилл',  'Львович',      '+79000002012', NULL,                              '2001-10-19', '2024-01-15', NULL,         '47000',  NULL),
    ('Менеджер',                'Хасанова',  'Алия',    'Рустамовна',   '+79000002013', 'khasanova@floranetexample.com', '1990-10-05', '2021-02-01', NULL,         '72000',  NULL),
    ('Флорист',                 'Гайфуллин', 'Тимур',   'Ленарович',    '+79000002014', NULL,                              '1999-03-27', '2022-09-12', NULL,         '56000',  NULL),
    ('Продавец-консультант',    'Яковлева',  'Вера',    'Николаевна',   '+79000002015', NULL,                              '2002-01-16', '2024-05-06', NULL,         '45000',  NULL),
    ('Аналитик',                'Борисов',   'Лев',     'Аркадьевич',   '+79000002016', 'borisov@floranetexample.com',   '1990-07-07', '2022-01-10', NULL,         '90000',  'Работает с отчётами по всей сети'),
    ('Системный администратор', 'Тихонов',   'Роман',   'Эдуардович',   '+79000002017', 'tikhonov@floranetexample.com',  '1987-11-22', '2018-08-20', NULL,         '100000', NULL)
) AS v(position_name, last_name, first_name, middle_name, phone, email, birth, hire, fire, salary, info)
JOIN core.emp_positions p ON p.emp_position_name = v.position_name;

DO $$
BEGIN
    IF (SELECT count(*) FROM core.employees) <> 17 THEN
        RAISE EXCEPTION 'Ожидалось 17 сотрудников, вставлено %', (SELECT count(*) FROM core.employees);
    END IF;
END
$$;

INSERT INTO core.employee_stores (employee_id, store_id)
SELECT e.employee_id, s.store_id
FROM (VALUES
    ('Соколова',  'Флора на Арбате'),
    ('Соколова',  'Бутон на Чистых прудах'),
    ('Крылов',    'Студия «Лепесток»'),
    ('Белова',    'Флора на Арбате'),
    ('Орлов',     'Флора на Арбате'),
    ('Орлов',     'Студия «Лепесток»'),
    ('Зайцева',   'Бутон на Чистых прудах'),
    ('Громов',    'Флора на Арбате'),
    ('Лебедева',  'Бутон на Чистых прудах'),
    ('Лебедева',  'Студия «Лепесток»'),
    ('Фролов',    'Студия «Лепесток»'),
    ('Воронцова', 'Невский букет'),
    ('Воронцова', 'Пикколо Фиори'),
    ('Макаров',   'Невский букет'),
    ('Наумова',   'Пикколо Фиори'),
    ('Егоров',    'Невский букет'),
    ('Егоров',    'Пикколо Фиори'),
    ('Хасанова',  'Казанская роза'),
    ('Гайфуллин', 'Казанская роза'),
    ('Яковлева',  'Казанская роза')
) AS v(last_name, store_name)
JOIN core.employees e ON e.last_name  = v.last_name
JOIN core.stores    s ON s.store_name = v.store_name;

DO $$
BEGIN
    IF (SELECT count(*) FROM core.employee_stores) <> 20 THEN
        RAISE EXCEPTION 'Ожидалось 20 связей сотрудник-магазин, вставлено %',
            (SELECT count(*) FROM core.employee_stores);
    END IF;
END
$$;

COMMIT;

SELECT s.store_name, count(es.employee_id) AS staff
FROM core.stores s
LEFT JOIN core.employee_stores es ON es.store_id = s.store_id
GROUP BY s.store_name
ORDER BY s.store_name;
