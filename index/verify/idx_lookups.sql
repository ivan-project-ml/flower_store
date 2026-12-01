-- Verify index:idx_lookups on pg

BEGIN;

DO $$
DECLARE bad text;
BEGIN
    SELECT string_agg(n, ', ') INTO bad
    FROM unnest(ARRAY['core.idx_employee_stores_store', 'core.idx_products_category']) AS n
    WHERE NOT EXISTS (SELECT 1 FROM pg_index i
                      WHERE i.indexrelid = to_regclass(n) AND i.indisvalid);
    IF bad IS NOT NULL THEN RAISE EXCEPTION 'нет индексов: %', bad; END IF;
END $$;

ROLLBACK;
