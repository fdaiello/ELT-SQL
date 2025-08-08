CREATE OR REPLACE PROCEDURE vault.sp_normalize_suboperations(schema_name VARCHAR) 
LANGUAGE plpgsql
AS $$

BEGIN
    -- Log the start of the procedure
    RAISE NOTICE 'Starting sp_normalize_suboperation for %', schema_name;

    -- Choose schema
    EXECUTE 'SET search_path TO ' || schema_name;

    -- Temp table with vault.services for dealers of current schema
    CREATE TEMP TABLE temp_service_vault AS
    SELECT 
        t.dealer_id || '-' || CAST(s.ro_number AS VARCHAR)        as service_id,
        s.operation_codes,
        s.tech_labor_line,
        s.tech_number,
        s.tech_name,
        s.labor_tech_hours as tech_hours,
        s.labor_tech_rate as tech_rate
    FROM vault.services s
    LEFT JOIN bocore.tenants t ON LEFT(s.vendor_dealer_id, 8) = t.dealervault_id
    WHERE t.schema = schema_name
    AND s.ro_number IS NOT NULL
    AND s.date_processed IS NULL;

    -- Create a temporary table with UNION for all split parts
    EXECUTE 'CREATE TEMP TABLE temp_suboperation_list AS
        SELECT
            service_id,
            SPLIT_PART(operation_codes, ''|'', 1) AS operation_codes,
            SPLIT_PART(tech_labor_line, ''|'', 1) AS tech_labor_line,
            SPLIT_PART(tech_number, ''|'', 1) AS tech_number,
            SPLIT_PART(tech_name, ''|'', 1) AS tech_name,
            SPLIT_PART(tech_hours, ''|'', 1) AS tech_hours,
            SPLIT_PART(tech_rate, ''|'', 1) AS tech_rate
        FROM temp_service_vault';

    -- Dynamically add UNION ALL for additional parts (2 to 10)
    FOR i IN 2..20 LOOP
        EXECUTE 'INSERT INTO temp_suboperation_list
            SELECT
                service_id,
                SPLIT_PART(operation_codes, ''|'', ' || i || ') AS operation_codes,
                SPLIT_PART(tech_labor_line, ''|'', ' || i || ') AS tech_labor_line,
                SPLIT_PART(tech_number, ''|'', ' || i || ') AS tech_number,
                SPLIT_PART(tech_name, ''|'', ' || i || ') AS tech_name,
                SPLIT_PART(tech_hours, ''|'', ' || i || ') AS tech_hours,
                SPLIT_PART(tech_rate, ''|'', ' || i || ') AS tech_rate
                FROM temp_service_vault';
    END LOOP;

    -- Create a temporary table with the second level of split parts
    EXECUTE 'CREATE TEMP TABLE temp_suboperation AS
        SELECT
            service_id,
            operation_codes,
            tech_labor_line,
            SPLIT_PART(tech_number, ''^'', 1) AS tech_number,
            SPLIT_PART(tech_name, ''^'', 1) AS tech_name,
            SPLIT_PART(tech_hours, ''^'', 1) AS tech_hours,
            SPLIT_PART(tech_rate, ''^'', 1) AS tech_rate
        FROM temp_suboperation_list';

    -- Dynamically add UNION ALL for additional parts (2 to 10)
    FOR i IN 2..20 LOOP
        EXECUTE 'INSERT INTO temp_suboperation
            SELECT
                service_id,
                operation_codes,
                tech_labor_line,
                SPLIT_PART(tech_number, ''^'', ' || i || ') AS tech_number,
                SPLIT_PART(tech_name, ''^'', ' || i || ') AS tech_name,
                SPLIT_PART(tech_hours, ''^'', ' || i || ') AS tech_hours,
                SPLIT_PART(tech_rate, ''^'', ' || i || ') AS tech_rate
                FROM temp_suboperation_list';
    END LOOP;

    -- Delete previous suboperations - in case was previously run
    DELETE FROM suboperations
    WHERE operation_id IN (
        SELECT DISTINCT so.service_id + '-' + so.operation_codes + '-' + so.tech_labor_line as operation_id 
        FROM temp_suboperation so
    );

    -- Insert into suboperations table
    INSERT INTO suboperations
     (
        operation_id,
        tech_number,
        tech_name,
        tech_hours,
        tech_rate
     )
    SELECT DISTINCT 
        so.service_id + '-' + so.operation_codes + '-' + so.tech_labor_line as operation_id ,
        so.tech_number,
        so.tech_name,
        COALESCE(TRY_CAST (so.tech_hours AS NUMERIC),0) AS tech_hours,
        COALESCE(TRY_CAST (so.tech_rate AS NUMERIC),0) AS tech_rate
    FROM temp_suboperation so;

    -- Drop temp tables
    DROP TABLE temp_service_vault;
    DROP TABLE temp_suboperation_list;
    DROP TABLE temp_suboperation;
    
    -- Log the end of the procedure
    RAISE NOTICE 'Completed sp_normalize_suboperation for %', schema_name;
END;
$$;