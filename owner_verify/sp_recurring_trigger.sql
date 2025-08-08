CREATE OR REPLACE PROCEDURE owner_verify.sp_recurring_trigger()
 LANGUAGE plpgsql
AS $$

BEGIN

    -- Log the start of the procedure
    RAISE NOTICE 'owner_verify.sp_recurring_trigger() - Starting execution';
    
    -- Call procedure to mark ownnership transfers for all schemas - transfers we can check based on our own data
    CALL owner_verify.sp_mark_ownership_transferred_all();

    -- Call procedure to add vins to the vins_to_verify table for all schemas
    CALL owner_verify.sp_add_vins_to_verify_all();

    -- Call procedure to process already verified vins for all schemas - previously added to the queue
    CALL owner_verify.sp_process_verified_vins_all();

    -- Log the end of the procedure
    RAISE NOTICE 'owner_verify.sp_recurring_trigger() - Finished execution';

END;
$$