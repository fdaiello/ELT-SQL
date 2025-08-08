CREATE OR REPLACE PROCEDURE vault.sp_normalize_operations(schema_name VARCHAR) 
LANGUAGE plpgsql
AS $$

BEGIN
    -- Log the start of the procedure
    RAISE NOTICE 'Starting sp_normalize_operations for %', schema_name;

    -- Choose schema
    EXECUTE 'SET search_path TO ' || schema_name;

    -- Temp table with vault.services for dealers of current schema
    CREATE TEMP TABLE temp_service_vault AS
    SELECT 
        t.dealer_id || '-' || CAST(s.ro_number AS VARCHAR)        as service_id,
        s.operation_codes,
        s.operation_code_descriptions,
        s.labor_cause,
        s.labor_complaint,
        s.labor_correction,
        s.labor_comments,
        s.labor_bill_hours,
        s.labor_bill_rate,
        s.operation_sale_types as sale_types,
        LEFT(s.operation_line_number, 300) as line_number,
        s.operation_line_cost as line_cost,
        s.operation_line_sale as line_sale,
        s.tech_labor_line
    FROM vault.services s
    LEFT JOIN bocore.tenants t ON LEFT(s.vendor_dealer_id, 8) = t.dealervault_id
    WHERE t.schema = schema_name
    AND s.ro_number IS NOT NULL
    AND s.date_processed IS NULL;

    -- Create a temporary table with UNION for all split parts
    EXECUTE 'CREATE TEMP TABLE temp_operation_codes AS
        SELECT
            service_id,
            SPLIT_PART(operation_codes, ''|'', 1) AS operation_codes,
            SPLIT_PART(operation_code_descriptions, ''|'', 1) AS operation_descriptions,
            SPLIT_PART(labor_cause, ''|'', 1) AS labor_cause,
            SPLIT_PART(labor_complaint, ''|'', 1) AS labor_complaint,
            SPLIT_PART(labor_correction, ''|'', 1) AS labor_correction,
            SPLIT_PART(labor_comments, ''|'', 1) AS labor_comments,
            SPLIT_PART(labor_bill_hours, ''|'', 1) AS labor_bill_hours,
            SPLIT_PART(labor_bill_rate, ''|'', 1) AS labor_bill_rate,
            SPLIT_PART(sale_types, ''|'', 1) AS sale_types,
            SPLIT_PART(line_number, ''|'', 1) AS line_number,
            SPLIT_PART(line_cost, ''|'', 1) AS line_cost,
            SPLIT_PART(line_sale, ''|'', 1) AS line_sale,
            SPLIT_PART(tech_labor_line, ''|'', 1) AS tech_labor_line
        FROM temp_service_vault';

    -- Dynamically add UNION ALL for additional parts (2 to 10)
    FOR i IN 2..20 LOOP
        EXECUTE 'INSERT INTO temp_operation_codes
            SELECT
                service_id,
                SPLIT_PART(operation_codes, ''|'', ' || i || ') AS operation_codes,
                SPLIT_PART(operation_code_descriptions, ''|'', ' || i || ') AS operation_descriptions,
                SPLIT_PART(labor_cause, ''|'', ' || i || ') AS labor_cause,
                SPLIT_PART(labor_complaint, ''|'', ' || i || ') AS labor_complaint,
                SPLIT_PART(labor_correction, ''|'', ' || i || ') AS labor_correction,
                SPLIT_PART(labor_comments, ''|'', ' || i || ') AS labor_comments,
                SPLIT_PART(labor_bill_hours, ''|'', ' || i || ') AS labor_bill_hours,
                SPLIT_PART(labor_bill_rate, ''|'', ' || i || ') AS labor_bill_rate,
                SPLIT_PART(sale_types, ''|'', ' || i || ') AS sale_types,
                SPLIT_PART(line_number, ''|'', ' || i || ') AS line_number,
                SPLIT_PART(line_cost, ''|'', ' || i || ') AS line_cost,
                SPLIT_PART(line_sale, ''|'', ' || i || ') AS line_sale,
                SPLIT_PART(tech_labor_line, ''|'', ' || i || ') AS tech_labor_line
            FROM temp_service_vault';
    END LOOP;
    
    -- Insert into operations table if not exists
    INSERT INTO operations
     (
        operation_id,
        service_id,
        code,
        description,
        labor_cause,
        labor_complaint,
        labor_correction,
        labor_comments,
        labor_bill_hours,
        labor_bill_rate,
        sale_type,
        line_number,
        line_cost,
        line_sale
     )
    SELECT DISTINCT 
        tsc.service_id + '-' + tsc.operation_codes + '-' + tsc.tech_labor_line as operation_id,
        tsc.service_id,
        tsc.operation_codes,
        tsc.operation_descriptions,
        tsc.labor_cause,
        tsc.labor_complaint,
        tsc.labor_correction,
        tsc.labor_comments,
        COALESCE(TRY_CAST (tsc.labor_bill_hours AS NUMERIC),0) AS labor_bill_hours,
        COALESCE(TRY_CAST (tsc.labor_bill_rate AS NUMERIC),0) AS labor_bill_rate,
        tsc.sale_types,
        tsc.line_number,
        COALESCE(TRY_CAST (tsc.line_cost AS NUMERIC),0) AS line_cost,
        COALESCE(TRY_CAST (tsc.line_sale AS NUMERIC),0) AS line_sale
    FROM temp_operation_codes tsc
    LEFT JOIN operations sc ON tsc.service_id + '-' + tsc.operation_codes + '-' + tsc.tech_labor_line  = sc.operation_id
    WHERE sc.code IS NULL
        AND tsc.operation_codes IS NOT NULL
        AND tsc.operation_codes <> '';

    -- Drop temp tables
    DROP TABLE temp_service_vault;
    DROP TABLE temp_operation_codes;
    
    -- Log the end of the procedure
    RAISE NOTICE 'Completed sp_normalize_operations for %', schema_name;
END;
$$;