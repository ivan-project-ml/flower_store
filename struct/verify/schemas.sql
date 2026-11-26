-- Verify struct:schemas on pg

BEGIN;

-- Приведение к regnamespace само падает с ошибкой, если схемы нет
SELECT 'core'::regnamespace,
       'report'::regnamespace,
       'account'::regnamespace;

-- Владелец: все три схемы должны принадлежать текущей роли
DO $$
BEGIN
    IF (SELECT count(*)
          FROM pg_namespace
         WHERE oid IN ('core'::regnamespace,
                       'report'::regnamespace,
                       'account'::regnamespace)
           AND pg_get_userbyid(nspowner) = current_user) <> 3 THEN
        RAISE EXCEPTION 'Владелец одной из схем core, report, account не совпадает с текущей ролью';
    END IF;
END
$$;

ROLLBACK;
