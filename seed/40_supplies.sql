\set ON_ERROR_STOP on


BEGIN;

CREATE TEMP TABLE t_store (
    store_name text PRIMARY KEY,
    factor     int  NOT NULL,   -- масштаб поставки
    receiver   text NOT NULL    -- фамилия принимающего (работает в этом магазине)
) ON COMMIT DROP;

INSERT INTO t_store VALUES
    ('Флора на Арбате',        3, 'Соколова'),
    ('Бутон на Чистых прудах', 2, 'Соколова'),
    ('Студия «Лепесток»',      2, 'Крылов'),
    ('Невский букет',          3, 'Воронцова'),
    ('Пикколо Фиори',          2, 'Воронцова'),
    ('Казанская роза',         2, 'Хасанова');

CREATE TEMP TABLE t_mat (
    material_name text PRIMARY KEY,
    supplier_name text    NOT NULL,
    base_qty      int     NOT NULL,   -- количество при factor = 1
    shelf_days    int,                -- NULL = срока годности нет
    price         numeric(10,2) NOT NULL
) ON COMMIT DROP;

INSERT INTO t_mat VALUES
    ('Роза красная',                 'Северный розарий',   30, 14,   95.00),
    ('Роза белая',                   'Северный розарий',   30, 14,   90.00),
    ('Роза кремовая',                'Северный розарий',   30, 14,  100.00),
    ('Пион розовый',                 'Северный розарий',   20, 12,  210.00),
    ('Гортензия белая',              'Северный розарий',   12, 14,  320.00),
    ('Эустома белая',                'Северный розарий',   25, 12,   85.00),
    ('Тюльпан красный',              'Тюльпановая долина', 40, 12,   45.00),
    ('Тюльпан жёлтый',               'Тюльпановая долина', 40, 12,   42.00),
    ('Хризантема кустовая',          'Тюльпановая долина', 30, 14,   70.00),
    ('Подсолнух',                    'Тюльпановая долина', 20, 12,   80.00),
    ('Эвкалипт',                     'Зелёный аранжемент', 20, 14,   60.00),
    ('Рускус',                       'Зелёный аранжемент', 20, 21,   35.00),
    ('Писташ',                       'Зелёный аранжемент', 10, 14,   55.00),
    ('Орхидея фаленопсис (горшок)',  'Оранжерея №7',        6, 30, 1100.00),
    ('Кашпо керамическое',           'Оранжерея №7',        8, NULL, 350.00),
    ('Крафт-бумага (лист)',          'УпакДекор',          30, NULL,  12.00),
    ('Плёнка прозрачная (лист)',     'УпакДекор',          30, NULL,  10.00),
    ('Коробка шляпная',              'УпакДекор',           6, NULL, 450.00),
    ('Корзина плетёная',             'УпакДекор',           6, NULL, 520.00),
    ('Лента атласная',               'УпакДекор',          40, NULL,  18.00),
    ('Лента джутовая',               'УпакДекор',          40, NULL,  14.00),
    ('Флористическая пена (брусок)', 'УпакДекор',          10, NULL,  65.00);

-- Что магазин не закупает (из-за этого часть позиций окажется недоступной)
CREATE TEMP TABLE t_skip (
    store_name    text NOT NULL,
    material_name text NOT NULL
) ON COMMIT DROP;

INSERT INTO t_skip VALUES
    ('Казанская роза',    'Пион розовый'),
    ('Казанская роза',    'Гортензия белая'),
    ('Пикколо Фиори',     'Корзина плетёная'),
    ('Пикколо Фиори',     'Коробка шляпная'),
    ('Пикколо Фиори',     'Флористическая пена (брусок)'),
    ('Студия «Лепесток»', 'Орхидея фаленопсис (горшок)'),
    ('Студия «Лепесток»', 'Кашпо керамическое');

INSERT INTO core.supplies (supplier_id, store_id, received_by, supply_date)
SELECT DISTINCT sp.supplier_id, s.store_id, e.employee_id, current_date - 10
FROM t_store ts
JOIN core.stores    s  ON s.store_name  = ts.store_name
JOIN core.employees e  ON e.last_name   = ts.receiver
CROSS JOIN t_mat m
JOIN core.suppliers sp ON sp.supplier_name = m.supplier_name
WHERE NOT EXISTS (
    SELECT 1 FROM t_skip k
    WHERE k.store_name = ts.store_name AND k.material_name = m.material_name
);

INSERT INTO core.supply_items (supply_id, material_id, delivered_quantity, accepted_quantity, expires_at, unit_price)
SELECT su.supply_id,
       ma.material_id,
       m.base_qty * ts.factor,
       m.base_qty * ts.factor,
       CASE WHEN m.shelf_days IS NULL THEN NULL ELSE su.supply_date + m.shelf_days END,
       m.price
