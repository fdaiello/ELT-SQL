CREATE OR REPLACE PROCEDURE ixi.sp_process_all()
LANGUAGE plpgsql
AS $$
BEGIN
    -- Log: Start of the procedure
    RAISE NOTICE 'Starting procedure ixi.sp_process_all';

    -- Log and call each sub-procedure
    RAISE NOTICE 'Calling ixi.sp_adresses_load';
    CALL ixi.sp_adresses_load();

    RAISE NOTICE 'Calling ixi.sp_cities_load';
    CALL ixi.sp_cities_load();

    RAISE NOTICE 'Calling ixi.sp_consumers_cities_load';
    CALL ixi.sp_consumers_cities_load();

    RAISE NOTICE 'Calling ixi.sp_consumers_cartypes_load';
    CALL ixi.sp_consumers_cartypes_load();

    RAISE NOTICE 'Calling ixi.sp_consumers_load';
    CALL ixi.sp_consumers_load();

    RAISE NOTICE 'Calling ixi.sp_consumers_makes_load';
    CALL ixi.sp_consumers_makes_load();

    RAISE NOTICE 'Calling ixi.sp_consumers_segments_load';
    CALL ixi.sp_consumers_segments_load();

    RAISE NOTICE 'Calling ixi.sp_emails_load';
    CALL ixi.sp_emails_load();

    RAISE NOTICE 'Calling ixi.sp_makes_load';
    CALL ixi.sp_makes_load();

    RAISE NOTICE 'Calling ixi.sp_phones_load';
    CALL ixi.sp_phones_load();

    -- Log: End of the procedure
    RAISE NOTICE 'Finished procedure ixi.sp_process_all';
END;
$$;