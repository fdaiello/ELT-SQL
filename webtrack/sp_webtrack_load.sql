CREATE OR REPLACE PROCEDURE webtrack.sp_webtrack_load(schema_name VARCHAR)
LANGUAGE plpgsql
AS $$
BEGIN
    EXECUTE 'SET search_path TO ' || quote_ident(schema_name);

    -- Materialize new_pageviews as a temp table
    CREATE TEMP TABLE tmp_new_pageviews AS
    SELECT
        w.pageview_at AS date,
        w.url,
        w.dealer_id,
        REPLACE(REGEXP_SUBSTR(w.url, 'lead_id=[^&]+', 1), 'lead_id=', '') AS lead_id,
        REPLACE(REGEXP_SUBSTR(w.url, 'contact_id=[^&]+', 1), 'contact_id=', '') AS contact_id,
        REPLACE(REGEXP_SUBSTR(w.url, 'utm_source=[^&]+', 1), 'utm_source=', '') AS utm_source,
        REPLACE(REGEXP_SUBSTR(w.url, 'utm_medium=[^&]+', 1), 'utm_medium=', '') AS utm_medium,
        REPLACE(REGEXP_SUBSTR(w.url, 'utm_campaign=[^&]+', 1), 'utm_campaign=', '') AS utm_campaign,
        REPLACE(REGEXP_SUBSTR(w.url, 'utm_content=[^&]+', 1), 'utm_content=', '') AS utm_content
    FROM webtrack.pageviews w
    JOIN bocore.dealership_mapping dm
        ON w.dealer_id = dm.bocore_dealer_id
    WHERE w.processed_at IS NULL
    AND dm.schema = schema_name
    AND (
        REGEXP_SUBSTR(w.url, 'lead_id=[^&]+', 1) IS NOT NULL
        OR REGEXP_SUBSTR(w.url, 'contact_id=[^&]+', 1) IS NOT NULL
    );

    -- Insert new pageviews into the pageviews table
    INSERT INTO pageviews (
        date,
        http_referer,
        dealer_id,
        lead_id,
        contact_id,
        utm_source,
        utm_medium,
        utm_campaign,
        utm_content
    )
    SELECT 
        date,
        url,
        dealer_id,
        lead_id,
        contact_id,
        utm_source,
        utm_medium,
        utm_campaign,
        utm_content
    FROM tmp_new_pageviews;

    -- insert new visitors based on lead_id
    INSERT INTO visitors (lead_id, dealer_id, email, date_and_time)
    SELECT
        np.lead_id,
        np.dealer_id,
        l.email,
        np.date AS date_and_time
    FROM tmp_new_pageviews np
    JOIN leads l ON np.lead_id = l.lead_id
    WHERE np.lead_id IS NOT NULL
      AND l.email IS NOT NULL
      AND NOT EXISTS (
          SELECT 1 FROM visitors v WHERE v.email = l.email
      );

    -- insert new visitors based on contact_id
    INSERT INTO visitors (contact_id, dealer_id, email, date_and_time)
    SELECT
        np.contact_id,
        np.dealer_id,
        c.email,
        np.date AS date_and_time
    FROM tmp_new_pageviews np
    JOIN contacts c ON np.contact_id = c.contact_id
    WHERE np.contact_id IS NOT NULL
    AND c.email IS NOT NULL
    AND NOT EXISTS (
        SELECT 1 FROM visitors v WHERE v.email = c.email
    );

    -- Mark processed records in webtrack.pageviews
    UPDATE webtrack.pageviews w
    SET processed_at = CURRENT_TIMESTAMP
    FROM bocore.dealership_mapping dm
    WHERE w.dealer_id = dm.bocore_dealer_id
    AND w.processed_at IS NULL
    AND dm.schema = schema_name
    AND (
        REGEXP_SUBSTR(w.url, 'lead_id=[^&]+', 1) IS NOT NULL
        OR REGEXP_SUBSTR(w.url, 'contact_id=[^&]+', 1) IS NOT NULL
    );

    DROP TABLE tmp_new_pageviews;

END;
$$;