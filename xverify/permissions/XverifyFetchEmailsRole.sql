-- Create db user without password as it will be used by lambda function with IAM role impersonating it
CREATE USER "IAMR:XverifyFetchEmailsRole" WITH PASSWORD DISABLE;

-- Grant access to schema xverify
GRANT USAGE ON SCHEMA xverify TO "IAMR:XverifyFetchEmailsRole";

-- Grant permissions on all existing tables
GRANT SELECT, INSERT, UPDATE ON ALL TABLES IN SCHEMA xverify TO "IAMR:XverifyFetchEmailsRole";

-- Grant execute permissions on all existing procedures
GRANT EXECUTE ON ALL PROCEDURES IN SCHEMA xverify TO "IAMR:XverifyFetchEmailsRole";
