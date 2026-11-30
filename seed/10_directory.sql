\set ON_ERROR_STOP on

BEGIN;

INSERT INTO core.cities (city_name) VALUES
    ('Москва'),
    ('Санкт-Петербург'),
    ('Казань');

INSERT INTO core.categories (category_name, category_description) VALUES
    ('Монобукеты',          'Букеты из цветов одного вида'),
    ('Авторские композиции','Композиции флориста из смешанных цветов и зелени'),
    ('Свадебные',           'Букеты невесты, бутоньерки и оформление торжества'),
    ('Комнатные растения',  'Горшечные растения с кашпо или без'),
    ('Корзины и коробки',   'Композиции в корзинах, шляпных коробках и ящиках'),
    ('Подарочные наборы',   NULL);

INSERT INTO core.emp_positions (emp_position_name) VALUES
    ('Управляющий магазином'),
    ('Менеджер'),
    ('Старший флорист'),
    ('Флорист'),
    ('Продавец-консультант'),
    ('Аналитик'),
    ('Системный администратор');

INSERT INTO core.suppliers (supplier_name, supplier_phone, supplier_email) VALUES
    ('Северный розарий',    '+79000000101', 'sales@rozariumexample.com'),
    ('Тюльпановая долина',  '+79000000102', 'order@tulipvalleyexample.com'),
    ('Зелёный аранжемент',  '+79000000103', 'info@greenarrangeexample.org'),
    ('УпакДекор',           '+79000000104', 'zakaz@upakdecorexample.com'),
    ('Оранжерея №7',        '+79000000105', NULL);

INSERT INTO account.roles (role_name, role_description) VALUES
    ('administ',    'Полный доступ: магазины, сотрудники, ассортимент, заказы, учётные записи'),
    ('analyst',     'Чтение всех таблиц для отчётов и статистики'),
    ('manager',     'Заказы и запасы своего магазина'),
    ('florist',     'Заказы к сборке, запасы, заявки на закупку'),
    ('salesperson', 'Ассортимент магазина и оформление заказов');

DO $$
DECLARE
    r text;
BEGIN
    FOR r IN SELECT role_name FROM account.roles LOOP
        IF NOT EXISTS (
            SELECT 1 FROM pg_roles WHERE rolname = r AND NOT rolcanlogin
        ) THEN
            RAISE EXCEPTION 'Для роли "%" нет группы БД без входа (проверь start/00_start.sql)', r;
        END IF;
    END LOOP;
END
$$;

COMMIT;

SELECT 'cities' AS tbl, count(*) FROM core.cities
UNION ALL SELECT 'categories',   count(*) FROM core.categories
UNION ALL SELECT 'emp_positions',count(*) FROM core.emp_positions
UNION ALL SELECT 'suppliers',    count(*) FROM core.suppliers
UNION ALL SELECT 'roles',        count(*) FROM account.roles;
