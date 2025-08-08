CREATE OR REPLACE PROCEDURE vault.sp_load_contacts_emails_from_sales(schema_name VARCHAR)
 LANGUAGE plpgsql
AS $$

BEGIN

    -- Choose schema
    EXECUTE 'SET search_path TO ' || schema_name;

    -- Build email list from sales table. Filter by given schema based on tenants
    WITH email_list AS (
        SELECT 
            t.dealer_id || '-' || CAST (customer_number AS VARCHAR) AS contact_id,
            email_1 AS email
        FROM vault.sales s
        JOIN bocore.tenants t ON LEFT(s.vendor_dealer_id, 8) = t.dealervault_id
        WHERE email_1 IS NOT NULL
        AND TRIM(email_1) != ''
        AND t.schema = schema_name
        AND s.date_processed IS NULL
        AND customer_number IS NOT NULL

        UNION

        SELECT 
            t.dealer_id || '-' || CAST (customer_number AS VARCHAR) AS contact_id,
            email_2 AS email
        FROM vault.sales s
        JOIN bocore.tenants t ON LEFT(s.vendor_dealer_id, 8) = t.dealervault_id
        WHERE email_2 IS NOT NULL
        AND TRIM(email_2) != ''
        AND t.schema = schema_name
        AND s.date_processed IS NULL
        AND customer_number IS NOT NULL  

        UNION

        SELECT 
            t.dealer_id || '-' || CAST (customer_number AS VARCHAR) AS contact_id,
            email_3 AS email
        FROM vault.sales s 
        JOIN bocore.tenants t ON LEFT(s.vendor_dealer_id, 8) = t.dealervault_id
        WHERE email_3 IS NOT NULL
        AND TRIM(email_3) != ''
        AND t.schema = schema_name
        AND s.date_processed IS NULL
        AND customer_number IS NOT NULL
    )
    
    -- Insert email list into temp table
    SELECT DISTINCT contact_id, email
    INTO TEMP TABLE email_list_temp
    FROM email_list
    WHERE contact_id IS NOT NULL
    AND email IS NOT NULL
    AND TRIM(email) != '';

    -- Insert email list into emails table, if not already exists
    INSERT INTO emails (contact_id, email)
    SELECT pl.contact_id, pl.email
    FROM email_list_temp pl
    LEFT JOIN emails p ON pl.contact_id = p.contact_id AND pl.email = p.email
    WHERE p.contact_id IS NULL;

    -- Drop temp table
    DROP TABLE email_list_temp;        
END;
$$
