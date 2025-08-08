CREATE OR REPLACE PROCEDURE owner_verify.sp_process_verified_vins_all()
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
        RAISE NOTICE 'owner_verify.sp_process_verified_vins_all() - Processing schema: (%)', rec.schema;
        
        -- Call procedure to process vins to sales for the current schema
        CALL owner_verify.sp_process_verified_vins_sales(rec.schema);

        -- Call procedure to process vins to services for the current schema
        CALL owner_verify.sp_process_verified_vins_services(rec.schema);

        -- Call procedure to process vins to contacts for the current schema
        CALL owner_verify.sp_process_verified_vins_contacts(rec.schema);

        -- Mark VINs as processed in the vins_verified table
        UPDATE owner_verify.vins_verified vv
        SET processed_at = CURRENT_TIMESTAMP
        FROM owner_verify.vins_to_verify vtv
        WHERE vv.batch_id = vtv.batch_id
        AND vv.vin = vtv.vin
        AND vtv.schema = rec.schema
        AND vv.processed_at IS NULL;

        -- Print the schema name to the console
        RAISE NOTICE 'owner_verify.sp_process_verified_vins_all() - Finished processing schema: (%)', rec.schema;
    END LOOP;

END;
$$