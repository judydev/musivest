CREATE TABLE user_investments (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  track_id text NOT NULL,
  action text NOT NULL CHECK (action IN ('buy', 'sell')),
  amount numeric NOT NULL,
  date timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX user_investments_user_id_idx ON user_investments (user_id);
CREATE INDEX user_investments_track_id_idx ON user_investments (track_id);

ALTER TABLE user_investments ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view all investments"
  ON user_investments FOR SELECT USING (true);

CREATE POLICY "Users can insert their own investments"
  ON user_investments FOR INSERT
  WITH CHECK (auth.uid() = user_id);
