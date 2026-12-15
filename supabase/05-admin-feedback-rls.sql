-- WHAT WE HAVE — Giai đoạn 1 (15/12/2026): quản trị phê duyệt + phản hồi từ người đọc
-- Quyết định của Bảo:
--   * Thông tin mới chỉ do AI tự động thu thập, ở trạng thái chờ duyệt; quản trị duyệt mới công khai.
--   * Người xem không đề xuất/sửa thông tin.
--   * Phản hồi từ người đọc hiện ngay, thu gọn mặc định trên web; quản trị sửa trạng thái/xóa được.
--   * Không sửa/xóa/ghi đè fact P1 đã khóa (trigger protect_p1 hiện hữu vẫn giữ nguyên).
-- Chạy lại được nhiều lần, không tạo trùng dữ liệu quản trị.

create extension if not exists pgcrypto;

-- 1) Danh sách quản trị. Nhận diện bằng email trong JWT hoặc GitHub username
--    (user_metadata.user_name) để tránh phụ thuộc việc GitHub có công khai email hay không.
create table if not exists public.admins (
  email text primary key,
  github_username text unique,
  note text,
  created_at timestamptz not null default now()
);

insert into public.admins (email, github_username, note)
values ('baoceoai@gmail.com', 'baoceoai-lgtm', 'Chủ sở hữu WHAT WE HAVE (Bảo)')
on conflict (email) do update
set github_username = excluded.github_username,
    note = excluded.note;

alter table public.admins enable row level security;
revoke all on table public.admins from anon, authenticated;

create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.admins a
    where lower(a.email) = lower(coalesce(auth.jwt() ->> 'email', ''))
       or lower(coalesce(a.github_username, '')) =
          lower(coalesce(auth.jwt() -> 'user_metadata' ->> 'user_name', ''))
  );
$$;

revoke all on function public.is_admin() from public;
grant execute on function public.is_admin() to anon, authenticated;

-- 2) Phản hồi từ người đọc, gắn với từng thông tin.
create table if not exists public.feedback (
  id uuid primary key default gen_random_uuid(),
  fact_id uuid not null references public.facts(id) on delete cascade,
  reader_name text not null check (char_length(btrim(reader_name)) between 1 and 80),
  category text not null check (category in ('bao_sai','bo_sung_nguon','de_nghi_cap_nhat','khac')),
  content text not null check (char_length(btrim(content)) between 1 and 2000),
  status text not null default 'moi' check (status in ('moi','da_tiep_nhan','da_xu_ly')),
  created_at timestamptz not null default now()
);

create index if not exists feedback_fact_created_idx
  on public.feedback (fact_id, created_at desc);
create index if not exists feedback_status_created_idx
  on public.feedback (status, created_at desc);

alter table public.feedback enable row level security;

-- 3) Quyền ở tầng bảng; RLS bên dưới mới là hàng rào quyết định.
grant usage on schema public to anon, authenticated;

revoke insert, update, delete on public.facts from anon;
revoke insert, update, delete on public.sources from anon;
revoke insert, update, delete on public.verifications from anon;
revoke insert, update, delete on public.update_history from anon;
revoke insert, update, delete on public.locations, public.profiles, public.media_assets from anon, authenticated;

grant select on public.locations, public.facts, public.sources, public.verifications,
  public.profiles, public.media_assets, public.update_history to anon, authenticated;
grant insert, update on public.facts to authenticated;
grant insert on public.sources, public.verifications, public.update_history to authenticated;
grant select, insert, update, delete on public.feedback to anon, authenticated;

-- 4) Facts: công khai chỉ thấy approved; quản trị thấy mọi trạng thái và duyệt/sửa fact không khóa.
drop policy if exists "web doc" on public.facts;
drop policy if exists "web them fact khong phai p1" on public.facts;
drop policy if exists "web sua fact khong khoa" on public.facts;
drop policy if exists "facts public read approved" on public.facts;
drop policy if exists "facts admin read all" on public.facts;
drop policy if exists "facts admin insert draft" on public.facts;
drop policy if exists "facts admin update unlocked" on public.facts;

