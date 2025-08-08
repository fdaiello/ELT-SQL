CREATE OR REPLACE PROCEDURE pixl.sp_all_load()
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
        RAISE NOTICE '-> Processing schema: (%)', rec.schema;
        
        -- Call the load procedures
        RAISE NOTICE 'sp_visitors_load (%)', rec.schema;
        CALL pixl.sp_visitors_load(rec.schema);

        RAISE NOTICE 'sp_visitors_labels_load (%)', rec.schema;
        CALL pixl.sp_visitors_labels_load(rec.schema);

        RAISE NOTICE 'sp_pageviews_load (%)', rec.schema;
        CALL pixl.sp_pageviews_load(rec.schema);

        RAISE NOTICE 'sp_client_id_load (%)', rec.schema;
        CALL pixl.sp_client_id_load(rec.schema);

        UPDATE pixl.imports
        SET date_processed = CURRENT_TIMESTAMP
        WHERE date_processed IS NULL
        AND pixl_id IN (
            SELECT DISTINCT pixl_id
            FROM bocore.tenants
            WHERE schema = rec.schema
        );          

    END LOOP;

END;
$$
