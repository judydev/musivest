ALTER TABLE public.users
ADD COLUMN IF NOT EXISTS tastemaker_score integer NOT NULL DEFAULT 0
  CHECK (tastemaker_score BETWEEN 0 AND 99);
