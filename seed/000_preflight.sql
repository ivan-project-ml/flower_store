\set ON_ERROR_STOP on

SELECT t.typname AS enum_type,
       string_agg(e.enumlabel, ', ' ORDER BY e.enumsortorder) AS labels
FROM pg_type t
JOIN pg_enum e ON e.enumtypid = t.oid
JOIN pg_namespace n ON n.oid = t.typnamespace
WHERE n.nspname = 'core'
GROUP BY t.typname
ORDER BY t.typname;

DO $$

DECLARE
    r       record;
    missing text := '';
BEGIN
    FOR r IN
        SELECT * FROM (VALUES
            ('core.type_store',     'salon'),
            ('core.type_store',     'pavilion'),
            ('core.type_store',     'studio'),
            ('core.order_type',     'in_store'),
            ('core.order_type',     'delivery'),
            ('core.order_status',   'created'),
            ('core.order_status',   'in_progress'),
            ('core.order_status',   'assembled'),
            ('core.order_status',   'done'),
            ('core.order_status',   'cancelled'),
            ('core.material_type',  'flower'),
            ('core.material_type',  'greenery'),
            ('core.material_type',  'packaging'),
            ('core.material_type',  'ribbon'),
            ('core.material_type',  'foam'),
            ('core.unit',           'pcs'),
            ('core.unit',           'm'),
            ('core.movement',       'order_issue'),
            ('core.movement',       'return'),
            ('core.movement',       'write_off'),
            ('core.movement',       'correct_up'),
            ('core.movement',       'correct_down'),
            ('core.request_status', 'created'),
            ('core.request_status', 'approved'),
            ('core.request_status', 'rejected'),
            ('core.request_status', 'cancelled')
        ) AS t(typ, lbl)
    LOOP
        IF NOT EXISTS (
            SELECT 1 FROM pg_enum e
            WHERE e.enumtypid = r.typ::regtype AND e.enumlabel = r.lbl
        ) THEN
            missing := missing || format('%s.%s; ', r.typ, r.lbl);
        END IF;
    END LOOP;

    IF missing <> '' THEN
        RAISE EXCEPTION 'В перечислениях нет значений, которые использует seed: %', missing;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_extension WHERE extname = 'pgcrypto') THEN
        RAISE EXCEPTION 'Не установлено расширение pgcrypto (ставится в start/)';
    END IF;

END
$$;

