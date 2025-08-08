-- Runned only once mannually for all DGx

-- Set schema
SET SEARCH_PATH TO DG1;

-- Add is_email_valid column to contacts table
ALTER TABLE contacts
ADD COLUMN is_email_valid BOOLEAN DEFAULT NULL;

-- Add is_email_valid column to emails table
ALTER TABLE emails
ADD COLUMN is_email_valid BOOLEAN DEFAULT NULL;

-- Add is_email_valid column to leads table
ALTER TABLE leads
ADD COLUMN is_email_valid BOOLEAN DEFAULT NULL;

-- Add is_email_valid column to visitors table
ALTER TABLE visitors
ADD COLUMN is_email_valid BOOLEAN DEFAULT NULL;