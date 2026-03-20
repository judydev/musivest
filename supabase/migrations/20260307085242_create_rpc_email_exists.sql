-- RPC: Check if an email is already registered in auth.users.
-- Call via: supabase.rpc('email_exists', params: {'check_email': email})
CREATE OR REPLACE FUNCTION public.email_exists(check_email text)
RETURNS boolean
LANGUAGE sql
SECURITY DEFINER
SET search_path = auth, public
AS $$
  SELECT EXISTS (SELECT 1 FROM auth.users WHERE email = check_email);
$$;

GRANT EXECUTE ON FUNCTION public.email_exists(text) TO anon;
GRANT EXECUTE ON FUNCTION public.email_exists(text) TO authenticated;
