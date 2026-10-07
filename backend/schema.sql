-- Run this once in the Neon SQL Editor.

create table if not exists faculty (
  id            serial primary key,
  username      text not null unique,
  full_name     text not null,
  role          text not null default 'faculty' check (role in ('admin', 'faculty')),
  password_hash text not null
);

create table if not exists schedules (
  id         serial primary key,
  faculty_id int references faculty(id) on delete cascade,  -- NULL = "All Faculty"
  title      text not null,
  type       text not null check (type in ('classSession','meeting','leave','seminar','activity')),
  start_at   timestamptz not null,
  end_at     timestamptz not null,
  all_day    boolean not null default false,
  status     text not null default 'Active',
  check (end_at > start_at)
);
create index if not exists schedules_start_idx on schedules (start_at);

create table if not exists leave_requests (
  id            serial primary key,
  faculty_id    int not null references faculty(id) on delete cascade,
  title         text not null,
  start_date    date not null,
  end_date      date not null,
  substitute_id int references faculty(id) on delete set null,
  check (end_date >= start_date)
);