create policy "facts public read approved"
on public.facts for select to anon, authenticated
using (status = 'approved');

create policy "facts admin read all"
on public.facts for select to authenticated
using (public.is_admin());

create policy "facts admin insert draft"
on public.facts for insert to authenticated
with check (
  public.is_admin()
  and is_p1_locked = false
  and level <> 'P1'
  and status in ('draft','pending_review')
);

create policy "facts admin update unlocked"
on public.facts for update to authenticated
using (public.is_admin() and is_p1_locked = false)
with check (
  public.is_admin()
  and is_p1_locked = false
  and level <> 'P1'
);

-- 5) Bảng phụ trợ: công khai đọc; chỉ quản trị thêm nguồn/xác minh/lịch sử qua web.
drop policy if exists "web them source" on public.sources;
drop policy if exists "web them verification" on public.verifications;
drop policy if exists "web them history" on public.update_history;
drop policy if exists "sources admin insert" on public.sources;
drop policy if exists "verifications admin insert" on public.verifications;
drop policy if exists "update history admin insert" on public.update_history;

create policy "sources admin insert"
on public.sources for insert to authenticated
with check (public.is_admin());

create policy "verifications admin insert"
on public.verifications for insert to authenticated
with check (public.is_admin());

create policy "update history admin insert"
on public.update_history for insert to authenticated
with check (public.is_admin());

-- Các policy "web doc" của locations/sources/verifications/profiles/media_assets/update_history
-- được giữ nguyên (chỉ SELECT). Tạo lại để file này tự chứa và chạy lại an toàn.
drop policy if exists "web doc" on public.locations;
drop policy if exists "web doc" on public.sources;
drop policy if exists "web doc" on public.verifications;
drop policy if exists "web doc" on public.profiles;
drop policy if exists "web doc" on public.media_assets;
drop policy if exists "web doc" on public.update_history;
create policy "web doc" on public.locations for select to anon, authenticated using (true);
create policy "web doc" on public.sources for select to anon, authenticated using (true);
create policy "web doc" on public.verifications for select to anon, authenticated using (true);
create policy "web doc" on public.profiles for select to anon, authenticated using (true);
create policy "web doc" on public.media_assets for select to anon, authenticated using (true);
create policy "web doc" on public.update_history for select to anon, authenticated using (true);

-- 6) Feedback: đọc + gửi hiện ngay cho thông tin đã công khai;
--    chỉ quản trị đổi trạng thái hoặc xóa.
drop policy if exists "feedback public read" on public.feedback;
drop policy if exists "feedback public insert" on public.feedback;
drop policy if exists "feedback admin update" on public.feedback;
drop policy if exists "feedback admin delete" on public.feedback;

create policy "feedback public read"
on public.feedback for select to anon, authenticated
using (true);

create policy "feedback public insert"
on public.feedback for insert to anon, authenticated
with check (
  status = 'moi'
  and exists (
    select 1 from public.facts f
    where f.id = fact_id and f.status = 'approved'
  )
);

create policy "feedback admin update"
on public.feedback for update to authenticated
using (public.is_admin())
with check (public.is_admin());

create policy "feedback admin delete"
on public.feedback for delete to authenticated
using (public.is_admin());

-- 7) Kiểm chứng sau khi chạy (chỉ đọc).
select count(*) as total_facts,
       count(*) filter (where status = 'approved') as approved_facts,
       count(*) filter (where level = 'P1' and is_p1_locked) as locked_p1_facts
from public.facts;

select indicator, level, status, is_p1_locked
from public.facts
where indicator = 'population_p1_owner';

select to_regclass('public.feedback') as feedback_table,
       to_regclass('public.admins') as admins_table;

select tablename, policyname, cmd, roles
from pg_policies
where schemaname = 'public'
  and tablename in ('facts','feedback','sources','verifications','update_history')
order by tablename, cmd, policyname;
