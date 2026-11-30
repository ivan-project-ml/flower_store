-- Verify rls:rls_pol_stores on pg

BEGIN;

DO $$
DECLARE missing text;
BEGIN
    SELECT string_agg(n, ', ') INTO missing
    FROM unnest(ARRAY['pol_stores_own', 'pol_employee_stores_own',
                      'pol_store_products_own', 'pol_employees_own_stores']) AS n
    WHERE NOT EXISTS (SELECT 1 FROM pg_policies p WHERE p.policyname = n);
    IF missing IS NOT NULL THEN RAISE EXCEPTION 'нет политик: %', missing; END IF;
END $$;

ROLLBACK;
