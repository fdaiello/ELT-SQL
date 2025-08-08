CREATE OR REPLACE PROCEDURE ixi.sp_cities_load()
 LANGUAGE plpgsql
AS $_$
BEGIN

    DROP TABLE IF EXISTS ixi.cities;

    CREATE TABLE IF NOT EXISTS ixi.cities (
        id INT,
        city_name VARCHAR,
        state_abbreviation VARCHAR
    );

    INSERT INTO ixi.cities (id, city_name, state_abbreviation)
    SELECT
        ROW_NUMBER() OVER (ORDER BY city_name) AS id,
        city_name,
        state_abbreviation
    FROM 
        (SELECT DISTINCT city_name, state_abbreviation FROM ixi.addresses WHERE city_name ~ '^[A-Za-z]+$' AND LEN(city_name)>4 AND state_abbreviation IN (SELECT state_abbreviation FROM ixi.states) ) AS city_name;

END;
$_$
