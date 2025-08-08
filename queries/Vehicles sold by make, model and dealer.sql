-- Change to desired schema according to target Dealer Group
SET search_path TO dg1;

-- Can you break down vehicles by how frequently sold they are by make, model and dealership
SELECT 
    d.name AS dealership_name,
    s.make,
    s.model,
    COUNT(*) AS vehicles_sold,
    RANK() OVER (PARTITION BY d.dealer_id ORDER BY COUNT(*) DESC) AS rank_within_dealership
FROM 
    SALES s
JOIN 
    DEALERS d ON s.dealer_id = d.dealer_id
GROUP BY 
    d.dealer_id,
    d.name,
    s.make,
    s.model
ORDER BY 
    d.name,
    vehicles_sold DESC;

    