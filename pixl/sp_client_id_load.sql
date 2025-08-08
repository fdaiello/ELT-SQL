CREATE OR REPLACE PROCEDURE pixl.sp_client_id_load(schema_name VARCHAR)
 LANGUAGE plpgsql
AS $$
BEGIN

-- Choose schema
EXECUTE 'SET search_path TO ' || schema_name;

-- Update visitors with contact_id by email match
UPDATE visitors
SET 
    contact_id = emails.contact_id
FROM 
    emails
WHERE LOWER(visitors.email) = LOWER(emails.email)
AND visitors.contact_id IS NULL;

-- Update visitors with contact_id by email match
UPDATE visitors
SET 
    contact_id = contacts.contact_id
FROM 
    ixi.emails
JOIN contacts ON contacts.consumer_key = ixi.emails.consumer_key
WHERE LOWER(visitors.email) = LOWER(ixi.emails.email)
AND visitors.contact_id IS NULL;


END;
$$
