/*
    Description:
        Create a batch of emails to be processed.
        Mark the batch with specifed batch id.

    Usage:  
        CALL xverify.sp_fetch_emails_to_validate(batch_size, generated_batch_id);
        SELECT email FROM xverify.emails_to_validate WHERE batch_id = generated_batch_id;
*/


CREATE OR REPLACE PROCEDURE xverify.sp_fetch_emails_to_validate(batch_size INT, generated_batch_id VARCHAR(36))
LANGUAGE plpgsql
AS $$
BEGIN

    WITH rows_to_update AS (
        SELECT email_to_validate_id
        FROM (
            SELECT email_to_validate_id, ROW_NUMBER() OVER () AS row_num
            FROM xverify.emails_to_validate
            WHERE batch_id IS NULL
        ) subquery
        WHERE row_num <= batch_size
    )
    UPDATE xverify.emails_to_validate
    SET last_updated_at = CURRENT_TIMESTAMP, batch_id = generated_batch_id
    WHERE email_to_validate_id IN (SELECT email_to_validate_id FROM rows_to_update);
END;
$$;