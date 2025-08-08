CREATE OR REPLACE PROCEDURE vault.sp_process_sales(schema_name VARCHAR)
LANGUAGE plpgsql
AS $$
BEGIN
    -- Log the start of the procedure
    RAISE NOTICE 'Starting sp_process_sales for schema: %', schema_name;

    -- Begin transaction
    BEGIN
        -- Call all the procedures that process sale data
        CALL vault.sp_load_sales(schema_name);
        RAISE NOTICE 'Completed sp_load_sales for schema: %', schema_name;

        CALL vault.sp_load_contacts_from_sales(schema_name);
        RAISE NOTICE 'Completed sp_load_contacts_from_sales for schema: %', schema_name;

        CALL vault.sp_load_contacts_from_sales_cobuyers(schema_name);
        RAISE NOTICE 'Completed sp_load_contacts_from_sales_cobuyers for schema: %', schema_name;

        CALL vault.sp_load_contacts_phones_from_sales(schema_name);
        RAISE NOTICE 'Completed sp_load_contacts_phones_from_sales for schema: %', schema_name;

        CALL vault.sp_load_contacts_emails_from_sales(schema_name);
        RAISE NOTICE 'Completed sp_load_contacts_emails_from_sales for schema: %', schema_name;

        -- Mark vault sales records as processed
        UPDATE vault.sales s
        SET date_processed = CURRENT_DATE
        FROM bocore.tenants t
        WHERE LEFT(s.vendor_dealer_id, 8) = t.dealervault_id
        AND date_processed IS NULL
        AND t.schema = schema_name;

        -- Completed message
        RAISE NOTICE 'Completed sp_process_sales for schema: %', schema_name;
    EXCEPTION
        WHEN OTHERS THEN
            -- Rollback transaction in case of error
            ROLLBACK;
            RAISE EXCEPTION 'An error occurred in sp_process_sales for schema: %: %', schema_name, SQLERRM;
    END;
END;
$$;