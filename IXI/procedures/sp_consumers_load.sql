CREATE OR REPLACE PROCEDURE ixi.sp_consumers_load()
LANGUAGE plpgsql
AS $$
BEGIN
    -- Check if the table exists
    IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema = 'ixi' AND table_name = 'consumers') THEN
        -- Log that the table exists and will be truncated
        RAISE NOTICE 'Table ixi.consumers exists. Truncating records.';
        TRUNCATE TABLE ixi.consumers;
    END IF;

    -- Insert data into the consumers table
    INSERT INTO ixi.consumers (
        consumer_key,
        prefix,
        first_name,
        middle_name,
        last_name,
        suffix,
        gender,
        date_of_birth,
        age,
        deceased,
        first_seen_date_primary_name,
        last_seen_date_primary_name,
        income360_complete,
        income360_salary,
        income360_non_salary,
        economiccohortscode,
        financialdurabilityindex,
        financialdurabilityscore,
        spending_power,
        affluence_index,
        balance_auto_finance_loan_accounts,
        p_balance_to_high_auto_finance_credit,
        vantage_score_neighborhood_risk_score,
        automotive_response_intent_indicator,
        auto_in_market_aim_propensity_score,
        marketing_email_flag
    )
    WITH RankedRecords AS (
        SELECT 
            consumer_key,
            prefix,
            first_name,
            middle_name,
            last_name,
            suffix,
            gender,
            date_of_birth,
            age,
            deceased,
            first_seen_date_primary_name,
            last_seen_date_primary_name,
            income360_complete,
            income360_salary,
            income360_non_salary,
            economiccohortscode,
            financialdurabilityindex,
            financialdurabilityscore,
            spending_power,
            affluence_index,
            balance_auto_finance_loan_accounts,
            p_balance_to_high_auto_finance_credit,
            vantage_score_neighborhood_risk_score,
            automotive_response_intent_indicator,
            auto_in_market_aim_propensity_score,
            marketing_email_flag,
            ROW_NUMBER() OVER (
                PARTITION BY consumer_key 
                ORDER BY last_seen_date_primary_name DESC, first_seen_date_primary_name DESC
            ) AS rn
        FROM 
            ixi.flat
        WHERE 
            consumer_key IS NOT NULL
    )
    SELECT 
        CAST(consumer_key AS BIGINT) AS consumer_key,
        prefix,
        first_name,
        middle_name,
        last_name,
        suffix,
        gender,
        CAST(date_of_birth AS INT) AS date_of_birth,
        CAST(age AS INT) AS age,
        deceased,
        CAST(first_seen_date_primary_name AS BIGINT) AS first_seen_date_primary_name,
        CAST(last_seen_date_primary_name AS BIGINT) AS last_seen_date_primary_name,
        CAST(income360_complete AS BIGINT) AS income360_complete,
        CAST(income360_salary AS BIGINT) AS income360_salary,
        CAST(income360_non_salary AS BIGINT) AS income360_non_salary,
        economiccohortscode,
        CAST(financialdurabilityindex AS BIGINT) AS financialdurabilityindex,
        CAST(financialdurabilityscore AS BIGINT) AS financialdurabilityscore,
        CAST(spending_power AS BIGINT) AS spending_power,
        CAST(affluence_index AS BIGINT) AS affluence_index,
        CAST(balance_auto_finance_loan_accounts AS BIGINT) AS balance_auto_finance_loan_accounts,
        CAST(p_balance_to_high_auto_finance_credit AS BIGINT) AS p_balance_to_high_auto_finance_credit,
        CAST(vantage_score_neighborhood_risk_score AS BIGINT) AS vantage_score_neighborhood_risk_score,
        CAST(automotive_response_intent_indicator AS BIGINT) AS automotive_response_intent_indicator,
        CAST(auto_in_market_aim_propensity_score AS BIGINT) AS auto_in_market_aim_propensity_score,
        marketing_email_flag
    FROM 
        RankedRecords
    WHERE 
        rn = 1;

    -- Log completion
    RAISE NOTICE 'Finished loading data into ixi.consumers';
END;
$$;