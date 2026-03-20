-- Trigger function: insert a user_accounts record only for users with a valid email
-- (excludes anonymous users who have no email).
CREATE OR REPLACE FUNCTION public.insert_account_for_new_user()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_email text;
  v_is_anonymous boolean;
BEGIN
  -- Look up user in auth.users
  SELECT email, is_anonymous INTO v_email, v_is_anonymous
  FROM auth.users
  WHERE id = NEW.id;

  -- Only insert if user has valid email and is not anonymous
  IF v_email IS NOT NULL
     AND length(trim(v_email)) > 0
     AND (v_is_anonymous IS NULL OR v_is_anonymous = false) THEN
    INSERT INTO user_accounts (user_id, amount)
    VALUES (NEW.id, 10);
  END IF;
  RETURN NEW;
END;
$$;

