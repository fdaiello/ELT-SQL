
SET SEARCH_PATH TO DG1;

WITH sales_agg AS (
    SELECT
        contact_id,
        COUNT(sale_id) AS number_of_purchases,
        SUM(sale_price) AS total_purchase_amount
    FROM sales
    GROUP BY contact_id
),
services_agg AS (
    SELECT
        contact_id,
        COUNT(service_id) AS number_of_services,
        SUM(service_price) AS total_service_amount
    FROM services
    GROUP BY contact_id
)
SELECT
    c.contact_id,
    c.first_name,
    c.last_name,
    c.email,
    c.phone,
    c.individual_business_flag,
    COALESCE(sa.number_of_purchases, 0) AS number_of_purchases,
    COALESCE(sa.total_purchase_amount, 0) AS total_purchase_amount,
    COALESCE(sva.number_of_services, 0) AS number_of_services,
    COALESCE(sva.total_service_amount, 0) AS total_service_amount,
    COALESCE(sa.total_purchase_amount, 0) + COALESCE(sva.total_service_amount, 0) AS lifetime_value
FROM
    contacts c
LEFT JOIN sales_agg sa ON c.contact_id = sa.contact_id
LEFT JOIN services_agg sva ON c.contact_id = sva.contact_id
WHERE c.individual_business_flag = 'I'
ORDER BY lifetime_value DESC
LIMIT 10;