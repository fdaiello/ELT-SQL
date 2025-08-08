CREATE OR REPLACE PROCEDURE owner_verify.sp_add_vins_to_verify_from_services(target_schema VARCHAR)
LANGUAGE plpgsql
AS $$
BEGIN
    -- Set the search path to the target schema
    EXECUTE 'SET search_path TO ' || quote_ident(target_schema);

    -- Insert only the latest date_sold per vin, dealer_id, contact_id, including dealervault_id
    INSERT INTO owner_verify.vins_to_verify (vin, dealer_id, contact_id, schema, date, dealervault_id)
    SELECT
        s.vin,
        s.dealer_id,
        s.contact_id,
        target_schema AS schema,
        s.open_date AS date,
        dds.service_id AS dealervault_id
    FROM (
        SELECT
            vin,
            dealer_id,
            contact_id,
            open_date,
            ROW_NUMBER() OVER (
                PARTITION BY vin, dealer_id, contact_id
                ORDER BY open_date DESC
            ) AS rn
        FROM services
        WHERE ( is_vin_ownership_transferred OR is_vin_ownership_transferred IS NULL )
          AND vin IS NOT NULL
          AND vin <> ''
          AND dealer_id IS NOT NULL
          AND contact_id IS NOT NULL
    ) s
    LEFT JOIN owner_verify.vins_to_verify v
        ON s.vin = v.vin
        AND s.dealer_id = v.dealer_id
        AND s.contact_id = v.contact_id
        AND v.schema = target_schema
    LEFT JOIN bocore.dealership_data_services dds
        ON s.dealer_id = dds.dealership_id
        AND dds.service_name = 'DEALER_VAULT'
    WHERE s.rn = 1
      AND v.vin IS NULL
      AND dds.service_id IS NOT NULL;
END;
$$;