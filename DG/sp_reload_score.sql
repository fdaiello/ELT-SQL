CREATE OR REPLACE PROCEDURE dg.sp_reload_score(dgx VARCHAR)
 LANGUAGE plpgsql
AS $$
BEGIN

    -- Select Schema
    EXECUTE 'SET search_path TO ' || dgx;

    -- Denormalize into customers score values from IXI.consumers table
    UPDATE contacts c
    SET
        automotive_response_intent_indicator = i.automotive_response_intent_indicator,
        auto_in_market_aim_propensity_score = i.auto_in_market_aim_propensity_score
    FROM ixi.consumers i
    WHERE
        c.consumer_key = i.consumer_key;

    -- Log the end of the procedure
    RAISE NOTICE 'Completed sp_load_score(%)', dgx;
END;
$$
