    CREATE TABLE geolocation.addresses_checked (
        address_to_check_id BIGINT,       
        schema_name character varying(256) NOT NULL,
        contact_id character varying(256),
        dealer_id character varying(256),
        latitude DOUBLE PRECISION,
        longitude DOUBLE PRECISION,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        processed_at TIMESTAMP
    )
