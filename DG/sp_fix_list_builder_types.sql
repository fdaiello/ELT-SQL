CREATE OR REPLACE PROCEDURE dg.sp_change_column_type(
    schema_name     VARCHAR,
    table_name      VARCHAR,
    column_name     VARCHAR,
    data_type       VARCHAR
)
LANGUAGE plpgsql AS $$
BEGIN
    EXECUTE 'SET search_path TO ' || quote_ident(schema_name);

    EXECUTE 'ALTER TABLE ' || quote_ident(table_name) || ' ADD COLUMN ' || column_name || '_new ' || data_type || ';';
    EXECUTE 'UPDATE ' || quote_ident(table_name) || ' SET ' || column_name || '_new = TRY_CAST(' || column_name || ' AS ' || data_type || ');';
    EXECUTE 'ALTER TABLE ' || quote_ident(table_name) || ' DROP COLUMN ' || column_name || ';';
    EXECUTE 'ALTER TABLE ' || quote_ident(table_name) || ' RENAME COLUMN ' || column_name || '_new TO ' || column_name || ';';

    RESET search_path;
END;
$$;

CREATE OR REPLACE PROCEDURE dg.sp_change_column_type_replace_commas(
    schema_name     VARCHAR,
    table_name      VARCHAR,
    column_name     VARCHAR,
    data_type       VARCHAR
)
LANGUAGE plpgsql AS $$
BEGIN
    EXECUTE 'SET search_path TO ' || quote_ident(schema_name);

    EXECUTE 'ALTER TABLE ' || quote_ident(table_name) || ' ADD COLUMN ' || column_name || '_new ' || data_type || ';';
    EXECUTE 'UPDATE ' || quote_ident(table_name) || ' SET ' || column_name || '_new = TRY_CAST(REPLACE(' || column_name || ', '','', '''') AS ' || data_type || ');';
    EXECUTE 'ALTER TABLE ' || quote_ident(table_name) || ' DROP COLUMN ' || column_name || ';';
    EXECUTE 'ALTER TABLE ' || quote_ident(table_name) || ' RENAME COLUMN ' || column_name || '_new TO ' || column_name || ';';

    RESET search_path;
END;
$$;

-- ============================================================================

CREATE OR REPLACE PROCEDURE dg.sp_fix_list_builder_types()
LANGUAGE plpgsql 
AS $$

DECLARE
    rec RECORD;
BEGIN

    -- Declare a cursor to iterate over distinct schema names
    FOR rec IN
        SELECT DISTINCT schema
        FROM bocore.tenants
        WHERE schema IS NOT NULL
        ORDER BY schema
    LOOP
        -- Print the schema name to the console
        RAISE NOTICE 'Updating table definitions in schema: (%)', rec.schema;
        
        -- sales table
        -- ====================================================================

        -- date columns
        CALL dg.sp_change_column_type(rec.schema, 'sales',       'entry_date',       'date');
        CALL dg.sp_change_column_type(rec.schema, 'sales',       'finalized_date',   'date');
        CALL dg.sp_change_column_type(rec.schema, 'sales',       'contract_date',    'date');
        CALL dg.sp_change_column_type(rec.schema, 'sales',       'accounting_date',  'date');
        CALL dg.sp_change_column_type(rec.schema, 'sales',       'first_pay_date',   'date');

        -- warranty columns
        CALL dg.sp_change_column_type_replace_commas(rec.schema, 'sales',   'warranty_1_sale',    'numeric(18, 2)');
        CALL dg.sp_change_column_type_replace_commas(rec.schema, 'sales',   'warranty_1_cost',    'numeric(18, 2)');
        
        CALL dg.sp_change_column_type_replace_commas(rec.schema, 'sales',   'warranty_2_sale',    'numeric(18, 2)');
        CALL dg.sp_change_column_type_replace_commas(rec.schema, 'sales',   'warranty_2_cost',    'numeric(18, 2)');
        
        CALL dg.sp_change_column_type_replace_commas(rec.schema, 'sales',   'warranty_4_miles',   'bigint');
        CALL dg.sp_change_column_type_replace_commas(rec.schema, 'sales',   'warranty_4_term',    'bigint');
        
        CALL dg.sp_change_column_type_replace_commas(rec.schema, 'sales',   'warranty_5_miles',   'bigint');
        CALL dg.sp_change_column_type_replace_commas(rec.schema, 'sales',   'warranty_5_term',    'bigint');

        -- trade columns
        CALL dg.sp_change_column_type_replace_commas(rec.schema, 'sales',   'trade_1_actual_cash_value',   'numeric(18, 2)');
        CALL dg.sp_change_column_type_replace_commas(rec.schema, 'sales',   'trade_1_gross',               'numeric(18, 2)');
        CALL dg.sp_change_column_type_replace_commas(rec.schema, 'sales',   'trade_1_payoff',              'numeric(18, 2)');

        CALL dg.sp_change_column_type_replace_commas(rec.schema, 'sales',   'trade_2_actual_cash_value',   'numeric(18, 2)');
        CALL dg.sp_change_column_type_replace_commas(rec.schema, 'sales',   'trade_2_gross',               'numeric(18, 2)');
        CALL dg.sp_change_column_type_replace_commas(rec.schema, 'sales',   'trade_2_payoff',              'numeric(18, 2)');

        -- misc numeric columns
        CALL dg.sp_change_column_type_replace_commas(rec.schema, 'sales',   'adjusted_cost',      'numeric(18, 2)');
        CALL dg.sp_change_column_type_replace_commas(rec.schema, 'sales',   'adjustments',        'numeric(18, 2)');
        CALL dg.sp_change_column_type_replace_commas(rec.schema, 'sales',   'back_gross',         'numeric(18, 2)');
        CALL dg.sp_change_column_type_replace_commas(rec.schema, 'sales',   'cost',               'numeric(18, 2)');
        CALL dg.sp_change_column_type_replace_commas(rec.schema, 'sales',   'deposit',            'numeric(18, 2)');
        CALL dg.sp_change_column_type_replace_commas(rec.schema, 'sales',   'down_payment',       'numeric(18, 2)');
        CALL dg.sp_change_column_type_replace_commas(rec.schema, 'sales',   'finance_charge',     'numeric(18, 2)');
        CALL dg.sp_change_column_type_replace_commas(rec.schema, 'sales',   'gross_profit',       'numeric(18, 2)');
        CALL dg.sp_change_column_type_replace_commas(rec.schema, 'sales',   'monthly_payment',    'numeric(18, 2)');
        CALL dg.sp_change_column_type_replace_commas(rec.schema, 'sales',   'payment_total',      'numeric(18, 2)');
        CALL dg.sp_change_column_type_replace_commas(rec.schema, 'sales',   'rebates',            'numeric(18, 2)');
        CALL dg.sp_change_column_type_replace_commas(rec.schema, 'sales',   'total_net_trades',   'numeric(18, 2)');
        CALL dg.sp_change_column_type_replace_commas(rec.schema, 'sales',   'total_profit',       'numeric(18, 2)');

        -- visitors table
        -- ====================================================================
        CALL dg.sp_change_column_type_replace_commas(rec.schema, 'visitors',     '_2nd_mortgage_amount',     'numeric(18, 2)');
        CALL dg.sp_change_column_type(rec.schema, 'visitors',     'latitude',    'numeric(9, 6)');
        CALL dg.sp_change_column_type(rec.schema, 'visitors',     'longitude',    'numeric(9, 6)');
        CALL dg.sp_change_column_type_replace_commas(rec.schema, 'visitors',     'tmp_tank1_gal',            'numeric(18, 2)');   

        -- appointments table
        -- ====================================================================
        -- CALL dg.sp_change_column_type_replace_commas(rec.schema, 'appointments', 'delivery_mileage',         'bigint');
        -- CALL dg.sp_change_column_type(rec.schema, 'appointments', 'appointment_time',          'time');

        -- activities table
        -- ====================================================================
        CALL dg.sp_change_column_type(rec.schema, 'activities',   'datecompleted',        'date');
        CALL dg.sp_change_column_type(rec.schema, 'activities',   'datedue',              'date');
        CALL dg.sp_change_column_type(rec.schema, 'activities',   'timecompleted',        'time');
        CALL dg.sp_change_column_type(rec.schema, 'activities',   'timedue',              'time');

    END LOOP;

END;
$$;
