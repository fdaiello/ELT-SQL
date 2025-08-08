-- Show me who visited my website in the last 45
SELECT
   firstname,
   lastname,
   email,
   city,
   state,
   date_and_time
FROM
    visitors
WHERE
    date_and_time >= DATEADD(day, -45, GETDATE())
ORDER BY
    date_and_time DESC;