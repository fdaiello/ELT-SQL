CREATE TABLE owner_verify.vins_verified (
    batch_id VARCHAR(256),
    vin VARCHAR(256),
    compareDate VARCHAR(256),
    transactionIndicator VARCHAR(256),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    processed_at TIMESTAMP
);

