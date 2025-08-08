CREATE OR REPLACE PROCEDURE geolocation.sp_load_contacts_to_check(p_schema_name VARCHAR)
LANGUAGE plpgsql
AS $$
BEGIN
    -- Set search path to the target schema
    EXECUTE 'SET search_path TO ' || quote_ident(p_schema_name);

    -- Insert records from contacts into addresses_to_check if not already present
    INSERT INTO geolocation.addresses_to_check (
        schema_name,
        contact_id,
        address,
        city,
        state,
        zip
    )
    SELECT
        p_schema_name,
        contact_id,
        address_1,
        city,
        state,
        zip
    FROM contacts
    WHERE address_1 IS NOT NULL
    AND TRIM(address_1) <> ''
    AND city IS NOT NULL
    AND TRIM(city) <> ''
    AND state IS NOT NULL
    AND TRIM(state) <> ''
    AND NOT EXISTS (
        SELECT 1
        FROM geolocation.addresses_to_check ctc
        WHERE ctc.schema_name = schema_name
          AND ctc.contact_id = contacts.contact_id
    );

END;
$$;