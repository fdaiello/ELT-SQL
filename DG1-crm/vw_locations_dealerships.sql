DROP VIEW IF EXISTS dg1_crm.vw_locations_dealerships;

-- This view combines CRM locations with their associated dealerships using bocore.dealership_data_services.
CREATE view dg1_crm.vw_locations_dealerships AS (
    SELECT 
        l.name as crm_location_name, 
        l.id as crm_location_id,
        d.dealer_id as dealer_id,
        d.name AS dealer_name
    FROM
        dg1_crm.locations l
    LEFT JOIN bocore.dealership_data_services dds 
        ON (dds.service_name = 'FOUR_EYES' AND dds.service_id = l.id)
    LEFT JOIN dg1.dealers d
        ON d.dealer_id = dds.dealership_id 
)
WITH NO SCHEMA BINDING; -- use late-binding view to allow for schema changes without breaking the view
