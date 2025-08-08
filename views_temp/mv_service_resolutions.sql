CREATE MATERIALIZED VIEW dg1.mv_service_resolutions AS (
    SELECT
        red.service_id,
        s.vin,
        red.service_code as failed_service_code,
        (weight > 0.5) as resolved,
        green.service_code as resolved_by,
        COALESCE(green.weight, 0) as weight,
        s.service_date -- , s.service_descs,
        -- s.service_codes
    FROM
        (
            -- instances of a red code on a service
            SELECT
                op.service_id,
                op.service_code
            FROM
                dg1.service_service_codes op
            WHERE
                op.service_code IN (
                    SELECT
                        DISTINCT failed_service_code
                    FROM
                        dg1.service_resolution_weights
                )
        ) AS red
        LEFT JOIN (
            -- instances of a green code on a service
            SELECT
                op.service_id,
                op.service_code,
                res.failed_service_code as resolves,
                res.weight,
                s.service_codes
            FROM
                dg1.service_service_codes op
                INNER JOIN dg1.service_resolution_weights res ON op.service_code = res.resolved_service_code -- inner join to get only services that are green codes
                LEFT JOIN dg1.services s ON s.service_id = op.service_id
        ) AS green ON red.service_id = green.service_id
        AND green.resolves = red.service_code -- where this green code resolves a red code
        LEFT JOIN dg1.services s ON red.service_id = s.service_id
);