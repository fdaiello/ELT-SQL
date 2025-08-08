-- Updating all existing services and sales in place for all schemas to 
-- leverage the cleaned and normalized makes from the vault.clean_makes table.

-- ============================================================================

CREATE OR REPLACE PROCEDURE vault.clean_makes_for(
  schema_name   VARCHAR,
  table_name    VARCHAR
)
LANGUAGE plpgsql AS $$
BEGIN

EXECUTE 
    'UPDATE ' 
    || quote_ident(schema_name) || '.' 
    || quote_ident(table_name) || ' s '
    || 'SET make = cm.cleaned_make '
    || 'FROM vault.clean_makes cm '
    || 'WHERE UPPER(s.make) = cm.make '
        || 'AND s.make <> cm.cleaned_make '
;

END;
$$;

-- ============================================================================

CREATE OR REPLACE PROCEDURE vault.clean_makes_all_schemas()
LANGUAGE plpgsql AS $$
DECLARE 
    rec RECORD; 
BEGIN

    -- 
    FOR rec IN 
        SELECT DISTINCT schema
        FROM bocore.tenants
        WHERE schema IS NOT NULL
    LOOP 
        CALL vault.clean_makes_for(rec.schema, 'services');
        CALL vault.clean_makes_for(rec.schema, 'sales');
    END LOOP;
END;
$$;

-- ============================================================================

-- CALL vault.clean_makes_all_schemas();