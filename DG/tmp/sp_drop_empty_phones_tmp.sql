CREATE OR REPLACE PROCEDURE dg.sp_drop_empty_phones_tmp()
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
        RAISE NOTICE 'dg.sp_drop_empty_phones_tmp - Processing schema: (%)', rec.schema_name;
        BEGIN
            EXECUTE 'DELETE ' || quote_ident(rec.schema_name) || '.phones WHERE phone IS NULL OR TRIM(phone) = '''';';
        END;
    END LOOP;
END;
$$;