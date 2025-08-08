CREATE OR REPLACE PROCEDURE dg.sp_add_table_tmp()
 LANGUAGE plpgsql
AS $$

BEGIN
    FOR i IN 1..9 LOOP

        -- Print the schema name to the console
        RAISE NOTICE 'dg.sp_add_tables() - Processing schema: dg(%)', i;
        
        -- Set path
        EXECUTE 'SET search_path TO dg' || i;

        DROP TABLE IF EXISTS service_codes;
        DROP TABLE IF EXISTS service_technicals;
        DROP TABLE IF EXISTS technicals;

        --- Service Operations
        CREATE TABLE IF NOT EXISTS operations (
            operation_id VARCHAR NOT NULL,
            service_id VARCHAR,
            code VARCHAR,
            description VARCHAR(max),
            labor_cause VARCHAR(max),
            labor_complaint VARCHAR(max),
            labor_correction VARCHAR(max),
            labor_comments VARCHAR(max),
            labor_bill_hours NUMERIC,
            labor_bill_rate NUMERIC,
            sale_type VARCHAR,
            line_number VARCHAR,
            line_cost NUMERIC,
            line_sale NUMERIC
        ) SORTKEY (operation_id);

        --- Sub Operations
        CREATE TABLE IF NOT EXISTS suboperations (
            suboperation_id INT IDENTITY(1,1) PRIMARY KEY,
            operation_id VARCHAR,
            tech_number VARCHAR,
            tech_name VARCHAR,
            tech_hours NUMERIC,
            tech_rate NUMERIC
        ) SORTKEY (operation_id);

        --- Operation Parts
        CREATE TABLE IF NOT EXISTS operationparts (
            operationpart_id INT IDENTITY(1,1) PRIMARY KEY,
            operation_id VARCHAR,
            parts_cost NUMERIC,
            parts_sale NUMERIC,
            parts_sale_type VARCHAR,
            part_number VARCHAR,
            part_description VARCHAR,
            part_quantity NUMERIC,
            parts_unit_cost NUMERIC,
            parts_unit_sale NUMERIC
        ) SORTKEY (operationpart_id);   


        -- Print the schema name to the console
        RAISE NOTICE 'dg.sp_add_tables() - Finished processing schema: dg(%)', i;

    END LOOP;


END;
$$