CREATE OR REPLACE PROCEDURE dg.sp_reload_score_all()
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
    LOOP
        -- Print the schema name to the console
        RAISE NOTICE 'Reload SCORE on contacts - Processing schema: (%)', rec_tenant.schema;
        
        -- Call the process procedure
        CALL dg.sp_reload_score(rec_tenant.schema);

    END LOOP;

END;
$$;