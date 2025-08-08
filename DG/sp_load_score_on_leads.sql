CREATE OR REPLACE PROCEDURE dg.sp_load_score_on_leads()
 LANGUAGE plpgsql
AS $$
BEGIN
    EXECUTE 'SET SESSION CHARACTERISTICS AS TRANSACTION ISOLATION LEVEL READ COMMITTED';

    -- Denormalize into leads score values from IXI.consumers table
    UPDATE leads l
    SET
        automotive_response_intent_indicator = i.automotive_response_intent_indicator,
        auto_in_market_aim_propensity_score = i.auto_in_market_aim_propensity_score
    FROM ixi.consumers i
    WHERE
        l.consumer_key = i.consumer_key
        AND l.automotive_response_intent_indicator IS NULL
        AND l.auto_in_market_aim_propensity_score IS NULL;

    -- Log the end of the procedure
    RAISE NOTICE 'Completed sp_load_score()';
END;
$$

