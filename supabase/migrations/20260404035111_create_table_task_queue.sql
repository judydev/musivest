-- Queue for background/async tasks triggered by clients.
-- Initial use case: anonymous auth cleanup.
CREATE TABLE IF NOT EXISTS public.task_queue (
  task_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  task_type text NOT NULL CHECK (task_type IN ('anonymous_cleanup')),
  user_id uuid REFERENCES auth.users (id) ON DELETE CASCADE,
  status text NOT NULL DEFAULT 'pending'
    CHECK (status IN ('pending', 'in_progress', 'completed', 'failed', 'cancelled')),
  payload jsonb NOT NULL DEFAULT '{}'::jsonb,
  result jsonb,
  attempts integer NOT NULL DEFAULT 0 CHECK (attempts >= 0),
  max_attempts integer NOT NULL DEFAULT 5 CHECK (max_attempts > 0),
  last_error text,
  scheduled_at timestamptz NOT NULL DEFAULT now(),
  started_at timestamptz,
  completed_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS task_queue_status_scheduled_idx
  ON public.task_queue (status, scheduled_at);

CREATE INDEX IF NOT EXISTS task_queue_type_status_created_idx
  ON public.task_queue (task_type, status, created_at DESC);

CREATE INDEX IF NOT EXISTS task_queue_user_idx
  ON public.task_queue (user_id);

-- Prevent duplicate active anonymous cleanup tasks for the same user.
CREATE UNIQUE INDEX IF NOT EXISTS task_queue_anon_active_unique
  ON public.task_queue (task_type, user_id)
  WHERE task_type = 'anonymous_cleanup'
    AND status IN ('pending', 'in_progress');

-- Auto-maintain updated_at.
CREATE OR REPLACE FUNCTION public.set_task_queue_updated_at()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
  NEW.updated_at := now();
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS task_queue_set_updated_at ON public.task_queue;
CREATE TRIGGER task_queue_set_updated_at
BEFORE UPDATE ON public.task_queue
FOR EACH ROW
EXECUTE FUNCTION public.set_task_queue_updated_at();

ALTER TABLE public.task_queue ENABLE ROW LEVEL SECURITY;

-- Clients can insert only their own tasks.
CREATE POLICY "Users can enqueue own tasks"
  ON public.task_queue
  FOR INSERT
  TO authenticated
  WITH CHECK (auth.uid() = user_id);

-- Clients can read only their own tasks.
CREATE POLICY "Users can read own tasks"
  ON public.task_queue
  FOR SELECT
  TO authenticated
  USING (auth.uid() = user_id);

-- Cleanup function for completed/cancelled tasks older than retention window.
CREATE OR REPLACE FUNCTION public.cleanup_completed_tasks(
  p_retention interval DEFAULT interval '30 days'
)
RETURNS integer
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_deleted integer;
BEGIN
  DELETE FROM public.task_queue
  WHERE status IN ('completed', 'cancelled')
    AND coalesce(completed_at, updated_at, created_at) < (now() - p_retention);

  GET DIAGNOSTICS v_deleted = ROW_COUNT;
  RETURN v_deleted;
END;
$$;

REVOKE ALL ON FUNCTION public.cleanup_completed_tasks(interval) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.cleanup_completed_tasks(interval) TO service_role;

-- Worker: process queued anonymous cleanup tasks by deleting from auth.users.
CREATE OR REPLACE FUNCTION public.process_anonymous_cleanup_tasks(
  p_batch_size integer DEFAULT 500
)
RETURNS integer
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, auth
AS $$
DECLARE
  v_task record;
  v_processed integer := 0;
  v_attempts integer;
  v_max_attempts integer;
BEGIN
  FOR v_task IN
    SELECT task_id, user_id
    FROM public.task_queue
    WHERE task_type = 'anonymous_cleanup'
      AND status = 'pending'
      AND scheduled_at <= now()
    ORDER BY created_at
    LIMIT p_batch_size
    FOR UPDATE SKIP LOCKED
  LOOP
    UPDATE public.task_queue
    SET status = 'in_progress',
        started_at = now(),
        attempts = attempts + 1
    WHERE task_id = v_task.task_id
    RETURNING attempts, max_attempts INTO v_attempts, v_max_attempts;

    BEGIN
      DELETE FROM auth.users
      WHERE id = v_task.user_id
        AND is_anonymous = true;

      UPDATE public.task_queue
      SET status = 'completed',
          completed_at = now(),
          result = jsonb_build_object('deleted', true, 'processed_at', now())
      WHERE task_id = v_task.task_id;
    EXCEPTION WHEN OTHERS THEN
      UPDATE public.task_queue
      SET status = CASE
            WHEN v_attempts >= v_max_attempts THEN 'failed'
            ELSE 'pending'
          END,
          last_error = SQLERRM,
          scheduled_at = CASE
            WHEN v_attempts >= v_max_attempts THEN scheduled_at
            ELSE now() + interval '1 day'
          END
      WHERE task_id = v_task.task_id;
    END;

    v_processed := v_processed + 1;
  END LOOP;

  RETURN v_processed;
END;
$$;

REVOKE ALL ON FUNCTION public.process_anonymous_cleanup_tasks(integer) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.process_anonymous_cleanup_tasks(integer) TO service_role;

-- Weekly cron (Sun 02:30 UTC): process queued anonymous cleanup tasks.
DO $$
DECLARE
  v_existing_job_id bigint;
BEGIN
  IF to_regnamespace('cron') IS NOT NULL
     AND to_regprocedure('cron.schedule(text,text,text)') IS NOT NULL THEN
    SELECT jobid
      INTO v_existing_job_id
      FROM cron.job
     WHERE jobname = 'task-queue-anonymous-cleanup-weekly'
     LIMIT 1;

    IF v_existing_job_id IS NOT NULL THEN
      PERFORM cron.unschedule(v_existing_job_id);
    END IF;

    PERFORM cron.schedule(
      'task-queue-anonymous-cleanup-weekly',
      '30 2 * * 0',
      $cron$SELECT public.process_anonymous_cleanup_tasks(1000);$cron$
    );
  END IF;
END;
$$;

-- Weekly cron (Sun 03:00 UTC): cleanup old completed/cancelled tasks.
DO $$
DECLARE
  v_existing_job_id bigint;
BEGIN
  IF to_regnamespace('cron') IS NOT NULL
     AND to_regprocedure('cron.schedule(text,text,text)') IS NOT NULL THEN
    SELECT jobid
      INTO v_existing_job_id
      FROM cron.job
     WHERE jobname = 'task-queue-weekly-cleanup'
     LIMIT 1;

    IF v_existing_job_id IS NOT NULL THEN
      PERFORM cron.unschedule(v_existing_job_id);
    END IF;

    PERFORM cron.schedule(
      'task-queue-weekly-cleanup',
      '0 3 * * 0',
      $cron$SELECT public.cleanup_completed_tasks(interval '30 days');$cron$
    );
  END IF;
END;
$$;


