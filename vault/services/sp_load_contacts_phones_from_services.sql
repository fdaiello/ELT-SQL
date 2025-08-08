CREATE OR REPLACE PROCEDURE vault.sp_load_contacts_phones_from_services(schema_name VARCHAR)
 LANGUAGE plpgsql
AS $$

BEGIN

    -- Log the start of the procedure
    RAISE NOTICE 'Starting sp_load_contacts_phones_from_services for %', schema_name;

    -- Choose schema
    EXECUTE 'SET search_path TO ' || schema_name;

    -- Build phone list from services table. Filter by given schema based on tenants
    WITH phone_list AS (
        SELECT 
            (t.dealer_id || '-' || s.customer_number) AS contact_id,
            home_phone AS phone,
            'home' AS phone_type
        FROM vault.services s
        JOIN bocore.tenants t ON LEFT(s.vendor_dealer_id, 8) = t.dealervault_id
        WHERE home_phone IS NOT NULL
        AND TRIM(home_phone) != ''
        AND t.schema = schema_name
        AND s.date_processed IS NULL

        UNION

        SELECT 
            (t.dealer_id || '-' || s.customer_number) AS contact_id,
            cell_phone AS phone,
            'mobile' AS phone_type
        FROM vault.services s
        JOIN bocore.tenants t ON LEFT(s.vendor_dealer_id, 8) = t.dealervault_id
        WHERE cell_phone IS NOT NULL
        AND TRIM(cell_phone) != ''
        AND t.schema = schema_name
        AND s.date_processed IS NULL      

        UNION

        SELECT 
            (t.dealer_id || '-' || s.customer_number) AS contact_id,
            work_phone AS phone,
            'work' AS phone_type
        FROM vault.services s
        JOIN bocore.tenants t ON LEFT(s.vendor_dealer_id, 8) = t.dealervault_id
        WHERE work_phone IS NOT NULL
        AND TRIM(work_phone) != ''
        AND t.schema = schema_name
        AND s.date_processed IS NULL   
    )

    -- Insert phone list into temp table
    SELECT DISTINCT contact_id, phone, phone_type
    INTO TEMP TABLE phone_list_temp
    FROM phone_list
    WHERE phone IS NOT NULL
    AND TRIM(phone) != ''
    AND contact_id IS NOT NULL;

    -- Insert phone list into phones table, if not already exists
    INSERT INTO phones (contact_id, phone, phone_type)
    SELECT pl.contact_id, pl.phone, pl.phone_type
    FROM phone_list_temp pl
    LEFT JOIN phones p ON pl.contact_id = p.contact_id AND pl.phone = p.phone
    WHERE p.contact_id IS NULL;

    -- Drop temp table
    DROP TABLE phone_list_temp; 

    END ;
    $$