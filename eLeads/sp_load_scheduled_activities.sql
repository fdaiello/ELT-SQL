CREATE OR REPLACE PROCEDURE eleads.sp_load_scheduled_activities(schema_name VARCHAR)
LANGUAGE plpgsql
AS $$
BEGIN
    -- Log the start of the procedure
    RAISE NOTICE 'Starting sp_load_scheduled_activities for %', schema_name;

    -- Choose schema
    EXECUTE 'SET search_path TO ' || schema_name;

    -- Create a temporary table to hold the new data
    CREATE TEMP TABLE temp_scheduled_activities AS
    SELECT
        CAST(t.dealer_id AS VARCHAR) || '-' || CAST(taskid AS VARCHAR)AS activityid,
        CAST(t.dealer_id AS VARCHAR) AS dealer_id,
        company AS dealer_name,
        eleadid AS leadid,
        firstname,
        lastname,
        tasktype AS activitytype,
        taskname AS activityname,
        user_name AS agent_name,
        TRY_CAST(datedue AS DATE) AS datedue,
        TRY_CAST(timedue AS TIME) AS timedue,
        date_processed
    FROM eleads.scheduled_activities e
    JOIN bocore.tenants t ON e.companyid = t.eleads_companyid
    WHERE t.schema = schema_name
    AND date_processed IS NULL;

    -- Merge new records into the activities table
    MERGE INTO activities
    USING temp_scheduled_activities AS source
    ON activities.activityid = source.activityid
    WHEN MATCHED THEN
        UPDATE SET
            dealer_id = source.dealer_id,
            dealer_name = source.dealer_name,
            leadid = source.leadid,
            firstname = source.firstname,
            lastname = source.lastname,
            activitytype = source.activitytype,
            activityname = source.activityname,
            agent_name = source.agent_name,
            datedue = source.datedue,
            timedue = source.timedue,
            date_processed = source.date_processed
    WHEN NOT MATCHED THEN
        INSERT (
            activityid,
            dealer_id,
            dealer_name,
            leadid,
            firstname,
            lastname,
            activitytype,
            activityname,
            agent_name,
            datedue,
            timedue,
            date_processed
        )
        VALUES (
            source.activityid,
            source.dealer_id,
            source.dealer_name,
            source.leadid,
            source.firstname,
            source.lastname,
            source.activitytype,
            source.activityname,
            source.agent_name,
            source.datedue,
            source.timedue,
            source.date_processed
        );


    -- Drop the temporary table
    DROP TABLE temp_scheduled_activities;

    -- Update the date_processed field in the source table
    UPDATE eleads.scheduled_activities
    SET date_processed = CURRENT_DATE
    FROM bocore.tenants t 
    WHERE companyid = t.eleads_companyid
    AND t.schema = schema_name
    AND date_processed IS NULL;

    -- Log the end of the procedure
    RAISE NOTICE 'Completed sp_load_scheduled_activities';
END;
$$;