CREATE OR REPLACE PROCEDURE vault.sp_normalize_operationparts(schema_name VARCHAR) 
LANGUAGE plpgsql
AS $$

BEGIN
    -- Log the start of the procedure
    RAISE NOTICE 'Starting sp_normalize_operationparts for %', schema_name;

    -- Choose schema
    EXECUTE 'SET search_path TO ' || schema_name;

    -- Temp table with vault.services for dealers of current schema
    CREATE TEMP TABLE temp_service_vault AS
    SELECT 
        t.dealer_id || '-' || CAST(s.ro_number AS VARCHAR)        as service_id,
        s.operation_codes,
        s.tech_labor_line,
        s.parts_cost,
        s.parts_sale,
        s.parts_sale_type,
        s.part_number,
        s.part_description,
        s.part_quantity,
        s.parts_unit_cost,
        s.parts_unit_sale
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
            SPLIT_PART(parts_cost, ''|'', 1) AS parts_cost,
            SPLIT_PART(parts_sale, ''|'', 1) AS parts_sale,
            SPLIT_PART(parts_sale_type, ''|'', 1) AS parts_sale_type,
            SPLIT_PART(part_number, ''|'', 1) AS part_number,
            SPLIT_PART(part_description, ''|'', 1) AS part_description,
            SPLIT_PART(part_quantity, ''|'', 1) AS part_quantity,
            SPLIT_PART(parts_unit_cost, ''|'', 1) AS parts_unit_cost,
            SPLIT_PART(parts_unit_sale, ''|'', 1) AS parts_unit_sale
        FROM temp_service_vault';

    -- Dynamically add UNION ALL for additional parts (2 to 10)
    FOR i IN 2..20 LOOP
        EXECUTE 'INSERT INTO temp_suboperation_list
            SELECT
                service_id,
                SPLIT_PART(operation_codes, ''|'', ' || i || ') AS operation_codes,
                SPLIT_PART(tech_labor_line, ''|'', ' || i || ') AS tech_labor_line,
                SPLIT_PART(parts_cost, ''|'', ' || i || ') AS parts_cost,
                SPLIT_PART(parts_sale, ''|'', ' || i || ') AS parts_sale,
                SPLIT_PART(parts_sale_type, ''|'', ' || i || ') AS parts_sale_type,
                SPLIT_PART(part_number, ''|'', ' || i || ') AS part_number,
                SPLIT_PART(part_description, ''|'', ' || i || ') AS part_description,
                SPLIT_PART(part_quantity, ''|'', ' || i || ') AS part_quantity,
                SPLIT_PART(parts_unit_cost, ''|'', ' || i || ') AS parts_unit_cost,
                SPLIT_PART(parts_unit_sale, ''|'', ' || i || ') AS parts_unit_sale
                FROM temp_service_vault';
    END LOOP;

    -- Create a temporary table with the second level of split parts
    EXECUTE 'CREATE TEMP TABLE temp_operationparts AS
        SELECT
            service_id,
            operation_codes,
            tech_labor_line,
            SPLIT_PART(parts_cost, ''^'', 1) AS parts_cost,
            SPLIT_PART(parts_sale, ''^'', 1) AS parts_sale,
            SPLIT_PART(parts_sale_type, ''^'', 1) AS parts_sale_type,
            SPLIT_PART(part_number, ''^'', 1) AS part_number,
            SPLIT_PART(part_description, ''^'', 1) AS part_description,
            SPLIT_PART(part_quantity, ''^'', 1) AS part_quantity,
            SPLIT_PART(parts_unit_cost, ''^'', 1) AS parts_unit_cost,
            SPLIT_PART(parts_unit_sale, ''^'', 1) AS parts_unit_sale
        FROM temp_suboperation_list';

    -- Dynamically add UNION ALL for additional parts (2 to 10)
    FOR i IN 2..20 LOOP
        EXECUTE 'INSERT INTO temp_operationparts
            SELECT
                service_id,
                operation_codes,
                tech_labor_line,
                SPLIT_PART(parts_cost, ''^'', ' || i || ') AS parts_cost,
                SPLIT_PART(parts_sale, ''^'', ' || i || ') AS parts_sale,
                SPLIT_PART(parts_sale_type, ''^'', ' || i || ') AS parts_sale_type,
                SPLIT_PART(part_number, ''^'', ' || i || ') AS part_number,
                SPLIT_PART(part_description, ''^'', ' || i || ') AS part_description,
                SPLIT_PART(part_quantity, ''^'', ' || i || ') AS part_quantity,
                SPLIT_PART(parts_unit_cost, ''^'', ' || i || ') AS parts_unit_cost,
                SPLIT_PART(parts_unit_sale, ''^'', ' || i || ') AS parts_unit_sale
                FROM temp_suboperation_list';
    END LOOP;

    -- Delete previous operationsparts - in case was previously run
    DELETE FROM operationparts
    WHERE operation_id IN (
        SELECT DISTINCT so.service_id + '-' + so.operation_codes + '-' + so.tech_labor_line as operation_id 
        FROM temp_operationparts so
    );

    -- Insert into operationsparts table
    INSERT INTO operationparts
     (
        operation_id,
        parts_cost,
        parts_sale,
        parts_sale_type,
        part_number,
        part_description,
        part_quantity,
        parts_unit_cost,
        parts_unit_sale
     )
    SELECT DISTINCT 
        so.service_id + '-' + so.operation_codes + '-' + so.tech_labor_line as operation_id ,
        COALESCE(TRY_CAST(so.parts_cost AS NUMERIC),0) AS parts_cost,
        COALESCE(TRY_CAST(so.parts_sale AS NUMERIC),0) AS parts_sale,
        so.parts_sale_type,
        so.part_number,
        so.part_description,
        COALESCE(TRY_CAST(so.part_quantity AS NUMERIC),0) AS part_quantity,
        COALESCE(TRY_CAST(so.parts_unit_cost AS NUMERIC),0) AS parts_unit_cost,
        COALESCE(TRY_CAST(so.parts_unit_sale AS NUMERIC),0) AS parts_unit_sale
    FROM temp_operationparts so;

    -- Drop temp tables
    DROP TABLE temp_service_vault;
    DROP TABLE temp_suboperation_list;
    DROP TABLE temp_operationparts;
    
    -- Log the end of the procedure
    RAISE NOTICE 'Completed sp_normalize_operationparts for %', schema_name;
END;
$$;