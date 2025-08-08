/*
   Create a map between sales makes abbreviations and the closest make in the MAKES table.
*/

DROP TABLE IF EXISTS public.make_mappings;

-- Step 1: Create a temporary table to store the mappings
CREATE TABLE public.make_mappings (
    abbreviation VARCHAR(2),
    closest_make VARCHAR(256)
);

-- Choose a schema to pick makes abbreviations from
SET SEARCH_PATH TO dg1;

-- Step 2: Populate the make_mappings table with closest matches
INSERT INTO public.make_mappings (abbreviation, closest_make)
SELECT DISTINCT
    abbreviation,
    make
FROM (
    SELECT
        LEFT(s.make, 2) AS abbreviation,
        m.make,
        ROW_NUMBER() OVER (PARTITION BY LEFT(s.make, 2) ORDER BY LENGTH(m.make)) AS rn
    FROM sales s
    JOIN public.MAKES m
    ON LOWER(LEFT(m.make, 1)) = LOWER(LEFT(s.make, 1))
    AND (
        POSITION(LOWER(SUBSTRING(s.make, 2, 1)) IN LOWER(m.make)) > 1
        OR POSITION(LOWER(SUBSTRING(s.make, 2, 1)) IN SPLIT_PART(LOWER(m.make), ' ', 2)) = 1
    )
    WHERE LENGTH(s.make) = 2
) subquery
WHERE rn = 1
  AND NOT EXISTS (
      SELECT 1
      FROM public.make_mappings mm
      WHERE LOWER(mm.abbreviation) = LOWER(subquery.abbreviation)
  );