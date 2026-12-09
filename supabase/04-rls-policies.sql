-- WHAT WE HAVE — Bật RLS + phân quyền cho web (chạy ngày 10/12/2026 theo yêu cầu của Bảo:
-- web có chức năng bấm vào từng thông tin để sửa, ghi thẳng vào Supabase)
-- Nguyên tắc:
--  - Vai "anon" (khóa công khai của web): ĐỌC được mọi bảng; GHI chỉ giới hạn:
--      + facts: thêm/sửa được thông tin KHÔNG PHẢI P1 và KHÔNG bị khóa (is_p1_locked = false);
--        không tạo/sửa được P1, không mở khóa được, không xóa được gì.
--      + sources, verifications, update_history: chỉ thêm dòng mới (để web ghi nguồn + lịch sử khi sửa).
--      + locations, profiles, media_assets: chỉ đọc.
--  - P1 đã khóa chỉ thay đổi qua Dashboard của chủ sở hữu (như lần duyệt P1 dân số).

grant usage on schema public to anon, authenticated;
grant select on all tables in schema public to anon, authenticated;
grant insert, update on facts to anon, authenticated;
grant insert on sources, verifications, update_history to anon, authenticated;
grant usage, select on all sequences in schema public to anon, authenticated;

alter table locations enable row level security;
alter table facts enable row level security;
alter table sources enable row level security;
alter table verifications enable row level security;
alter table profiles enable row level security;
alter table media_assets enable row level security;
alter table update_history enable row level security;

drop policy if exists "web doc" on locations;
drop policy if exists "web doc" on facts;
drop policy if exists "web doc" on sources;
drop policy if exists "web doc" on verifications;
drop policy if exists "web doc" on profiles;
drop policy if exists "web doc" on media_assets;
drop policy if exists "web doc" on update_history;
create policy "web doc" on locations for select to anon, authenticated using (true);
create policy "web doc" on facts for select to anon, authenticated using (true);
create policy "web doc" on sources for select to anon, authenticated using (true);
create policy "web doc" on verifications for select to anon, authenticated using (true);
create policy "web doc" on profiles for select to anon, authenticated using (true);
create policy "web doc" on media_assets for select to anon, authenticated using (true);
create policy "web doc" on update_history for select to anon, authenticated using (true);

drop policy if exists "web them fact khong phai p1" on facts;
create policy "web them fact khong phai p1" on facts for insert to anon, authenticated
  with check (is_p1_locked = false and level <> 'P1');
drop policy if exists "web sua fact khong khoa" on facts;
create policy "web sua fact khong khoa" on facts for update to anon, authenticated
  using (is_p1_locked = false)
  with check (is_p1_locked = false and level <> 'P1');

drop policy if exists "web them source" on sources;
create policy "web them source" on sources for insert to anon, authenticated with check (true);
drop policy if exists "web them verification" on verifications;
create policy "web them verification" on verifications for insert to anon, authenticated with check (true);
drop policy if exists "web them history" on update_history;
create policy "web them history" on update_history for insert to anon, authenticated with check (true);
