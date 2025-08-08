CREATE OR REPLACE PROCEDURE vault.sp_load_contacts_from_services(schema_name VARCHAR) 
LANGUAGE plpgsql AS $$ 
BEGIN 

    -- Log the start of the procedure
    RAISE NOTICE 'Starting sp_load_contacts_from_services for %', schema_name;

    -- Set context to the current schema
    EXECUTE 'SET search_path TO ' || schema_name;

    -- Create a temporary table for the most recent copy of each customer's contact
    CREATE TEMP TABLE temp_contacts AS
    SELECT 
        t.dealer_id || '-' || CAST(s.customer_number AS VARCHAR) AS contact_id,
        t.dealer_id AS dealer_id,
        s.full_name AS name,
        s.first_name,
        s.last_name,
        s.address_line_1,
        s.address_line_2,
        s.city,
        s.state,
        s.zip,
        s.vin,
        CASE 
            WHEN year < 1000 THEN 
                CASE 
                    WHEN year <= (EXTRACT(YEAR FROM CURRENT_DATE) % 100) + 1 THEN 2000 + year
                    ELSE 1900 + year
                END
            ELSE year
        END AS year,
        s.make,
        s.model,
        s.opt_out,
        s.block_email,
        s.block_phone,
        s.individual_business_flag
    FROM vault.services s
    JOIN bocore.tenants t ON LEFT(s.vendor_dealer_id, 8) = t.dealervault_id
    WHERE t.schema = schema_name
    AND s.date_processed IS NULL
    AND s.customer_number IS NOT NULL
    QUALIFY ROW_NUMBER() OVER (
      PARTITION BY contact_id
      ORDER BY TO_DATE(close_date, 'MM/DD/YYYY') DESC
    ) = 1;

    -- Use a MERGE statement to handle both INSERT and UPDATE
    MERGE INTO contacts
    USING temp_contacts AS source
    ON contacts.contact_id = source.contact_id
    WHEN MATCHED THEN
        UPDATE SET
            dealer_id = source.dealer_id,
            name = source.name,
            first_name = source.first_name,
            last_name = source.last_name,
            address_1 = source.address_line_1,
            address_2 = source.address_line_2,
            city = source.city,
            state = source.state,
            zip = source.zip,
            vin = source.vin,
            year = source.year,
            make = source.make,
            model = source.model,
            opt_out = source.opt_out,
            block_email = source.block_email,
            block_phone = source.block_phone,
            individual_business_flag = source.individual_business_flag,
            updated_at = CURRENT_TIMESTAMP
    WHEN NOT MATCHED THEN
        INSERT (
            contact_id,
            dealer_id,
            name,
            first_name,
            last_name,
            address_1,
            address_2,
            city,
            state,
            zip,
            vin,
            year,
            make,
            model,
            opt_out,
            block_email,
            block_phone,
            individual_business_flag,
            created_at
        )
        VALUES (
            source.contact_id,
            source.dealer_id,
            source.name,
            source.first_name,
            source.last_name,
            source.address_line_1,
            source.address_line_2,
            source.city,
            source.state,
            source.zip,
            source.vin,
            source.year,
            source.make,
            source.model,
            source.opt_out,
            source.block_email,
            source.block_phone,
            source.individual_business_flag,
            CURRENT_TIMESTAMP
        );

    -- Drop the temporary table
    DROP TABLE temp_contacts;

    -- Log the completion of the procedure
    RAISE NOTICE 'Completed sp_load_contacts_from_services for %', schema_name;

END;
$$;