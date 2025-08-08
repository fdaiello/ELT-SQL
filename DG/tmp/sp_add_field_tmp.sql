CREATE OR REPLACE PROCEDURE dg.sp_add_field_tmp()
LANGUAGE plpgsql
AS $$
DECLARE
    rec RECORD;
    col_exists INT;
BEGIN
    FOR rec IN
        SELECT DISTINCT schema AS schema_name
        FROM bocore.tenants
        WHERE schema IS NOT NULL
        ORDER BY schema
    LOOP
        RAISE NOTICE 'dg.sp_add_field() - Processing schema: (%)', rec.schema_name;

        -- Check and add latitude
        SELECT COUNT(*) INTO col_exists
        FROM information_schema.columns
        WHERE table_schema = rec.schema_name
          AND table_name = 'dealers'
          AND column_name = 'latitude';
        IF col_exists = 0 THEN
            EXECUTE 'ALTER TABLE ' || quote_ident(rec.schema_name) || '.dealers ADD COLUMN latitude DOUBLE PRECISION;';
            RAISE NOTICE 'ADD COLUMN latitude schema: (%)', rec.schema_name;
        END IF;

        -- Check and add longitude
        SELECT COUNT(*) INTO col_exists
        FROM information_schema.columns
        WHERE table_schema = rec.schema_name
          AND table_name = 'dealers'
          AND column_name = 'longitude';
        IF col_exists = 0 THEN
            EXECUTE 'ALTER TABLE ' || quote_ident(rec.schema_name) || '.dealers ADD COLUMN longitude DOUBLE PRECISION;';
            RAISE NOTICE 'ADD COLUMN longitude schema: (%)', rec.schema_name;
        END IF;

        RAISE NOTICE 'dg.sp_add_field() - Finished processing schema: (%)', rec.schema_name;
    END LOOP;
END;
$$;