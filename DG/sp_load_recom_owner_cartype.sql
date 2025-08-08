CREATE OR REPLACE PROCEDURE dg.sp_load_recom_owner_cartype()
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
    SORTKEY (body, price);

    -- Insert filtered data into the temporary table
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

    DELETE FROM recommendations WHERE rec_type = 'owner_cartype';

    -- Generates a list of vehicle recommendations based on ownership relationships with specific car types.
    -- It matches users who own certain vehicle types and ranks the recommended vehicles by price.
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
        rec_type)
    WITH ranked_owned_cartypes AS (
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
            2 AS rank,
            ROW_NUMBER() OVER (
                PARTITION BY c.consumer_key
                ORDER BY
                    v.price ASC
            ) AS row_num
        FROM
            contacts c
            JOIN ixi.consumers ecc ON c.consumer_key = ecc.consumer_key
            JOIN ixi.consumers_cartypes cc ON c.consumer_key = cc.consumer_key 
            JOIN ixi.relationtypes r ON cc.relationtype_id = r.id
            AND r.type = 'Owner'
            JOIN ixi.cartypes_patterns cp ON cc.cartype_id = (
                SELECT
                    ct.id
                FROM
                    ixi.cartypes ct
                WHERE
                    ct.cartype = cp.cartype
            )
            JOIN inventory_filtered v ON LOWER(v.body) = LOWER(cp.pattern)
        WHERE
            v.price <= ecc.spending_power * 0.8
        AND
            c.auto_in_market_aim_propensity_score > 700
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
        'owner_cartype'
    FROM
        ranked_owned_cartypes
    WHERE
        row_num <= 10;

    -- Drop the temporary table.
    DROP TABLE inventory_filtered;

    -- Log the end of the procedure
    RAISE NOTICE 'Completed sp_load_recom_owner_cartype()';    
        
END;
$$ LANGUAGE plpgsql;