CREATE OR REPLACE PROCEDURE owner_verify.sp_create_batch_on_vins_to_validate(batch_size INT, batch_id_param VARCHAR(36))
LANGUAGE plpgsql
AS $$
DECLARE
    selected_dealer_id VARCHAR(256);
    selected_schema VARCHAR(256);
BEGIN
    SET SEARCH_PATH TO owner_verify;

    -- 1. Select only one dealer_id and schema that has rows without a batch_id
    SELECT dealer_id, schema
    INTO selected_dealer_id, selected_schema
    FROM vins_to_verify
    WHERE batch_id IS NULL
    ORDER BY schema DESC
    LIMIT 1;

    -- 2. Update up to batch_size rows for that dealer_id and schema, setting the batch_id
    IF selected_dealer_id IS NOT NULL THEN
        WITH to_update AS (
            SELECT vin, dealer_id, contact_id
            FROM vins_to_verify
            WHERE dealer_id = selected_dealer_id
              AND schema = selected_schema
              AND batch_id IS NULL
            LIMIT batch_size
        )
        UPDATE vins_to_verify
        SET batch_id = batch_id_param, updated_at = CURRENT_TIMESTAMP
        FROM to_update
        WHERE vins_to_verify.vin = to_update.vin
          AND vins_to_verify.dealer_id = to_update.dealer_id
          AND vins_to_verify.contact_id = to_update.contact_id
          AND vins_to_verify.dealer_id = selected_dealer_id
          AND vins_to_verify.schema = selected_schema
          AND vins_to_verify.batch_id IS NULL;
    END IF;
END;
$$;