-- Verify trigger:trg_supplies on pg

BEGIN;

DO $$
DECLARE missing text;
BEGIN
    SELECT string_agg(n, ', ') INTO missing
    FROM unnest(ARRAY['trg_supplies_guard', 'trg_supply_items_guard']) AS n
    WHERE NOT EXISTS (SELECT 1 FROM pg_trigger t WHERE t.tgname = n AND NOT t.tgisinternal);
    IF missing IS NOT NULL THEN RAISE EXCEPTION 'нет триггеров: %', missing; END IF;
END $$;

ROLLBACK;
