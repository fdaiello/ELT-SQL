CREATE OR REPLACE PROCEDURE ixi.sp_makes_load()
 LANGUAGE plpgsql
AS $$
BEGIN

    -- Check if the table exists
    IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema = 'ixi' AND table_name = 'makes') THEN
        -- Log that the table exists and will be appended to
        RAISE NOTICE 'Table ixi.makes exists. Truncating records.';
        TRUNCATE TABLE ixi.makes;
    ELSE
        CREATE TABLE ixi.makes (
            id SMALLINT,
            make VARCHAR
        );
    END IF;

    INSERT INTO ixi.makes (id, make)
    SELECT 
        ROW_NUMBER() OVER (ORDER BY make) AS id,
        make
    FROM 
        (SELECT DISTINCT make FROM bocore.vehicles WHERE MAKE <>'') AS make;
    
END;
$$
