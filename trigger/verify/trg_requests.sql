-- Verify trigger:trg_requests on pg

BEGIN;

DO $$
DECLARE missing text;
BEGIN
    IF NOT (ARRAY['created', 'approved', 'rejected', 'cancelled']
            <@ enum_range(NULL::core.request_status)::text[]) THEN
        RAISE EXCEPTION 'В core.request_status нет ожидаемых значений';
    END IF;
    SELECT string_agg(n, ', ') INTO missing
    FROM unnest(ARRAY['trg_requests_guard', 'trg_requests_no_delete', 'trg_request_items_guard']) AS n
    WHERE NOT EXISTS (SELECT 1 FROM pg_trigger t WHERE t.tgname = n AND NOT t.tgisinternal);
    IF missing IS NOT NULL THEN RAISE EXCEPTION 'нет триггеров: %', missing; END IF;
END $$;

ROLLBACK;