FROM t_store ts
JOIN core.stores    s  ON s.store_name  = ts.store_name
CROSS JOIN t_mat m
JOIN core.materials ma ON ma.material_name = m.material_name
JOIN core.suppliers sp ON sp.supplier_name = m.supplier_name
JOIN core.supplies  su ON su.store_id = s.store_id
                      AND su.supplier_id = sp.supplier_id
                      AND su.supply_date = current_date - 10
WHERE NOT EXISTS (
    SELECT 1 FROM t_skip k
    WHERE k.store_name = ts.store_name AND k.material_name = m.material_name
);

CREATE TEMP TABLE t_wave2 (
    store_name    text NOT NULL,
    material_name text NOT NULL,
    delivered     int  NOT NULL,
    accepted      int  NOT NULL
) ON COMMIT DROP;

INSERT INTO t_wave2 VALUES
    ('Флора на Арбате', 'Роза красная',    30, 30),
    ('Флора на Арбате', 'Роза белая',      30, 30),
    ('Флора на Арбате', 'Тюльпан красный', 40,  0),   -- отказ: некондиция
    ('Флора на Арбате', 'Эвкалипт',        20, 20),
    ('Невский букет',   'Роза красная',    30, 30),
    ('Невский букет',   'Роза белая',      30, 24),   -- брак: принято 24 из 30
    ('Невский букет',   'Тюльпан красный', 40, 40),
    ('Невский букет',   'Эвкалипт',        20, 20);

INSERT INTO core.supplies (supplier_id, store_id, received_by, supply_date)
SELECT DISTINCT sp.supplier_id, s.store_id, e.employee_id, current_date - 3
FROM t_wave2 w
JOIN t_store ts        ON ts.store_name = w.store_name
JOIN core.stores s     ON s.store_name  = w.store_name
JOIN core.employees e  ON e.last_name   = ts.receiver
JOIN t_mat m           ON m.material_name = w.material_name
JOIN core.suppliers sp ON sp.supplier_name = m.supplier_name;

INSERT INTO core.supply_items (supply_id, material_id, delivered_quantity, accepted_quantity, expires_at, unit_price)
SELECT su.supply_id, ma.material_id, w.delivered, w.accepted,
       su.supply_date + m.shelf_days, m.price
FROM t_wave2 w
JOIN t_mat m           ON m.material_name = w.material_name
JOIN core.materials ma ON ma.material_name = w.material_name
JOIN core.stores s     ON s.store_name = w.store_name
JOIN core.suppliers sp ON sp.supplier_name = m.supplier_name
JOIN core.supplies su  ON su.store_id = s.store_id
                      AND su.supplier_id = sp.supplier_id
                      AND su.supply_date = current_date - 3;

INSERT INTO core.supplies (supplier_id, store_id, received_by, supply_date)
SELECT sp.supplier_id, s.store_id, e.employee_id, current_date - 16
FROM core.suppliers sp, core.stores s, core.employees e
WHERE sp.supplier_name = 'Северный розарий'
  AND s.store_name     = 'Флора на Арбате'
  AND e.last_name      = 'Соколова';

INSERT INTO core.supply_items (supply_id, material_id, delivered_quantity, accepted_quantity, expires_at, unit_price)
SELECT su.supply_id, ma.material_id, 40, 40, current_date - 3, 95.00
FROM core.supplies su
JOIN core.stores s     ON s.store_id = su.store_id AND s.store_name = 'Флора на Арбате'
JOIN core.materials ma ON ma.material_name = 'Роза красная'
WHERE su.supply_date = current_date - 16;

DO $$
DECLARE
    n_sup  int;
    n_item int;
BEGIN
    SELECT count(*) INTO n_sup  FROM core.supplies;
    SELECT count(*) INTO n_item FROM core.supply_items;
    IF n_sup = 0 OR n_item = 0 THEN
        RAISE EXCEPTION 'Поставки не созданы (supplies=%, supply_items=%)', n_sup, n_item;
    END IF;
    IF (SELECT count(*) FROM core.supply_items WHERE accepted_quantity < delivered_quantity) <> 2 THEN
        RAISE EXCEPTION 'Ожидались две строки с неполной приёмкой (брак и отказ)';
    END IF;
END
$$;

COMMIT;

SELECT s.store_name,
       count(DISTINCT su.supply_id) AS supplies,
       count(si.supply_item_id)     AS batches
FROM core.stores s
LEFT JOIN core.supplies su    ON su.store_id = s.store_id
LEFT JOIN core.supply_items si ON si.supply_id = su.supply_id
GROUP BY s.store_name
ORDER BY s.store_name;
