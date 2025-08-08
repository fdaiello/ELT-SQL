CREATE OR REPLACE PROCEDURE xverify.sp_add_email_to_validation_queue_from_contacts(schema_name VARCHAR)
AS $$
DECLARE
    inserted_count INT;
BEGIN
    -- Log: Start of procedure
    RAISE INFO 'Starting procedure sp_add_email_to_validation_queue_from_contacts for schema: %', schema_name;

    -- Choose schema
    EXECUTE 'SET search_path TO ' || schema_name;

    -- Insert emails from contacts where is_email_valid is NULL
    -- and are not already present in xverify.emails_to_validate
    INSERT INTO xverify.emails_to_validate (email)
    SELECT DISTINCT c.email
    FROM contacts c
    LEFT JOIN xverify.emails_to_validate ev
    ON c.email = ev.email
    WHERE c.is_email_valid IS NULL
      AND ev.email IS NULL
      AND c.email IS NOT NULL
      AND c.email != '';

    -- Get the number of rows inserted
    GET DIAGNOSTICS inserted_count = ROW_COUNT;

    -- Log: Number of rows inserted
    RAISE INFO 'Inserted % rows from Contacts into emails_to_validate', inserted_count;

EXCEPTION
    WHEN OTHERS THEN
        -- Log: Error message
        RAISE EXCEPTION 'An error occurred: %', SQLERRM;
END;
$$ LANGUAGE plpgsql;