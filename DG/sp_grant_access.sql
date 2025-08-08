CREATE OR REPLACE PROCEDURE dg.sp_grant_access(schema_name VARCHAR)
LANGUAGE plpgsql
AS $$
BEGIN

    -- Grant USAGE permissions on the schema
    EXECUTE 'GRANT USAGE ON SCHEMA ' || schema_name || ' TO GROUP full_access;';

    -- Grant SELECT on all tables in the schema to the group:
    EXECUTE 'GRANT ALL ON ALL TABLES IN SCHEMA ' || schema_name || ' TO GROUP full_access;';

    EXECUTE 'GRANT EXECUTE ON ALL PROCEDURES IN SCHEMA ' || schema_name || ' TO GROUP full_access;';


    -- Grant USAGE permissions on the schema
    EXECUTE 'GRANT USAGE ON SCHEMA ' || schema_name || ' TO GROUP readonly_group;';

    -- Grant SELECT on all tables in the schema to the group:
    EXECUTE 'GRANT SELECT ON ALL TABLES IN SCHEMA ' || schema_name || ' TO GROUP readonly_group;';

END;
$$
