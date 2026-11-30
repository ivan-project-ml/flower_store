-- Verify struct:correct on pg

BEGIN;

DO $$
BEGIN
    IF NOT 'rejected' = ANY (enum_range(NULL::core.request_status)::text[]) THEN
        RAISE EXCEPTION 'В core.request_status нет значения rejected';
    END IF;
END
$$;

ROLLBACK;
