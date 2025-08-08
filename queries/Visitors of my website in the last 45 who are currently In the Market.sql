SET search_path TO dg1;

-- Show me who visited my website in the last 45 and are currently in the market
SELECT
   firstname,
   lastname,
   email,
   city,
   state,
   date_and_time
FROM
    visitors v
JOIN
    ixi.consumers i on v.consumer_key = i.consumer_key
AND
    i.auto_in_market_aim_propensity_score > 750
WHERE
    date_and_time >= DATEADD(day, -45, CURRENT_DATE)
ORDER BY
    date_and_time DESC;