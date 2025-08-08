CREATE OR REPLACE PROCEDURE dg.sp_load_phones()
LANGUAGE plpgsql
AS $$
BEGIN

    -- Step 1: Create a temporary table to select the prioritized phone for contacts with NULL phone
    CREATE TEMP TABLE temp_prioritized_phones AS
    SELECT 
        contact_id,
        phone
    FROM (
        SELECT 
            p.contact_id,
            p.phone,
            ROW_NUMBER() OVER (
                PARTITION BY p.contact_id
                ORDER BY 
                    LENGTH(p.phone) DESC, -- Prioritize phones with area code (longer length)
                    CASE 
                        WHEN p.phone_type = 'mobile' THEN 1
                        WHEN p.phone_type = 'home' THEN 2
                        WHEN p.phone_type = 'work' THEN 3
                        ELSE 4 -- Default priority for unknown phone types
                    END
            ) AS row_num
        FROM phones p
        WHERE p.phone IS NOT NULL
          AND TRIM(p.phone) != ''
    ) ranked_phones
    WHERE row_num = 1;

    -- Step 2: Update contacts with the prioritized phone
    UPDATE contacts c
    SET
        phone = tp.phone
    FROM temp_prioritized_phones tp
    WHERE
        (c.phone IS NULL OR TRIM(c.phone) = '')
        AND TRIM(tp.phone) != ''
        AND tp.phone IS NOT NULL
        AND c.contact_id = tp.contact_id;

    -- Step 3: Drop the temporary table
    DROP TABLE temp_prioritized_phones;

    -- Log the end of the procedure
    RAISE NOTICE 'Completed sp_load_phones()';

END;
$$;