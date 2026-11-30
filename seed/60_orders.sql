\set ON_ERROR_STOP on
\echo '== 60_orders: заказы, движения запасов, заявки на закупку =='

-- Логика расхода (партия по ближайшему сроку годности, деление между партиями)
-- повторена здесь временной функцией pg_temp.issue_material, потому что
-- боевая функция создания заказа появится только на этапе 5.
-- Заказы обрабатываются строго по времени (от старых к новым).

BEGIN;

CREATE FUNCTION pg_temp.issue_material(
    p_order_id    int,
    p_store_id    int,
    p_material_id int,
    p_need        int,
    p_employee_id int,
    p_at          timestamptz
) RETURNS void
LANGUAGE plpgsql AS $$
DECLARE
    b      record;
    v_take int;
    v_left int := p_need;
BEGIN
    FOR b IN
        SELECT vb.supply_item_id, vb.balance
        FROM core.v_batch_balance vb
        JOIN core.supply_items si ON si.supply_item_id = vb.supply_item_id
        JOIN core.supplies     su ON su.supply_id      = si.supply_id
        WHERE vb.store_id    = p_store_id
          AND vb.material_id = p_material_id
          AND vb.balance     > 0
          AND su.supply_date <= p_at::date
          AND (vb.expires_at IS NULL OR vb.expires_at >= p_at::date)
        ORDER BY vb.expires_at NULLS LAST, vb.supply_item_id
    LOOP
        EXIT WHEN v_left = 0;
        v_take := LEAST(b.balance, v_left)::int;

        INSERT INTO core.stock_movements
            (supply_item_id, order_id, employee_id, movement_type, quantity, moved_at)
        VALUES
            (b.supply_item_id, p_order_id, p_employee_id,
             'order_issue'::core.movement, v_take, p_at);

        v_left := v_left - v_take;
    END LOOP;

    IF v_left > 0 THEN
        RAISE EXCEPTION 'Не хватило материала % в магазине % для заказа %: не покрыто %',
            p_material_id, p_store_id, p_order_id, v_left;
    END IF;
END
$$;

-- ---------------------------------------------------------------------------
-- Описание заказов
-- ---------------------------------------------------------------------------
CREATE TEMP TABLE t_order (
    n              int PRIMARY KEY,
    store_name     text NOT NULL,
    customer_phone text,
    creator        text NOT NULL,   -- фамилия создателя
    picker         text,            -- фамилия сборщика
    otype          text NOT NULL,
    ostatus        text NOT NULL,
    days_ago       int  NOT NULL,
    at_time        time NOT NULL,
    minutes        int,             -- длительность до завершения (только done и cancelled)
    wish           text,
    card           text,
    address        text
) ON COMMIT DROP;

