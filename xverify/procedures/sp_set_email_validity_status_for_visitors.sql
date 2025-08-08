CREATE OR REPLACE PROCEDURE xverify.sp_set_email_validity_status_for_visitors(schema_name VARCHAR)
AS $$
DECLARE
    updated_count INT;
BEGIN
    -- Log: Start of procedure
    RAISE INFO 'Starting procedure sp_set_email_validity_status_for_visitors';

    -- Choose schema
    EXECUTE 'SET search_path TO ' || schema_name;

    -- Update is_email_valid in visitors based on xverify.emails_validated
    UPDATE visitors c
    SET is_email_valid = CASE WHEN ev.is_email_valid = 'valid' THEN TRUE ELSE FALSE END
    FROM xverify.emails_validated ev
    WHERE c.email = ev.email
      AND c.is_email_valid IS NULL
      AND c.email IS NOT NULL
      AND c.email != '';

    -- Get the number of rows updated
    GET DIAGNOSTICS updated_count = ROW_COUNT;

    -- Log: Number of rows updated
    RAISE INFO 'Updated % rows in visitors with email validity status.', updated_count;

EXCEPTION
    WHEN OTHERS THEN
        -- Log: Error message
        RAISE EXCEPTION 'An error occurred: %', SQLERRM;
END;
$$ LANGUAGE plpgsql;