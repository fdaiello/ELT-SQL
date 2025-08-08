-- Change to desired schema according to target Dealer Group
SET search_path TO dg1;

-- Show me aged inventory and customers likely to be in market to buy these vehicles
WITH aged_inventory AS (
    SELECT 
        stock,
        make,
        model,
        year,
        price,
        date_in_stock,
        DATEDIFF(day, date_in_stock, CURRENT_DATE) AS days_in_stock
    FROM 
        Inventory
    WHERE 
        available = true
        AND DATEDIFF(day, date_in_stock, CURRENT_DATE) > 90
),
in_market_customers AS (
    SELECT 
        contact_id,
        name,
        phone,
        email,
        auto_in_market_aim_propensity_score
    FROM 
        contacts
    WHERE 
        auto_in_market_aim_propensity_score > 750
),
ranked_recommendations AS (
    SELECT 
        r.contact_id,
        r.stock,
        r.make,
        r.model,
        r.year,
        r.price,
        ROW_NUMBER() OVER (PARTITION BY r.contact_id ORDER BY r.price DESC) AS rec_num
    FROM 
        Recommendations r
    JOIN 
        aged_inventory i ON r.stock = i.stock
)
SELECT 
    c.contact_id,
    c.name AS customer_name,
    c.phone AS customer_phone,
    c.email AS customer_email,
    c.auto_in_market_aim_propensity_score,
    MAX(CASE WHEN rr.rec_num = 1 THEN rr.stock END) AS rec1_stock,
    MAX(CASE WHEN rr.rec_num = 1 THEN rr.make END) AS rec1_make,
    MAX(CASE WHEN rr.rec_num = 1 THEN rr.model END) AS rec1_model,
    MAX(CASE WHEN rr.rec_num = 1 THEN rr.year END) AS rec1_year,
    MAX(CASE WHEN rr.rec_num = 1 THEN rr.price END) AS rec1_price,
    MAX(CASE WHEN rr.rec_num = 2 THEN rr.stock END) AS rec2_stock,
    MAX(CASE WHEN rr.rec_num = 2 THEN rr.make END) AS rec2_make,
    MAX(CASE WHEN rr.rec_num = 2 THEN rr.model END) AS rec2_model,
    MAX(CASE WHEN rr.rec_num = 2 THEN rr.year END) AS rec2_year,
    MAX(CASE WHEN rr.rec_num = 2 THEN rr.price END) AS rec2_price,
    MAX(CASE WHEN rr.rec_num = 3 THEN rr.stock END) AS rec3_stock,
    MAX(CASE WHEN rr.rec_num = 3 THEN rr.make END) AS rec3_make,
    MAX(CASE WHEN rr.rec_num = 3 THEN rr.model END) AS rec3_model,
    MAX(CASE WHEN rr.rec_num = 3 THEN rr.year END) AS rec3_year,
    MAX(CASE WHEN rr.rec_num = 3 THEN rr.price END) AS rec3_price
FROM 
    in_market_customers c
LEFT JOIN 
    ranked_recommendations rr ON c.contact_id = rr.contact_id
GROUP BY 
    c.contact_id, 
    c.name, 
    c.phone, 
    c.email, 
    c.auto_in_market_aim_propensity_score
HAVING 
    MAX(CASE WHEN rr.rec_num = 1 THEN rr.stock END) IS NOT NULL
ORDER BY 
    c.auto_in_market_aim_propensity_score DESC;