INSERT INTO t_order VALUES
-- Флора на Арбате
( 1,'Флора на Арбате','+79000003001','Громов',   'Белова','in_store','done',       9,'10:15',20,  NULL,NULL,NULL),
( 2,'Флора на Арбате','+79000003002','Громов',   'Белова','delivery','done',       8,'12:30',75,  'Доставить до 14:00, без звонка в дверь','Любимой жене в день свадьбы','Москва, Новый Арбат, д. 412, кв. 15'),
( 3,'Флора на Арбате',NULL,          'Громов',   'Орлов', 'in_store','done',       7,'16:40',35,  'Пастельная гамма',NULL,NULL),
( 4,'Флора на Арбате','+79000003004','Соколова', 'Орлов', 'in_store','done',       6,'09:50',25,  NULL,NULL,NULL),
( 5,'Флора на Арбате','+79000003005','Громов',   NULL,    'delivery','cancelled',  5,'14:00', 5,  'Доставка в офис','Поздравляем с юбилеем!','Москва, ул. Тверская, д. 340, офис 5'),
( 6,'Флора на Арбате','+79000003001','Громов',   'Белова','in_store','done',       3,'18:10',15,  NULL,NULL,NULL),
( 7,'Флора на Арбате','+79000003002','Соколова', 'Белова','delivery','done',       2,'11:20',90,  'Нежно-розовая гамма','Лучшей маме','Москва, Староконюшенный пер., д. 88'),
( 8,'Флора на Арбате',NULL,          'Громов',   'Орлов', 'in_store','in_progress',0,'13:05',NULL,NULL,NULL,NULL),
-- Невский букет
( 9,'Невский букет',  '+79000003003','Егоров',   'Макаров','in_store','done',      8,'11:00',30,  NULL,NULL,NULL),
(10,'Невский букет',  '+79000003006','Егоров',   'Макаров','in_store','done',      7,'15:30',70,  'Белые цветы без сильного запаха',NULL,NULL),
(11,'Невский букет',  NULL,          'Воронцова','Макаров','in_store','done',      5,'17:00',60,  NULL,NULL,NULL),
(12,'Невский букет',  '+79000003009','Егоров',   'Макаров','delivery','done',      4,'10:45',110, NULL,'С днём рождения!','Санкт-Петербург, Московский проспект, д. 241, кв. 7'),
(13,'Невский букет',  '+79000003010','Егоров',   'Макаров','delivery','done',      2,'13:15',95,  'Красные розы, красная лента','Люблю тебя','Санкт-Петербург, ул. Рубинштейна, д. 154, кв. 31'),
(14,'Невский букет',  '+79000003003','Егоров',   NULL,     'in_store','created',   0,'15:20',NULL,NULL,NULL,NULL),
-- Бутон на Чистых прудах
(15,'Бутон на Чистых прудах','+79000003007','Лебедева','Зайцева','in_store','done',6,'12:00',25,  NULL,NULL,NULL),
(16,'Бутон на Чистых прудах',NULL,          'Лебедева','Зайцева','in_store','done',4,'14:20',20,  NULL,NULL,NULL),
(17,'Бутон на Чистых прудах','+79000003004','Лебедева','Зайцева','delivery','done',3,'09:30',80,  'Доставить к 11:00','Спасибо!','Москва, ул. Покровка, д. 129, кв. 4'),
(18,'Бутон на Чистых прудах',NULL,          'Лебедева','Зайцева','in_store','done',1,'19:00',15,  NULL,NULL,NULL),
-- Студия «Лепесток»
(19,'Студия «Лепесток»','+79000003005','Крылов',  'Орлов','in_store','done',     7,'11:30',85,  'Пионы в сливочной гамме','Поздравляю!',NULL),
(20,'Студия «Лепесток»','+79000003001','Лебедева','Орлов','in_store','done',     5,'16:10',80,  NULL,NULL,NULL),
(21,'Студия «Лепесток»','+79000003006','Крылов',  'Орлов','in_store','assembled',1,'14:40',NULL,NULL,NULL,NULL),
-- Пикколо Фиори
(22,'Пикколо Фиори','+79000003006','Егоров',   'Наумова','in_store','done',       6,'10:10',20,  NULL,NULL,NULL),
(23,'Пикколо Фиори',NULL,          'Егоров',   'Наумова','in_store','done',       3,'15:50',45,  NULL,NULL,NULL),
(24,'Пикколо Фиори','+79000003009','Воронцова','Наумова','in_store','in_progress',0,'12:40',NULL,NULL,NULL,NULL),
-- Казанская роза
(25,'Казанская роза','+79000003008','Яковлева','Гайфуллин','in_store','done',     5,'13:00',25,  NULL,NULL,NULL),
(26,'Казанская роза','+79000003008','Яковлева','Гайфуллин','delivery','done',     3,'11:45',70,  NULL,'С 8 Марта!','Казань, ул. Пушкина, д. 143, кв. 12'),
(27,'Казанская роза',NULL,          'Яковлева',NULL,       'in_store','cancelled',2,'17:20',10,  NULL,NULL,NULL),
(28,'Казанская роза','+79000003008','Яковлева',NULL,       'in_store','created',  0,'16:00',NULL,NULL,NULL,NULL);

CREATE TEMP TABLE t_item (
    n            int  NOT NULL,
    item_no      int  NOT NULL,
    product_name text NOT NULL,
    qty          int  NOT NULL,
    color        text,
    excl         text[],          -- исключаемые цветы
    PRIMARY KEY (n, item_no)
) ON COMMIT DROP;

