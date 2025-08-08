CREATE OR REPLACE PROCEDURE eleads.sp_load_leads_from_appointments(schema_name character varying(256))
LANGUAGE plpgsql
AS $$

BEGIN

    -- Log the start of the procedure
    RAISE NOTICE 'Starting sp_load_leads_from_appointments for %', schema_name;

    -- Choose schema
    EXECUTE 'SET search_path TO ' || schema_name;

    -- Merge new records into the contacts table
    MERGE INTO leads
    USING (
        SELECT 
            dealer_id,
            lead_id,
            opportunityid,
            first_name,
            last_name,
            phone,
            email
        FROM (
            SELECT 
                CAST(t.dealer_id AS VARCHAR) AS dealer_id,
                c.eleadid as lead_id,
                c.firstname AS first_name,
                c.lastname AS last_name,
                cellphone AS phone,
                email,
                opportunityid,
                ROW_NUMBER() OVER (PARTITION BY c.eleadid ORDER BY appt_date DESC) AS rn
            FROM eleads.appt e
            JOIN bocore.tenants t ON e.companyid = t.eleads_companyid
            JOIN eleads.customers c ON e.eleadid = c.eleadid
            WHERE t.schema = schema_name
            AND date_processed IS NULL
        ) subquery
        WHERE rn = 1
    ) AS source
    ON leads.lead_id = source.lead_id
    AND leads.opportunityid = source.opportunityid
    WHEN MATCHED THEN
        UPDATE SET
            firstname = source.first_name,
            lastname = source.last_name,
            phone = source.phone,
            email = source.email
    WHEN NOT MATCHED THEN
        INSERT (
            dealer_id,
            lead_id,
            firstname,
            lastname,
            phone,
            email
        )
        VALUES (
            source.dealer_id,
            source.lead_id,
            source.first_name,
            source.last_name,
            source.phone,
            source.email
        );

END;
$$;