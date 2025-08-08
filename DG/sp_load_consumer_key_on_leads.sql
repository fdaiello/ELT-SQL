CREATE OR REPLACE PROCEDURE dg.sp_load_consumer_key_on_leads()
 LANGUAGE plpgsql
AS $$

BEGIN

    -- Update Consumer_Key based on match by email
    UPDATE leads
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
        WHERE i.email IS NOT NULL
    ) AS RankedEmails
    WHERE LOWER(TRIM(leads.email)) = RankedEmails.email
    AND RankedEmails.rn = 1
    AND leads.consumer_key IS NULL;

    -- Update Consumer_Key based on match by phone
    UPDATE leads
    SET 
        consumer_key = RankedPhones.consumer_key
    FROM (
        SELECT 
            p.phone,
            p.consumer_key, 
            p.last_seen_date,
            ROW_NUMBER() OVER (PARTITION BY p.phone ORDER BY p.last_seen_date DESC) AS rn
        FROM
            ixi.phones AS p
        WHERE p.phone IS NOT NULL
    ) AS RankedPhones
    WHERE TRANSLATE(leads.phone, ' ()-./', '') = RankedPhones.phone
    AND RankedPhones.rn = 1
    AND leads.consumer_key IS NULL;   

    -- Log the end of the procedure
    RAISE NOTICE 'Completed sp_load_consumer_key_on_leads()';

END
$$
