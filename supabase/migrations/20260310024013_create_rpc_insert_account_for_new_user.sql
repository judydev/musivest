-- Trigger function: insert a user_accounts record when a new user is created.
CREATE OR REPLACE FUNCTION public.insert_account_for_new_user()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  INSERT INTO user_accounts (user_id, amount)
  VALUES (NEW.id, 10);
  RETURN NEW;
END;
$$;

CREATE TRIGGER on_user_insert_create_account
  AFTER INSERT ON users
  FOR EACH ROW
  EXECUTE FUNCTION public.insert_account_for_new_user();
