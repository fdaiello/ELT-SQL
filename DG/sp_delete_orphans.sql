CREATE OR REPLACE PROCEDURE dg.sp_delete_vault_orphans()
LANGUAGE plpgsql
AS $$
DECLARE
    rec RECORD;
    deleted_count INT;
BEGIN
    -- Declare a cursor to iterate over distinct schema names
    FOR rec IN
        SELECT DISTINCT schema
        FROM bocore.tenants
        WHERE schema IS NOT NULL
        ORDER BY schema
    LOOP
        -- Set the search path to the current schema
        EXECUTE 'SET search_path TO ' || rec.schema;

        -- Print the schema name to the console
        RAISE NOTICE 'dg.sp_delete_vault_orphans() - Processing schema: (%)', rec.schema;

        -- Delete orphaned contacts and log the count
        DELETE FROM contacts
        WHERE contact_id IN (
            SELECT DISTINCT c.contact_id
            FROM contacts c
            JOIN bocore.tenants t ON c.dealer_id = t.dealer_id 
            LEFT JOIN vault.sales s ON s.customer_number = SPLIT_PART(c.contact_id, '-', 2) AND LEFT(s.vendor_dealer_id, 8) = t.dealervault_id
            LEFT JOIN vault.services se ON se.customer_number = SPLIT_PART(c.contact_id, '-', 2) AND LEFT(se.vendor_dealer_id, 8) = t.dealervault_id
            LEFT JOIN vault.service_appointments sa ON sa.customer_number = SPLIT_PART(c.contact_id, '-', 2) AND LEFT(sa.vendor_dealer_id, 8) = t.dealervault_id
            WHERE s.customer_number IS NULL
              AND se.customer_number IS NULL
              AND sa.customer_number IS NULL
        );
        GET DIAGNOSTICS deleted_count = ROW_COUNT;
        RAISE NOTICE 'Deleted % orphaned contacts for schema: %', deleted_count, rec.schema;

        -- Delete orphaned sales and log the count
        DELETE FROM sales
        WHERE sale_id IN (
            SELECT DISTINCT c.sale_id
            FROM sales c
            JOIN bocore.tenants t ON c.dealer_id = t.dealer_id 
            LEFT JOIN vault.sales s ON s.deal_number = SPLIT_PART(c.sale_id, '-', 2) AND LEFT(s.vendor_dealer_id, 8) = t.dealervault_id
            WHERE s.deal_number IS NULL
        );
        GET DIAGNOSTICS deleted_count = ROW_COUNT;
        RAISE NOTICE 'Deleted % orphaned sales for schema: %', deleted_count, rec.schema;

        -- Delete orphaned services and log the count
        DELETE FROM services
        WHERE service_id IN (
            SELECT DISTINCT c.service_id
            FROM services c
            JOIN bocore.tenants t ON c.dealer_id = t.dealer_id 
            LEFT JOIN vault.services s ON s.ro_number = SPLIT_PART(c.service_id, '-', 2) AND LEFT(s.vendor_dealer_id, 8) = t.dealervault_id
            WHERE s.ro_number IS NULL
        );
        GET DIAGNOSTICS deleted_count = ROW_COUNT;
        RAISE NOTICE 'Deleted % orphaned services for schema: %', deleted_count, rec.schema;

        -- Delete orphaned appointments and log the count
        DELETE FROM appointments
        WHERE appointment_id IN (
            SELECT DISTINCT c.appointment_id
            FROM appointments c
            JOIN bocore.tenants t ON c.dealer_id = t.dealer_id 
            LEFT JOIN vault.service_appointments s ON s.appointment_number = SPLIT_PART(c.appointment_id, '-', 2) AND LEFT(s.vendor_dealer_id, 8) = t.dealervault_id
            WHERE s.appointment_number IS NULL
        );
        GET DIAGNOSTICS deleted_count = ROW_COUNT;
        RAISE NOTICE 'Deleted % orphaned appointments for schema: %', deleted_count, rec.schema;

    END LOOP;

    -- Log End
    RAISE NOTICE 'dg.sp_delete_vault_orphans() - Finished!';

END;
$$;