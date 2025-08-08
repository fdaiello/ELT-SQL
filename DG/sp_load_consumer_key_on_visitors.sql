CREATE OR REPLACE PROCEDURE dg.sp_load_consumer_key_on_visitors()
 LANGUAGE plpgsql
AS $$

BEGIN

    -- Update Consumer_Key based on match by email
    UPDATE visitors
    SET 
        consumer_key = RankedEmails.consumer_key
    FROM (
        SELECT 
            i.email,
            i.consumer_key, 
            i.last_seen_date,
            ROW_NUMBER() OVER (PARTITION BY i.email ORDER BY i.last_seen_date DESC) AS rn
        FROM
            ixi.emails AS i
    ) AS RankedEmails
    WHERE visitors.email = RankedEmails.email
    AND RankedEmails.rn = 1
    AND visitors.consumer_key IS NULL;

    -- Log the end of the procedure
    RAISE NOTICE 'Completed sp_load_consumer_key_on_visitors()';

END
$$
