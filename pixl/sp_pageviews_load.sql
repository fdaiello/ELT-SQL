CREATE OR REPLACE PROCEDURE pixl.sp_pageviews_load(schema_name VARCHAR)
 LANGUAGE plpgsql
AS $$
BEGIN

-- Choose schema
EXECUTE 'SET search_path TO ' || schema_name;

-- Load pageviews from temp Pixl schema into destination schema
INSERT INTO pageviews (
    date,
    http_referer,
    http_user_agent,
    email,
    browser,
    device,
    os,
    pixl_id,
    dealer_id
    )
SELECT
    CAST(TO_TIMESTAMP(i.date, 'MM/DD/YYYY HH:MI:SS PM') AS DATETIME) as "date",
    i.http_referer,
    i.http_user_agent,
    i.email,
    i.browser,
    i.device,
    i.os,
    i.pixl_id,
    t.dealer_id
FROM pixl.vw_imports_new i
JOIN bocore.tenants t ON i.pixl_id = t.pixl_id
LEFT JOIN pageviews p                                                           -- check for existing records
ON p.email = i.email
AND p.date = CAST(TO_TIMESTAMP(i.date, 'MM/DD/YYYY HH:MI:SS PM') AS DATETIME) 
WHERE p.email IS NULL                                                           -- and avoid duplicates
AND t.schema = schema_name
AND p.date IS NULL
AND i.email IS NOT NULL
AND i.date IS NOT NULL;

END;
$$
