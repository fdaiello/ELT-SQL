CREATE OR REPLACE PROCEDURE xverify.sp_add_email_to_validation_queue_from_emails(schema_name VARCHAR)
AS $$
DECLARE
    inserted_count INT;
BEGIN
    -- Log: Start of procedure
    RAISE INFO 'Starting procedure sp_add_email_to_validation_queue_from_emails for schema: %', schema_name;

    -- Choose schema
    EXECUTE 'SET search_path TO ' || schema_name;

    -- Insert emails from Emails table where is_email_valid is NULL
    -- and are not already present in xverify.emails_to_validate
    INSERT INTO xverify.emails_to_validate (email)
    SELECT DISTINCT e.email
    FROM emails e
    WHERE e.is_email_valid IS NULL
    AND e.email IS NOT NULL
    AND e.email != ''
    AND NOT EXISTS (
        SELECT 1
        FROM xverify.emails_to_validate ev
        WHERE ev.email = e.email
    );

    -- Step 3: Get the number of rows inserted
    GET DIAGNOSTICS inserted_count = ROW_COUNT;

    -- Log: Number of rows inserted
    RAISE INFO 'Inserted % rows from Emails into emails_to_validate', inserted_count;

EXCEPTION
    WHEN OTHERS THEN
        -- Log: Error message
        RAISE EXCEPTION 'An error occurred: %', SQLERRM;
END;
$$ LANGUAGE plpgsql;