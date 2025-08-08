-- Grant USAGE permissions on the schema
GRANT USAGE ON SCHEMA dg2 TO GROUP readonly_group;
GRANT USAGE ON SCHEMA dg2 TO GROUP full_access;

-- Grant SELECT on all tables in the schema to the group:
GRANT ALL ON ALL TABLES IN SCHEMA dg2 TO GROUP full_access;
GRANT EXECUTE ON ALL PROCEDURES IN SCHEMA dg2 TO GROUP full_access;

-- Grant SELECT on all tables in the schema to the group:
GRANT SELECT ON ALL TABLES IN SCHEMA dg2 TO GROUP readonly_group;

-- Ensure future tables are also accessible to the group:
ALTER DEFAULT PRIVILEGES IN SCHEMA dg2 GRANT SELECT ON TABLES TO GROUP readonly_group;
ALTER DEFAULT PRIVILEGES IN SCHEMA dg2 GRANT ALL ON TABLES TO GROUP full_access;


ALTER DEFAULT PRIVILEGES IN SCHEMA dg2
GRANT SELECT ON TABLES TO GROUP readonly_group;