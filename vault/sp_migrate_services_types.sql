CREATE OR REPLACE PROCEDURE vault.sp_migrate_services_types()
LANGUAGE plpgsql 
AS $$

DECLARE
    rec RECORD;
BEGIN

    -- Declare a cursor to iterate over distinct schema names
    FOR rec IN
        SELECT DISTINCT schema
        FROM bocore.tenants
        WHERE schema IS NOT NULL
        ORDER BY schema
    LOOP
        -- Print the schema name to the console
        RAISE NOTICE 'Updating services table in schema: (%)', rec.schema;

        EXECUTE 'SET search_path TO ' || quote_ident(rec.schema);

        ALTER TABLE services ADD COLUMN open_date_new DATE;
        UPDATE services SET open_date_new = TRY_CAST(open_date AS DATE);
        ALTER TABLE services DROP COLUMN open_date;
        ALTER TABLE services RENAME COLUMN open_date_new TO open_date;

        ALTER TABLE services ADD COLUMN close_date_new DATE;
        UPDATE services SET close_date_new = TRY_CAST(close_date AS DATE);
        ALTER TABLE services DROP COLUMN close_date;
        ALTER TABLE services RENAME COLUMN close_date_new TO close_date;

        ALTER TABLE services ADD COLUMN appointment_date_new DATE;
        UPDATE services SET appointment_date_new = TRY_CAST(appointment_date AS DATE);
        ALTER TABLE services DROP COLUMN appointment_date;
        ALTER TABLE services RENAME COLUMN appointment_date_new TO appointment_date;

        ALTER TABLE services ADD COLUMN post_time_new TIME;
        UPDATE services SET post_time_new = TRY_CAST(post_time AS TIME);
        ALTER TABLE services DROP COLUMN post_time;
        ALTER TABLE services RENAME COLUMN post_time_new TO post_time;

        ALTER TABLE services ADD COLUMN promise_date_new DATE;
        UPDATE services SET promise_date_new = TRY_CAST(promise_date AS DATE);
        ALTER TABLE services DROP COLUMN promise_date;
        ALTER TABLE services RENAME COLUMN promise_date_new TO promise_date;

        ALTER TABLE services ADD COLUMN promise_time_new TIME;
        UPDATE services SET promise_time_new = TRY_CAST(promise_time AS TIME);
        ALTER TABLE services DROP COLUMN promise_time;
        ALTER TABLE services RENAME COLUMN promise_time_new TO promise_time;

        ALTER TABLE services ADD COLUMN print_time_new TIME;
        UPDATE services SET print_time_new = TRY_CAST(print_time AS TIME);
        ALTER TABLE services DROP COLUMN print_time;
        ALTER TABLE services RENAME COLUMN print_time_new TO print_time;

        ALTER TABLE services ADD COLUMN total_cost_new NUMERIC(18, 2);
        UPDATE services SET total_cost_new = TRY_CAST(total_cost AS NUMERIC(18, 2));
        ALTER TABLE services DROP COLUMN total_cost;
        ALTER TABLE services RENAME COLUMN total_cost_new TO total_cost;

        ALTER TABLE services ADD COLUMN total_sale_new NUMERIC(18, 2);
        UPDATE services SET total_sale_new = TRY_CAST(total_sale AS NUMERIC(18, 2));
        ALTER TABLE services DROP COLUMN total_sale;
        ALTER TABLE services RENAME COLUMN total_sale_new TO total_sale;

        ALTER TABLE services ADD COLUMN internal_total_cost_new NUMERIC(18, 2);
        UPDATE services SET internal_total_cost_new = TRY_CAST(internal_total_cost AS NUMERIC(18, 2));
        ALTER TABLE services DROP COLUMN internal_total_cost;
        ALTER TABLE services RENAME COLUMN internal_total_cost_new TO internal_total_cost;
        
        ALTER TABLE services ADD COLUMN internal_total_sale_new NUMERIC(18, 2);
        UPDATE services SET internal_total_sale_new = TRY_CAST(internal_total_sale AS NUMERIC(18, 2));
        ALTER TABLE services DROP COLUMN internal_total_sale;
        ALTER TABLE services RENAME COLUMN internal_total_sale_new TO internal_total_sale;

        ALTER TABLE services ADD COLUMN internal_parts_cost_new NUMERIC(18, 2);
        UPDATE services SET internal_parts_cost_new = TRY_CAST(internal_parts_cost AS NUMERIC(18, 2));
        ALTER TABLE services DROP COLUMN internal_parts_cost;
        ALTER TABLE services RENAME COLUMN internal_parts_cost_new TO internal_parts_cost;

        ALTER TABLE services ADD COLUMN internal_parts_sale_new NUMERIC(18, 2);
        UPDATE services SET internal_parts_sale_new = TRY_CAST(internal_parts_sale AS NUMERIC(18, 2));
        ALTER TABLE services DROP COLUMN internal_parts_sale;
        ALTER TABLE services RENAME COLUMN internal_parts_sale_new TO internal_parts_sale;
        
        ALTER TABLE services ADD COLUMN total_parts_cost_new NUMERIC(18, 2);
        UPDATE services SET total_parts_cost_new = TRY_CAST(total_parts_cost AS NUMERIC(18, 2));
        ALTER TABLE services DROP COLUMN total_parts_cost;
        ALTER TABLE services RENAME COLUMN total_parts_cost_new TO total_parts_cost;
        
        ALTER TABLE services ADD COLUMN total_parts_sale_new NUMERIC(18, 2);
        UPDATE services SET total_parts_sale_new = TRY_CAST(total_parts_sale AS NUMERIC(18, 2));
        ALTER TABLE services DROP COLUMN total_parts_sale;
        ALTER TABLE services RENAME COLUMN total_parts_sale_new TO total_parts_sale;

        ALTER TABLE services ADD COLUMN delivery_date_new DATE;
        UPDATE services SET delivery_date_new = TRY_CAST(delivery_date AS DATE);
        ALTER TABLE services DROP COLUMN delivery_date;
        ALTER TABLE services RENAME COLUMN delivery_date_new TO delivery_date;
        
        ALTER TABLE services ADD COLUMN in_service_date_new DATE;
        UPDATE services SET in_service_date_new = TRY_CAST(in_service_date AS DATE);
        ALTER TABLE services DROP COLUMN in_service_date; 
        ALTER TABLE services RENAME COLUMN in_service_date_new TO in_service_date;

        RESET search_path;
    END LOOP;

END;
$$