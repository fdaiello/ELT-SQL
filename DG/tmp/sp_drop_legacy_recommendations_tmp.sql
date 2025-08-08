CREATE OR REPLACE PROCEDURE dg.sp_drop_legacy_recommendations_tmp()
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
        RAISE NOTICE 'dg.sp_drop_legacy_recommendations_tmp - Processing schema: (%)', rec.schema_name;
        BEGIN
            EXECUTE 'TRUNCATE TABLE ' || quote_ident(rec.schema_name) || '.recommendations';
        EXCEPTION WHEN OTHERS THEN
            RAISE NOTICE 'Table recommendations does not exist in schema: %', rec.schema_name;
        END;
    END LOOP;
END;
$$;