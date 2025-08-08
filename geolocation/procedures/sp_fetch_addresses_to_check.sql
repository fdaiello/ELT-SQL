/*
    Description:
        Create a batch of addresses to be checked by the Geolocation pipeline.
        Mark the batch with specifed batch id.

    Usage:  
        CALL geolocation.sp_fetch_addresses_to_check(batch_size, generated_batch_id);
        SELECT address FROM geolocation.addresses_to_check WHERE batch_id = generated_batch_id;
*/


CREATE OR REPLACE PROCEDURE geolocation.sp_fetch_addresses_to_check(batch_size INT, generated_batch_id VARCHAR(36))
LANGUAGE plpgsql
AS $$
BEGIN

    WITH rows_to_update AS (
        SELECT address_to_check_id
        FROM (
            SELECT address_to_check_id, ROW_NUMBER() OVER () AS row_num
            FROM geolocation.addresses_to_check
            WHERE batch_id IS NULL
        ) subquery
        WHERE row_num <= batch_size
    )
    UPDATE geolocation.addresses_to_check
    SET updated_at = CURRENT_TIMESTAMP, batch_id = generated_batch_id
    WHERE address_to_check_id IN (SELECT address_to_check_id FROM rows_to_update);
END;
$$;