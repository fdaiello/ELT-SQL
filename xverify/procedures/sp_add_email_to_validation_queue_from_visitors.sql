CREATE OR REPLACE PROCEDURE xverify.sp_add_email_to_validation_queue_from_visitors(schema_name VARCHAR)
AS $$
DECLARE
    inserted_count INT;
BEGIN
    -- Log: Start of procedure
    RAISE INFO 'Starting procedure sp_add_email_to_validation_queue_from_visitors for schema: %', schema_name;

    -- Choose schema
    EXECUTE 'SET search_path TO ' || schema_name;

    -- Insert visitors from visitors where is_email_valid is NULL
    -- and are not already present in xverify.visitors_to_validate
    INSERT INTO xverify.emails_to_validate (email)
    SELECT DISTINCT v.email
    FROM visitors v
    LEFT JOIN xverify.emails_to_validate ev
    ON v.email = ev.email
    WHERE v.is_email_valid IS NULL
      AND ev.email IS NULL
      AND v.email IS NOT NULL
      AND v.email != '';

    -- Get the number of rows inserted
    GET DIAGNOSTICS inserted_count = ROW_COUNT;

    -- Log: Number of rows inserted
    RAISE INFO 'Inserted % rows from Visitors into emails_to_validate', inserted_count;

EXCEPTION
    WHEN OTHERS THEN
        -- Log: Error message
        RAISE EXCEPTION 'An error occurred: %', SQLERRM;
END;
$$ LANGUAGE plpgsql;