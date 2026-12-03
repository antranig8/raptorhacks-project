create table public.skill_trees (
    id uuid primary key default gen_random_uuid(),
    user_id uuid not null references auth.users (id) on delete cascade,
    goal text not null,
    title text not null,
    tree_json jsonb not null,
    completed_node_ids text[] not null default '{}',
    is_active boolean not null default false,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now()
);

create index skill_trees_user_created_idx on public.skill_trees (user_id, created_at desc);

create table public.learn_lessons (
    id uuid primary key default gen_random_uuid(),
    user_id uuid not null references auth.users (id) on delete cascade,
    skill_tree_id uuid not null references public.skill_trees (id) on delete cascade,
    node_id text not null,
    tree_title text not null,
    node_title text not null,
    difficulty text not null,
    lesson jsonb not null,
    version integer not null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    unique (user_id, skill_tree_id, node_id, version)
);

create table public.quizzes (
    id uuid primary key default gen_random_uuid(),
    user_id uuid not null references auth.users (id) on delete cascade,
    -- Standalone quizzes use the backend's mock-skill-tree marker.
    skill_tree_id text not null,
    node_id text not null,
    title text not null,
    data jsonb not null,
    created_at timestamptz not null default now()
);

create unique index quizzes_user_node_unique_idx on public.quizzes (user_id, skill_tree_id, node_id);

create table public.quiz_done (
    id uuid primary key default gen_random_uuid(),
    "user" uuid not null references auth.users (id) on delete cascade,
    quiz_id uuid not null references public.quizzes (id) on delete cascade,
    exp_gained integer not null,
    created_at timestamptz not null default now()
);

create table public.events (
    id uuid primary key default gen_random_uuid(),
    user_id uuid not null references auth.users (id) on delete cascade,
    scope text not null,
    data jsonb not null,
    created_at timestamptz not null default now()
);

create index events_user_scope_created_idx on public.events (user_id, scope, created_at);

create function public.set_skill_tree_updated_at() returns trigger
language plpgsql set search_path = '' as $$
begin
    new.updated_at = now();
    return new;
end;
$$;

create trigger skill_trees_set_updated_at before update on public.skill_trees
for each row execute function public.set_skill_tree_updated_at();

-- The browser uses Supabase Auth. FastAPI authorizes all table access.
alter table public.skill_trees enable row level security;
alter table public.learn_lessons enable row level security;
alter table public.quizzes enable row level security;
alter table public.quiz_done enable row level security;
alter table public.events enable row level security;

revoke all on public.skill_trees, public.learn_lessons, public.quizzes, public.quiz_done, public.events
    from public, anon, authenticated;
grant select, insert, update, delete on public.skill_trees, public.learn_lessons, public.quizzes, public.quiz_done, public.events
    to service_role;
