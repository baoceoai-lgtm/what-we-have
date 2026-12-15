-- WHAT WE HAVE — Giai đoạn bổ sung (15/12/2026): quản trị sửa được cả P1 đã khóa
-- Quyết định của Bảo ngày 15/12/2026: "Cho quản trị Sửa P1 luôn".
--   * Tài khoản quản trị (chính Bảo, đăng nhập email + mật khẩu trên web) sửa được
--     thông tin P1 đã khóa qua web.
--   * Quy tắc cũ giữ nguyên với AI: AI không bao giờ sửa/xóa/tạo P1,
--     P2 không tự nâng thành P1.
--   * SQL Editor chạy bằng postgres, auth.jwt() rỗng nên is_admin() = false ở đó:
--     P1 chỉ sửa được qua tài khoản quản trị đăng nhập trên web, không sửa từ SQL Editor.
-- Chạy lại được nhiều lần. Yêu cầu: đã chạy 05-admin-feedback-rls.sql (có public.is_admin()).

-- 1) Trigger protect_p1: vẫn chặn UPDATE/DELETE fact P1 đã khóa,
--    trừ khi người thực hiện là quản trị (public.is_admin() = true).
--    Khi quản trị sửa P1, mức vẫn phải là P1 và vẫn giữ khóa (không mở khóa, không hạ mức).
create or replace function public.protect_p1() returns trigger as $$
begin
  if old.is_p1_locked then
    if not public.is_admin() then
      raise exception 'P1 fact is locked: only the admin account can modify or delete';
    end if;
    if tg_op = 'UPDATE' and (new.is_p1_locked = false or new.level <> 'P1') then
      raise exception 'P1 fact must stay level P1 and locked after admin edit';
    end if;
  end if;
  if tg_op = 'DELETE' then return old; end if;
  return new;
end; $$ language plpgsql;

-- Trigger giữ nguyên tên/bảng như 01-schema.sql; tạo lại để file tự chứa, chạy lại an toàn.
drop trigger if exists facts_protect_p1_update on public.facts;
create trigger facts_protect_p1_update before update on public.facts
  for each row execute function public.protect_p1();
drop trigger if exists facts_protect_p1_delete on public.facts;
create trigger facts_protect_p1_delete before delete on public.facts
  for each row execute function public.protect_p1();

-- 2) Policy update cho quản trị: sửa được mọi fact kể cả P1 đã khóa.
--    with check bảo đảm: fact mức P1 sau khi sửa vẫn giữ khóa;
--    không biến fact thường thành P1 không khóa.
--    Policy insert giữ nguyên như 05 (chỉ tạo draft/pending_review P2/P3, không tạo P1 qua web).
drop policy if exists "facts admin update unlocked" on public.facts;
drop policy if exists "facts admin update" on public.facts;
create policy "facts admin update"
on public.facts for update to authenticated
using (public.is_admin())
with check (
  public.is_admin()
  and (level <> 'P1' or is_p1_locked = true)
);

-- 3) Kiểm chứng sau khi chạy (chỉ đọc).
select tablename, policyname, cmd, roles, qual, with_check
from pg_policies
where schemaname = 'public' and tablename = 'facts'
order by cmd, policyname;

select pg_get_functiondef('public.protect_p1()'::regprocedure) as protect_p1_definition;

select indicator, level, status, is_p1_locked, value_text
from public.facts
where indicator = 'population_p1_owner';

select count(*) as total_facts,
       count(*) filter (where status = 'approved') as approved_facts,
       count(*) filter (where level = 'P1' and is_p1_locked) as locked_p1_facts
from public.facts;
