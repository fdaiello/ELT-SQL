CREATE OR REPLACE PROCEDURE ixi.sp_adresses_load()
 LANGUAGE plpgsql
AS $$

BEGIN

    TRUNCATE TABLE ixi.addresses;

    INSERT INTO ixi.addresses ( consumer_key, address, house_number, predirectional, street_name, street_suffix, post_direction, unit_type, unit_number, city_name, state_abbreviation, zip, z4, delivery_point_code, delivery_point_validation, carrier_route, fips_code, z4_type, transaction_date)

   SELECT CAST(consumer_key as  BIGINT), address_1, house_number_1, predirectional_1, street_name_1, street_suffix_1, post_direction_1, unit_type_1, unit_number_1, city_name_1, state_abbreviation_1, CAST(zip_1 as bigint), CAST(z4_1 as bigint), CAST(delivery_point_code_1 as BIGINT), delivery_point_validation_1, carrier_route_1, CAST(fips_code_1 as BIGINT), z4_type_1, TO_DATE(CAST(transaction_date_1 AS VARCHAR), 'YYYYMM') AS transaction_date
    FROM ixi.flat 
    WHERE address_1 IS NOT NULL AND address_1 <> ''

    UNION ALL
    
   SELECT CAST(consumer_key as  BIGINT), address_2, house_number_2, predirectional_2, street_name_2, street_suffix_2, post_direction_2, unit_type_2, unit_number_2, city_name_2, state_abbreviation_2, CAST(zip_2 as bigint), CAST(z4_2 as bigint), CAST(delivery_point_code_2 as BIGINT), delivery_point_validation_2, carrier_route_2, CAST(fips_code_2 as BIGINT), z4_type_2, TO_DATE(CAST(transaction_date_2 AS VARCHAR), 'YYYYMM') AS transaction_date
    FROM ixi.flat 
    WHERE address_2 IS NOT NULL AND address_2 <> ''

    UNION ALL

   SELECT CAST(consumer_key as  BIGINT), address_3, house_number_3, predirectional_3, street_name_3, street_suffix_3, post_direction_3, unit_type_3, unit_number_3, city_name_3, state_abbreviation_3, CAST(zip_3 as bigint), CAST(z4_3 as bigint), CAST(delivery_point_code_3 as BIGINT), delivery_point_validation_3, carrier_route_3, CAST(fips_code_3 as BIGINT), z4_type_3, TO_DATE(CAST(transaction_date_3 AS VARCHAR), 'YYYYMM') AS transaction_date
    FROM ixi.flat 
    WHERE address_3 IS NOT NULL AND address_3 <> ''

    UNION ALL

   SELECT CAST(consumer_key as  BIGINT), address_4, house_number_4, predirectional_4, street_name_4, street_suffix_4, post_direction_4, unit_type_4, unit_number_4, city_name_4, state_abbreviation_4, CAST(zip_4 as bigint), CAST(z4_4 as bigint), CAST(delivery_point_code_4 as BIGINT), delivery_point_validation_4, carrier_route_4, CAST(fips_code_4 as BIGINT), z4_type_4, TO_DATE(CAST(transaction_date_4 AS VARCHAR), 'YYYYMM') AS transaction_date
    FROM ixi.flat 
    WHERE address_4 IS NOT NULL AND address_4 <> ''

    UNION ALL

   SELECT CAST(consumer_key as  BIGINT), address_5, house_number_5, predirectional_5, street_name_5, street_suffix_5, post_direction_5, unit_type_5, unit_number_5, city_name_5, state_abbreviation_5, CAST(zip_5 as bigint), CAST(z4_5 as bigint), CAST(delivery_point_code_5 as BIGINT), delivery_point_validation_5, carrier_route_5, CAST(fips_code_5 as BIGINT), z4_type_5, TO_DATE(CAST(transaction_date_5 AS VARCHAR), 'YYYYMM') AS transaction_date
    FROM ixi.flat 
    WHERE address_5 IS NOT NULL AND address_5 <> ''

    UNION ALL

   SELECT CAST(consumer_key as  BIGINT), address_6, house_number_6, predirectional_6, street_name_6, street_suffix_6, post_direction_6, unit_type_6, unit_number_6, city_name_6, state_abbreviation_6, CAST(zip_6 as bigint), CAST(z4_6 as bigint), CAST(delivery_point_code_6 as BIGINT), delivery_point_validation_6, carrier_route_6, CAST(fips_code_6 as BIGINT), z4_type_6, TO_DATE(CAST(transaction_date_6 AS VARCHAR), 'YYYYMM') AS transaction_date
    FROM ixi.flat 
    WHERE address_6 IS NOT NULL AND address_6 <> ''

    UNION ALL

   SELECT CAST(consumer_key as  BIGINT), address_7, house_number_7, predirectional_7, street_name_7, street_suffix_7, post_direction_7, unit_type_7, unit_number_7, city_name_7, state_abbreviation_7, CAST(zip_7 as bigint), CAST(z4_7 as bigint), CAST(delivery_point_code_7 as BIGINT), delivery_point_validation_7, carrier_route_7, CAST(fips_code_7 as BIGINT), z4_type_7, TO_DATE(CAST(transaction_date_7 AS VARCHAR), 'YYYYMM') AS transaction_date
    FROM ixi.flat 
    WHERE address_7 IS NOT NULL AND address_7 <> ''

    UNION ALL

   SELECT CAST(consumer_key as  BIGINT), address_8, house_number_8, predirectional_8, street_name_8, street_suffix_8, post_direction_8, unit_type_8, unit_number_8, city_name_8, state_abbreviation_8, CAST(zip_8 as bigint), CAST(z4_8 as bigint), CAST(delivery_point_code_8 as BIGINT), delivery_point_validation_8, carrier_route_8, CAST(fips_code_8 as BIGINT), z4_type_8, TO_DATE(CAST(transaction_date_8 AS VARCHAR), 'YYYYMM') AS transaction_date
    FROM ixi.flat 
    WHERE address_8 IS NOT NULL AND address_8 <> ''

    UNION ALL

   SELECT CAST(consumer_key as  BIGINT), address_9, house_number_9, predirectional_9, street_name_9, street_suffix_9, post_direction_9, unit_type_9, CAST(unit_number_9 AS VARCHAR) AS unit_number, city_name_9, state_abbreviation_9, CAST(zip_9 as bigint), CAST(z4_9 as bigint), CAST(delivery_point_code_9 as BIGINT), delivery_point_validation_9, carrier_route_9, CAST(fips_code_9 as BIGINT), z4_type_9, TO_DATE(CAST(transaction_date_9 AS VARCHAR), 'YYYYMM') AS transaction_date
    FROM ixi.flat 
    WHERE address_9 IS NOT NULL AND address_9 <> ''

    UNION ALL

   SELECT CAST(consumer_key as  BIGINT), address_10, house_number_10, predirectional_10, street_name_10, street_suffix_10, post_direction_10, unit_type_10, unit_number_10, city_name_10, state_abbreviation_10, CAST(zip_10 as bigint), CAST(z4_10 as bigint), CAST(delivery_point_code_10 as BIGINT), delivery_point_validation_10, carrier_route_10, CAST(fips_code_10 as BIGINT), z4_type_10, TO_DATE(CAST(transaction_date_10 AS VARCHAR), 'YYYYMM') AS transaction_date
    FROM ixi.flat 
    WHERE address_10 IS NOT NULL AND address_10 <> '';
    
END;
$$
