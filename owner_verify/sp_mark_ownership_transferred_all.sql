CREATE OR REPLACE PROCEDURE owner_verify.sp_mark_ownership_transferred_all()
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
        RAISE NOTICE 'owner_verify.sp_mark_ownership_transferred() - Processing schema: (%)', rec.schema;
        
        -- Call procedure to mark ownership transferred for the current schema
        CALL owner_verify.sp_mark_ownership_transferred(rec.schema);

        -- Print the schema name to the console
        RAISE NOTICE 'owner_verify.sp_mark_ownership_transferred() - Finished processing schema: (%)', rec.schema;
    END LOOP;

END;
$$