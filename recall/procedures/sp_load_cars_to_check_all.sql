CREATE OR REPLACE PROCEDURE recall.sp_load_cars_to_check_all()
LANGUAGE plpgsql
AS $$
DECLARE
    rec RECORD;
BEGIN
    -- Truncate the target table
    TRUNCATE TABLE recall.cars_to_check;
    
    -- Loop through each distinct schema in bocore.tenants
    FOR rec IN
        SELECT DISTINCT schema AS schema_name
        FROM bocore.tenants
        WHERE schema IS NOT NULL
        ORDER BY schema
    LOOP
        RAISE NOTICE 'Processing schema: %', rec.schema_name;
        
        -- Call the procedure for each schema
        CALL recall.sp_load_cars_to_check(rec.schema_name);
        
        RAISE NOTICE 'Completed processing schema: %', rec.schema_name;
    END LOOP;
    
    RAISE NOTICE 'recall.sp_load_cars_to_check_all completed for all schemas';
END;
$$;