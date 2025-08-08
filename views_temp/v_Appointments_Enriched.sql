SET search_path TO dg2;

DROP VIEW IF EXISTS v_Appointments_Enriched;

CREATE VIEW v_Appointments_Enriched AS
    -- Show all service appointments scheduled for today  
    SELECT 
    -- Customer fields
    c.contact_id,
    c.first_name,
    c.last_name,
    c.phone,
    c.email,
    -- IXI fields
    i.income360_complete as home_income,
    i.vantage_score_neighborhood_risk_score as credit_score,
    i.balance_auto_finance_loan_accounts,
    LISTAGG(m.make, ', ') WITHIN GROUP (ORDER BY m.make) AS loyal_to_makes,
    -- Appointments fields
    a.appointment_date,
    a.appointment_time,
    d.name as appointment_dealer,
    a.year,
    a.make,
    a.model,
    a.vin,
    a.delivery_mileage,
    a.operation_code_description,
    ds.name AS sale_dealer,
    s.date_sold,
    GREATEST(s.term - DATEDIFF(month, s.date_sold, CURRENT_DATE), 0) AS remaining_payments,
    c.auto_in_market_aim_propensity_score AS propensity_score,
    srv.service_date AS last_service_date
    FROM appointments a
    JOIN contacts c ON a.contact_id = c.contact_id
    JOIN ixi.consumers i ON c.consumer_key = i.consumer_key
    LEFT JOIN sales s ON c.contact_id = s.sale_id
    LEFT JOIN ixi.consumers_makes cm ON c.consumer_key = cm.consumer_key AND cm.relationtype_id = 2
    LEFT JOIN ixi.makes m ON cm.make_id = m.id
    LEFT JOIN dealers d ON a.dealer_id = d.dealer_id
    LEFT JOIN dealers ds ON s.dealer_id = ds.dealer_id
    LEFT JOIN (
        SELECT 
            service_id,
            contact_id,
            service_date,
            ROW_NUMBER() OVER (PARTITION BY contact_id ORDER BY service_date DESC) AS rn
        FROM services
    ) srv ON c.contact_id = srv.contact_id AND srv.rn = 1
    WHERE a.appointment_date = CURRENT_DATE
    -- Customer has a propensity to buy score > 500
    AND c.auto_in_market_aim_propensity_score > 500
    -- Customer has not purchased from us in the last 12 months
    AND (s.sale_id IS NULL OR s.date_sold < DATEADD(month, -12, CURRENT_DATE))
    -- To show makes in a single row as list, need to group by all other fields
    GROUP BY
    c.contact_id,
    c.first_name,
    c.last_name,
    c.phone,
    c.email,
    i.income360_complete,
    i.vantage_score_neighborhood_risk_score,
    balance_auto_finance_loan_accounts,
    a.appointment_date,
    a.appointment_time,
    d.name,
    a.year,
    a.make,
    a.model,
    a.vin,
    a.delivery_mileage,
    a.operation_code_description,
    sale_dealer,
    s.date_sold,
    remaining_payments,
    propensity_score,
    last_service_date;
