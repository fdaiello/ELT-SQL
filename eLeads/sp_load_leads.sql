CREATE OR REPLACE PROCEDURE eleads.sp_load_leads(schema_name character varying(256))
LANGUAGE plpgsql
AS $$
BEGIN
    -- Log the start of the procedure
    RAISE NOTICE 'Starting sp_load_leads for %', schema_name;

    -- Begin transaction
    BEGIN
        -- Choose schema
        EXECUTE 'SET search_path TO ' || schema_name;

        -- Merge new records into the leads table
        MERGE INTO leads
        USING (
            SELECT 
                CAST(t.dealer_id AS VARCHAR) AS dealer_id,
                c.eleadid AS lead_id,
                opportunityid,
                c.company AS dealer_name,
                c.firstname,
                c.lastname,
                cellphone as phone,
                email,
                primary_salesperson,
                CASE 
                    WHEN date_in ~ '^\d{4}-\d{2}-\d{2}$' THEN CAST(date_in AS DATE)
                    ELSE NULL
                END AS date_in,
                CASE 
                    WHEN date_close ~ '^\d{4}-\d{2}-\d{2}$' THEN CAST(date_close AS DATE)
                    ELSE NULL
                END AS date_close,
                up_type,
                source,
                subsource,
                status,
                substatus,
                voi_stocknum_1,
                voi_vin_1,
                voi_newused_1,
                voi_year_1,
                voi_make_1,
                voi_model_1,
                voi_stocknum_2,
                voi_vin_2,
                voi_newused_2,
                voi_year_2,
                voi_make_2,
                voi_model_2,
                trade_vin,
                trade_year,
                trade_make,
                trade_model,
                trade_miles
            FROM eleads.opps e
            JOIN bocore.tenants t ON e.companyid = t.eleads_companyid
            JOIN eleads.customers c on e.eleadid = c.eleadid
            WHERE t.schema = schema_name
            AND date_processed IS NULL
        ) AS source
        ON leads.lead_id = source.lead_id
        AND leads.opportunityid = source.opportunityid
        AND leads.dealer_id = source.dealer_id
        WHEN MATCHED THEN
            UPDATE SET
                dealer_id = source.dealer_id,
                dealer_name = source.dealer_name,
                firstname = source.firstname,
                lastname = source.lastname,
                phone = source.phone,
                email = source.email,
                primary_salesperson = source.primary_salesperson,
                date_in = source.date_in,
                date_close = source.date_close,
                up_type = source.up_type,
                source = source.source,
                subsource = source.subsource,
                status = source.status,
                substatus = source.substatus,
                voi_stocknum_1 = source.voi_stocknum_1,
                voi_vin_1 = source.voi_vin_1,
                voi_newused_1 = source.voi_newused_1,
                voi_year_1 = source.voi_year_1,
                voi_make_1 = source.voi_make_1,
                voi_model_1 = source.voi_model_1,
                voi_stocknum_2 = source.voi_stocknum_2,
                voi_vin_2 = source.voi_vin_2,
                voi_newused_2 = source.voi_newused_2,
                voi_year_2 = source.voi_year_2,
                voi_make_2 = source.voi_make_2,
                voi_model_2 = source.voi_model_2,
                trade_vin = source.trade_vin,
                trade_year = source.trade_year,
                trade_make = source.trade_make,
                trade_model = source.trade_model,
                trade_miles = source.trade_miles
        WHEN NOT MATCHED THEN
            INSERT (
                lead_id,
                opportunityid,
                dealer_id,
                dealer_name,
                firstname,
                lastname,
                phone,
                email,
                primary_salesperson,
                date_in,
                date_close,
                up_type,
                source,
                subsource,
                status,
                substatus,
                voi_stocknum_1,
                voi_vin_1,
                voi_newused_1,
                voi_year_1,
                voi_make_1,
                voi_model_1,
                voi_stocknum_2,
                voi_vin_2,
                voi_newused_2,
                voi_year_2,
                voi_make_2,
                voi_model_2,
                trade_vin,
                trade_year,
                trade_make,
                trade_model,
                trade_miles
            )
            VALUES (
                source.lead_id,
                source.opportunityid,
                source.dealer_id,
                source.dealer_name,
                source.firstname,
                source.lastname,
                source.phone,
                source.email,
                source.primary_salesperson,
                source.date_in,
                source.date_close,
                source.up_type,
                source.source,
                source.subsource,
                source.status,
                source.substatus,
                source.voi_stocknum_1,
                source.voi_vin_1,
                source.voi_newused_1,
                source.voi_year_1,
                source.voi_make_1,
                source.voi_model_1,
                source.voi_stocknum_2,
                source.voi_vin_2,
                source.voi_newused_2,
                source.voi_year_2,
                source.voi_make_2,
                source.voi_model_2,
                source.trade_vin,
                source.trade_year,
                source.trade_make,
                source.trade_model,
                source.trade_miles
            );

        -- Update the date_processed field in the source table
        UPDATE eleads.opps e
        SET date_processed = CURRENT_DATE
        FROM bocore.tenants t
        WHERE e.companyid = t.eleads_companyid
        AND t.schema = schema_name
        AND date_processed IS NULL;

        -- Final message
        RAISE NOTICE 'Completed sp_load_leads';
    EXCEPTION
        WHEN OTHERS THEN
            -- Rollback transaction in case of error
            ROLLBACK;
            RAISE EXCEPTION 'An error occurred in sp_load_leads: %', SQLERRM;
    END;
END;
$$;