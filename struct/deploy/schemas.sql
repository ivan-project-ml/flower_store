-- Deploy struct:schemas to pg

BEGIN;

CREATE SCHEMA core;
CREATE SCHEMA report;
CREATE SCHEMA account;

COMMIT;
