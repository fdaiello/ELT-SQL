CREATE OR REPLACE PROCEDURE eleads.sp_process_all()
 LANGUAGE plpgsql
AS $$

DECLARE
    rec RECORD;
BEGIN

    -- Print starting message to the console
    RAISE NOTICE 'Starting eleads.sp_process_all';

    -- Declare a cursor to iterate over distinct schema names
    FOR rec IN
        SELECT DISTINCT schema
        FROM bocore.tenants
        WHERE schema IS NOT NULL
        AND eleads_companyid IS NOT NULL
        ORDER BY schema
    LOOP
        -- Print the schema name to the console
        RAISE NOTICE 'Processing schema: (%)', rec.schema;
        
        -- Call the procedures
        RAISE NOTICE 'sp_process_appointments (%)', rec.schema;
        CALL eleads.sp_process_appointments(rec.schema);

        RAISE NOTICE 'sp_load_leads (%)', rec.schema;
        CALL eleads.sp_load_leads(rec.schema);

        RAISE NOTICE 'sp_load_quotes (%)', rec.schema;
        CALL eleads.sp_load_quotes(rec.schema);        

        RAISE NOTICE 'sp_load_activities (%)', rec.schema;
        CALL eleads.sp_load_activities(rec.schema);

        RAISE NOTICE 'sp_load_scheduled_activities (%)', rec.schema;
        CALL eleads.sp_load_scheduled_activities(rec.schema);

    END LOOP;

END;
$$