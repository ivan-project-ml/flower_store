-- Verify index:idx_orders on pg

BEGIN;

DO $$
DECLARE bad text;
BEGIN
    SELECT string_agg(n, ', ') INTO bad
    FROM unnest(ARRAY[
        'core.idx_customer_orders_store_created', 'core.idx_customer_orders_open',
        'core.idx_customer_orders_created_at', 'core.idx_customer_orders_picker',
        'core.idx_customer_orders_customer']) AS n
    WHERE NOT EXISTS (SELECT 1 FROM pg_index i
                      WHERE i.indexrelid = to_regclass(n) AND i.indisvalid);
    IF bad IS NOT NULL THEN RAISE EXCEPTION 'нет индексов: %', bad; END IF;

    IF NOT (SELECT indpred IS NOT NULL FROM pg_index
            WHERE indexrelid = 'core.idx_customer_orders_open'::regclass) THEN
        RAISE EXCEPTION 'idx_customer_orders_open должен быть частичным';
    END IF;
END $$;

ROLLBACK;
