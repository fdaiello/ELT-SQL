CREATE OR REPLACE PROCEDURE dg.sp_check_inmarket()
LANGUAGE plpgsql
AS $$
DECLARE
    rec RECORD;
    total_contacts INT;
    in_market_contacts INT;
    in_market_percentage DECIMAL(5,2);
BEGIN
    FOR rec IN
        SELECT DISTINCT schema AS schema_name
        FROM bocore.tenants
        WHERE schema IS NOT NULL
        ORDER BY schema
    LOOP
        -- Set search path to the current schema
        EXECUTE 'SET search_path TO ' || quote_ident(rec.schema_name);
        
        -- Get total contacts count
        SELECT COUNT(*) INTO total_contacts FROM contacts;
        
        -- Get in-market contacts count (score > 750)
        SELECT COUNT(*) INTO in_market_contacts 
        FROM contacts 
        WHERE auto_in_market_aim_propensity_score > 750;
        
        -- Calculate percentage
        IF total_contacts > 0 THEN
            in_market_percentage := ROUND((in_market_contacts * 100.0) / total_contacts, 2);
        ELSE
            in_market_percentage := 0;
        END IF;
        
        -- Display results
        RAISE NOTICE 'Schema: % | Total Contacts: % | In Market: % | Percentage: %', 
            rec.schema_name, total_contacts, in_market_contacts, in_market_percentage;
    END LOOP;
    
    RAISE NOTICE 'dg.sp_check_inmarket completed for all schemas';
END;
$$;