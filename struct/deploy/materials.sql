-- Deploy struct:materials to pg
-- requires: type

BEGIN;

CREATE TABLE core.materials (
    material_id   int GENERATED ALWAYS AS IDENTITY,
    material_name varchar(50)        NOT NULL,
    material_type core.material_type NOT NULL,
    material_unit core.unit          NOT NULL,

    CONSTRAINT pk_materials PRIMARY KEY (material_id),
    CONSTRAINT ck_materials_name_not_blank CHECK (TRIM(material_name) <> '')
);

CREATE UNIQUE INDEX idx_uq_materials_name
    ON core.materials (lower(material_name));

COMMIT;
