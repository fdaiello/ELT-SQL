CREATE SCHEMA geolocation;

GRANT USAGE ON SCHEMA geolocation TO GROUP full_access;

-- Grant permissions on all existing tables
GRANT SELECT, INSERT, UPDATE ON ALL TABLES IN SCHEMA geolocation TO GROUP full_access;

