CREATE OR REPLACE PROCEDURE ixi.sp_consumers_makes_load()
 LANGUAGE plpgsql
AS $$
BEGIN
    -- Check if the table exists
    IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema = 'ixi' AND table_name = 'consumers_makes') THEN
        -- Log that the table exists and will be truncated
        RAISE NOTICE 'Table ixi.consumers_makes exists. Truncating records.';
        TRUNCATE TABLE ixi.consumers_makes;
    ELSE
        -- Create the consumers_makes table if it does not exist
        CREATE TABLE ixi.consumers_makes (
            consumer_key VARCHAR,
            make VARCHAR,
            model VARCHAR,
            year INT,
            purchase_date DATE
        );
    END IF;

    INSERT INTO ixi.consumers_makes (consumer_key, make_id, relationtype_id)
        SELECT ixi.consumers_segments.consumer_key, ixi.makes.id, ixi.relationtypes.id
        FROM ixi.consumers_segments 
        JOIN ixi.segments ON ixi.consumers_segments.segment_id = ixi.segments.id
        JOIN ixi.makes ON description LIKE '%' || make || '%'
        LEFT JOIN ixi.relationtypes ON description  LIKE '%' || type || '%';

END;
$$
