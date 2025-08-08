DROP VIEW IF EXISTS pixl.Dashboard;

CREATE VIEW pixl.Dashboard AS
    SELECT 
        t.schema,
        'pixl' AS file_name,
        COUNT(CASE WHEN CAST(DATE AS DATE) = CURRENT_DATE THEN 1 END) AS today,
        COUNT(CASE WHEN CAST(DATE AS DATE) = DATEADD(day, -1, CURRENT_DATE) THEN 1 END) AS yesterday,
        COUNT(CASE WHEN CAST(DATE AS DATE) = DATEADD(day, -2, CURRENT_DATE) THEN 1 END) AS two_days_ago,
        COUNT(CASE WHEN CAST(DATE AS DATE) = DATEADD(day, -3, CURRENT_DATE) THEN 1 END) AS three_days_ago,
        COUNT(CASE WHEN CAST(DATE AS DATE) = DATEADD(day, -4, CURRENT_DATE) THEN 1 END) AS four_days_ago,
        COUNT(CASE WHEN CAST(DATE AS DATE) = DATEADD(day, -5, CURRENT_DATE) THEN 1 END) AS five_days_ago,
        COUNT(CASE WHEN CAST(DATE AS DATE) = DATEADD(day, -6, CURRENT_DATE) THEN 1 END) AS six_days_ago,
        COUNT(CASE WHEN CAST(DATE AS DATE) = DATEADD(day, -7, CURRENT_DATE) THEN 1 END) AS seven_days_ago,
        COUNT(CASE WHEN CAST(DATE AS DATE) IS NULL OR CAST(DATE AS DATE) < DATEADD(day, -7, CURRENT_DATE) THEN 1 END) AS previous
    FROM pixl.imports s
    JOIN bocore.tenants t ON s.pixl_id = t.pixl_id
    GROUP BY t.schema, file_name

    ORDER BY schema;
