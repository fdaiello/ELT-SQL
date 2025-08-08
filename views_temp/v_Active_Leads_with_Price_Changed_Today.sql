-- Purpose: View to show active leads with price change at desired car today
DROP VIEW IF EXISTS v_Active_Leads_with_Price_Changed_Today;

CREATE VIEW v_Active_Leads_with_Price_Changed_Today AS
    SELECT DISTINCT
        lead_id, l.dealer_id, firstname, lastname, phone, email, l.voi_make_1 as make, l.voi_model_1 as model, l.voi_year_1 as year, l.voi_vin_1 as vin, price_previous, real_price, price_updated_on
    FROM leads l
    JOIN inventory i ON l.voi_stocknum_1 = i.stock AND l.dealer_id = i.dealer_id
    WHERE l.status='Active'
    AND price_updated_on = CURRENT_DATE;

