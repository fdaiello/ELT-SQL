CREATE OR REPLACE PROCEDURE eleads.sp_load_activities(schema_name VARCHAR)
LANGUAGE plpgsql
AS $$
BEGIN
    -- Log the start of the procedure
    RAISE NOTICE 'Starting sp_load_activitiess for %', schema_name;

    -- Choose schema
    EXECUTE 'SET search_path TO ' || schema_name;

    -- Create a temporary table to hold the new data
    CREATE TEMP TABLE temp_activities AS
    SELECT
        CAST(t.dealer_id AS VARCHAR) || '-' || CAST(taskid AS VARCHAR)AS activityid,
        CAST(t.dealer_id AS VARCHAR) AS dealer_id,
        company AS dealer_name,
        eleadid,
        firstname,
        lastname,
        opportunityid,
        completedby,
        TRY_CAST(datecompleted AS DATE) AS datecompleted,
        TRY_CAST(timecompleted AS TIME) AS timecompleted,
        inbound,
        activitytype,
        activityname,
        outcome,
        comments,
        date_processed
    FROM eleads.activities e
    JOIN bocore.tenants t ON e.companyid = t.eleads_companyid
    WHERE t.schema = schema_name
    AND date_processed IS NULL;

    -- Merge new records into the activities table
    MERGE INTO activities
    USING temp_activities AS source
    ON activities.activityid = source.activityid
    WHEN MATCHED THEN
        UPDATE SET
            dealer_id = source.dealer_id,
            dealer_name = source.dealer_name,
            leadid = source.eleadid,
            firstname = source.firstname,
            lastname = source.lastname,
            completedby = source.completedby,
            datecompleted = source.datecompleted,
            timecompleted = source.timecompleted,
            inbound = source.inbound,
            activitytype = source.activitytype,
            activityname = source.activityname,
            outcome = source.outcome,
            comments = source.comments,
            date_processed = source.date_processed
    WHEN NOT MATCHED THEN
        INSERT (
            activityid,
            dealer_id,
            dealer_name,
            leadid,
            firstname,
            lastname,
            completedby,
            datecompleted,
            timecompleted,
            inbound,
            activitytype,
            activityname,
            outcome,
            comments,
            date_processed
        )
        VALUES (
            source.activityid,
            source.dealer_id,
            source.dealer_name,
            source.eleadid,
            source.firstname,
            source.lastname,
            source.completedby,
            source.datecompleted,
            source.timecompleted,
            source.inbound,
            source.activitytype,
            source.activityname,
            source.outcome,
            source.comments,
            source.date_processed
        );
        
    -- Drop the temporary table
    DROP TABLE temp_activities;

    -- Update the date_processed field in the source table
    UPDATE eleads.activities
    SET date_processed = CURRENT_DATE
    FROM bocore.tenants t 
    WHERE companyid = t.eleads_companyid
    AND t.schema = schema_name
    AND date_processed IS NULL;

    -- Log the end of the procedure
    RAISE NOTICE 'Completed sp_load_activities for %', schema_name;
END;
$$;