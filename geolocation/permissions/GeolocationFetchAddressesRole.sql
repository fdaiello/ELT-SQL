-- Create db user without password as it will be used by lambda function with IAM role impersonating it
CREATE USER "IAMR:GeolocationFetchAddressesRole" WITH PASSWORD DISABLE;

-- Grant access to schema geolocations
GRANT USAGE ON SCHEMA geolocation TO "IAMR:GeolocationFetchAddressesRole";

-- Grant permissions on all existing tables
GRANT SELECT, INSERT, UPDATE ON ALL TABLES IN SCHEMA geolocation TO "IAMR:GeolocationFetchAddressesRole";

-- Grant execute permissions on all existing procedures
GRANT EXECUTE ON ALL PROCEDURES IN SCHEMA geolocation TO "IAMR:GeolocationFetchAddressesRole";
