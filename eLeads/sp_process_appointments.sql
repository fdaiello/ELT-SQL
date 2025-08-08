CREATE OR REPLACE PROCEDURE eleads.sp_process_appointments(schema_name character varying(256))
LANGUAGE plpgsql
AS $$
BEGIN
    -- Log the start of the procedure
    RAISE NOTICE 'Starting sp_process_appointments for % from eLeads', schema_name;

    -- Begin transaction
    BEGIN
        -- Call all the procedures that process appointment data
        CALL eleads.sp_load_appointments(schema_name);

        CALL eLeads.sp_load_leads_from_appointments(schema_name);

        -- Mark vault appointments records as processed
        UPDATE eleads.appt 
        SET date_processed = CURRENT_DATE
        WHERE date_processed IS NULL;

        -- Complete message
        RAISE NOTICE 'Completed sp_process_appointments for % from eLeads', schema_name;
    EXCEPTION
        WHEN OTHERS THEN
            -- Rollback transaction in case of error
            ROLLBACK;
            RAISE EXCEPTION 'An error occurred in sp_process_appointments for %: %', schema_name, SQLERRM;
    END;
END;
$$;