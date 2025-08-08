-- Change to desired schema according to target Dealer Group
SET search_path TO dg1;

-- Customers In the Market: Treshold 500
SELECT name, email, phone, city, state 
FROM contacts 
WHERE auto_in_market_aim_auto_in_market_aim_propensity_score > 500
