-- Deploy struct:type_fix to pg

BEGIN;

ALTER TYPE core.type_store RENAME VALUE 'floral_studio' TO 'studio';
ALTER TYPE core.material_type RENAME VALUE 'flowers' TO 'flower';
ALTER TYPE core.material_type RENAME VALUE 'ribbons' TO 'ribbon';
ALTER TYPE core.material_type RENAME VALUE 'floral_foam' TO 'foam';
ALTER TYPE core.unit RENAME VALUE 'items' TO 'pcs';
ALTER TYPE core.unit RENAME VALUE 'meters' TO 'm';

COMMIT;
