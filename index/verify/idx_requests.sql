-- Verify index:idx_requests on pg

BEGIN;

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_index i
                   WHERE i.indexrelid = to_regclass('core.idx_requests_store_status') AND i.indisvalid) THEN
        RAISE EXCEPTION 'нет индекса idx_requests_store_status';
    END IF;
END $$;

ROLLBACK;
