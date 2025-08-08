CREATE OR REPLACE PROCEDURE geolocation.sp_update_contacts_lat_long(p_schema_name character varying(256))
 LANGUAGE plpgsql
AS $$
BEGIN
    -- Set search path to the target schema
    EXECUTE 'SET search_path TO ' || quote_ident(p_schema_name);

    -- Update contacts with latitude and longitude from addresses_checked where processed_at is null
    UPDATE contacts c
    SET
        latitude = ac.latitude,
        longitude = ac.longitude
    FROM geolocation.addresses_checked ac
    WHERE ac.schema_name = p_schema_name
      AND ac.contact_id is not null
      AND ac.contact_id != ''
      AND ac.contact_id = c.contact_id
      AND ac.processed_at IS NULL;

    -- Mark processed records in addresses_checked
    UPDATE geolocation.addresses_checked
    SET processed_at = CURRENT_TIMESTAMP
    WHERE schema_name = p_schema_name
      AND contact_id is not null
      AND contact_id != ''
      AND processed_at IS NULL;
END;
$$
