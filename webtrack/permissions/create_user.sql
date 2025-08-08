-- Create the group
CREATE GROUP webtrack_group;

-- Create the user and add to the group
CREATE USER webtrack_user PASSWORD '------';
ALTER GROUP webtrack_group ADD USER webtrack_user;

-- Grant usage on the schema to the group
GRANT USAGE ON SCHEMA webtrack TO GROUP webtrack_group;

-- Grant read/write on all existing tables in the schema
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA webtrack TO GROUP webtrack_group;

-- Ensure future tables also have permissions
ALTER DEFAULT PRIVILEGES IN SCHEMA webtrack
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO GROUP webtrack_group;