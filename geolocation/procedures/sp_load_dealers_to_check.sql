CREATE OR REPLACE PROCEDURE geolocation.sp_load_dealers_to_check(p_schema_name VARCHAR)
LANGUAGE plpgsql
AS $$
BEGIN
    -- Set search path to the target schema
    EXECUTE 'SET search_path TO ' || quote_ident(p_schema_name);

    -- Insert records from dealers into addresses_to_check if not already present
    INSERT INTO geolocation.addresses_to_check (
        schema_name,
        dealer_id,
        address,
        city,
        state,
        zip
    )
    SELECT
        p_schema_name,
        dealer_id,
        address,
        city,
        state,
        zip
    FROM dealers
    WHERE address IS NOT NULL
    AND TRIM(address) <> ''
    AND NOT EXISTS (
        SELECT 1
        FROM geolocation.addresses_to_check ctc
        WHERE ctc.schema_name = schema_name
          AND ctc.dealer_id = dealers.dealer_id
    );

END;
$$;