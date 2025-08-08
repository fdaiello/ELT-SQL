DROP VIEW IF EXISTS vault.Dashboard;

CREATE VIEW vault.Dashboard AS
    -- DATE_CREATED for sales table was converted to varchar
    SELECT 
        t.schema,
        'DealerVault - sales' AS file_name,
        COUNT(CASE WHEN s.DATE_CREATED = CURRENT_DATE THEN 1 END) AS today,
        COUNT(CASE WHEN s.DATE_CREATED = DATEADD(day, -1, CURRENT_DATE) THEN 1 END) AS yesterday,
        COUNT(CASE WHEN s.DATE_CREATED = DATEADD(day, -2, CURRENT_DATE) THEN 1 END) AS two_days_ago,
        COUNT(CASE WHEN s.DATE_CREATED = DATEADD(day, -3, CURRENT_DATE) THEN 1 END) AS three_days_ago,
        COUNT(CASE WHEN s.DATE_CREATED = DATEADD(day, -4, CURRENT_DATE) THEN 1 END) AS four_days_ago,
        COUNT(CASE WHEN s.DATE_CREATED = DATEADD(day, -5, CURRENT_DATE) THEN 1 END) AS five_days_ago,
        COUNT(CASE WHEN s.DATE_CREATED = DATEADD(day, -6, CURRENT_DATE) THEN 1 END) AS six_days_ago,
        COUNT(CASE WHEN s.DATE_CREATED = DATEADD(day, -7, CURRENT_DATE) THEN 1 END) AS seven_days_ago,
        COUNT(CASE WHEN s.DATE_CREATED IS NULL OR s.DATE_CREATED < DATEADD(day, -7, CURRENT_DATE) THEN 1 END) AS previous
    FROM vault.sales s
    JOIN bocore.tenants t ON LEFT(s.vendor_dealer_id, 8) = t.dealervault_id
    GROUP BY t.schema, file_name

    UNION

    SELECT 
        t.schema,
        'DealerVault - services' AS file_name,
        COUNT(CASE WHEN DATE_CREATED = CURRENT_DATE THEN 1 END) AS today,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -1, CURRENT_DATE) THEN 1 END) AS yesterday,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -2, CURRENT_DATE) THEN 1 END) AS two_days_ago,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -3, CURRENT_DATE) THEN 1 END) AS three_days_ago,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -4, CURRENT_DATE) THEN 1 END) AS four_days_ago,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -5, CURRENT_DATE) THEN 1 END) AS five_days_ago,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -6, CURRENT_DATE) THEN 1 END) AS six_days_ago,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -7, CURRENT_DATE) THEN 1 END) AS seven_days_ago,
        COUNT(CASE WHEN DATE_CREATED IS NULL OR DATE_CREATED < DATEADD(day, -7, CURRENT_DATE) THEN 1 END) AS previous
    FROM vault.services s
    JOIN bocore.tenants t ON LEFT(s.vendor_dealer_id, 8) = t.dealervault_id
    GROUP BY t.schema, file_name

    UNION

    SELECT 
        t.schema,
        'DealerVault - appointments' AS file_name,
        COUNT(CASE WHEN DATE_CREATED = CURRENT_DATE THEN 1 END) AS today,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -1, CURRENT_DATE) THEN 1 END) AS yesterday,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -2, CURRENT_DATE) THEN 1 END) AS two_days_ago,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -3, CURRENT_DATE) THEN 1 END) AS three_days_ago,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -4, CURRENT_DATE) THEN 1 END) AS four_days_ago,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -5, CURRENT_DATE) THEN 1 END) AS five_days_ago,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -6, CURRENT_DATE) THEN 1 END) AS six_days_ago,
        COUNT(CASE WHEN DATE_CREATED = DATEADD(day, -7, CURRENT_DATE) THEN 1 END) AS seven_days_ago,
        COUNT(CASE WHEN DATE_CREATED IS NULL OR DATE_CREATED < DATEADD(day, -7, CURRENT_DATE) THEN 1 END) AS previous
    FROM vault.service_appointments s
    JOIN bocore.tenants t ON LEFT(s.vendor_dealer_id, 8) = t.dealervault_id
    GROUP BY t.schema, file_name

    ORDER BY schema, file_name;
