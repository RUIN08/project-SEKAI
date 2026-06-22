-- ============================================================
-- SEKAI 초기 스키마 (0001_init)
-- 우리 반 커뮤니티: 프로필/역할, 채팅, 게시판, 시간표, 일정
-- ============================================================

-- ---------- 열거형(enum) ----------
create type public.user_role   as enum ('admin', 'student', 'mentor', 'mentee');
create type public.user_status as enum ('pending', 'approved', 'rejected', 'suspended');
create type public.post_type   as enum ('discussion', 'question');
create type public.event_type  as enum ('exam', 'assignment', 'event', 'etc');

-- ---------- 공통: updated_at 자동 갱신 ----------
create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

-- ---------- profiles (사용자) ----------
create table public.profiles (
  id           uuid primary key references auth.users (id) on delete cascade,
  email        text not null,
  display_name text not null,
  role         public.user_role   not null default 'student',
  status       public.user_status not null default 'pending',
  avatar_url   text,
  bio          text,
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now()
);
comment on table public.profiles is '사용자 프로필 · 역할 · 승인 상태';

-- ---------- mentorships (멘토-멘티 매칭) ----------
create table public.mentorships (
  id         uuid primary key default gen_random_uuid(),
  mentor_id  uuid not null references public.profiles (id) on delete cascade,
  mentee_id  uuid not null references public.profiles (id) on delete cascade,
  subject    text,
  created_at timestamptz not null default now(),
  unique (mentor_id, mentee_id, subject),
  check (mentor_id <> mentee_id)
);

-- ---------- channels (채팅 채널) ----------
create table public.channels (
  id          uuid primary key default gen_random_uuid(),
  name        text not null unique,
  description text,
  position    int  not null default 0,
  created_by  uuid references public.profiles (id) on delete set null,
  created_at  timestamptz not null default now()
);

-- ---------- messages (채팅 메시지) ----------
create table public.messages (
  id         uuid primary key default gen_random_uuid(),
  channel_id uuid not null references public.channels (id) on delete cascade,
  user_id    uuid not null references public.profiles (id) on delete cascade,
  content    text not null check (char_length(content) between 1 and 4000),
  created_at timestamptz not null default now(),
  edited_at  timestamptz
);
create index messages_channel_created_idx on public.messages (channel_id, created_at);

-- ---------- board_categories (게시판 카테고리) ----------
create table public.board_categories (
  id          uuid primary key default gen_random_uuid(),
  name        text not null unique,
  description text,
  position    int  not null default 0,
  created_at  timestamptz not null default now()
);

-- ---------- posts (게시글) ----------
create table public.posts (
  id          uuid primary key default gen_random_uuid(),
  category_id uuid not null references public.board_categories (id) on delete cascade,
  author_id   uuid not null references public.profiles (id) on delete cascade,
  title       text not null check (char_length(title) between 1 and 200),
  content     text not null,
  type        public.post_type not null default 'discussion',
  is_resolved boolean not null default false,
  view_count  int not null default 0,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);
create index posts_category_created_idx on public.posts (category_id, created_at desc);

-- ---------- comments (댓글/답변) ----------
create table public.comments (
  id          uuid primary key default gen_random_uuid(),
  post_id     uuid not null references public.posts (id) on delete cascade,
  author_id   uuid not null references public.profiles (id) on delete cascade,
  content     text not null,
  is_accepted boolean not null default false,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);
create index comments_post_created_idx on public.comments (post_id, created_at);

-- ---------- timetable (주간 시간표: 월~금 × 1~8교시) ----------
create table public.timetable (
  id          uuid primary key default gen_random_uuid(),
  day_of_week int  not null check (day_of_week between 1 and 5),
  period      int  not null check (period between 1 and 8),
  subject     text not null,
  teacher     text,
  location    text,
  color       text,
  updated_at  timestamptz not null default now(),
  unique (day_of_week, period)
);

-- ---------- events (일정) ----------
create table public.events (
  id          uuid primary key default gen_random_uuid(),
  title       text not null,
  description text,
  event_date  date not null,
  type        public.event_type not null default 'etc',
  created_by  uuid references public.profiles (id) on delete set null,
  created_at  timestamptz not null default now()
);
create index events_date_idx on public.events (event_date);

-- ---------- updated_at 트리거 ----------
create trigger trg_posts_updated     before update on public.posts     for each row execute function public.set_updated_at();
create trigger trg_comments_updated  before update on public.comments  for each row execute function public.set_updated_at();
create trigger trg_timetable_updated before update on public.timetable for each row execute function public.set_updated_at();

-- ============================================================
-- 권한 헬퍼 (security definer 로 RLS 재귀 방지)
-- ============================================================
create or replace function public.is_approved()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.profiles
    where id = auth.uid() and status = 'approved'
  );
$$;

create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.profiles
    where id = auth.uid() and role = 'admin' and status = 'approved'
  );
$$;

