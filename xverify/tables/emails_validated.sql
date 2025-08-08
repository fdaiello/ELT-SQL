CREATE TABLE xverify.emails_validated (
    email VARCHAR(256),
    is_email_valid VARCHAR(64),
    created_at TIMESTAMP DEFAULT GETDATE(),
    email_validated_id BIGINT IDENTITY(1,1)
)
SORTKEY(email);