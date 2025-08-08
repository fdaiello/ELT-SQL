-- Change to desired schema according to target Dealer Group
SET search_path TO dg1;

-- How many cars were sold last year, broken down by brand?
SELECT 
    make,
    COUNT(*) AS cars_sold
FROM 
    Inventory
WHERE 
    date_out_stock BETWEEN DATE_TRUNC('year', CURRENT_DATE) - INTERVAL '1 year' 
                        AND DATE_TRUNC('year', CURRENT_DATE) - INTERVAL '1 day'
GROUP BY 
    make
ORDER BY 
    cars_sold DESC;

    