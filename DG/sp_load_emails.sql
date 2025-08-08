CREATE OR REPLACE PROCEDURE dg.sp_load_emails()
 LANGUAGE plpgsql
AS $$
BEGIN

    -- Update contacts with phone from phones table (denormalized)
    UPDATE contacts c
    SET
        email = e.email
    FROM emails e
    WHERE
        (c.email IS NULL or TRIM(c.email) = '')
        AND TRIM(e.email) != ''
        AND e.email IS NOT NULL
        AND c.contact_id = e.contact_id;

    -- Log the end of the procedure
    RAISE NOTICE 'Completed sp_load_emails()';
END
$$
