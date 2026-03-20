CREATE TABLE user_accounts (
  user_id uuid PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
  amount numeric NOT NULL DEFAULT 0
);

ALTER TABLE user_accounts ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view all accounts"
  ON user_accounts FOR SELECT USING (true);

CREATE POLICY "Users can update their own account"
  ON user_accounts FOR UPDATE
  WITH CHECK (auth.uid() = user_id);
