CREATE OR REPLACE PROCEDURE dg.sp_grant_create(schema_name VARCHAR(256), group_name VARCHAR(256))
LANGUAGE plpgsql
AS $$
BEGIN
    -- Grant USAGE permissions on the schema
    EXECUTE 'GRANT CREATE ON SCHEMA ' || quote_ident(schema_name) || ' TO GROUP ' || quote_ident(group_name);

    RAISE NOTICE 'Create permissions granted successfully for schema: % to group %', schema_name, group_name;
END;
$$;