INSERT INTO t_item VALUES
( 1,1,'Монобукет «Красные розы» 15 шт',2,NULL,NULL),
( 2,1,'Букет невесты «Классика»',1,'белая с зелёным',NULL),
( 2,2,'Бутоньерка жениха',2,'белая',NULL),
( 3,1,'Композиция «Нежность»',1,'пастельная',ARRAY['Эустома белая']),
( 3,2,'Композиция «Солнечный день»',1,NULL,NULL),
( 4,1,'Монобукет «Тюльпаны» 25 шт',1,NULL,NULL),
( 4,2,'Мини-букет тюльпанов 11 шт',1,'ярко-жёлтая',NULL),
( 5,1,'Шляпная коробка «Розовая»',1,'розовая',NULL),
( 6,1,'Монобукет «Белые розы» 15 шт',1,NULL,NULL),
( 6,2,'Орхидея фаленопсис в кашпо',1,NULL,NULL),
( 7,1,'Букет невесты «Пионовый»',1,'нежно-розовая',NULL),
( 8,1,'Корзина «Осенняя»',1,'осенняя',NULL),
( 8,2,'Композиция «Облако»',1,'белая с зелёным',NULL),
( 9,1,'Монобукет «Пионы» 9 шт',1,NULL,NULL),
( 9,2,'Монобукет «Белые розы» 15 шт',1,NULL,NULL),
(10,1,'Букет невесты «Классика»',1,'кремово-белая',NULL),
(11,1,'Композиция «Облако»',2,'белая с зелёным',ARRAY['Эустома белая']),
(12,1,'Набор «Тюльпаны в кашпо»',2,'ярко-жёлтая',NULL),
(13,1,'Монобукет «Красные розы» 15 шт',3,'красная',NULL),
(14,1,'Композиция «Солнечный день»',1,NULL,NULL),
(15,1,'Монобукет «Тюльпаны» 25 шт',1,NULL,NULL),
(15,2,'Мини-букет тюльпанов 11 шт',1,NULL,NULL),
(16,1,'Набор «Тюльпаны в кашпо»',1,NULL,NULL),
(17,1,'Монобукет «Красные розы» 15 шт',1,'красная',NULL),
(18,1,'Орхидея фаленопсис в кашпо',2,NULL,NULL),
(19,1,'Букет невесты «Пионовый»',1,'сливочная',NULL),
(20,1,'Композиция «Нежность»',2,'пастельная',ARRAY['Эустома белая']),
(21,1,'Бутоньерка жениха',3,'белая',NULL),
(21,2,'Букет невесты «Классика»',1,'белая с зелёным',NULL),
(22,1,'Монобукет «Красные розы» 15 шт',1,NULL,NULL),
(23,1,'Композиция «Солнечный день»',1,NULL,NULL),
(23,2,'Монобукет «Тюльпаны» 25 шт',1,NULL,NULL),
(24,1,'Монобукет «Белые розы» 15 шт',1,NULL,NULL),
(25,1,'Монобукет «Красные розы» 15 шт',1,NULL,NULL),
(26,1,'Монобукет «Тюльпаны» 25 шт',2,'красная',NULL),
(27,1,'Композиция «Нежность»',1,'пастельная',ARRAY['Эустома белая']),
(28,1,'Орхидея фаленопсис в кашпо',1,NULL,NULL),
(28,2,'Мини-букет тюльпанов 11 шт',1,NULL,NULL);

-- ---------------------------------------------------------------------------
-- Создание заказов, позиций, исключений и расхода материалов
-- ---------------------------------------------------------------------------
DO $$
DECLARE
    o          record;
    it         record;
    c          record;
    v_store_id int;
    v_order_id int;
    v_item_id  int;
    v_actor    int;
    v_at       timestamptz;
    v_end      timestamptz;
