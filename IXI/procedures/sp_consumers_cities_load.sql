CREATE OR REPLACE PROCEDURE ixi.sp_consumers_cities_load()
 LANGUAGE plpgsql
AS $$
BEGIN
    DROP TABLE IF EXISTS ixi.consumers_cities;
    WITH lastaddress AS (
        SELECT 
            consumer_key,
            city_name,
            state_abbreviation,
            transaction_date,
            ROW_NUMBER() OVER (PARTITION BY consumer_key ORDER BY transaction_date DESC) AS rn
        FROM 
            ixi.addresses
    )
    SELECT 
        consumer_key,
        id as city_id
    INTO ixi.consumers_cities
    FROM 
        lastaddress
        JOIN ixi.cities ON lastaddress.city_name = ixi.cities.city_name AND lastaddress.state_abbreviation = ixi.cities.state_abbreviation
    WHERE 
        rn = 1;
END;
$$
