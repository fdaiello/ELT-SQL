CREATE SCHEMA xverify;

GRANT USAGE ON SCHEMA xverify TO GROUP full_access;

-- Grant permissions on all existing tables
GRANT SELECT, INSERT, UPDATE ON ALL TABLES IN SCHEMA xverify TO GROUP full_access;

