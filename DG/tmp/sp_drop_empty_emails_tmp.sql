CREATE OR REPLACE PROCEDURE dg.sp_drop_empty_emails_tmp()
LANGUAGE plpgsql
AS $$
DECLARE
    rec RECORD;
BEGIN
    FOR rec IN
        SELECT DISTINCT schema AS schema_name
        FROM bocore.tenants
        WHERE schema IS NOT NULL
        ORDER BY schema
    LOOP
        RAISE NOTICE 'dg.sp_drop_empty_emails_tmp - Processing schema: (%)', rec.schema_name;
        BEGIN
            EXECUTE 'DELETE ' || quote_ident(rec.schema_name) || '.emails WHERE email IS NULL OR TRIM(email) = '''';';
        END;
    END LOOP;
END;
$$;