-- Verify index:idx_stock on pg

BEGIN;

DO $$
DECLARE bad text;
BEGIN
    SELECT string_agg(n, ', ') INTO bad
    FROM unnest(ARRAY[
        'core.idx_supplies_store_date', 'core.idx_supply_items_supply',
        'core.idx_supply_items_material_expires', 'core.idx_stock_movements_batch',
        'core.idx_stock_movements_order']) AS n
    WHERE NOT EXISTS (SELECT 1 FROM pg_index i
                      WHERE i.indexrelid = to_regclass(n) AND i.indisvalid);
    IF bad IS NOT NULL THEN RAISE EXCEPTION 'нет индексов: %', bad; END IF;

    IF NOT (SELECT indpred IS NOT NULL FROM pg_index
            WHERE indexrelid = 'core.idx_supply_items_material_expires'::regclass)
       OR NOT (SELECT indnkeyatts < indnatts FROM pg_index
               WHERE indexrelid = 'core.idx_stock_movements_batch'::regclass) THEN
        RAISE EXCEPTION 'частичность или INCLUDE заданы неверно';
    END IF;
END $$;

ROLLBACK;
