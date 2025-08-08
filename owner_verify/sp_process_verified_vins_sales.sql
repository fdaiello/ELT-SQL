CREATE OR REPLACE PROCEDURE owner_verify.sp_process_verified_vins_sales(target_schema VARCHAR)
LANGUAGE plpgsql
AS $$
BEGIN
    -- Set the search path to the target schema
    EXECUTE 'SET search_path TO ' || quote_ident(target_schema);

    -- Update sales.is_vin_ownership_transferred 
    UPDATE sales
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
    WHERE sales.vin = vv.vin
      AND sales.dealer_id = vt.dealer_id
      AND sales.contact_id = vt.contact_id
      AND vt.schema = target_schema
      AND vv.transactionIndicator IN (4, 5, 6);

END;
$$;