CREATE OR REPLACE PROCEDURE dg.sp_process_all()
 LANGUAGE plpgsql
AS $$

-- Denormalize DGx schema loading properties from other tables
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
        RAISE NOTICE 'dg.sp_process_all() - Processing schema: (%)', rec.schema;
        
        -- Set path
        EXECUTE 'SET search_path TO ' || rec.schema;

        -- Load all data
        CALL dg.sp_load_all(rec.schema);

    END LOOP;

    -- Log End
    RAISE NOTICE 'dg.sp_process_all() - Finished!';

END;
$$