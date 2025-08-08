-- Change to desired schema according to target Dealer Group
SET search_path TO dg1;

-- Can you break down make and models by average time in stock
SELECT 
    make,
    model,
    COUNT(*) AS total_vehicles,
    AVG(
        CASE 
            WHEN date_out_stock IS NOT NULL THEN 
                DATEDIFF(day, date_in_stock, date_out_stock)
            ELSE 
                DATEDIFF(day, date_in_stock, CURRENT_DATE)
        END
    ) AS avg_days_in_stock,
    COUNT(CASE WHEN date_out_stock IS NULL THEN 1 END) AS currently_in_stock,
    COUNT(CASE WHEN date_out_stock IS NOT NULL THEN 1 END) AS sold_vehicles
FROM 
    Inventory
WHERE 
    date_in_stock IS NOT NULL
GROUP BY 
    make, 
    model
ORDER BY 
    make,
    model;