BEGIN
    FOR o IN SELECT * FROM t_order ORDER BY days_ago DESC, at_time, n LOOP
        SELECT store_id INTO STRICT v_store_id
        FROM core.stores WHERE store_name = o.store_name;

        v_at  := (current_date - o.days_ago)::timestamp + o.at_time;
        v_end := CASE WHEN o.minutes IS NULL THEN NULL
                      ELSE v_at + make_interval(mins => o.minutes) END;

        INSERT INTO core.customer_orders (
            customer_id, store_id, created_by, picker_id,
            order_type, order_status, created_at, end_at,
            order_wish, card_text, delivery_address
        ) VALUES (
            (SELECT customer_id FROM core.customers WHERE customer_phone = o.customer_phone),
            v_store_id,
            (SELECT employee_id FROM core.employees WHERE last_name = o.creator),
            (SELECT employee_id FROM core.employees WHERE last_name = o.picker),
            o.otype::core.order_type,
            o.ostatus::core.order_status,
            v_at, v_end,
            o.wish, o.card, o.address
        )
        RETURNING order_id INTO v_order_id;

        -- расход оформляет сборщик, а пока его нет, создатель заказа
        SELECT employee_id INTO STRICT v_actor
        FROM core.employees WHERE last_name = COALESCE(o.picker, o.creator);

        FOR it IN SELECT * FROM t_item WHERE n = o.n ORDER BY item_no LOOP
            v_item_id := NULL;

            INSERT INTO core.customer_order_items (order_id, product_id, quantity, unit_price, color_scheme)
            SELECT v_order_id, p.product_id, it.qty, p.price, it.color
            FROM core.products p
            WHERE p.product_name = it.product_name
            RETURNING order_item_id INTO v_item_id;

            IF v_item_id IS NULL THEN
                RAISE EXCEPTION 'Позиция "%" не найдена (заказ n=%)', it.product_name, o.n;
            END IF;

            IF it.excl IS NOT NULL THEN
                INSERT INTO core.order_item_exclusions (order_item_id, material_id)
                SELECT v_item_id, m.material_id
                FROM core.materials m
                WHERE m.material_name = ANY (it.excl);
            END IF;

            FOR c IN
                SELECT pc.material_id, pc.quantity
                FROM core.product_components pc
                JOIN core.products p ON p.product_id = pc.product_id
                WHERE p.product_name = it.product_name
            LOOP
                PERFORM pg_temp.issue_material(
                    v_order_id, v_store_id, c.material_id,
                    c.quantity * it.qty, v_actor, v_at);
            END LOOP;
        END LOOP;

        -- отмена: все партии возвращаются на склад теми же количествами
        IF o.ostatus = 'cancelled' THEN
            INSERT INTO core.stock_movements
                (supply_item_id, order_id, employee_id, movement_type, quantity, moved_at, movement_comment)
            SELECT sm.supply_item_id, sm.order_id, v_actor,
                   'return'::core.movement, sm.quantity, v_end, 'Возврат: заказ отменён'
            FROM core.stock_movements sm
            WHERE sm.order_id = v_order_id
              AND sm.movement_type = 'order_issue'::core.movement;
        END IF;
    END LOOP;
END
$$;

-- ---------------------------------------------------------------------------
-- Движения без заказа: списания и корректировки
-- ---------------------------------------------------------------------------

-- Остаток просроченной партии красных роз на Арбате: списание на следующий день после срока
INSERT INTO core.stock_movements
    (supply_item_id, order_id, employee_id, movement_type, quantity, moved_at, movement_comment)
SELECT vb.supply_item_id, NULL,
       (SELECT employee_id FROM core.employees WHERE last_name = 'Соколова'),
       'write_off'::core.movement, vb.balance::int,
       (vb.expires_at + 1)::timestamp + time '09:00',
       'Списание: истёк срок годности'
FROM core.v_batch_balance vb
JOIN core.stores    s ON s.store_id    = vb.store_id    AND s.store_name    = 'Флора на Арбате'
JOIN core.materials m ON m.material_id = vb.material_id AND m.material_name = 'Роза красная'
WHERE vb.expires_at < current_date AND vb.balance > 0;

-- Порча всех пионов на Чистых прудах (после этого «Монобукет «Пионы»» там недоступен)
INSERT INTO core.stock_movements
    (supply_item_id, order_id, employee_id, movement_type, quantity, moved_at, movement_comment)
SELECT vb.supply_item_id, NULL,
       (SELECT employee_id FROM core.employees WHERE last_name = 'Зайцева'),
       'write_off'::core.movement, vb.balance::int,
       (current_date - 1)::timestamp + time '08:30',
       'Списание: порча, цветы увяли'
FROM core.v_batch_balance vb
JOIN core.stores    s ON s.store_id    = vb.store_id    AND s.store_name    = 'Бутон на Чистых прудах'
JOIN core.materials m ON m.material_id = vb.material_id AND m.material_name = 'Пион розовый'
WHERE vb.balance > 0;

-- Инвентаризация: недостача крафт-бумаги на Арбате
INSERT INTO core.stock_movements
    (supply_item_id, order_id, employee_id, movement_type, quantity, moved_at, movement_comment)
SELECT vb.supply_item_id, NULL,
       (SELECT employee_id FROM core.employees WHERE last_name = 'Соколова'),
       'correct_down'::core.movement, 3,
       (current_date - 1)::timestamp + time '20:00',
       'Инвентаризация: недостача'
FROM core.v_batch_balance vb
JOIN core.stores    s ON s.store_id    = vb.store_id    AND s.store_name    = 'Флора на Арбате'
JOIN core.materials m ON m.material_id = vb.material_id AND m.material_name = 'Крафт-бумага (лист)'
WHERE vb.balance >= 3
ORDER BY vb.supply_item_id
LIMIT 1;

