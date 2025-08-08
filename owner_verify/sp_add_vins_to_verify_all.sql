CREATE OR REPLACE PROCEDURE owner_verify.sp_add_vins_to_verify_all()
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
        RAISE NOTICE 'owner_verify.sp_add_vins_to_verify_all() - Processing schema: (%)', rec.schema;
        
        -- Call procedure to get vins to verify from sales for the current schema
        CALL owner_verify.sp_add_vins_to_verify_from_sales(rec.schema);

        -- Call procedure to get vins to verify from services for the current schema
        CALL owner_verify.sp_add_vins_to_verify_from_services(rec.schema);

        -- Print the schema name to the console
        RAISE NOTICE 'owner_verify.sp_add_vins_to_verify_all() - Finished processing schema: (%)', rec.schema;
    END LOOP;

END;
$$