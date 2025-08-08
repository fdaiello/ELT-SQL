CREATE OR REPLACE PROCEDURE dg1_crm.sp_merge_leads()
LANGUAGE plpgsql
AS $$
BEGIN
    -- Log the start of the procedure
    RAISE NOTICE 'Starting sp_merge_leads procedure - DG1-CRM >> LUTHER';

    SET search_path TO dg1_crm;

    -- Create a temporary table to hold the selected data
    CREATE TEMP TABLE temp_leads AS
    WITH ranked_emails AS (
        SELECT 
            e.customer_id,
            e.email_address
        FROM emails e
        QUALIFY ROW_NUMBER() OVER (PARTITION BY e.customer_id ORDER BY e.is_primary DESC) = 1
    ),
    ranked_phones AS (
        SELECT 
            p.customer_id,
            p.phone_number
        FROM phones p
        QUALIFY ROW_NUMBER() OVER (PARTITION BY p.customer_id ORDER BY p.is_primary DESC) = 1
    )
    SELECT 
        CAST(o.id AS bigint) AS lead_id,
        t.dealer_id as dealer_id,
        t.dealership_name as dealer_name,
        c.first_name as firstname,
        c.last_name as lastname,
        re.email_address AS email,
        rp.phone_number AS phone,
        s3.full_name AS primary_salesperson,
        TO_DATE(LEFT(o.created_at, 10), 'YYYY-MM-DD') AS date_in,
        NULL AS up_type,
        s.name AS status,
        s2.name AS source,
        NULL AS substatus,
        p2.vin AS voi_vin_1,
        p2.stock_number AS voi_stocknum_1,
        p2.condition AS voi_newused_1,
        CASE 
            WHEN p2.year ~ '^[0-9]+$' THEN CAST(p2.year AS bigint)
            ELSE NULL
        END AS voi_year_1,
        p2.make AS voi_make_1,
        p2.model AS voi_model_1,
        o.updated_at AS opportunity_updated_at,
        sc.status AS closed_status
    FROM opportunities o
    LEFT JOIN customers c ON o.customer_id = c.id
    LEFT JOIN accounts a ON c.crm_account_id = a.id
    LEFT JOIN locations l ON a.location_id = l.id
    LEFT JOIN ranked_emails re ON c.id = re.customer_id
    LEFT JOIN ranked_phones rp ON c.id = rp.customer_id
    LEFT JOIN status s ON o.current_status_id = s.status_id
    LEFT JOIN sources s2 ON o.source_id = s2.source_id
    LEFT JOIN products p2 ON o.current_product_id = p2.id
    LEFT JOIN salespeople s3 ON o.current_salesperson_id = s3.id
    LEFT JOIN bocore.dealership_data_services dds ON dds.service_id = l.id AND dds.service_name = 'FOUR_EYES'
    LEFT JOIN bocore.tenants t ON t.dealer_id = dds.dealership_id
    LEFT JOIN status_closed sc ON s.name = sc.status
    WHERE 
        t.dealer_id IS NOT NULL AND     -- matches to a dealer
        o.date_processed IS NULL;       -- opportunity is unprocessed

    -- Merge the data from the temporary table into the leads table
    BEGIN
        -- Update existing records in the leads table
        UPDATE dg1.leads
        SET
            dealer_id = temp_leads.dealer_id,
            dealer_name = temp_leads.dealer_name,
            firstname = temp_leads.firstname,
            lastname = temp_leads.lastname,
            email = temp_leads.email,
            phone = temp_leads.phone,
            primary_salesperson = temp_leads.primary_salesperson,
            date_in = temp_leads.date_in,
            up_type = temp_leads.up_type,
            status = temp_leads.status,
            source = temp_leads.source,
            substatus = temp_leads.substatus,
            voi_stocknum_1 = temp_leads.voi_stocknum_1,
            voi_vin_1 = temp_leads.voi_vin_1,
            voi_newused_1 = temp_leads.voi_newused_1,
            voi_year_1 = temp_leads.voi_year_1,
            voi_make_1 = temp_leads.voi_make_1,
            voi_model_1 = temp_leads.voi_model_1,
            updated_at = CURRENT_TIMESTAMP,
            date_close = CASE WHEN temp_leads.closed_status IS NOT NULL THEN temp_leads.opportunity_updated_at ELSE dg1.leads.date_close END
        FROM temp_leads
        WHERE dg1.leads.lead_id = temp_leads.lead_id
        AND (temp_leads.firstname IS NOT NULL OR temp_leads.lastname IS NOT NULL OR temp_leads.email IS NOT NULL OR temp_leads.phone IS NOT NULL);

        -- Insert new records into the leads table
        INSERT INTO dg1.leads (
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
            up_type,
            status,
            source,
            substatus,
            voi_stocknum_1,
            voi_vin_1,
            voi_newused_1,
            voi_year_1,
            voi_make_1,
            voi_model_1,
            created_at,
            date_close
        )
        SELECT 
            temp_leads.lead_id,
            temp_leads.lead_id as opportunityid,
            temp_leads.dealer_id,
            temp_leads.dealer_name,
            temp_leads.firstname,
            temp_leads.lastname,
            temp_leads.email,
            temp_leads.phone,
            temp_leads.primary_salesperson,
            temp_leads.date_in,
            temp_leads.up_type,
            temp_leads.status,
            temp_leads.source,
            temp_leads.substatus,
            temp_leads.voi_stocknum_1,
            temp_leads.voi_vin_1,
            temp_leads.voi_newused_1,
            temp_leads.voi_year_1,
            temp_leads.voi_make_1,
            temp_leads.voi_model_1,
            CURRENT_TIMESTAMP,
            CASE WHEN temp_leads.closed_status IS NOT NULL THEN temp_leads.opportunity_updated_at ELSE NULL END
        FROM temp_leads
        LEFT JOIN dg1.leads l ON l.lead_id = temp_leads.lead_id
        WHERE l.lead_id IS NULL
        AND (temp_leads.firstname IS NOT NULL OR temp_leads.lastname IS NOT NULL OR temp_leads.email IS NOT NULL OR temp_leads.phone IS NOT NULL);

        -- Mark source as processed
        UPDATE opportunities
        SET date_processed = CURRENT_DATE
        WHERE CAST(id AS bigint) IN (SELECT lead_id FROM temp_leads);
    END;

    DROP TABLE temp_leads;

    RAISE NOTICE 'Completed sp_merge_leads procedure - DG1-CRM >> LUTHER';
END;
$$;