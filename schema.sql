-- Table: users (Handled by Supabase Auth, but we can access it via auth.users)
-- We don't typically recreate auth.users, but we can add triggers if we want a public.users clone.
-- For this app, simply using auth.uid() in RLS is enough.

-- Extend default JWT for better RLS if necessary, but default auth.uid() is fine.

-- Table: memories
CREATE TABLE IF NOT EXISTS public.memories (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES auth.users(id) NOT NULL DEFAULT auth.uid(),
  content TEXT NOT NULL,
  tags TEXT[] DEFAULT '{}',
  is_pinned BOOLEAN DEFAULT false,
  is_deleted BOOLEAN DEFAULT false,
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now()
);

-- Table: events
CREATE TABLE IF NOT EXISTS public.events (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES auth.users(id) NOT NULL DEFAULT auth.uid(),
  title TEXT NOT NULL,
  description TEXT,
  event_date TIMESTAMPTZ NOT NULL,
  notify_before_min INT DEFAULT 30,
  is_completed BOOLEAN DEFAULT false,
  is_deleted BOOLEAN DEFAULT false,
  created_at TIMESTAMPTZ DEFAULT now()
);

-- Table: tasks
CREATE TYPE recurrence_type AS ENUM ('daily', 'weekly', 'monthly', 'custom');

CREATE TABLE IF NOT EXISTS public.tasks (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES auth.users(id) NOT NULL DEFAULT auth.uid(),
  title TEXT NOT NULL,
  description TEXT,
  recurrence_type recurrence_type NOT NULL,
  recurrence_interval INT DEFAULT 1,
  recurrence_days INT[], -- Days of week (0=Sun...6=Sat)
  start_date DATE NOT NULL DEFAULT CURRENT_DATE,
  time_of_day TIME,
  notify_before_min INT DEFAULT 0,
  is_active BOOLEAN DEFAULT true,
  is_deleted BOOLEAN DEFAULT false,
  created_at TIMESTAMPTZ DEFAULT now()
);

-- Table: task_completions
CREATE TABLE IF NOT EXISTS public.task_completions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  task_id UUID REFERENCES public.tasks(id) ON DELETE CASCADE,
  user_id UUID REFERENCES auth.users(id) NOT NULL DEFAULT auth.uid(),
  completed_date DATE NOT NULL,
  completed_at TIMESTAMPTZ DEFAULT now(),
  notes TEXT
);

-- Enable RLS and create Policies
ALTER TABLE public.memories ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.events ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.tasks ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.task_completions ENABLE ROW LEVEL SECURITY;

-- Policies for memories
CREATE POLICY "Users can manage their own memories" ON public.memories
  FOR ALL USING (auth.uid() = user_id);

-- Policies for events
CREATE POLICY "Users can manage their own events" ON public.events
  FOR ALL USING (auth.uid() = user_id);

-- Policies for tasks
CREATE POLICY "Users can manage their own tasks" ON public.tasks
  FOR ALL USING (auth.uid() = user_id);

-- Policies for task_completions
CREATE POLICY "Users can manage their own task completions" ON public.task_completions
  FOR ALL USING (auth.uid() = user_id);

-- Create a sync mechanism for Full Text Search on Memories
-- This is optional but explicitly requested in PRD
-- We can add a gin index on content:
CREATE INDEX memories_content_idx ON public.memories USING GIN (to_tsvector('english', content));
