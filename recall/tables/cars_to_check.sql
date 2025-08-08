CREATE TABLE recall.cars_to_check (
    vin VARCHAR(17),
    year INTEGER,
    make VARCHAR(256),
    model VARCHAR(256),
    style VARCHAR(256),
    stock_number VARCHAR(256),
    store_number VARCHAR(256),
    new_used VARCHAR(10)
) SORTKEY (vin);