CREATE OR REPLACE PROCEDURE ixi.deploy_new_version()
LANGUAGE plpgsql
AS $$
DECLARE
    suffix VARCHAR;
    new_table_name VARCHAR;
BEGIN
    -- Rename current flat table with suffix
    suffix := TO_CHAR(DATEADD(month, -3, CURRENT_DATE), 'YYYY_MM');
    new_table_name := 'flat_' || suffix;
    EXECUTE 'ALTER TABLE ixi.flat RENAME TO ' || new_table_name;
    RAISE NOTICE 'RENAMED TABLE ixi.flat TO %', new_table_name;

    -- Rename new table to flat
    ALTER TABLE ixi.flat_new RENAME TO flat;
    RAISE NOTICE 'RENAMED TABLE ixi.flat_new TO flat';

    -- Call processing procedures
    CALL ixi.sp_process_all();
    CALL dg.sp_reload_score_all();
END;
$$;