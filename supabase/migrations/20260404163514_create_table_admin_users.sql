CREATE TABLE public.admin_users (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  display_name text NOT NULL,
  created_at timestamp with time zone NOT NULL DEFAULT now()
);

-- Enable row level security
ALTER TABLE public.admin_users ENABLE ROW LEVEL SECURITY;

-- Policy: Allow authenticated users to select/view admin_users data
CREATE POLICY "Allow authenticated users to view admin_users"
  ON public.admin_users
  FOR SELECT
  TO authenticated
  USING (true);