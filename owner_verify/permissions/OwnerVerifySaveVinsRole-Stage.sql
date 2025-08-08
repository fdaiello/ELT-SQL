-- Create User
CREATE USER "IAMR:OwnerVerifySaveVinsRole-Stage" WITH PASSWORD DISABLE;

-- Add to full_acccess group - it will have to update tables in all Dgs.
ALTER GROUP full_access ADD USER "IAMR:OwnerVerifySaveVinsRole-Stage";