-- Verify trigger:trg_movements on pg

BEGIN;

DO $$
DECLARE missing text;
BEGIN
    IF NOT (ARRAY['order_issue', 'return', 'write_off', 'correct_up', 'correct_down']
            <@ enum_range(NULL::core.movement)::text[]) THEN
        RAISE EXCEPTION 'В core.movement нет ожидаемых значений';
    END IF;
    SELECT string_agg(n, ', ') INTO missing
    FROM unnest(ARRAY['trg_stock_movements_guard', 'trg_stock_movements_immutable']) AS n
    WHERE NOT EXISTS (SELECT 1 FROM pg_trigger t WHERE t.tgname = n AND NOT t.tgisinternal);
    IF missing IS NOT NULL THEN RAISE EXCEPTION 'нет триггеров: %', missing; END IF;
END $$;

ROLLBACK;
