DROP TABLE ixi.consumers;

CREATE TABLE ixi.consumers(
    consumer_key bigint ENCODE az64,
        prefix character varying(256) ENCODE lzo,
        first_name character varying(256) ENCODE lzo,
        middle_name character varying(256) ENCODE lzo,
        last_name character varying(256) ENCODE lzo,
        suffix character varying(256) ENCODE lzo,
        gender character varying(256) ENCODE bytedict,
        date_of_birth bigint ENCODE az64,
        age bigint ENCODE az64,
        deceased character varying(256) ENCODE lzo,
        first_seen_date_primary_name bigint ENCODE az64,
        last_seen_date_primary_name bigint ENCODE az64,
        income360_complete bigint ENCODE az64,
        income360_salary bigint ENCODE az64,
        income360_non_salary bigint ENCODE az64,
        economiccohortscode character varying(256) ENCODE bytedict,
        financialdurabilityindex bigint ENCODE az64,
        financialdurabilityscore bigint ENCODE az64,
        spending_power bigint ENCODE az64,
        affluence_index bigint ENCODE az64,
        balance_auto_finance_loan_accounts bigint ENCODE az64,
        p_balance_to_high_auto_finance_credit bigint ENCODE az64,
        vantage_score_neighborhood_risk_score bigint ENCODE az64,
        automotive_response_intent_indicator bigint ENCODE az64,
        auto_in_market_aim_propensity_score bigint ENCODE raw,
        marketing_email_flag character varying(256) ENCODE bytedict
) DISTSTYLE AUTO
SORTKEY
    (consumer_key);