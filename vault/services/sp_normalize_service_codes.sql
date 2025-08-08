CREATE OR REPLACE PROCEDURE vault.sp_normalize_service_codes(schema_name VARCHAR) 
LANGUAGE plpgsql
AS $$

BEGIN
    -- Log the start of the procedure
    RAISE NOTICE 'Starting sp_normalize_service_codes for %', schema_name;

    -- Choose schema
    EXECUTE 'SET search_path TO ' || schema_name;

    -- Temp table with vault.services for dealers of current schema
    CREATE TEMP TABLE temp_service_vault AS
    SELECT 
        t.dealer_id || '-' || CAST(s.ro_number AS VARCHAR)        as service_id,
        s.operation_codes,
        s.operation_code_descriptions
    FROM vault.services s
    LEFT JOIN bocore.tenants t ON LEFT(s.vendor_dealer_id, 8) = t.dealervault_id
    WHERE t.schema = schema_name
    AND s.date_processed IS NULL;

    -- Temp table with Union for all split parts
    CREATE TEMP TABLE temp_service_codes AS
    SELECT
        service_id,
        SPLIT_PART(operation_codes,'|',1) as service_code,
        SPLIT_PART(operation_code_descriptions,'|',1) as service_desc 
    FROM temp_service_vault

    UNION ALL
    SELECT
        service_id,
        SPLIT_PART(operation_codes,'|',2) as service_code,
        SPLIT_PART(operation_code_descriptions,'|',2) as service_desc 
    FROM temp_service_vault
    
    UNION ALL
    SELECT
        service_id,
        SPLIT_PART(operation_codes,'|',3) as service_code,
        SPLIT_PART(operation_code_descriptions,'|',3) as service_desc 
    FROM temp_service_vault
    
    UNION ALL
    SELECT
        service_id,
        SPLIT_PART(operation_codes,'|',4) as service_code,
        SPLIT_PART(operation_code_descriptions,'|',4) as service_desc 
    FROM temp_service_vault
    
    UNION ALL
    SELECT
        service_id,
        SPLIT_PART(operation_codes,'|',5) as service_code,
        SPLIT_PART(operation_code_descriptions,'|',5) as service_desc 
    FROM temp_service_vault
    
    UNION ALL
    SELECT
        service_id,
        SPLIT_PART(operation_codes,'|',6) as service_code,
        SPLIT_PART(operation_code_descriptions,'|',6) as service_desc 
    FROM temp_service_vault
    
    UNION ALL
    SELECT
        service_id,
        SPLIT_PART(operation_codes,'|',7) as service_code,
        SPLIT_PART(operation_code_descriptions,'|',7) as service_desc 
    FROM temp_service_vault
    
    UNION ALL
    SELECT
        service_id,
        SPLIT_PART(operation_codes,'|',8) as service_code,
        SPLIT_PART(operation_code_descriptions,'|',8) as service_desc 
    FROM temp_service_vault
    
    UNION ALL
    SELECT
        service_id,
        SPLIT_PART(operation_codes,'|',9) as service_code,
        SPLIT_PART(operation_code_descriptions,'|',9) as service_desc 
    FROM temp_service_vault
    
    UNION ALL
    SELECT
        service_id,
        SPLIT_PART(operation_codes,'|',10) as service_code,
        SPLIT_PART(operation_code_descriptions,'|',10) as service_desc 
    FROM temp_service_vault;
    
    -- Insert into service_codes table if not exists
    INSERT INTO service_codes (service_code, service_desc)
    SELECT DISTINCT tsc.service_code, tsc.service_desc
    FROM temp_service_codes tsc
    LEFT JOIN service_codes sc ON tsc.service_code = sc.service_code
    WHERE sc.service_code IS NULL
    AND tsc.service_code IS NOT NULL
    AND tsc.service_code <> '';

    -- Insert into service_service_codes table if not exists
    INSERT INTO service_service_codes (service_id, service_code)
    SELECT DISTINCT tsc.service_id, tsc.service_code
    FROM temp_service_codes tsc
    LEFT JOIN service_service_codes ssc ON tsc.service_id = ssc.service_id AND tsc.service_code = ssc.service_code
    WHERE ssc.service_id IS NULL
    AND tsc.service_code IS NOT NULL
    AND tsc.service_code <> '';

    -- Drop temp tables
    DROP TABLE temp_service_vault;
    DROP TABLE temp_service_codes;
    
    -- Log the end of the procedure
    RAISE NOTICE 'Completed sp_normalize_service_codes for %', schema_name;
END;
$$;