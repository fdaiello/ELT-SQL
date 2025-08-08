CREATE TABLE owner_verify.vins_to_verify (
    vin VARCHAR(256),
    dealer_id VARCHAR(256),
    dealervault_id VARCHAR(256),
    contact_id VARCHAR(256),
    schema VARCHAR(256),
    date DATE,
    batch_id varchar(256),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP
);
