CREATE OR REPLACE PROCEDURE ixi.sp_phones_load()
 LANGUAGE plpgsql
AS $$

BEGIN

    CREATE TEMP TABLE IF NOT EXISTS phones_tmp (consumer_key VARCHAR, phone VARCHAR, phonetype_id VARCHAR(1), last_seen_date DATE);

    -- Insert data into temporary table
    INSERT INTO phones_tmp (consumer_key, phone, phonetype_id, last_seen_date)
    SELECT consumer_key, CAST(mobile_phone_1 AS VARCHAR), 'M' as phonetype_id, NULL FROM ixi.flat WHERE mobile_phone_1 IS NOT NULL AND mobile_phone_1 >0
    UNION
    SELECT consumer_key, CAST(mobile_phone_2 AS VARCHAR), 'M' as phonetype_id, NULL FROM ixi.flat WHERE mobile_phone_2 IS NOT NULL AND mobile_phone_2 >0
    UNION
    SELECT consumer_key, CAST(phone_1 AS VARCHAR), 'L' as phonetype_id, TO_DATE(last_seen_date_phone_1::VARCHAR, 'YYYYMMDD') FROM ixi.flat WHERE phone_1 IS NOT NULL AND phone_1 >0
    UNION
    SELECT consumer_key, CAST(phone_2 AS VARCHAR), 'L' as phonetype_id, TO_DATE(last_seen_date_phone_2::VARCHAR, 'YYYYMMDD') FROM ixi.flat WHERE phone_2 IS NOT NULL AND phone_2 >0
    UNION
    SELECT consumer_key, CAST(phone_3 AS VARCHAR), 'L' as phonetype_id, TO_DATE(last_seen_date_phone_3::VARCHAR, 'YYYYMMDD') FROM ixi.flat WHERE phone_3 IS NOT NULL AND phone_3 >0
    UNION
    SELECT consumer_key, CAST(phone_4 AS VARCHAR), 'L' as phonetype_id, TO_DATE(last_seen_date_phone_4::VARCHAR, 'YYYYMMDD') FROM ixi.flat WHERE phone_4 IS NOT NULL AND phone_4 >0
    UNION
    SELECT consumer_key, CAST(phone_5 AS VARCHAR), 'L' as phonetype_id, TO_DATE(last_seen_date_phone_5::VARCHAR, 'YYYYMMDD') FROM ixi.flat WHERE phone_5 IS NOT NULL AND phone_5 >0;

    -- Truncate phones table to remove old records
    TRUNCATE TABLE ixi.phones;

    -- Insert new records with deduplicated phones
    INSERT INTO ixi.phones (consumer_key, phone, phonetype_id, last_seen_date)
    SELECT consumer_key, REPLACE(REPLACE(REPLACE(REPLACE(phone, ' ', ''), '(', ''), ')', ''), '-', ''), phonetype_id, last_seen_date
    FROM (
        SELECT 
            CAST (consumer_key AS BIGINT) AS consumer_key, 
            phone,
            phonetype_id,
            last_seen_date,
            ROW_NUMBER() OVER (PARTITION BY phone ORDER BY last_seen_date DESC) AS rn
        FROM 
            phones_tmp
    ) AS RankedPhones2
    WHERE rn = 1
    AND NOT EXISTS (
        SELECT 1
        FROM ixi.phones
        WHERE ixi.phones.phone = RankedPhones2.phone
    );

    -- Drop temporary TABLE
    DROP TABLE phones_tmp;
END;
$$
