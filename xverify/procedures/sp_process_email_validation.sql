CREATE OR REPLACE PROCEDURE xverify.sp_process_email_validation()
LANGUAGE plpgsql
AS $$

DECLARE
    rec RECORD;
BEGIN
    RAISE NOTICE 'Starting procedure sp_process_email_validation';

    BEGIN
        -- Wrap the SELECT statement in an EXCEPTION block to catch errors
        FOR rec IN
            SELECT DISTINCT schema
            FROM bocore.tenants
            WHERE schema IS NOT NULL
            ORDER BY schema
        LOOP
            BEGIN
                RAISE NOTICE 'Processing schema: (%)', rec.schema;

                -- Add granular error handling for each sub-procedure
                BEGIN
                    CALL xverify.sp_set_email_validity_status_for_contacts(rec.schema);
                EXCEPTION WHEN OTHERS THEN
                    RAISE WARNING 'Error in sp_set_email_validity_status_for_contacts for schema %: %', rec.schema, SQLERRM;
                END;

                BEGIN
                    CALL xverify.sp_set_email_validity_status_for_emails(rec.schema);
                EXCEPTION WHEN OTHERS THEN
                    RAISE WARNING 'Error in sp_set_email_validity_status_for_emails for schema %: %', rec.schema, SQLERRM;
                END;

                BEGIN
                    CALL xverify.sp_set_email_validity_status_for_leads(rec.schema);
                EXCEPTION WHEN OTHERS THEN
                    RAISE WARNING 'Error in sp_set_email_validity_status_for_leads for schema %: %', rec.schema, SQLERRM;
                END;

                BEGIN
                    CALL xverify.sp_set_email_validity_status_for_visitors(rec.schema);
                EXCEPTION WHEN OTHERS THEN
                    RAISE WARNING 'Error in sp_set_email_validity_status_for_visitors for schema %: %', rec.schema, SQLERRM;
                END;

                BEGIN
                    CALL xverify.sp_add_email_to_validation_queue_from_contacts(rec.schema);
                EXCEPTION WHEN OTHERS THEN
                    RAISE WARNING 'Error in sp_add_email_to_validation_queue_from_contacts for schema %: %', rec.schema, SQLERRM;
                END;

                BEGIN
                    CALL xverify.sp_add_email_to_validation_queue_from_emails(rec.schema);
                EXCEPTION WHEN OTHERS THEN
                    RAISE WARNING 'Error in sp_add_email_to_validation_queue_from_emails for schema %: %', rec.schema, SQLERRM;
                END;

                BEGIN
                    CALL xverify.sp_add_email_to_validation_queue_from_leads(rec.schema);
                EXCEPTION WHEN OTHERS THEN
                    RAISE WARNING 'Error in sp_add_email_to_validation_queue_from_leads for schema %: %', rec.schema, SQLERRM;
                END;

                BEGIN
                    CALL xverify.sp_add_email_to_validation_queue_from_visitors(rec.schema);
                EXCEPTION WHEN OTHERS THEN
                    RAISE WARNING 'Error in sp_add_email_to_validation_queue_from_visitors for schema %: %', rec.schema, SQLERRM;
                END;

            EXCEPTION WHEN OTHERS THEN
                RAISE WARNING 'Error processing schema %: %', rec.schema, SQLERRM;
            END;
        END LOOP;

    EXCEPTION WHEN OTHERS THEN
        -- Log errors in the SELECT statement
        RAISE WARNING 'Error selecting from bocore.tenants: %', SQLERRM;
    END;

    RAISE NOTICE 'Finished procedure sp_process_email_validation';
END;
$$;