CREATE OR REPLACE PROCEDURE owner_verify.sp_mark_ownership_transferred(schema_name VARCHAR)
LANGUAGE plpgsql
AS $$
BEGIN
    -- Set the search path to the informed schema
    EXECUTE 'SET search_path TO ' || quote_ident(schema_name);

    -- Create a temporary table with the latest contact_id per VIN
    CREATE TEMP TABLE latest_ownership AS
    SELECT VIN, contact_id
    FROM (
        SELECT
            VIN,
            contact_id,
            event_date,
            ROW_NUMBER() OVER (PARTITION BY VIN ORDER BY event_date DESC) AS rn
        FROM (
            SELECT VIN, contact_id, service_date AS event_date FROM services
            WHERE is_vin_ownership_transferred = false OR is_vin_ownership_transferred IS NULL

            UNION ALL

            SELECT VIN, contact_id, date_sold AS event_date FROM sales
            WHERE is_vin_ownership_transferred = false OR is_vin_ownership_transferred IS NULL
        ) all_events
    ) ranked
    WHERE rn = 1;

    -- Update contacts table using a join
    UPDATE contacts
    SET is_vin_ownership_transferred = true
    FROM latest_ownership lo
    WHERE contacts.VIN = lo.VIN
    AND contacts.contact_id <> lo.contact_id
    AND ( contacts.is_vin_ownership_transferred = false OR contacts.is_vin_ownership_transferred IS NULL );

    -- Update sales table using a join
    UPDATE sales
    SET is_vin_ownership_transferred = true
    FROM latest_ownership lo
    WHERE sales.VIN = lo.VIN
    AND sales.contact_id <> lo.contact_id
    AND ( sales.is_vin_ownership_transferred = false OR sales.is_vin_ownership_transferred IS NULL );

    -- Update services table using a join
    UPDATE services
    SET is_vin_ownership_transferred = true
    FROM latest_ownership lo
    WHERE services.VIN = lo.VIN
    AND services.contact_id <> lo.contact_id
    AND ( services.is_vin_ownership_transferred = false OR services.is_vin_ownership_transferred IS NULL );

    -- Drop the temp table
    DROP TABLE latest_ownership;
END;
$$;