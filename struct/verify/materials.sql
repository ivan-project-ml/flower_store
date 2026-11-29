-- Verify struct:materials on pg

BEGIN;

SELECT material_id, material_name, material_type, material_unit
FROM core.materials WHERE false;

ROLLBACK;
