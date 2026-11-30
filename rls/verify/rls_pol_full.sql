-- Verify rls:rls_pol_full on pg

BEGIN;

DO $$
BEGIN
    IF (SELECT count(*) FROM pg_policies
        WHERE schemaname IN ('core', 'account')
          AND (policyname LIKE 'pol\_%\_administ' OR policyname LIKE 'pol\_%\_analyst')) <> 26 THEN
        RAISE EXCEPTION 'ожидалось 26 политик administ/analyst';
    END IF;
END $$;

ROLLBACK;
