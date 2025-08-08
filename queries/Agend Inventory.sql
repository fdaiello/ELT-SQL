-- Change to desired schema according to target Dealer Group
SET search_path TO dg1;

-- Aged Inventory: Treshold 90 days
SELECT DISTINCT Stock, Make, Model, Year, "Trim", Body, Price, DATEDIFF(D,date_in_stock,CURRENT_DATE) AS "Days in Stock"
FROM inventory
WHERE available
AND "Days in Stock" > 60
ORDER BY "Days in Stock" DESC;
