CREATE OR REPLACE PROCEDURE eleads.sp_load_appointments(schema_name character varying(256))
LANGUAGE plpgsql
AS $$

BEGIN

    -- Log the start of the procedure
    RAISE NOTICE 'Starting sp_load_appointments for %', schema_name;

    -- Choose schema
    EXECUTE 'SET search_path TO ' || schema_name;

    -- Merge new records into the appointments table
    MERGE INTO appointments
    USING (
        SELECT 
            eleadid || 'D' || appt_date AS appointment_id,
            CAST(NULL AS DATE) AS create_date,
            TO_DATE(appt_date, 'YYYY-MM-DD') AS appointment_date,
            appt_time AS appointment_time,
            t.dealer_id AS dealer_id,
            eleadid AS lead_id,
            'eLeads appt' AS appointment_type,
            '' AS vin,
            confirmedby
        FROM eleads.appt e
        JOIN bocore.tenants t ON e.companyid = t.eleads_companyid
        WHERE t.schema = schema_name
        AND date_processed IS NULL
    ) AS source
    ON appointments.appointment_id = source.appointment_id
    AND appointments.dealer_id = source.dealer_id
    WHEN MATCHED THEN
        UPDATE SET
            create_date = source.create_date,
            appointment_date = source.appointment_date,
            appointment_time = source.appointment_time,
            dealer_id = source.dealer_id,
            appointment_type = source.appointment_type,
            vin = source.vin,
            service_advisor_name = source.confirmedby
    WHEN NOT MATCHED THEN
        INSERT (
            appointment_id,
            create_date,
            appointment_date,
            appointment_time,
            dealer_id,
            lead_id,
            appointment_type,
            vin,
            service_advisor_name
        )
        VALUES (
            source.appointment_id,
            source.create_date,
            source.appointment_date,
            source.appointment_time,
            source.dealer_id,
            source.lead_id,
            source.appointment_type,
            source.vin,
            confirmedby
        );

END;
$$;