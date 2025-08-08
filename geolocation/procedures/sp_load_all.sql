CREATE OR REPLACE PROCEDURE geolocation.sp_load_all()
LANGUAGE plpgsql
AS $$

DECLARE
    rec RECORD;
BEGIN
    RAISE NOTICE 'geolocation.sp_load_all started';

    BEGIN
        -- Wrap the SELECT statement in an EXCEPTION block to catch errors
        FOR rec IN
            SELECT DISTINCT schema
            FROM bocore.tenants
            WHERE schema IS NOT NULL
            ORDER BY schema
        LOOP
            BEGIN
                RAISE NOTICE 'Processing schema: (%)', rec.schema;

                CALL geolocation.sp_load_contacts_to_check(rec.schema);
                CALL geolocation.sp_load_dealers_to_check(rec.schema);
                CALL geolocation.sp_update_contacts_lat_long(rec.schema);
                CALL geolocation.sp_update_dealers_lat_long(rec.schema);

            EXCEPTION WHEN OTHERS THEN
                RAISE WARNING 'Error processing schema %: %', rec.schema, SQLERRM;
            END;
        END LOOP;

    EXCEPTION WHEN OTHERS THEN
        -- Log errors in the SELECT statement
        RAISE WARNING 'Error selecting from bocore.tenants: %', SQLERRM;
    END;

    RAISE NOTICE 'Finished procedure geolocation.sp_load_all';
END;
$$;