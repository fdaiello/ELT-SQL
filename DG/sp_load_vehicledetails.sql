CREATE OR REPLACE PROCEDURE dg.sp_load_vehicledetails()
 LANGUAGE plpgsql
AS $$
BEGIN

    -- Enrich vehicle data by VIN from bocore.vehicles
    -- TODO: Should we pull vehicles from bocore.vehicles or from tenant's inventory table?
    -- This may need to change based on how we populate current vs historic inventory
    UPDATE contacts c
    SET
        year = v.year,
        make = v.make,
        model = v.model,
        trim = v.trim,
        body = v.body
    FROM bocore.vehicles v
    WHERE
        c.make IS NULL
        AND c.body IS NULL
        AND c.vin = v.vin;

    -- Log the end of the procedure
    RAISE NOTICE 'Completed sp_load_vehicledetails()';
END;
$$
