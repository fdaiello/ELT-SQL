CREATE TABLE recall.errors (
    vin VARCHAR(17),
    vehicle_description VARCHAR(65535),
    stock_number VARCHAR(256),
    store_number VARCHAR(256),
    account_name VARCHAR(256),
    reason_code VARCHAR(256)
) SORTKEY (vin);