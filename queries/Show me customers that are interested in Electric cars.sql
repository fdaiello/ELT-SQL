-- Show me customers that are interested in Electric cars
SELECT
    c.contact_id,
    c.first_name,
    c.last_name,
    c.email,
    c.phone,
    ic.auto_in_market_aim_propensity_score AS propensity_score,
    d.name as dealer
FROM
    contacts c 
JOIN 
    dealers d ON c.dealer_id = d.dealer_id
JOIN
    ixi.consumers ic ON c.consumer_key = ic.consumer_key
JOIN
    ixi.consumers_cartypes cc ON ic.consumer_key = cc.consumer_key
JOIN
    ixi.cartypes ct ON cc.cartype_id = ct.id
WHERE
    ct.cartype = 'Electric' 
    AND ic.auto_in_market_aim_propensity_score > 750 