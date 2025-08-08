CREATE TABLE xverify.emails_to_validate (
    email_to_validate_id BIGINT IDENTITY(1,1) PRIMARY KEY,
    email VARCHAR(256),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    last_updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    batch_id VARCHAR(36)
)
SORTKEY(email);