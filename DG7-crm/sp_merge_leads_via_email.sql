CREATE OR REPLACE PROCEDURE dg7_crm.sp_merge_leads_via_email()
 LANGUAGE plpgsql
AS $$
BEGIN
    -- Log the start of the procedure
    RAISE NOTICE 'Starting sp_merge_leads_via_email procedure - DG7-CRM >> DG7';

    -- Create a temporary table to hold the selected data
    CREATE TEMP TABLE temp_leads AS
    SELECT 
      l.lead_id,
      NULL::BIGINT AS opportunityid,
      '3929' AS dealer_id,
      'Twin Falls Subaru' AS dealer_name,
      l.first_name AS firstname,
      l.last_name AS lastname,
      l.email,
      COALESCE(l.daytime_phone, l.evening_phone) AS phone,
      l.sales_rep AS primary_salesperson,
      TRY_CAST(l.lead_origination_date AS date) AS date_in,
      NULL::date AS date_close,
      NULL AS up_type,
      l.lead_source AS source,
      l.lead_source_group AS subsource,
      l.lead_status AS status,
      l.lead_status_type AS substatus,
      l.stock_number AS voi_stocknum_1,
      l.vin AS voi_vin_1,
      l.inventory_type AS voi_newused_1,
      l.year AS voi_year_1,
      l.make AS voi_make_1,
      l.model AS voi_model_1,
      NULL AS voi_stocknum_2,             -- only one vehicle of interest exists on the lead
      NULL AS voi_vin_2,
      NULL AS voi_newused_2,
      NULL::BIGINT AS voi_year_2,
      NULL AS voi_make_2,
      NULL AS voi_model_2,
      NULL AS trade_vin,
      l.trade_1_year AS trade_year,
      l.trade_1_make AS trade_make,
      l.trade_1_model AS trade_model,
      NULL::BIGINT AS trade_miles,
      GETDATE() AS created_at,
      GETDATE() AS updated_at
    FROM dg7_crm.leads_via_email l
    WHERE l.date_processed IS NULL;

    -- Merge the data from the temporary table into the leads table
    MERGE INTO dg7.leads
    USING temp_leads
    ON leads.lead_id = temp_leads.lead_id
    WHEN MATCHED THEN UPDATE SET
      lead_id = temp_leads.lead_id,
      opportunityid = temp_leads.opportunityid,
      dealer_id = temp_leads.dealer_id,
      dealer_name = temp_leads.dealer_name,
      firstname = temp_leads.firstname,
      lastname = temp_leads.lastname,
      email = temp_leads.email,
      phone = temp_leads.phone,
      primary_salesperson = temp_leads.primary_salesperson,
      date_in = temp_leads.date_in,
      date_close = temp_leads.date_close, 
      up_type = temp_leads.up_type,
      source = temp_leads.source,
      subsource = temp_leads.subsource,
      status = temp_leads.status,
      substatus = temp_leads.substatus,
      voi_stocknum_1 = temp_leads.voi_stocknum_1,
      voi_vin_1 = temp_leads.voi_vin_1,
      voi_newused_1 = temp_leads.voi_newused_1,
      voi_year_1 = temp_leads.voi_year_1,
      voi_make_1 = temp_leads.voi_make_1,
      voi_model_1 = temp_leads.voi_model_1,
      voi_stocknum_2 = temp_leads.voi_stocknum_2,
      voi_vin_2 = temp_leads.voi_vin_2,
      voi_newused_2 = temp_leads.voi_newused_2,
      voi_year_2 = temp_leads.voi_year_2,
      voi_make_2 = temp_leads.voi_make_2,
      voi_model_2 = temp_leads.voi_model_2,
      trade_vin = temp_leads.trade_vin,
      trade_year = temp_leads.trade_year,
      trade_make = temp_leads.trade_make,
      trade_model = temp_leads.trade_model,
      trade_miles = temp_leads.trade_miles,
      updated_at = temp_leads.updated_at
    WHEN NOT MATCHED THEN INSERT (
      lead_id,
      opportunityid,
      dealer_id,
      dealer_name,
      firstname,
      lastname,
      email,
      phone,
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
      trade_miles,
      created_at
    )
    VALUES (
      temp_leads.lead_id,
      temp_leads.opportunityid,
      temp_leads.dealer_id,
      temp_leads.dealer_name,
      temp_leads.firstname,
      temp_leads.lastname,
      temp_leads.email,
      temp_leads.phone,
      temp_leads.primary_salesperson,
      temp_leads.date_in,
      temp_leads.date_close,
      temp_leads.up_type,
      temp_leads.source,
      temp_leads.subsource,
      temp_leads.status,
      temp_leads.substatus,
      temp_leads.voi_stocknum_1,
      temp_leads.voi_vin_1,
      temp_leads.voi_newused_1,
      temp_leads.voi_year_1,
      temp_leads.voi_make_1,
      temp_leads.voi_model_1,
      temp_leads.voi_stocknum_2,
      temp_leads.voi_vin_2,
      temp_leads.voi_newused_2,
      temp_leads.voi_year_2,
      temp_leads.voi_make_2,
      temp_leads.voi_model_2,
      temp_leads.trade_vin,
      temp_leads.trade_year,
      temp_leads.trade_make,
      temp_leads.trade_model,
      temp_leads.trade_miles,
      temp_leads.created_at
    );

    -- Drop the temporary table
    DROP TABLE temp_leads;

    -- Mark records as processed
    UPDATE dg7_crm.leads_via_email l
    SET date_processed = CURRENT_DATE
    WHERE date_processed IS NULL;

    -- Log the end of the procedure
    RAISE NOTICE 'Completed sp_merge_leads_via_email procedure - DG7-CRM >> DG7';
EXCEPTION
  WHEN OTHERS THEN
      -- Rollback transaction in case of error
      ROLLBACK;
      RAISE EXCEPTION 'An error occurred in sp_merge_leads_via_email: %', SQLERRM;
END;
$$
