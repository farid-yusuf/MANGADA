-- MANGADA UM BUTON: schema awal
create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null,
  role text not null check (role in ('admin','lecturer')),
  created_at timestamptz not null default now()
);
create table if not exists public.courses (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  program_study text not null,
  semester text,
  academic_year text default '2026/2027',
  created_at timestamptz not null default now()
);
create table if not exists public.classes (
  id uuid primary key default gen_random_uuid(),
  course_id uuid not null references public.courses(id) on delete cascade,
  class_name text not null,
  unique(course_id,class_name)
);
create table if not exists public.students (
  id uuid primary key default gen_random_uuid(),
  npm text not null unique,
  full_name text not null,
  program_study text,
  created_at timestamptz not null default now()
);
create table if not exists public.enrollments (
  id uuid primary key default gen_random_uuid(),
  student_id uuid not null references public.students(id) on delete cascade,
  class_id uuid not null references public.classes(id) on delete cascade,
  unique(student_id,class_id)
);
create table if not exists public.activities (
  id uuid primary key default gen_random_uuid(),
  class_id uuid not null references public.classes(id) on delete cascade,
  kind text not null check (kind in ('Materi','Absensi','Tugas','UTS','UAS')),
  title text not null,
  description text,
  file_path text,
  opens_at timestamptz,
  closes_at timestamptz,
  is_published boolean not null default false,
  created_at timestamptz not null default now()
);
create table if not exists public.attendance (
  id uuid primary key default gen_random_uuid(),
  activity_id uuid not null references public.activities(id) on delete cascade,
  student_id uuid not null references public.students(id) on delete cascade,
  attendance_status text not null check (attendance_status in ('Hadir','Izin','Sakit','Alpa')),
  submitted_at timestamptz not null default now(),
  unique(activity_id,student_id)
);
create table if not exists public.submissions (
  id uuid primary key default gen_random_uuid(),
  activity_id uuid not null references public.activities(id) on delete cascade,
  student_id uuid not null references public.students(id) on delete cascade,
  file_path text,
  answer_text text,
  score numeric(5,2) check (score between 0 and 100),
  feedback text,
  submitted_at timestamptz not null default now(),
  unique(activity_id,student_id)
);
create table if not exists public.announcements (
  id uuid primary key default gen_random_uuid(),
  message text not null,
  is_active boolean not null default true,
  starts_at timestamptz,
  ends_at timestamptz,
  created_at timestamptz not null default now()
);

create or replace function public.is_staff()
returns boolean language sql stable security definer set search_path=public
as $$ select exists(select 1 from public.profiles p where p.id=auth.uid() and p.role in ('admin','lecturer')); $$;

alter table public.profiles enable row level security;
alter table public.courses enable row level security;
alter table public.classes enable row level security;
alter table public.students enable row level security;
alter table public.enrollments enable row level security;
alter table public.activities enable row level security;
alter table public.attendance enable row level security;
alter table public.submissions enable row level security;
alter table public.announcements enable row level security;

create policy "staff manage profiles" on public.profiles for all to authenticated using (public.is_staff()) with check (public.is_staff());
create policy "staff manage courses" on public.courses for all to authenticated using (public.is_staff()) with check (public.is_staff());
create policy "staff manage classes" on public.classes for all to authenticated using (public.is_staff()) with check (public.is_staff());
create policy "staff manage students" on public.students for all to authenticated using (public.is_staff()) with check (public.is_staff());
create policy "staff manage enrollments" on public.enrollments for all to authenticated using (public.is_staff()) with check (public.is_staff());
create policy "staff manage activities" on public.activities for all to authenticated using (public.is_staff()) with check (public.is_staff());
create policy "staff manage attendance" on public.attendance for all to authenticated using (public.is_staff()) with check (public.is_staff());
create policy "staff manage submissions" on public.submissions for all to authenticated using (public.is_staff()) with check (public.is_staff());
create policy "public read active announcements" on public.announcements for select to anon, authenticated using (is_active=true and (starts_at is null or starts_at<=now()) and (ends_at is null or ends_at>=now()));
create policy "staff manage announcements" on public.announcements for all to authenticated using (public.is_staff()) with check (public.is_staff());

-- RPC gerbang mahasiswa: hanya mengembalikan hasil cocok/tidak cocok, tidak membocorkan daftar mahasiswa.
create or replace function public.student_gate(p_npm text,p_full_name text,p_course_name text,p_class_name text)
returns jsonb language plpgsql security definer set search_path=public
as $$
declare v_ok boolean;
begin
  select exists(
    select 1 from public.students s
    join public.enrollments e on e.student_id=s.id
    join public.classes cl on cl.id=e.class_id
    join public.courses co on co.id=cl.course_id
    where s.npm=trim(p_npm)
      and upper(trim(s.full_name))=upper(trim(p_full_name))
      and co.name=trim(p_course_name)
      and cl.class_name=trim(p_class_name)
  ) into v_ok;
  return jsonb_build_object('allowed',v_ok);
end; $$;
revoke all on function public.student_gate(text,text,text,text) from public;
grant execute on function public.student_gate(text,text,text,text) to anon, authenticated;

-- Tambahkan admin setelah membuat user melalui Authentication:
-- insert into public.profiles(id,full_name,role)
-- values ('UUID_AUTH_USER','Nama Admin','admin');
