-- Verify grant:base_privileges on pg

BEGIN;

DO $$
DECLARE
    r record;
BEGIN
    FOR r IN
        SELECT n.nspname
        FROM pg_namespace n
        WHERE n.nspname IN ('core', 'account', 'report')
          AND EXISTS (
              SELECT 1
              FROM aclexplode(COALESCE(n.nspacl, acldefault('n', n.nspowner))) a
              WHERE a.grantee = 0
          )
    LOOP
        RAISE EXCEPTION 'У PUBLIC остались права на схему %', r.nspname;
    END LOOP;

    FOR r IN
        SELECT p.oid::regprocedure AS fn
        FROM pg_proc p
        JOIN pg_namespace n ON n.oid = p.pronamespace
        WHERE n.nspname IN ('core', 'account', 'report')
          AND EXISTS (
              SELECT 1
              FROM aclexplode(COALESCE(p.proacl, acldefault('f', p.proowner))) a
              WHERE a.grantee = 0 AND a.privilege_type = 'EXECUTE'
          )
    LOOP
        RAISE EXCEPTION 'У PUBLIC остался EXECUTE на %', r.fn;
    END LOOP;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_default_acl d
        WHERE d.defaclrole = (SELECT oid FROM pg_roles WHERE rolname = current_user)
          AND d.defaclnamespace = 0
          AND d.defaclobjtype = 'f'
          AND NOT EXISTS (SELECT 1 FROM aclexplode(d.defaclacl) a WHERE a.grantee = 0)
    ) THEN
        RAISE EXCEPTION 'Не задан отзыв EXECUTE у PUBLIC по умолчанию для будущих функций';
    END IF;
END
$$;

ROLLBACK;
