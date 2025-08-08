CREATE OR REPLACE PROCEDURE owner_verify.sp_process_verified_vins_services(target_schema VARCHAR)
LANGUAGE plpgsql
AS $$
BEGIN
    EXECUTE 'SET search_path TO ' || quote_ident(target_schema);

    UPDATE services s
    SET is_vin_ownership_transferred = 
        CASE 
            WHEN vv.transactionIndicator = '4' THEN TRUE
            WHEN vv.transactionIndicator IN ('5', '6') THEN FALSE
            ELSE s.is_vin_ownership_transferred
        END
    FROM owner_verify.vins_to_verify vtv
    JOIN owner_verify.vins_verified vv
      ON vtv.vin = vv.vin
     AND vtv.batch_id = vv.batch_id
     AND vv.processed_at IS NULL
    WHERE vtv.schema = target_schema
      AND vv.transactionIndicator IN ('4', '5', '6')
      AND s.vin = vtv.vin
      AND s.dealer_id = vtv.dealer_id
      AND s.contact_id = vtv.contact_id;

END;
$$;