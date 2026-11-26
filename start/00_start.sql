SELECT format('CREATE ROLE %I LOGIN', :'owner_role')
  WHERE NOT EXISTS (
  SELECT 1  
    FROM pg_roles
    WHERE rolname=:'owner_role'
)
\gexec

ALTER ROLE :"owner_role"
  NOSUPERUSER NOCREATEDB NOCREATEROLE LOGIN
  PASSWORD :'owner_pass';

SELECT format('CREATE ROLE %I NOLOGIN', r)
FROM unnest(ARRAY['analyst', 'manager', 'florist', 'administ', 'salesperson']) AS r
WHERE NOT EXISTS (SELECT FROM pg_roles WHERE rolname = r)
\gexec

SELECT format('CREATE DATABASE %I OWNER %I TEMPLATE template0 ENCODING ''UTF8''',
              :'dbname', :'owner_role')
WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = :'dbname')
\gexec

\c :dbname

REVOKE ALL ON DATABASE :"dbname" FROM PUBLIC;
REVOKE CREATE ON SCHEMA public FROM PUBLIC;
GRANT CONNECT ON DATABASE :"dbname" TO analyst, manager, florist, administ, salesperson;

\l :dbname
\du 
