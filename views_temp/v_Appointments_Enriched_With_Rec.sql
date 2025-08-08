SET search_path TO dg2;

DROP VIEW IF EXISTS v_Appointments_Enriched_With_Rec;

CREATE VIEW v_Appointments_Enriched_With_Rec AS

    WITH RRec AS (
        SELECT 
            t2.contact_id,
            t2.vin,
            t2.make,
            t2.model,
            t2.year,
            ROW_NUMBER() OVER (PARTITION BY t2.contact_id ORDER BY t2.vin) AS rn
        FROM recommendations t2
    )
    SELECT 
        t1.first_name,
        t1.last_name,
        t1.phone,
        t1.email,
        home_income,
        credit_score,
        balance_auto_finance_loan_accounts,
        appointment_date,
        appointment_time,
        appointment_dealer,
        t1.year,
        t1.make,
        t1.model,
        t1.vin,
        delivery_mileage,
        operation_code_description,
        sale_dealer,
        date_sold,
        remaining_payments,
        propensity_score,
        last_service_date,
        LISTAGG(RRec.make || ' ' || RRec.model || ' ' || RRec.Year || ' ' || RRec.vin, ', ') WITHIN GROUP (ORDER BY RRec.vin) AS recommendations
    FROM v_Appointments_Enriched t1
    LEFT JOIN RRec ON t1.contact_id = RRec.contact_id AND RRec.rn <= 3
    GROUP BY
        t1.first_name,
        t1.last_name,
        t1.phone,
        t1.email,
        home_income,
        credit_score,
        appointment_date,
        appointment_time,
        appointment_dealer,
        t1.year,
        t1.make,
        t1.model,
        t1.vin,
        delivery_mileage,
        operation_code_description,
        sale_dealer,
        date_sold,
        remaining_payments,
        propensity_score,
        last_service_date,
        balance_auto_finance_loan_accounts;

