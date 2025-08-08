CREATE OR REPLACE PROCEDURE dg.sp_grant_change(schema_name VARCHAR(256), group_name VARCHAR(256))
LANGUAGE plpgsql
AS $$
BEGIN
    -- Grant USAGE permissions on the schema
    EXECUTE 'GRANT USAGE ON SCHEMA ' || quote_ident(schema_name) || ' TO GROUP ' || quote_ident(group_name);

    -- Grant permissions using EXECUTE (schema name required)
    EXECUTE 'GRANT ALL ON ALL TABLES IN SCHEMA ' || quote_ident(schema_name) || ' TO GROUP ' || quote_ident(group_name);
    EXECUTE 'GRANT EXECUTE ON ALL PROCEDURES IN SCHEMA ' || quote_ident(schema_name) || ' TO GROUP ' || quote_ident(group_name);

    -- Set default privileges for future objects
    EXECUTE 'ALTER DEFAULT PRIVILEGES IN SCHEMA ' || quote_ident(schema_name) || ' GRANT ALL ON TABLES TO GROUP ' || quote_ident(group_name);
    RAISE NOTICE 'All permissions granted successfully for schema % to group %', schema_name, group_name;
END;
$$;