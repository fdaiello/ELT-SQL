CREATE OR REPLACE PROCEDURE vault.sp_load_contacts_from_sales_cobuyers(schema_name VARCHAR)
LANGUAGE plpgsql
AS $$
BEGIN

    -- Choose schema
    EXECUTE 'SET search_path TO ' || schema_name;

    -- Step 1: Create a temporary table to store the source data
    CREATE TEMP TABLE temp_contacts AS
    SELECT 
        t.dealer_id || '-' || CAST(co_buyer_customer_number AS VARCHAR) AS contact_id,
        t.dealer_id AS dealer_id,
        co_buyer_full_name AS name,
        co_buyer_first_name AS first_name,
        co_buyer_last_name AS last_name,
        co_buyer_address_line_1 AS address_line_1,
        co_buyer_address_line_2 AS address_line_2,
        co_buyer_city AS city,
        co_buyer_state AS state,
        co_buyer_zip AS zip,
        vin,
        CASE 
            WHEN year < 1000 THEN 
                CASE 
                    WHEN year <= (EXTRACT(YEAR FROM CURRENT_DATE) % 100) + 1 THEN 2000 + year
                    ELSE 1900 + year
                END
            ELSE year
        END AS year,
        make,
        model,
        opt_out,
        block_phone,
        block_email,
        co_buyer_individual_business_flag AS individual_business_flag
    FROM vault.sales s
    JOIN bocore.tenants t ON LEFT(s.vendor_dealer_id, 8) = t.dealervault_id
    WHERE t.schema = schema_name
    AND s.date_processed IS NULL
    AND co_buyer_customer_number IS NOT NULL
      QUALIFY ROW_NUMBER() OVER (
      PARTITION BY contact_id
      ORDER BY delivery_date DESC
    ) = 1;

    -- Step 3: Use a MERGE statement to handle both INSERT and UPDATE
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
            block_phone = source.block_phone,
            block_email = source.block_email,
            individual_business_flag = source.individual_business_flag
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
            block_phone,
            block_email,
            individual_business_flag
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
            source.block_phone,
            source.block_email,
            source.individual_business_flag
        );

    -- Step 4: Drop the temporary table
    DROP TABLE temp_contacts;

END;
$$;