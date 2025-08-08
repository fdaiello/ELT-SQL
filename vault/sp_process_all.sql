CREATE OR REPLACE PROCEDURE vault.sp_process_all()
 LANGUAGE plpgsql
AS $$

DECLARE
    rec RECORD;
BEGIN

    -- Declare a cursor to iterate over distinct schema names
    FOR rec IN
        SELECT DISTINCT schema
        FROM bocore.tenants
        WHERE schema IS NOT NULL
        ORDER BY schema
    LOOP
        -- Print the schema name to the console
        RAISE NOTICE 'Processing schema: (%)', rec.schema;
        
        -- Call the load procedures
        RAISE NOTICE 'sp_process_services (%)', rec.schema;
        CALL vault.sp_process_services(rec.schema);

        RAISE NOTICE 'sp_process_sales (%)', rec.schema;
        CALL vault.sp_process_sales(rec.schema);

        RAISE NOTICE 'sp_process_appointments (%)', rec.schema;
        CALL vault.sp_process_appointments(rec.schema);

        RAISE NOTICE 'sp_fix_makes (%)', rec.schema;
        CALL vault.sp_fix_makes(rec.schema);       

    END LOOP;

END;
$$