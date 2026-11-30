\set ON_ERROR_STOP on
\echo '== 50_accounts: клиенты и учётные записи =='

-- Пароль тестовых учётных записей берётся из переменной psql seed_password
-- (её передаёт scripts/seed.sh из SEED_PASSWORD в .env). В файлах пароля и готовых хешей нет.

BEGIN;

-- Клиенты (ФИО вымышленные, телефоны нерабочие, почта на зарезервированных доменах)
INSERT INTO core.customers (customer_name, customer_phone, customer_email) VALUES
    ('Анна Ветрова',      '+79000003001', 'vetrova@mailexample.com'),
    ('Борис Лукин',       '+79000003002', NULL),
    ('Вероника Шилова',   '+79000003003', 'shilova@mailexample.org'),
    ('Георгий Мельников', '+79000003004', NULL),
    ('Дарья Ковалёва',    '+79000003005', 'kovaleva.d@mailexample.com'),
    ('Евгений Сорокин',   '+79000003006', NULL),
    ('Жанна Абрамова',    '+79000003007', 'abramova@mailexample.net'),
    ('Зарина Исмаилова',  '+79000003008', 'ismailova@mailexample.com'),
    ('Игорь Власов',      '+79000003009', NULL),
    ('Лариса Платонова',  '+79000003010', 'platonova@mailexample.org');

-- Учётные записи. Роли магазинов (manager, florist, salesperson) требуют сотрудника
-- (триггер), администратор и аналитик могут быть без него.
-- Уволенный сотрудник получает отключённую запись.
INSERT INTO account.user_accounts (employee_id, role_id, login, password_hash, is_active)
SELECT e.employee_id,
       r.role_id,
       v.login,
       crypt(:'seed_password', gen_salt('bf', 10)),
       v.is_active
FROM (VALUES
    ('admin_tikhonov',  'administ',    'Тихонов',   true),
    ('sysadmin',        'administ',    NULL,        true),
    ('analyst_borisov', 'analyst',     'Борисов',   true),
    ('mgr_sokolova',    'manager',     'Соколова',  true),
    ('mgr_krylov',      'manager',     'Крылов',    true),
    ('mgr_vorontsova',  'manager',     'Воронцова', true),
    ('mgr_khasanova',   'manager',     'Хасанова',  true),
    ('flr_belova',      'florist',     'Белова',    true),
    ('flr_orlov',       'florist',     'Орлов',     true),
    ('flr_zaitseva',    'florist',     'Зайцева',   true),
    ('flr_makarov',     'florist',     'Макаров',   true),
    ('flr_naumova',     'florist',     'Наумова',   true),
    ('flr_gayfullin',   'florist',     'Гайфуллин', true),
    ('flr_frolov',      'florist',     'Фролов',    false),
    ('slr_gromov',      'salesperson', 'Громов',    true),
    ('slr_lebedeva',    'salesperson', 'Лебедева',  true),
    ('slr_egorov',      'salesperson', 'Егоров',    true),
    ('slr_yakovleva',   'salesperson', 'Яковлева',  true)
) AS v(login, role_name, last_name, is_active)
JOIN account.roles r        ON r.role_name = v.role_name
LEFT JOIN core.employees e  ON e.last_name = v.last_name;

DO $$
BEGIN
    IF (SELECT count(*) FROM core.customers) <> 10 THEN
        RAISE EXCEPTION 'Ожидалось 10 клиентов';
    END IF;
    IF (SELECT count(*) FROM account.user_accounts) <> 18 THEN
        RAISE EXCEPTION 'Ожидалось 18 учётных записей, вставлено %',
            (SELECT count(*) FROM account.user_accounts);
    END IF;
END
$$;

COMMIT;

SELECT r.role_name, count(*) AS accounts
FROM account.user_accounts a
JOIN account.roles r ON r.role_id = a.role_id
GROUP BY r.role_name
ORDER BY r.role_name;
