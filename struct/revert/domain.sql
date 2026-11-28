-- Revert struct:domain from pg

BEGIN;

DROP DOMAIN core.phone;
DROP DOMAIN core.email;

COMMIT;
