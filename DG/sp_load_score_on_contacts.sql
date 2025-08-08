CREATE OR REPLACE PROCEDURE dg.sp_load_score_on_contacts()
 LANGUAGE plpgsql
AS $$
BEGIN

    EXECUTE 'SET SESSION CHARACTERISTICS AS TRANSACTION ISOLATION LEVEL READ COMMITTED';

    -- Denormalize into customers score values from IXI.consumers table
    UPDATE contacts c
    SET
        automotive_response_intent_indicator = i.automotive_response_intent_indicator,
        auto_in_market_aim_propensity_score = i.auto_in_market_aim_propensity_score
    FROM ixi.consumers i
    WHERE
        c.consumer_key = i.consumer_key
        AND c.automotive_response_intent_indicator IS NULL
        AND c.auto_in_market_aim_propensity_score IS NULL;

    -- Log the end of the procedure
    RAISE NOTICE 'Completed sp_load_score()';
END;
$$
