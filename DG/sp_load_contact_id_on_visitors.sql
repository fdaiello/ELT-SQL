CREATE OR REPLACE PROCEDURE dg.sp_load_contact_id_on_visitors()
AS $$
BEGIN
    -- Log the start of the procedure
    RAISE NOTICE 'Starting sp_load_contact_id_on_visitors()';

    -- Update the VISITORS table with the contact_id from the CONTACTS table based on the consumer_key
    UPDATE VISITORS l
    SET contact_id = c.contact_id
    FROM CONTACTS c
    WHERE l.consumer_key = c.consumer_key
      AND c.consumer_key IS NOT NULL
      AND l.contact_id IS NULL;

    -- Log the end of the procedure
    RAISE NOTICE 'Completed sp_load_contact_id_on_visitors()';    

END;
$$ LANGUAGE plpgsql;    