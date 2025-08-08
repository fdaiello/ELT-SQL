CREATE OR REPLACE PROCEDURE dg.sp_load_recom_leads()
AS $$
BEGIN

    -- Create a temporary table for LeadInterests
    CREATE TEMPORARY TABLE LeadInterests AS
    SELECT 
        lead_id,
        dealer_id,
        firstname,
        lastname, 
        phone,
        email,
        voi_year_1 AS year, 
        voi_make_1 AS make, 
        voi_model_1 AS model
    FROM LEADS;

    -- Create a temporary table for RankedInventory
    CREATE TEMPORARY TABLE RankedInventory AS
    SELECT 
        id,
        dealer_id,
        stock,
        year,
        make,
        model,
        price,
        ROW_NUMBER() OVER (
            PARTITION BY stock 
            ORDER BY 
                (CASE WHEN make IS NOT NULL THEN 1 ELSE 0 END) DESC,
                (CASE WHEN model IS NOT NULL THEN 1 ELSE 0 END) DESC,
                (CASE WHEN year IS NOT NULL THEN 1 ELSE 0 END) DESC,
                id DESC
        ) AS rn
    FROM INVENTORY
    WHERE price > 0;

    -- Create a temporary table for UniqueInventory
    CREATE TEMPORARY TABLE UniqueInventory AS
    SELECT 
        id,
        dealer_id,
        stock,
        year,
        make,
        model,
        price
    FROM RankedInventory
    WHERE rn = 1;

    -- Create a temporary table for InventoryMatches
    CREATE TEMPORARY TABLE InventoryMatches AS
    SELECT 
        l.lead_id,
        l.firstname,
        l.lastname,
        l.phone,
        l.email,
        i.id,
        i.stock,
        i.year,
        i.make,
        i.model,
        i.price,
        -- Calculate matching score with more granular scoring
        (CASE WHEN l.make = i.make THEN 4 ELSE 0 END +
        CASE WHEN l.model = i.model THEN 3 ELSE 0 END +
        CASE WHEN l.year = i.year THEN 2 ELSE 0 END) AS match_score
    FROM LeadInterests l
    CROSS JOIN UniqueInventory i
    WHERE 
        (l.make = i.make OR l.model = i.model OR l.year = i.year)
        AND l.dealer_id = i.dealer_id;

    -- Create a temporary table for RankedRecommendations
    CREATE TEMPORARY TABLE RankedRecommendations AS
    SELECT 
        lead_id,
        firstname,
        lastname,
        phone,
        email,
        id,
        stock,
        year,
        make,
        model,
        price,
        match_score,
        ROW_NUMBER() OVER (
            PARTITION BY lead_id 
            ORDER BY match_score DESC, price ASC
        ) AS recommendation_rank,
        ROW_NUMBER() OVER (
            PARTITION BY lead_id, stock 
            ORDER BY match_score DESC, price ASC
        ) AS stock_unique_rank
    FROM InventoryMatches;

    -- Create a temporary table for UniqueStockRecommendations
    CREATE TEMPORARY TABLE UniqueStockRecommendations AS
    SELECT *,
    ROW_NUMBER() OVER (
        PARTITION BY lead_id 
        ORDER BY match_score DESC, price ASC
    ) AS final_rank
    FROM (
        SELECT *
        FROM RankedRecommendations
        WHERE stock_unique_rank = 1
    ) AS unique_stock_matches;

    -- Delete existing recommendations for leads
    DELETE FROM recommendations WHERE rec_type = 'make/model/year';

    -- Insert the recommendations into the recommendations table
    INSERT INTO recommendations (
        contact_id,
        lead_id,
        name,
        first_name,
        last_name,
        phone,
        email,
        vin,
        year,
        make,
        model,
        price,
        stock,
        rec_type
    )
    SELECT 
        '' as contact_id,
        lead_id,
        firstname || ' ' || lastname AS name,
        firstname,
        lastname,
        phone,
        email,
        id AS vin,
        year,
        make,
        model,
        price,
        stock,
        'lead' AS rec_type
    FROM UniqueStockRecommendations
    WHERE final_rank <= 3
    AND match_score > 2
    ORDER BY lead_id, final_rank;

    -- Optional: Clean up temporary tables
    DROP TABLE LeadInterests;
    DROP TABLE RankedInventory;
    DROP TABLE UniqueInventory;
    DROP TABLE InventoryMatches;
    DROP TABLE RankedRecommendations;
    DROP TABLE UniqueStockRecommendations;

    -- Log the end of the procedure
    RAISE NOTICE 'Completed sp_load_recom_leads()';    

END;
$$ LANGUAGE plpgsql;    