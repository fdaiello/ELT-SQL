/*
  Generate makes table based on distinct makes in inventory
  Using DG1 but supposing same makes will apply to others.
*/

-- Create the public.makes table with an auto-generated primary key
CREATE TABLE public.makes (
    make_id INT IDENTITY(1,1) PRIMARY KEY,
    make VARCHAR(256) NOT NULL
);

-- Insert distinct makes from dg1.INVENTORY into public.makes with standardized format
INSERT INTO public.makes (make)
SELECT DISTINCT
    INITCAP(make) AS make
FROM dg1.INVENTORY
WHERE make IS NOT NULL;

-- Verify the inserted data
SELECT * FROM public.makes;

-- This is duplicated by 'Rools Roice' with space
delete public.makes where make = 'Rolls-Roice'

