CREATE OR REPLACE PROCEDURE dg4_crm.sp_merge_leads()
LANGUAGE plpgsql
AS $$
BEGIN
    -- Log the start of the procedure
    RAISE NOTICE 'Starting sp_merge_leads procedure - DG4-CRM >> DG4';

    -- Create a temporary table to hold the selected data
    CREATE TEMP TABLE temp_leads AS
    SELECT 
        'dg4_crm-' || md5(random()::text) AS lead_id,  -- Generate a unique key for lead_id
        NULL::BIGINT AS opportunityid,
        t.dealer_id,  -- Use dealer_id from bocore.tenants
        t.dealer_name AS dealer_name,
        l.first_name AS firstname,
        l.last_name AS lastname,
        l.email,
        COALESCE(l.cell_phone, l.daytime_phone, l.evening_phone) AS phone,  -- Use the first non-null phone number
        NULL AS primary_salesperson,
        CASE 
            WHEN l.lead_origination_date LIKE '%/%/% %:%' THEN TO_DATE(SPLIT_PART(l.lead_origination_date, ' ', 1), 'MM/DD/YYYY')
            ELSE NULL
        END AS date_in, 
        CASE 
            WHEN l.sold_date LIKE '%/%/%' THEN TO_DATE(LEFT(l.sold_date, 10), 'MM/DD/YYYY')
            ELSE NULL
        END AS date_close,
        NULL AS up_type,
        l.lead_source AS source,
        NULL AS subsource,
        l.lead_status AS status,
        l.lead_status_type AS substatus,
        NULL AS voi_stocknum_1,
        NULL AS voi_vin_1,
        NULL AS voi_newused_1,
        NULL::INT AS voi_year_1,
        l.make AS voi_make_1,
        l.model AS voi_model_1,
        NULL AS voi_stocknum_2,
        NULL AS voi_vin_2,
        NULL AS voi_newused_2,
        NULL::INT AS voi_year_2,
        NULL AS voi_make_2,
        NULL AS voi_model_2,
        NULL AS trade_vin,
        NULL::INT AS trade_year,
        NULL AS trade_make,
        NULL AS trade_model,
        NULL::INT AS trade_miles,
        NULL::BIGINT AS consumer_key
    FROM dg4_crm.leads l
    LEFT JOIN bocore.tenants t
    ON SPLIT_PART(l.dealer, ' ', 1) = SPLIT_PART(t.dealership_name, ' ', 1)
    AND SPLIT_PART(l.dealer, ' ', 2) = SPLIT_PART(t.dealership_name, ' ', 2)
    WHERE l.date_processed IS NULL;

    -- Merge the data from the temporary table into the leads table
    BEGIN
        -- Update existing records in the leads table
        UPDATE dg4.leads
        SET
            dealer_id = temp_leads.dealer_id,
            dealer_name = temp_leads.dealer_name,
            firstname = temp_leads.firstname,
            lastname = temp_leads.lastname,
            email = temp_leads.email,
            phone = temp_leads.phone,
            date_in = temp_leads.date_in,
            date_close = temp_leads.date_close,
            source = temp_leads.source,
            status = temp_leads.status,
            substatus = temp_leads.substatus,
            voi_make_1 = temp_leads.voi_make_1,
            voi_model_1 = temp_leads.voi_model_1,
            updated_at = CURRENT_TIMESTAMP
        FROM temp_leads
        WHERE dg4.leads.firstname = temp_leads.firstname
        AND dg4.leads.lastname = temp_leads.lastname
        AND dg4.leads.phone = temp_leads.phone
        AND dg4.leads.email = temp_leads.email;

        -- Insert new records into the leads table
        INSERT INTO dg4.leads (
            lead_id,
            opportunityid,
            dealer_id,
            dealer_name,
            firstname,
            lastname,
            email,
            phone,
            primary_salesperson,
            date_in,
            date_close,
            up_type,
            source,
            subsource,
            status,
            substatus,
            voi_stocknum_1,
            voi_vin_1,
            voi_newused_1,
            voi_year_1,
            voi_make_1,
            voi_model_1,
            voi_stocknum_2,
            voi_vin_2,
            voi_newused_2,
            voi_year_2,
            voi_make_2,
            voi_model_2,
            trade_vin,
            trade_year,
            trade_make,
            trade_model,
            trade_miles,
            consumer_key,
            created_at
        )
        SELECT 
            temp_leads.lead_id,
            temp_leads.opportunityid,
            temp_leads.dealer_id,
            temp_leads.dealer_name,
            temp_leads.firstname,
            temp_leads.lastname,
            temp_leads.email,
            temp_leads.phone,
            temp_leads.primary_salesperson,
            temp_leads.date_in,
            temp_leads.date_close,
            temp_leads.up_type,
            temp_leads.source,
            temp_leads.subsource,
            temp_leads.status,
            temp_leads.substatus,
            temp_leads.voi_stocknum_1,
            temp_leads.voi_vin_1,
            temp_leads.voi_newused_1,
            temp_leads.voi_year_1,
            temp_leads.voi_make_1,
            temp_leads.voi_model_1,
            temp_leads.voi_stocknum_2,
            temp_leads.voi_vin_2,
            temp_leads.voi_newused_2,
            temp_leads.voi_year_2,
            temp_leads.voi_make_2,
            temp_leads.voi_model_2,
            temp_leads.trade_vin,
            temp_leads.trade_year,
            temp_leads.trade_make,
            temp_leads.trade_model,
            temp_leads.trade_miles,
            temp_leads.consumer_key,
            CURRENT_TIMESTAMP
        FROM temp_leads
        LEFT JOIN dg4.leads l ON l.firstname = temp_leads.firstname
        AND l.lastname = temp_leads.lastname
        AND l.phone = temp_leads.phone
        AND l.email = temp_leads.email
        WHERE l.lead_id IS NULL;

    END;

    -- Drop the temporary table
    DROP TABLE temp_leads;

    -- Mark records as processed
    UPDATE dg4_crm.leads l
    SET date_processed = CURRENT_DATE
    WHERE date_processed IS NULL
    AND EXISTS (
        SELECT 1
        FROM bocore.tenants t
        WHERE SPLIT_PART(l.dealer, ' ', 1) = SPLIT_PART(t.dealership_name, ' ', 1)
        AND SPLIT_PART(l.dealer, ' ', 2) = SPLIT_PART(t.dealership_name, ' ', 2)
    );


    -- Log the end of the procedure
    RAISE NOTICE 'Completed sp_merge_leads procedure - DG4-CRM >> DG4';
EXCEPTION
    WHEN OTHERS THEN
        -- Rollback transaction in case of error
        ROLLBACK;
        RAISE EXCEPTION 'An error occurred in sp_merge_leads: %', SQLERRM;
END;
$$;