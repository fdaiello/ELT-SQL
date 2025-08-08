CREATE TABLE webtrack.pageviews (
    url VARCHAR,
    dealer_id VARCHAR,
    pageview_at TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    processed_at TIMESTAMP
)