-- Revert trigger:trg_role_names from pg

BEGIN;

DROP TRIGGER trg_roles_name_immutable ON account.roles;
DROP FUNCTION account.fn_roles_name_immutable();

COMMIT;
