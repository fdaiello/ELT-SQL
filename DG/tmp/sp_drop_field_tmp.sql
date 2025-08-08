
CREATE OR REPLACE PROCEDURE dg.sp_drop_field_tmp()
 LANGUAGE plpgsql
AS $$
DECLARE
    rec RECORD;
    col_exists INT;
    fields_list TEXT := 'name,first_name,last_name,email,phone,address_1,address_2,city,state,zip';
    field_name TEXT;
    num_fields INT;
BEGIN
    num_fields := REGEXP_COUNT(fields_list, ',') + 1;

    FOR rec IN
        SELECT DISTINCT schema AS schema_name
        FROM bocore.tenants
        WHERE schema IS NOT NULL
        ORDER BY schema
    LOOP
        RAISE NOTICE 'dg.sp_remove_recommendation_fields() - Processing schema: (%)', rec.schema_name;

        FOR i IN 1..num_fields LOOP
            field_name := SPLIT_PART(fields_list, ',', i);

            EXECUTE 'ALTER TABLE ' || quote_ident(rec.schema_name) || '.recommendations DROP COLUMN ' || quote_ident(field_name) || ';';
            RAISE NOTICE 'DROP COLUMN % from schema: (%)', field_name, rec.schema_name;

        END LOOP;

        RAISE NOTICE 'dg.sp_remove_recommendation_fields() - Finished processing schema: (%)', rec.schema_name;
    END LOOP;
END;
$$
