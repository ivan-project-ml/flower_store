\set ON_ERROR_STOP on 

DROP DATABASE IF EXISTS :"dbname" WITH (FORCE);

\if :drop_roles
    DROP ROLE IF EXISTS administ;
    DROP ROLE IF EXISTS florist;
    DROP ROLE IF EXISTS analyst;
    DROP ROLE IF EXISTS manager;
    DROP ROLE IF EXISTS salesperson;
    DROP ROLE IF EXISTS :"owner_role";
\endif

\l
\du
