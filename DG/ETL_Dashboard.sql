-- Drop the existing view if it exists
DROP VIEW IF EXISTS dg.etl_dashboard;

-- Create the new view
CREATE VIEW dg.etl_dashboard AS
WITH unioned_dashboards AS (
    SELECT * FROM dg1_crm.Dashboard
    UNION
    SELECT * FROM eLeads.Dashboard
    UNION
    SELECT * FROM pixl.Dashboard
    UNION
    SELECT * FROM vault.Dashboard
    UNION
    SELECT * FROM bocore.ADF_Leads_Dashboard
    UNION
    SELECT * FROM dg4_crm.Dashboard
)
SELECT 
    t.dealer_group,
    u.*
FROM 
    unioned_dashboards u
JOIN 
    (SELECT DISTINCT dealer_group, schema FROM bocore.tenants) t ON u.schema = t.schema
ORDER BY 
    u.schema, u.file_name;