DROP VIEW IF EXISTS dg1_crm.Dashboard;

CREATE VIEW dg1_crm.Dashboard AS
    SELECT 
        'dg1' as "schema",
        'foureyes - customers' AS file_name,
        COUNT(CASE WHEN DATE_CREATED = CURRENT_DATE THEN 1 END) AS today,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -1, CURRENT_DATE) THEN 1 END) AS yesterday,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -2, CURRENT_DATE) THEN 1 END) AS two_days_ago,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -3, CURRENT_DATE) THEN 1 END) AS three_days_ago,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -4, CURRENT_DATE) THEN 1 END) AS four_days_ago,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -5, CURRENT_DATE) THEN 1 END) AS five_days_ago,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -6, CURRENT_DATE) THEN 1 END) AS six_days_ago,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -7, CURRENT_DATE) THEN 1 END) AS seven_days_ago,
        COUNT(CASE WHEN DATE_CREATED IS NULL OR DATE_CREATED < DATEADD(day, -7, CURRENT_DATE) THEN 1 END) AS previous
    FROM dg1_crm.customers
    GROUP BY "schema", file_name

    UNION

    SELECT 
        'dg1' as "schema",
        'foureyes - opportunities' AS file_name,
        COUNT(CASE WHEN DATE_CREATED = CURRENT_DATE THEN 1 END) AS today,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -1, CURRENT_DATE) THEN 1 END) AS yesterday,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -2, CURRENT_DATE) THEN 1 END) AS two_days_ago,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -3, CURRENT_DATE) THEN 1 END) AS three_days_ago,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -4, CURRENT_DATE) THEN 1 END) AS four_days_ago,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -5, CURRENT_DATE) THEN 1 END) AS five_days_ago,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -6, CURRENT_DATE) THEN 1 END) AS six_days_ago,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -7, CURRENT_DATE) THEN 1 END) AS seven_days_ago,
        COUNT(CASE WHEN DATE_CREATED IS NULL OR DATE_CREATED < DATEADD(day, -7, CURRENT_DATE) THEN 1 END) AS previous
    FROM dg1_crm.opportunities
    GROUP BY "schema", file_name

    UNION

    SELECT 
        'dg1' as "schema",
        'foureyes - products' AS file_name,
        COUNT(CASE WHEN DATE_CREATED = CURRENT_DATE THEN 1 END) AS today,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -1, CURRENT_DATE) THEN 1 END) AS yesterday,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -2, CURRENT_DATE) THEN 1 END) AS two_days_ago,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -3, CURRENT_DATE) THEN 1 END) AS three_days_ago,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -4, CURRENT_DATE) THEN 1 END) AS four_days_ago,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -5, CURRENT_DATE) THEN 1 END) AS five_days_ago,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -6, CURRENT_DATE) THEN 1 END) AS six_days_ago,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -7, CURRENT_DATE) THEN 1 END) AS seven_days_ago,
        COUNT(CASE WHEN DATE_CREATED IS NULL OR DATE_CREATED < DATEADD(day, -7, CURRENT_DATE) THEN 1 END) AS previous
    FROM dg1_crm.products
    GROUP BY "schema", file_name

    UNION
    
    SELECT 
        'dg1' as "schema",
        'foureyes - sales' AS file_name,
        COUNT(CASE WHEN DATE_CREATED = CURRENT_DATE THEN 1 END) AS today,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -1, CURRENT_DATE) THEN 1 END) AS yesterday,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -2, CURRENT_DATE) THEN 1 END) AS two_days_ago,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -3, CURRENT_DATE) THEN 1 END) AS three_days_ago,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -4, CURRENT_DATE) THEN 1 END) AS four_days_ago,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -5, CURRENT_DATE) THEN 1 END) AS five_days_ago,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -6, CURRENT_DATE) THEN 1 END) AS six_days_ago,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -7, CURRENT_DATE) THEN 1 END) AS seven_days_ago,
        COUNT(CASE WHEN DATE_CREATED IS NULL OR DATE_CREATED < DATEADD(day, -7, CURRENT_DATE) THEN 1 END) AS previous
    FROM dg1_crm.sales
    GROUP BY "schema", file_name

    ORDER BY "schema", file_name;
