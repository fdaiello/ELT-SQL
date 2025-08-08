CREATE OR REPLACE PROCEDURE dg.sp_grant_etl(group_name VARCHAR(256))
LANGUAGE plpgsql
AS $$
DECLARE
    schema_list TEXT := 'bocore,dg1_crm,dg4_crm,dg7_crm,eleads,geolocation,ixi,owner_verify,pixl,vault,webtrack,xverify,recall';
    schema_name TEXT;
    num_schemas INT;
BEGIN
    num_schemas := REGEXP_COUNT(schema_list, ',') + 1;

    FOR i IN 1..num_schemas LOOP
        schema_name := SPLIT_PART(schema_list, ',', i);
        
        RAISE NOTICE 'Granting change and create permissions for schema % to group: %', schema_name, group_name;
        
        CALL dg.sp_grant_change(schema_name, group_name);
        CALL dg.sp_grant_create(schema_name, group_name);
        
        RAISE NOTICE 'Completed permissions for schema %', schema_name;
    END LOOP;
    
    RAISE NOTICE 'All schemas processed successfully for group %', group_name;
END;
$$;