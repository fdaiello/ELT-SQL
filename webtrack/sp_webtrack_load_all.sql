CREATE OR REPLACE PROCEDURE webtrack.sp_webtrack_load_all()
LANGUAGE plpgsql
AS $$
DECLARE
    rec_tenant RECORD;
BEGIN

    -- Declare a cursor to iterate over distinct schema names
    FOR rec_tenant IN
        SELECT DISTINCT schema
        FROM bocore.tenants
        WHERE schema IS NOT NULL
        AND dealervault_id IS NOT NULL
        AND dealervault_id != ''
    LOOP
        -- Print the schema name to the console
        RAISE NOTICE 'Webtrack - Processing schema: (%)', rec_tenant.schema;
        
        -- Call the process procedure
        CALL webtrack.sp_webtrack_load(rec_tenant.schema);

    END LOOP;

END;
$$;