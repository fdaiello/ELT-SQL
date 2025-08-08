CREATE OR REPLACE PROCEDURE owner_verify.sp_process_verified_vins_contacts(target_schema VARCHAR)
LANGUAGE plpgsql
AS $$
BEGIN
    EXECUTE 'SET search_path TO ' || quote_ident(target_schema);

    UPDATE contacts
    SET is_vin_ownership_transferred = 
        CASE 
            WHEN vv.transactionIndicator = 4 THEN TRUE
            WHEN vv.transactionIndicator IN (5, 6) THEN FALSE
            ELSE is_vin_ownership_transferred
        END
    FROM owner_verify.vins_verified vv
    JOIN owner_verify.vins_to_verify vt
      ON vv.vin = vt.vin
      AND vv.batch_id = vt.batch_id
      AND vv.processed_at IS NULL
    WHERE contacts.vin = vv.vin
      AND contacts.dealer_id = vt.dealer_id
      AND contacts.contact_id = vt.contact_id
      AND vt.schema = target_schema
      AND vv.transactionIndicator IN (4, 5, 6);

END;
$$;