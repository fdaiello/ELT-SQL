
-- Calculates the number of matched makes in the sales and services tables
-- for each schema in the bocore.tenants table.


-- Joins makes against cleaned_makes to verify that the current value is normalized.
-- ============================================================================

CREATE TABLE IF NOT EXISTS vault.make_match_stats (
    schema_name   VARCHAR,
    table_name    VARCHAR,
    num_matched   BIGINT,
    total         BIGINT,
    percent_matched DECIMAL(7,4)
);

-- ============================================================================

CREATE OR REPLACE PROCEDURE vault.insert_match_stats_for(
  in_schema   VARCHAR,
  in_table    VARCHAR
)
LANGUAGE plpgsql AS $$
BEGIN
  EXECUTE
    'INSERT INTO vault.make_match_stats SELECT '
      || quote_literal(in_schema) || ' AS schema_name, '
      || quote_literal(in_table ) || ' AS table_name, '
      || 'SUM(CASE WHEN cm.cleaned_make IS NOT NULL THEN 1 ELSE 0 END) AS num_matched, '
      || 'COUNT(*) AS total, '
      || '((SUM (CASE WHEN cm.cleaned_make IS NOT NULL THEN 1 ELSE 0 END)::decimal / COUNT(*)) * 100) :: DECIMAL(7, 4) AS percent_matched '
      || 'FROM '
      || quote_ident(in_schema) || '.'
      || quote_ident(in_table ) || ' s '
      || 'LEFT JOIN vault.clean_makes cm '
      || 'ON s.make = cm.cleaned_make;'
  ;
END;
$$;

-- ============================================================================

CREATE OR REPLACE PROCEDURE vault.compute_match_stats()
LANGUAGE plpgsql AS $$
DECLARE
  rec RECORD;
BEGIN

    TRUNCATE vault.make_match_stats;

    -- 1) Loop over each schema in tenants
    FOR rec IN
        SELECT DISTINCT schema
        FROM bocore.tenants
        WHERE schema IS NOT NULL
    LOOP
        -- 2) Delegate the INSERT to the helper proc for each table
        CALL vault.insert_match_stats_for(rec.schema, 'services');
        CALL vault.insert_match_stats_for(rec.schema, 'sales');
    END LOOP;
END;
$$;