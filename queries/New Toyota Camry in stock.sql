-- How many New Toyota Camry do I have in stock?
SELECT 
    COUNT(*) AS camry_in_stock
FROM 
    inventory
WHERE
    make ILIKE 'Toyota'
    AND model ILIKE 'Camry'
    AND new_used = 'New'
    AND available = TRUE;