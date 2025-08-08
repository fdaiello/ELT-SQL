CREATE OR REPLACE PROCEDURE vault.sp_process_appointments(schema_name VARCHAR)
LANGUAGE plpgsql
AS $$
BEGIN
    -- Log the start of the procedure
    RAISE NOTICE 'Starting sp_process_appointments for schema: %', schema_name;

    -- Begin transaction
    BEGIN
        -- Call all the procedures that process appointment data
        CALL vault.sp_load_appointments(schema_name);
        RAISE NOTICE 'Completed sp_load_appointments for schema: %', schema_name;

        CALL vault.sp_load_contacts_from_appointments(schema_name);
        RAISE NOTICE 'Completed sp_load_contacts_from_appointments for schema: %', schema_name;

        CALL vault.sp_load_contacts_phones_from_appointments(schema_name);
        RAISE NOTICE 'Completed sp_load_contacts_phones_from_appointments for schema: %', schema_name;

        CALL vault.sp_load_contacts_emails_from_appointments(schema_name);
        RAISE NOTICE 'Completed sp_load_contacts_emails_from_appointments for schema: %', schema_name;

        -- Mark vault appointments records as processed
        UPDATE vault.service_appointments s
        SET date_processed = CURRENT_DATE
        FROM bocore.tenants t
        WHERE LEFT(s.vendor_dealer_id, 8) = t.dealervault_id
        AND date_processed IS NULL
        AND t.schema = schema_name;

        -- Complete message
        RAISE NOTICE 'Completed sp_process_appointments for schema: %', schema_name;
        
    EXCEPTION
        WHEN OTHERS THEN
            -- Rollback transaction in case of error
            ROLLBACK;
            RAISE EXCEPTION 'An error occurred in sp_process_appointments for schema: %: %', schema_name, SQLERRM;
    END;
END;
$$;