-- ============================================================
-- 신규 가입 시 프로필 자동 생성 (상태=pending)
-- ============================================================
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, email, display_name)
  values (
    new.id,
    new.email,
    coalesce(
      nullif(new.raw_user_meta_data ->> 'display_name', ''),
      split_part(new.email, '@', 1)
    )
  );
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- ============================================================
-- 일반 사용자는 자신의 role/status 를 바꿀 수 없도록 보호
-- ============================================================
create or replace function public.guard_profile_update()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if not public.is_admin() then
    new.role   := old.role;
    new.status := old.status;
  end if;
  new.updated_at := now();
  return new;
end;
$$;

create trigger trg_guard_profile_update
  before update on public.profiles
  for each row execute function public.guard_profile_update();

-- ============================================================
-- Row Level Security
-- ============================================================
alter table public.profiles         enable row level security;
alter table public.mentorships      enable row level security;
alter table public.channels         enable row level security;
alter table public.messages         enable row level security;
alter table public.board_categories enable row level security;
alter table public.posts            enable row level security;
alter table public.comments         enable row level security;
alter table public.timetable        enable row level security;
alter table public.events           enable row level security;

-- ----- profiles -----
create policy "프로필 조회: 본인/승인회원/관리자"
  on public.profiles for select
  using ( id = auth.uid() or public.is_admin() or public.is_approved() );
create policy "프로필 생성: 본인"
  on public.profiles for insert
  with check ( id = auth.uid() );
create policy "프로필 수정: 본인/관리자"
  on public.profiles for update
  using ( id = auth.uid() or public.is_admin() )
  with check ( id = auth.uid() or public.is_admin() );
create policy "프로필 삭제: 관리자"
  on public.profiles for delete
  using ( public.is_admin() );

-- ----- mentorships -----
create policy "멘토십 조회: 승인회원"
  on public.mentorships for select using ( public.is_approved() );
create policy "멘토십 관리: 관리자"
  on public.mentorships for all using ( public.is_admin() ) with check ( public.is_admin() );

-- ----- channels -----
create policy "채널 조회: 승인회원"
  on public.channels for select using ( public.is_approved() );
create policy "채널 관리: 관리자"
  on public.channels for all using ( public.is_admin() ) with check ( public.is_admin() );

-- ----- messages -----
create policy "메시지 조회: 승인회원"
  on public.messages for select using ( public.is_approved() );
create policy "메시지 작성: 승인회원 본인"
  on public.messages for insert
  with check ( public.is_approved() and user_id = auth.uid() );
create policy "메시지 수정: 작성자"
  on public.messages for update
  using ( user_id = auth.uid() ) with check ( user_id = auth.uid() );
create policy "메시지 삭제: 작성자/관리자"
  on public.messages for delete
  using ( user_id = auth.uid() or public.is_admin() );

-- ----- board_categories -----
create policy "카테고리 조회: 승인회원"
  on public.board_categories for select using ( public.is_approved() );
create policy "카테고리 관리: 관리자"
  on public.board_categories for all using ( public.is_admin() ) with check ( public.is_admin() );

-- ----- posts -----
create policy "게시글 조회: 승인회원"
  on public.posts for select using ( public.is_approved() );
create policy "게시글 작성: 승인회원 본인"
  on public.posts for insert with check ( public.is_approved() and author_id = auth.uid() );
create policy "게시글 수정: 작성자/관리자"
  on public.posts for update
  using ( author_id = auth.uid() or public.is_admin() )
  with check ( author_id = auth.uid() or public.is_admin() );
create policy "게시글 삭제: 작성자/관리자"
  on public.posts for delete using ( author_id = auth.uid() or public.is_admin() );

-- ----- comments -----
create policy "댓글 조회: 승인회원"
  on public.comments for select using ( public.is_approved() );
create policy "댓글 작성: 승인회원 본인"
  on public.comments for insert with check ( public.is_approved() and author_id = auth.uid() );
create policy "댓글 수정: 작성자/관리자"
  on public.comments for update
  using ( author_id = auth.uid() or public.is_admin() )
  with check ( author_id = auth.uid() or public.is_admin() );
create policy "댓글 삭제: 작성자/관리자"
  on public.comments for delete using ( author_id = auth.uid() or public.is_admin() );

-- ----- timetable -----
create policy "시간표 조회: 승인회원"
  on public.timetable for select using ( public.is_approved() );
create policy "시간표 관리: 관리자"
  on public.timetable for all using ( public.is_admin() ) with check ( public.is_admin() );

-- ----- events -----
create policy "일정 조회: 승인회원"
  on public.events for select using ( public.is_approved() );
create policy "일정 관리: 관리자"
  on public.events for all using ( public.is_admin() ) with check ( public.is_admin() );

-- ============================================================
-- Realtime: 메시지 실시간 구독 활성화
-- ============================================================
do $$
begin
  if exists (select 1 from pg_publication where pubname = 'supabase_realtime') then
    alter publication supabase_realtime add table public.messages;
  end if;
end $$;
