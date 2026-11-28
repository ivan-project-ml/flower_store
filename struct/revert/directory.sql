-- Revert struct:directory from pg

BEGIN;

DROP TABLE core.cities;
DROP TABLE core.categories;
DROP TABLE core.emp_positions;
DROP TABLE account.roles;
DROP TABLE core.suppliers;

COMMIT;
