DROP VIEW IF EXISTS eLeads.Dashboard;

CREATE VIEW eLeads.Dashboard AS
    SELECT 
        t.schema,
        'eLeads - activities' AS file_name,
        COUNT(CASE WHEN DATE_CREATED = CURRENT_DATE THEN 1 END) AS today,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -1, CURRENT_DATE) THEN 1 END) AS yesterday,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -2, CURRENT_DATE) THEN 1 END) AS two_days_ago,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -3, CURRENT_DATE) THEN 1 END) AS three_days_ago,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -4, CURRENT_DATE) THEN 1 END) AS four_days_ago,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -5, CURRENT_DATE) THEN 1 END) AS five_days_ago,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -6, CURRENT_DATE) THEN 1 END) AS six_days_ago,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -7, CURRENT_DATE) THEN 1 END) AS seven_days_ago,
        COUNT(CASE WHEN DATE_CREATED IS NULL OR DATE_CREATED < DATEADD(day, -7, CURRENT_DATE) THEN 1 END) AS previous
    FROM eLeads.activities s
    JOIN bocore.tenants t ON s.companyid = t.eleads_companyid
    GROUP BY t.schema, file_name

    UNION

    SELECT 
        t.schema,
        'eLeads - appointments' AS file_name,
        COUNT(CASE WHEN DATE_CREATED = CURRENT_DATE THEN 1 END) AS today,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -1, CURRENT_DATE) THEN 1 END) AS yesterday,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -2, CURRENT_DATE) THEN 1 END) AS two_days_ago,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -3, CURRENT_DATE) THEN 1 END) AS three_days_ago,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -4, CURRENT_DATE) THEN 1 END) AS four_days_ago,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -5, CURRENT_DATE) THEN 1 END) AS five_days_ago,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -6, CURRENT_DATE) THEN 1 END) AS six_days_ago,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -7, CURRENT_DATE) THEN 1 END) AS seven_days_ago,
        COUNT(CASE WHEN DATE_CREATED IS NULL OR DATE_CREATED < DATEADD(day, -7, CURRENT_DATE) THEN 1 END) AS previous
    FROM eleads.appt s
    JOIN bocore.tenants t ON s.companyid = t.eleads_companyid
    GROUP BY t.schema, file_name

    UNION

    SELECT 
        t.schema,
        'eLeads - customers' AS file_name,
        COUNT(CASE WHEN DATE_CREATED = CURRENT_DATE THEN 1 END) AS today,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -1, CURRENT_DATE) THEN 1 END) AS yesterday,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -2, CURRENT_DATE) THEN 1 END) AS two_days_ago,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -3, CURRENT_DATE) THEN 1 END) AS three_days_ago,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -4, CURRENT_DATE) THEN 1 END) AS four_days_ago,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -5, CURRENT_DATE) THEN 1 END) AS five_days_ago,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -6, CURRENT_DATE) THEN 1 END) AS six_days_ago,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -7, CURRENT_DATE) THEN 1 END) AS seven_days_ago,
        COUNT(CASE WHEN DATE_CREATED IS NULL OR DATE_CREATED < DATEADD(day, -7, CURRENT_DATE) THEN 1 END) AS previous
    FROM eleads.customers s
    JOIN bocore.tenants t ON s.companyid = t.eleads_companyid
    GROUP BY t.schema, file_name

    UNION

    SELECT 
        t.schema,
        'eLeads - opportunities' AS file_name,
        COUNT(CASE WHEN DATE_CREATED = CURRENT_DATE THEN 1 END) AS today,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -1, CURRENT_DATE) THEN 1 END) AS yesterday,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -2, CURRENT_DATE) THEN 1 END) AS two_days_ago,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -3, CURRENT_DATE) THEN 1 END) AS three_days_ago,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -4, CURRENT_DATE) THEN 1 END) AS four_days_ago,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -5, CURRENT_DATE) THEN 1 END) AS five_days_ago,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -6, CURRENT_DATE) THEN 1 END) AS six_days_ago,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -7, CURRENT_DATE) THEN 1 END) AS seven_days_ago,
        COUNT(CASE WHEN DATE_CREATED IS NULL OR DATE_CREATED < DATEADD(day, -7, CURRENT_DATE) THEN 1 END) AS previous
    FROM eleads.opps s
    JOIN bocore.tenants t ON s.companyid = t.eleads_companyid
    GROUP BY t.schema, file_name

     UNION

    SELECT 
        t.schema,
        'eLeads - quotes' AS file_name,
        COUNT(CASE WHEN DATE_CREATED = CURRENT_DATE THEN 1 END) AS today,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -1, CURRENT_DATE) THEN 1 END) AS yesterday,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -2, CURRENT_DATE) THEN 1 END) AS two_days_ago,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -3, CURRENT_DATE) THEN 1 END) AS three_days_ago,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -4, CURRENT_DATE) THEN 1 END) AS four_days_ago,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -5, CURRENT_DATE) THEN 1 END) AS five_days_ago,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -6, CURRENT_DATE) THEN 1 END) AS six_days_ago,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -7, CURRENT_DATE) THEN 1 END) AS seven_days_ago,
        COUNT(CASE WHEN DATE_CREATED IS NULL OR DATE_CREATED < DATEADD(day, -7, CURRENT_DATE) THEN 1 END) AS previous
    FROM eleads.quotes s
    JOIN bocore.tenants t ON s.companyid = t.eleads_companyid
    GROUP BY t.schema, file_name   

    UNION

    SELECT 
        t.schema,
        'eLeads - scheduled activities' AS file_name,
        COUNT(CASE WHEN DATE_CREATED = CURRENT_DATE THEN 1 END) AS today,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -1, CURRENT_DATE) THEN 1 END) AS yesterday,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -2, CURRENT_DATE) THEN 1 END) AS two_days_ago,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -3, CURRENT_DATE) THEN 1 END) AS three_days_ago,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -4, CURRENT_DATE) THEN 1 END) AS four_days_ago,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -5, CURRENT_DATE) THEN 1 END) AS five_days_ago,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -6, CURRENT_DATE) THEN 1 END) AS six_days_ago,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -7, CURRENT_DATE) THEN 1 END) AS seven_days_ago,
        COUNT(CASE WHEN DATE_CREATED IS NULL OR DATE_CREATED < DATEADD(day, -7, CURRENT_DATE) THEN 1 END) AS previous
    FROM eleads.scheduled_activities s
    JOIN bocore.tenants t ON s.companyid = t.eleads_companyid
    GROUP BY t.schema, file_name

    ORDER BY schema, file_name;
