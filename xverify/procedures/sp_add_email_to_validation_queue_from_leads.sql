CREATE OR REPLACE PROCEDURE xverify.sp_add_email_to_validation_queue_from_leads(schema_name VARCHAR)
AS $$
DECLARE
    inserted_count INT;
BEGIN
    -- Log: Start of procedure
    RAISE INFO 'Starting procedure sp_add_email_to_validation_queue_from_leads for schema: %', schema_name;

    -- Choose schema
    EXECUTE 'SET search_path TO ' || schema_name;

    -- Insert leads from leads where is_email_valid is NULL
    -- and are not already present in xverify.leads_to_validate
    INSERT INTO xverify.emails_to_validate (email)
    SELECT DISTINCT l.email
    FROM leads l
    LEFT JOIN xverify.emails_to_validate ev
    ON l.email = ev.email
    WHERE l.is_email_valid IS NULL
      AND ev.email IS NULL
      AND l.email IS NOT NULL
      AND l.email != '';
      
    -- Get the number of rows inserted
    GET DIAGNOSTICS inserted_count = ROW_COUNT;

    -- Log: Number of rows inserted
    RAISE INFO 'Inserted % rows from Leads into emails_to_validate', inserted_count;

EXCEPTION
    WHEN OTHERS THEN
        -- Log: Error message
        RAISE EXCEPTION 'An error occurred: %', SQLERRM;
END;
$$ LANGUAGE plpgsql;