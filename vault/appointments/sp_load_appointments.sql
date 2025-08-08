CREATE OR REPLACE PROCEDURE vault.sp_load_appointments(schema_name character varying(256))
LANGUAGE plpgsql
AS $$
BEGIN

    -- Log the start of the procedure
    RAISE NOTICE 'Starting sp_load_appointments for %', schema_name;

    -- Choose schema
    EXECUTE 'SET search_path TO ' || schema_name;

    -- Step 1: Create a temporary table to store the source data
    CREATE TEMP TABLE temp_appointments AS
    SELECT 
        t.dealer_id || '-' || appointment_number AS appointment_id,
        CASE 
            WHEN appointment_create_date != '' THEN TO_DATE(NULLIF(appointment_create_date, ''), 'MM/DD/YYYY')
            ELSE NULL
        END AS appointment_create_date,
        CASE 
            WHEN appointment_date != '' THEN TO_DATE(NULLIF(appointment_date, ''), 'MM/DD/YYYY')
            ELSE NULL
        END AS appointment_date,
        TRY_CAST(appointment_time AS time) as appointment_time,
        'Service' AS appointment_type,
        operation_code_description,
        vin,
        t.dealer_id AS dealer_id,
        t.dealer_id || '-' || customer_number AS contact_id,
        year,
        make,
        model,
        TRY_CAST(REPLACE(appointment_mileage, ',', '') AS bigint) AS appointment_mileage,
        vin_explosion_transmission_type,
        vin_explosion_fuel_type,
        delivery_mileage,
        service_advisor_number,
        service_advisor_name
    FROM vault.service_appointments s
    JOIN bocore.tenants t ON LEFT(s.vendor_dealer_id, 8) = t.dealervault_id
    WHERE t.schema = schema_name
    AND s.date_processed IS NULL;

    -- Step 2: Use a MERGE statement to handle both INSERT and UPDATE
    MERGE INTO appointments
    USING temp_appointments AS source
    ON appointments.appointment_id = source.appointment_id
    WHEN MATCHED THEN
        UPDATE SET
            contact_id = source.contact_id,
            create_date = source.appointment_create_date,
            appointment_date = source.appointment_date,
            appointment_time = source.appointment_time,
            operation_code_description = source.operation_code_description,
            vin = source.vin,
            year = source.year,
            make = source.make,
            model = source.model,
            appointment_mileage = source.appointment_mileage,
            vin_explosion_transmission_type = source.vin_explosion_transmission_type,
            vin_explosion_fuel_type = source.vin_explosion_fuel_type,
            delivery_mileage = source.delivery_mileage,
            service_advisor_number = source.service_advisor_number,
            service_advisor_name = source.service_advisor_name
    WHEN NOT MATCHED THEN
        INSERT (
            appointment_id,
            create_date,
            appointment_date,
            appointment_time,
            operation_code_description,
            appointment_type,
            vin,
            dealer_id,
            contact_id,
            year,
            make,
            model,
            appointment_mileage,
            vin_explosion_transmission_type,
            vin_explosion_fuel_type,
            delivery_mileage,
            service_advisor_number,
            service_advisor_name
        )
        VALUES (
            source.appointment_id,
            source.appointment_create_date,
            source.appointment_date,
            source.appointment_time,
            source.operation_code_description,
            source.appointment_type,
            source.vin,
            source.dealer_id,
            source.contact_id,
            source.year,
            source.make,
            source.model,
            source.appointment_mileage,
            source.vin_explosion_transmission_type,
            source.vin_explosion_fuel_type,
            source.delivery_mileage,
            source.service_advisor_number,
            source.service_advisor_name
        );

    -- Step 3: Update contacts table based on temp_appointments
    UPDATE contacts
    SET
        vin = temp_appointments.vin,
        year = temp_appointments.year,
        make = temp_appointments.make,
        model = temp_appointments.model,
        is_vin_ownership_transferred = FALSE
    FROM temp_appointments
    WHERE contacts.contact_id = temp_appointments.contact_id;

    -- Drop the temporary table
    DROP TABLE temp_appointments;

    -- Log the completion of the procedure
    RAISE NOTICE 'Completed sp_load_appointments for %', schema_name;

END;
$$;