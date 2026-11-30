-- Verify trigger:trg_orders on pg

BEGIN;

DO $$
DECLARE missing text;
BEGIN
    IF NOT (ARRAY['created', 'in_progress', 'assembled', 'done', 'cancelled']
            <@ enum_range(NULL::core.order_status)::text[]) THEN
        RAISE EXCEPTION 'В core.order_status нет ожидаемых значений';
    END IF;
    IF NOT ('flower' = ANY (enum_range(NULL::core.material_type)::text[])) THEN
        RAISE EXCEPTION 'В core.material_type нет значения flower';
    END IF;

    SELECT string_agg(n, ', ') INTO missing
    FROM unnest(ARRAY['trg_customer_orders_guard', 'trg_customer_orders_no_delete',
                      'trg_order_items_insert', 'trg_order_items_immutable',
                      'trg_order_items_no_delete', 'trg_order_excl_guard']) AS n
    WHERE NOT EXISTS (SELECT 1 FROM pg_trigger t WHERE t.tgname = n AND NOT t.tgisinternal);
    IF missing IS NOT NULL THEN RAISE EXCEPTION 'нет триггеров: %', missing; END IF;
END $$;

ROLLBACK;
