CREATE OR REPLACE PROCEDURE ixi.sp_emails_load()
 LANGUAGE plpgsql
AS $$

BEGIN
    -- Extract emails from ixi.flat_dedup and normalize in new temporary table
    CREATE TABLE IF NOT EXISTS ixi.emails_tmp (consumer_key VARCHAR, email VARCHAR, last_seen_date DATE)
    DISTSTYLE KEY
    DISTKEY (email)
    SORTKEY (email);

    -- Insert data into the emails temporary table
    INSERT INTO ixi.emails_tmp (consumer_key, email, last_seen_date)
    SELECT consumer_key, email_1, TO_DATE(last_seen_date_email_1::VARCHAR, 'YYYYMMDD') FROM ixi.flat WHERE email_1 IS NOT NULL AND email_1 <> ''
    UNION
    SELECT consumer_key, email_2, TO_DATE(last_seen_date_email_2::VARCHAR, 'YYYYMMDD') FROM ixi.flat WHERE email_2 IS NOT NULL AND email_2 <> ''
    UNION
    SELECT consumer_key, email_3, TO_DATE(last_seen_date_email_3::VARCHAR, 'YYYYMMDD') FROM ixi.flat WHERE email_3 IS NOT NULL AND email_3 <> ''
    UNION
    SELECT consumer_key, email_4, TO_DATE(last_seen_date_email_4::VARCHAR, 'YYYYMMDD') FROM ixi.flat WHERE email_4 IS NOT NULL AND email_4 <> ''
    UNION
    SELECT consumer_key, email_5, TO_DATE(last_seen_date_email_5::VARCHAR, 'YYYYMMDD') FROM ixi.flat WHERE email_5 IS NOT NULL AND email_5 <> ''
    UNION
    SELECT consumer_key, email_6, TO_DATE(last_seen_date_email_6::VARCHAR, 'YYYYMMDD') FROM ixi.flat WHERE email_6 IS NOT NULL AND email_6 <> ''
    UNION
    SELECT consumer_key, email_7, TO_DATE(last_seen_date_email_7::VARCHAR, 'YYYYMMDD') FROM ixi.flat WHERE email_7 IS NOT NULL AND email_7 <> ''
    UNION
    SELECT consumer_key, email_8, TO_DATE(last_seen_date_email_8::VARCHAR, 'YYYYMMDD') FROM ixi.flat WHERE email_8 IS NOT NULL AND email_8 <> ''
    UNION
    SELECT consumer_key, email_9, TO_DATE(last_seen_date_email_7::VARCHAR, 'YYYYMMDD') FROM ixi.flat WHERE email_9 IS NOT NULL AND email_9 <> ''
    UNION
    SELECT consumer_key, email_10, TO_DATE(last_seen_date_email_8::VARCHAR, 'YYYYMMDD') FROM ixi.flat WHERE email_10 IS NOT NULL AND email_10 <> ''
    UNION
    SELECT consumer_key, email_11, TO_DATE(last_seen_date_email_8::VARCHAR, 'YYYYMMDD') FROM ixi.flat WHERE email_11 IS NOT NULL AND email_11 <> ''
    UNION
    SELECT consumer_key, email_12, TO_DATE(last_seen_date_email_8::VARCHAR, 'YYYYMMDD') FROM ixi.flat WHERE email_12 IS NOT NULL AND email_12 <> ''
    UNION
    SELECT consumer_key, email_13, TO_DATE(last_seen_date_email_8::VARCHAR, 'YYYYMMDD') FROM ixi.flat WHERE email_13 IS NOT NULL AND email_13 <> ''
    UNION
    SELECT consumer_key, email_14, TO_DATE(last_seen_date_email_8::VARCHAR, 'YYYYMMDD') FROM ixi.flat WHERE email_14 IS NOT NULL AND email_14 <> ''
    UNION
    SELECT consumer_key, email_15, TO_DATE(last_seen_date_email_8::VARCHAR, 'YYYYMMDD') FROM ixi.flat WHERE email_15 IS NOT NULL AND email_15 <> '';

    -- Truncate emails table to remove old records
    TRUNCATE TABLE ixi.emails;

    -- Insert new records with deduplicated emails
    INSERT INTO ixi.emails (consumer_key, email, last_seen_date)
    SELECT consumer_key, LOWER(email), last_seen_date
    FROM (
        SELECT 
            CAST (consumer_key AS BIGINT) AS consumer_key, 
            email, 
            last_seen_date,
            ROW_NUMBER() OVER (PARTITION BY email ORDER BY last_seen_date DESC) AS rn
        FROM 
            ixi.emails_tmp
    ) AS RankedEmails2
    WHERE rn = 1
    AND NOT EXISTS (
        SELECT 1
        FROM ixi.emails
        WHERE ixi.emails.email = RankedEmails2.email
    );

    -- Drop temporary email TABLE
    DROP TABLE ixi.emails_tmp;
END;
$$
