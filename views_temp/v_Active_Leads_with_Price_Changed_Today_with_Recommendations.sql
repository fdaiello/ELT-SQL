DROP VIEW IF EXISTS v_Active_Leads_with_Price_Changed_Today_with_Recommendations;

CREATE VIEW v_Active_Leads_with_Price_Changed_Today_with_Recommendations AS
    SELECT 
        l.lead_id, 
        l.dealer_id,
        l.firstname, 
        l.lastname, 
        l.phone, 
        l.email, 
        l.make, 
        l.model, 
        l.year, 
        l.vin, 
        l.price_previous, 
        l.real_price, 
        l.price_updated_on,
        MAX(CASE WHEN r.rec_num = 1 THEN r.make END) AS rec1_make,
        MAX(CASE WHEN r.rec_num = 1 THEN r.model END) AS rec1_model,
        MAX(CASE WHEN r.rec_num = 1 THEN r.year END) AS rec1_year,
        MAX(CASE WHEN r.rec_num = 1 THEN r.stock END) AS rec1_stock,
        MAX(CASE WHEN r.rec_num = 1 THEN r.price END) AS rec1_price,
        MAX(CASE WHEN r.rec_num = 2 THEN r.make END) AS rec2_make,
        MAX(CASE WHEN r.rec_num = 2 THEN r.model END) AS rec2_model,
        MAX(CASE WHEN r.rec_num = 2 THEN r.year END) AS rec2_year,
        MAX(CASE WHEN r.rec_num = 2 THEN r.stock END) AS rec2_stock,
        MAX(CASE WHEN r.rec_num = 2 THEN r.price END) AS rec2_price,
        MAX(CASE WHEN r.rec_num = 3 THEN r.make END) AS rec3_make,
        MAX(CASE WHEN r.rec_num = 3 THEN r.model END) AS rec3_model,
        MAX(CASE WHEN r.rec_num = 3 THEN r.year END) AS rec3_year,
        MAX(CASE WHEN r.rec_num = 3 THEN r.stock END) AS rec3_stock,
        MAX(CASE WHEN r.rec_num = 3 THEN r.price END) AS rec3_price
    FROM v_Active_Leads_with_Price_Changed_Today l
    LEFT JOIN (
        SELECT 
            lead_id,
            make,
            model,
            year,
            stock,
            price,
            ROW_NUMBER() OVER (PARTITION BY lead_id ORDER BY price DESC) AS rec_num
        FROM Recommendations
    ) r ON l.lead_id = r.lead_id
    GROUP BY 
        l.lead_id, 
        l.dealer_id,
        l.firstname, 
        l.lastname, 
        l.phone, 
        l.email, 
        l.make, 
        l.model, 
        l.year, 
        l.vin, 
        l.price_previous, 
        l.real_price, 
        l.price_updated_on;