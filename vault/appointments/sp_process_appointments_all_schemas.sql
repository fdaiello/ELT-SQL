CREATE OR REPLACE PROCEDURE vault.sp_process_appointments_all_schemas()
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
        RAISE NOTICE 'Processing schema: (%)', rec_tenant.schema;
        
        -- Call the process procedure
        CALL vault.sp_process_appointments(rec_tenant.schema);

    END LOOP;

END;
$$;