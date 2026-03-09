-- RPC: Get mutual connections (users who follow each other) in a single query.
-- Call via: supabase.rpc('get_mutual_connections', params: {'p_user_id': userId, 'p_limit': 10, 'p_offset': 0})
CREATE OR REPLACE FUNCTION public.get_mutual_connections(
  p_user_id uuid,
  p_limit int DEFAULT 10,
  p_offset int DEFAULT 0
)
RETURNS SETOF public.users
LANGUAGE sql
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT u.*
  FROM user_follows f1
  JOIN user_follows f2
    ON f1.following_id = f2.follower_id
    AND f1.follower_id = f2.following_id
  JOIN users u ON u.id = f1.following_id
  WHERE f1.follower_id = p_user_id
  ORDER BY f2.created_at DESC
  LIMIT p_limit
  OFFSET p_offset;
$$;

GRANT EXECUTE ON FUNCTION public.get_mutual_connections(uuid, int, int) TO anon;
GRANT EXECUTE ON FUNCTION public.get_mutual_connections(uuid, int, int) TO authenticated;
