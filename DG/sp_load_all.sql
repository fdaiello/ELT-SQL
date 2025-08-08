CREATE OR REPLACE PROCEDURE dg.sp_load_all(schema_name VARCHAR)
AS $$
BEGIN

-- Denormalize DGx schema loading properties from other tables
EXECUTE 'SET search_path TO ' || schema_name;

CALL dg.sp_load_consumer_key_on_contacts();
CALL dg.sp_load_consumer_key_on_leads();
CALL dg.sp_load_consumer_key_on_visitors();
CALL dg.sp_load_emails();
CALL dg.sp_load_phones();
CALL dg.sp_load_vehicledetails();
CALL dg.sp_load_score_on_contacts();
CALL dg.sp_load_score_on_leads();
CALL dg.sp_load_contact_id_on_leads();
CALL dg.sp_load_contact_id_on_visitors();

END;
$$ LANGUAGE plpgsql;
