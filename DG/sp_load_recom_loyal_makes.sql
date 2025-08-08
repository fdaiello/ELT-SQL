CREATE OR REPLACE PROCEDURE dg.sp_load_recom_loyal_makes()
AS $$
BEGIN

   -- Create a temporary table to store filtered inventory data with specified sort keys.
    CREATE TEMP TABLE inventory_filtered (
        vin VARCHAR,
        year INTEGER,
        make VARCHAR,
        model VARCHAR,
        trim VARCHAR,
        body VARCHAR,
        price NUMERIC(18, 2),
        stock VARCHAR,
        date_out_stock DATE
    )
    SORTKEY (make, price);

    -- Insert filtered data into the temporary table, selecting only one record for each vin
    INSERT INTO inventory_filtered
    SELECT
        vin,
        year,
        make,
        model,
        trim,
        body,
        price,
        stock,
        date_out_stock
    FROM (
        SELECT
            v.vin,
            v.year,
            v.make,
            v.model,
            v.trim,
            v.body,
            v.price,
            v.stock,
            v.date_out_stock,
            ROW_NUMBER() OVER (PARTITION BY v.vin ORDER BY v.date_in_stock DESC) AS rn
        FROM
            inventory v
        WHERE
            v.price IS NOT NULL
            AND v.price > 0
            AND v.stock IS NOT NULL
            AND v.date_out_stock IS NULL
            AND v.available = TRUE
    ) subquery
    WHERE rn = 1;

    DELETE FROM recommendations WHERE rec_type = 'loyal_makes';

    -- Generates a list of vehicle recommendations based on *loyalist* relationships with specific brands (makes).
    -- It matches users who are loyal to certain vehicle brands and ranks the recommended vehicles by price.
    -- Considers users' spending power and ensures the selected vehicles are within 80% of their spending power.
    INSERT INTO recommendations (contact_id,
        name,
        first_name,
        last_name,
        email,
        phone,
        address_1,
        address_2,
        city,
        state,
        zip,
        vin,
        year,
        make,
        model,
        trim,
        body,
        price,
        stock,
        rec_type
        )
    WITH ranked_loyal_makes AS (
         SELECT
            c.contact_id,
            c.name,
            c.first_name,
            c.last_name,
            c.email,
            c.phone,
            c.address_1,
            c.address_2,
            c.city,
            c.state,
            c.zip,
            v.vin,
            v.year,
            v.make,
            v.model,
            v.trim,
            v.body,
            v.price,
            v.stock,
            1 AS rank,
            ROW_NUMBER() OVER (
                PARTITION BY c.consumer_key
                ORDER BY
                    v.price ASC
            ) AS row_num
        FROM
            contacts c
            JOIN ixi.consumers_makes cm ON c.consumer_key = cm.consumer_key 
            JOIN ixi.relationtypes r ON cm.relationtype_id = r.id
            AND r.type = 'Loyalist'
            JOIN ixi.makes m ON cm.make_id = m.id
            JOIN inventory_filtered v ON LOWER(v.make) = LOWER(m.make)
            LEFT JOIN ixi.consumers ic ON c.consumer_key = ic.consumer_key 
        WHERE
            v.price <= ic.spending_power * 0.8
            AND c.auto_in_market_aim_propensity_score > 700
    )
    SELECT
        contact_id,
        name,
        first_name,
        last_name,
        email,
        phone,
        address_1,
        address_2,
        city,
        state,
        zip,
        vin,
        year,
        make,
        model,
        trim,
        body,
        price,
        stock,
        'loyal_makes' as rec_type
    FROM
        ranked_loyal_makes
    WHERE
        row_num <= 10;

    -- Drop the temporary table.
    DROP TABLE inventory_filtered;

    -- Log the end of the procedure
    RAISE NOTICE 'Completed sp_load_recom_loyal_makes()';
        
END;
$$ LANGUAGE plpgsql;