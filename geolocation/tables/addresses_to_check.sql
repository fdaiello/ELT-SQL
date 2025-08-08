    CREATE TABLE geolocation.addresses_to_check (
        address_to_check_id BIGINT IDENTITY(1,1) PRIMARY KEY,
        schema_name character varying(256) NOT NULL,
        contact_id character varying(256),
        dealer_id character varying(256),
        address character varying(256),
        city character varying(256),
        state character varying(256),
        zip character varying(256),
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMP,
        batch_id VARCHAR(36)
    );