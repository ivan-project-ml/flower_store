-- Verify trigger:trg_role_names on pg

BEGIN;

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname = 'trg_roles_name_immutable' AND NOT tgisinternal) THEN
        RAISE EXCEPTION 'нет триггера trg_roles_name_immutable';
    END IF;
END $$;

ROLLBACK;
