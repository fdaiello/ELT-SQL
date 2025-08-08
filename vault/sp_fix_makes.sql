CREATE OR REPLACE PROCEDURE vault.sp_fix_makes(schema_name VARCHAR) 
LANGUAGE plpgsql 
AS $$ 

BEGIN 

    -- Log the start of the procedure
    RAISE NOTICE 'Starting sp_fix_makes for %', schema_name;

    -- Choose schema
    EXECUTE 'SET search_path TO ' || schema_name;

    -- Step 1: Update the sales table with the closest match from the shortening mapping table
    UPDATE sales s
    SET make = mm.closest_make
    FROM public.make_mappings mm
    WHERE LOWER(s.make) = LOWER(mm.abbreviation)
    AND LEN(s.make) = 2;

    -- Step 2: Update the services table with the closest match from the shortening mapping table
    UPDATE services s
    SET make = mm.closest_make
    FROM public.make_mappings mm
    WHERE LOWER(s.make) = LOWER(mm.abbreviation)
    AND LEN(s.make) = 2;

    -- Step 3: Update the sales table based on model match
    UPDATE sales s
    SET make = m.make
    FROM public.models m
    WHERE LOWER(s.model) = LOWER(m.model)
    AND LEN(s.make) = 2;   

    -- Step 4: Update the services table based on model match
    UPDATE services s
    SET make = m.make   
    FROM public.models m
    WHERE LOWER(s.model) = LOWER(m.model)
    AND LEN(s.make) = 2;

    -- Log the completion of the procedure
    RAISE NOTICE 'Completed sp_fix_makes for %', schema_name;

END;
$$;