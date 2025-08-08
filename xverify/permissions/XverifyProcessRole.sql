-- Create db user without password as it will be used by lambda function with IAM role impersonating it
CREATE USER "IAMR:XverifyProcessRole" WITH PASSWORD DISABLE;

-- Add to full_acccess group - it will have to update tables in all Dgs.
ALTER GROUP full_access ADD USER "IAMR:XverifyProcessRole";