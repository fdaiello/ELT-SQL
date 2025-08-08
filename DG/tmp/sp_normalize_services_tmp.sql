CREATE OR REPLACE PROCEDURE dg.sp_normalize_services_tmp()
 LANGUAGE plpgsql
AS $$

BEGIN
    FOR i IN 1..9 LOOP

        -- Print the schema name to the console
        RAISE NOTICE 'dg.normalize_services() - Processing schema: dg(%)', i;
        
        CALL vault.sp_normalize_operations('dg' || i);
        CALL vault.sp_normalize_suboperations('dg' || i);
        CALL vault.sp_normalize_operationparts('dg' || i);

        -- Print the schema name to the console
        RAISE NOTICE 'dg.sp_normalize_services() - Finished processing schema: dg(%)', i;

    END LOOP;


END;
$$