CREATE OR REPLACE PROCEDURE dg.sp_load_consumer_key_on_contacts()
 LANGUAGE plpgsql
AS $$

BEGIN

    --- Update Consumer_Key and email based on match by email
    UPDATE contacts
    SET 
        consumer_key = RankedEmails.consumer_key,
        email = RankedEmails.email
    FROM (
            SELECT 
                contact_id,
                consumer_key, 
                i.email as email,
                last_seen_date,
                ROW_NUMBER() OVER (PARTITION BY i.email ORDER BY last_seen_date DESC) AS rn
            FROM
                ixi.emails AS i
            JOIN emails AS q ON LOWER(q.email) = i.email
    ) As RankedEmails
    WHERE contacts.contact_id = RankedEmails.contact_id
    AND rn = 1
    AND contacts.consumer_key IS NULL;


    -- Update Consumer_Key and email based on match by phone
    UPDATE contacts
    SET 
        consumer_key = RankedPhones.consumer_key,
        phone = RankedPhones.phone
    FROM (
            SELECT 
                contact_id,
                consumer_key, 
                i.phone as phone,
                last_seen_date,
                ROW_NUMBER() OVER (PARTITION BY i.phone ORDER BY last_seen_date DESC) AS rn
            FROM
                ixi.phones AS i
            JOIN phones AS q 
            ON REPLACE(REPLACE(REPLACE(REPLACE(q.phone, ' ', ''), '(', ''), ')', ''), '-', '') = i.phone
        ) As RankedPhones
    WHERE contacts.contact_id = RankedPhones.contact_id
    AND rn = 1
    AND ( contacts.consumer_key IS NULL OR contacts.phone IS NULL);

    -- Log the end of the procedure
    RAISE NOTICE 'Completed sp_load_consumer_key_on_contacts()';    

END
$$
