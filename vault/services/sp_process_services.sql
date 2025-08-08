CREATE OR REPLACE PROCEDURE vault.sp_process_services(schema_name VARCHAR)
  LANGUAGE plpgsql
AS $$

BEGIN

  -- call all procedures for processing services
  CALL vault.sp_load_services(schema_name);
  CALL vault.sp_load_contacts_from_services(schema_name);
  CALL vault.sp_load_contacts_emails_from_services(schema_name);
  CALL vault.sp_load_contacts_phones_from_services(schema_name);
  CALL vault.sp_normalize_operations(schema_name);
  CALL vault.sp_normalize_suboperations(schema_name);
  CALL vault.sp_normalize_operationparts(schema_name);
  CALL vault.sp_normalize_service_codes(schema_name);

  -- set status of loaded records to processed
  UPDATE vault.services
  SET date_processed = CURRENT_TIMESTAMP
  WHERE date_processed IS NULL
  AND LEFT(vendor_dealer_id, 8) IN (
    SELECT DISTINCT dealervault_id
    FROM bocore.tenants
    WHERE schema = schema_name
  );

END;

$$