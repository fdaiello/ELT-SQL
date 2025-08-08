CREATE OR REPLACE PROCEDURE ixi.sp_consumers_cartypes_load()
 LANGUAGE plpgsql
AS $$
BEGIN

    CREATE TABLE IF NOT EXISTS ixi.consumers_cartypes (
        consumer_key BIGINT,
        cartype_id SMALLINT,
        relationtype_id SMALLINT
    );

    DELETE ixi.consumers_cartypes;

    INSERT INTO ixi.consumers_cartypes (consumer_key, cartype_id, relationtype_id)
        SELECT DISTINCT ixi.consumers_segments.consumer_key, ixi.cartypes.id, ixi.relationtypes.id
        FROM ixi.consumers_segments 
        JOIN ixi.segments ON ixi.consumers_segments.segment_id = ixi.segments.id
        JOIN ixi.cartypes ON description LIKE '%' || cartype || '%'
        LEFT JOIN ixi.relationtypes ON description  LIKE '%' || type || '%';

END;
$$
