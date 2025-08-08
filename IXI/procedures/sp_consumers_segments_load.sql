CREATE OR REPLACE PROCEDURE ixi.sp_consumers_segments_load()
LANGUAGE plpgsql
AS $$
BEGIN
    -- Set the search path
    SET search_path TO ixi;

    -- Drop the table if it exists
    DROP TABLE IF EXISTS ixi.consumers_segments;

    -- Create the table if it does not exist
    CREATE TABLE IF NOT EXISTS ixi.consumers_segments
    (
        consumer_key BIGINT,
        segment_id VARCHAR
    );

    -- Use a single INSERT statement with UNION ALL for better performance
    INSERT INTO ixi.consumers_segments
    SELECT CAST(consumer_key AS BIGINT), 'VDS' FROM flat WHERE VDS = 1
    UNION ALL
    SELECT CAST(consumer_key AS BIGINT), 'VF' FROM flat WHERE VF = 1
    UNION ALL
    SELECT CAST(consumer_key AS BIGINT), 'VR' FROM flat WHERE VR = 1
    UNION ALL
    SELECT CAST(consumer_key AS BIGINT), 'VG' FROM flat WHERE VG = 1
    UNION ALL
    SELECT CAST(consumer_key AS BIGINT), 'VH' FROM flat WHERE VH = 1
    UNION ALL
    SELECT CAST(consumer_key AS BIGINT), 'VJ' FROM flat WHERE VJ = 1
    UNION ALL
    SELECT CAST(consumer_key AS BIGINT), 'VAC' FROM flat WHERE VAC = 1
    UNION ALL
    SELECT CAST(consumer_key AS BIGINT), 'VY' FROM flat WHERE VY = 1
    UNION ALL
    SELECT CAST(consumer_key AS BIGINT), 'VS' FROM flat WHERE VS = 1
    UNION ALL
    SELECT CAST(consumer_key AS BIGINT), 'VT' FROM flat WHERE VT = 1
    UNION ALL
    SELECT CAST(consumer_key AS BIGINT), 'VC' FROM flat WHERE VC = 1
    UNION ALL
    SELECT CAST(consumer_key AS BIGINT), 'VDO' FROM flat WHERE VDO = 1
    UNION ALL
    SELECT CAST(consumer_key AS BIGINT), 'VCW' FROM flat WHERE VCW = 1
    UNION ALL
    SELECT CAST(consumer_key AS BIGINT), 'VDA' FROM flat WHERE VDA = 1
    UNION ALL
    SELECT CAST(consumer_key AS BIGINT), 'VCZ' FROM flat WHERE VCZ = 1
    UNION ALL
    SELECT CAST(consumer_key AS BIGINT), 'VBS' FROM flat WHERE VBS = 1
    UNION ALL
    SELECT CAST(consumer_key AS BIGINT), 'VBY' FROM flat WHERE VBY = 1
    UNION ALL
    SELECT CAST(consumer_key AS BIGINT), 'VBR' FROM flat WHERE VBR = 1
    UNION ALL
    SELECT CAST(consumer_key AS BIGINT), 'VBW' FROM flat WHERE VBW = 1;

END;
$$;