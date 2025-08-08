CREATE OR REPLACE PROCEDURE recall.sp_load_cars_to_check(p_schema_name VARCHAR(256))
LANGUAGE plpgsql
AS $$
DECLARE
    rows_inserted INT;
BEGIN
    -- Set search path to the specified schema
    EXECUTE 'SET search_path TO ' || quote_ident(p_schema_name);
    
    -- Insert data from future appointments joined with inventory
    INSERT INTO recall.cars_to_check (
        vin,
        year,
        make,
        model,
        style,
        stock_number,
        store_number,
        new_used
    )
    SELECT DISTINCT
        a.vin,
        COALESCE(i.year, a.year) AS year,
        COALESCE(i.make, a.make) AS make,
        COALESCE(i.model, a.model) AS model,
        i.trim AS style,
        CASE 
            WHEN i.stock IS NULL OR TRIM(i.stock) = '' THEN a.vin
            ELSE i.stock
        END AS stock_number,
        p_schema_name || '-' || a.dealer_id AS store_number,
        CASE 
            WHEN i.new_used IS NOT NULL AND TRIM(i.new_used) != '' THEN UPPER(i.new_used)
            WHEN COALESCE(i.year, a.year) = EXTRACT(YEAR FROM CURRENT_DATE) THEN 'NEW'
            ELSE 'USED'
        END AS new_used
    FROM appointments a
    LEFT JOIN inventory i ON a.vin = i.vin AND a.dealer_id = i.dealer_id
    WHERE a.appointment_date >= CURRENT_DATE
      AND a.vin IS NOT NULL
      AND TRIM(a.vin) != ''
      AND NOT EXISTS (
          SELECT 1 
          FROM recall.cars_to_check c 
          WHERE c.vin = a.vin
      );
    
    -- Get the count of inserted rows
    GET DIAGNOSTICS rows_inserted = ROW_COUNT;
    
    RAISE NOTICE 'recall.sp_load_cars_to_check completed for schema: %. Rows inserted: %', 
        p_schema_name, rows_inserted;
END;
$$;