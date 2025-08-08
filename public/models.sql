/*
  Generate models table based on distinct models in inventory
  Using DG1 but supposing same models will apply to others.
*/

DROP TABLE IF EXISTS public.models;

-- Create the public.models table with an auto-generated primary key
CREATE TABLE public.models (
    model_id INT IDENTITY(1,1) PRIMARY KEY,
    make VARCHAR(256) NOT NULL,
    model VARCHAR(256) NOT NULL
);

-- Insert distinct models from dg1.INVENTORY into public.models with standardized format
INSERT INTO public.models (make, model)
SELECT DISTINCT
    INITCAP(make) As make,
    INITCAP(model) AS model
FROM dg1.INVENTORY
WHERE model IS NOT NULL
AND make IS NOT NULL;

-- Remove known duplicate record
DELETE FROM public.models WHERE make = 'Rolls-Royce' and model = 'Cullinan';
DELETE FROM public.models WHERE make = 'Chevrolet Truck' and model = 'Equinox';
DELETE FROM public.models WHERE make = 'Gmc' and model = 'Suburban';

-- Delete ambiguous records
DELETE public.models
WHERE model IN (    
    select model
    from public.models
    group by model
    having count(*) > 1
)

-- Verify the inserted data
SELECT * FROM public.models
ORDER BY make, model;

