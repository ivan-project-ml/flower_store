-- Verify index:idx_order_items on pg

BEGIN;

DO $$
DECLARE bad text;
BEGIN
    SELECT string_agg(n, ', ') INTO bad
    FROM unnest(ARRAY['core.idx_customer_order_items_order',
                      'core.idx_customer_order_items_product']) AS n
    WHERE NOT EXISTS (SELECT 1 FROM pg_index i
                      WHERE i.indexrelid = to_regclass(n) AND i.indisvalid
                        AND i.indnkeyatts < i.indnatts);   -- есть INCLUDE-колонки
    IF bad IS NOT NULL THEN RAISE EXCEPTION 'нет покрывающих индексов: %', bad; END IF;
END $$;

ROLLBACK;
