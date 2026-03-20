-- RPC: Insert investment and update user_accounts atomically.
-- For 'buy': validates sufficient balance, inserts investment, subtracts from account.
-- For 'sell': inserts investment, adds to account.
--
-- Transaction safety: PL/pgSQL functions run in a single transaction. Any RAISE EXCEPTION
-- or failed statement rolls back the entire transaction—no partial commits. If validation
-- fails, INSERT fails, or UPDATE fails, all changes are reverted.
--
-- Call via: supabase.rpc('execute_user_investment', params: {'p_track_id': trackId, 'p_action': 'buy'|'sell', 'p_amount': amount})
CREATE OR REPLACE FUNCTION public.execute_user_investment(
  p_track_id text,
  p_action text,
  p_amount numeric
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_user_id uuid;
  v_current_balance numeric;
BEGIN
  v_user_id := auth.uid();
  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'Not authenticated';
  END IF;

  IF p_action NOT IN ('buy', 'sell') THEN
    RAISE EXCEPTION 'Action must be buy or sell';
  END IF;

  IF p_amount <= 0 THEN
    RAISE EXCEPTION 'Amount must be positive';
  END IF;

  -- For buy: validate user has enough balance before any changes
  IF p_action = 'buy' THEN
    SELECT amount INTO v_current_balance
    FROM user_accounts
    WHERE user_id = v_user_id;

    IF v_current_balance IS NULL THEN
      RAISE EXCEPTION 'User account not found';
    END IF;

    IF v_current_balance < p_amount THEN
      RAISE EXCEPTION 'Insufficient funds. Available: %', v_current_balance;
    END IF;
  END IF;

  -- Insert investment (if this fails, transaction rolls back - no account update)
  INSERT INTO user_investments (user_id, track_id, action, amount)
  VALUES (v_user_id, p_track_id, p_action, p_amount);

  -- Update user_accounts: subtract for buy, add for sell
  IF p_action = 'buy' THEN
    UPDATE user_accounts
    SET amount = amount - p_amount
    WHERE user_id = v_user_id;
  ELSE
    UPDATE user_accounts
    SET amount = amount + p_amount
    WHERE user_id = v_user_id;
  END IF;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Failed to update user account';
  END IF;
END;
$$;

GRANT EXECUTE ON FUNCTION public.execute_user_investment(text, text, numeric) TO authenticated;
