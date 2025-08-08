--- Batches created
select batch_id as batches_created, count(*)
from owner_verify.vins_to_verify
where batch_id is not null
and batch_id not like 'n/a%'
group by batch_id;

-- processed batches with time taken
select a.batch_id as processed_batches, max(b.created_at - a.updated_at ) AS time_taken,  count(*) as records
 from owner_verify.vins_verified b
 join owner_verify.vins_to_verify a on a.batch_id = b.batch_id and a.vin = b.vin
 group by a.batch_id;

 -- processed vins count by schema
select "schema", count(*) as vins_validated_count
 from owner_verify.vins_verified b
 join owner_verify.vins_to_verify a on a.batch_id = b.batch_id and a.vin = b.vin
 group by a."schema";

 -- vins to verify with null batch count - verify queue
 select count(*) as vins_in_queue from
  owner_verify.vins_to_verify
  where batch_id is null;

   -- vins verified
 select count(*) as vins_verified from
  owner_verify.vins_verified;

-- Queued batches size
select sum (batch_count) as batch_in_queue_count from (
select dealer_id, CEIL(count(*)/cast(1000 as DECIMAL)) as batch_count
from owner_verify.vins_to_verify
where batch_id is null
group by dealer_id ) as g1;


--- Missed bacthes
select distinct batch_id as open_batches, updated_at
from owner_verify.vins_to_verify
where batch_id not IN
   ( select batch_id from owner_verify.vins_verified );

-- Missed Vins
select vin as missed_vins, schema, dealer_id
from owner_verify.vins_to_verify
where batch_id not in (
    --- Missed bacthes
    select distinct batch_id as open_batches
    from owner_verify.vins_to_verify
    where batch_id not IN
    ( select batch_id from owner_verify.vins_verified )
)
and ( batch_id, vin ) not in (
    select batch_id, vin
    from owner_verify.vins_verified
);

--- Sample of marked contacts
SELECT
  SUM(CASE WHEN is_vin_ownership_transferred = TRUE THEN 1 ELSE 0 END) AS true_count,
  SUM(CASE WHEN is_vin_ownership_transferred = FALSE THEN 1 ELSE 0 END) AS false_count,
  SUM(CASE WHEN is_vin_ownership_transferred IS NULL THEN 1 ELSE 0 END) AS null_count
FROM dg1.contacts;