-- Инвентаризация: найден излишек атласной ленты на Невском
INSERT INTO core.stock_movements
    (supply_item_id, order_id, employee_id, movement_type, quantity, moved_at, movement_comment)
SELECT vb.supply_item_id, NULL,
       (SELECT employee_id FROM core.employees WHERE last_name = 'Воронцова'),
       'correct_up'::core.movement, 5,
       (current_date - 1)::timestamp + time '20:30',
       'Инвентаризация: найден излишек'
FROM core.v_batch_balance vb
JOIN core.stores    s ON s.store_id    = vb.store_id    AND s.store_name    = 'Невский букет'
JOIN core.materials m ON m.material_id = vb.material_id AND m.material_name = 'Лента атласная'
ORDER BY vb.supply_item_id
LIMIT 1;

-- ---------------------------------------------------------------------------
-- Заявки на закупку (все статусы)
-- ---------------------------------------------------------------------------
CREATE TEMP TABLE t_req (
    n          int PRIMARY KEY,
    store_name text NOT NULL,
    req_by     text NOT NULL,
    dec_by     text,
    status     text NOT NULL,
    days_ago   int  NOT NULL
) ON COMMIT DROP;

INSERT INTO t_req VALUES
    (1, 'Флора на Арбате',        'Белова',    'Соколова',  'approved',  6),
    (2, 'Флора на Арбате',        'Орлов',     NULL,        'created',   1),
    (3, 'Невский букет',          'Макаров',   'Воронцова', 'rejected',  5),
    (4, 'Казанская роза',         'Гайфуллин', NULL,        'cancelled', 4),
    (5, 'Студия «Лепесток»',      'Орлов',     'Крылов',    'approved',  4),
    (6, 'Бутон на Чистых прудах', 'Зайцева',   NULL,        'created',   0),
    (7, 'Пикколо Фиори',          'Наумова',   'Воронцова', 'approved',  3);

CREATE TEMP TABLE t_req_item (
    n             int  NOT NULL,
    material_name text NOT NULL,
    qty           int  NOT NULL,
    PRIMARY KEY (n, material_name)
) ON COMMIT DROP;

INSERT INTO t_req_item VALUES
    (1, 'Роза красная',                 40),
    (1, 'Эвкалипт',                     20),
    (2, 'Тюльпан красный',              60),
    (3, 'Пион розовый',                 30),
    (4, 'Гортензия белая',              10),
    (5, 'Роза кремовая',                30),
    (5, 'Флористическая пена (брусок)',  5),
    (6, 'Пион розовый',                 40),
    (7, 'Рускус',                       20);

DO $$
DECLARE
    r         record;
    v_id      int;
    v_created timestamptz;
BEGIN
    FOR r IN SELECT * FROM t_req ORDER BY n LOOP
        v_created := (current_date - r.days_ago)::timestamp + time '10:00';

        INSERT INTO core.requests (store_id, request_by, decided_by, request_status, created_at, decided_at)
        VALUES (
            (SELECT store_id    FROM core.stores    WHERE store_name = r.store_name),
            (SELECT employee_id FROM core.employees WHERE last_name  = r.req_by),
            (SELECT employee_id FROM core.employees WHERE last_name  = r.dec_by),
            r.status::core.request_status,
            v_created,
            CASE WHEN r.status IN ('approved', 'rejected')
                 THEN v_created + interval '3 hours' END
        )
        RETURNING request_id INTO v_id;

        INSERT INTO core.request_items (request_id, material_id, quantity)
        SELECT v_id, m.material_id, i.qty
        FROM t_req_item i
        JOIN core.materials m ON m.material_name = i.material_name
        WHERE i.n = r.n;
    END LOOP;
END
$$;

DO $$
BEGIN
    IF (SELECT count(*) FROM core.customer_orders) <> 28 THEN
        RAISE EXCEPTION 'Ожидалось 28 заказов, создано %', (SELECT count(*) FROM core.customer_orders);
    END IF;
    IF (SELECT count(*) FROM core.requests) <> 7 THEN
        RAISE EXCEPTION 'Ожидалось 7 заявок';
    END IF;
    IF (SELECT count(*) FROM core.request_items) <> 9 THEN
        RAISE EXCEPTION 'Ожидалось 9 строк заявок';
    END IF;
END
$$;

COMMIT;

SELECT order_status, count(*) AS orders
FROM core.customer_orders
GROUP BY order_status
ORDER BY order_status;
