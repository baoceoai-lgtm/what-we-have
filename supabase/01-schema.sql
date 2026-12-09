-- WHAT WE HAVE – CHÚNG TA CÓ GÌ?
-- Supabase PostgreSQL schema — Giai đoạn 3 (thiết kế, CHƯA áp dụng lên Supabase thật)
-- Nguyên tắc: P1 không bị AI ghi đè/xóa; không trùng (location, indicator, scope, period);
-- giữ lịch sử phiên bản và bằng chứng, không xóa evidence khi cập nhật.

create extension if not exists pgcrypto;

create type admin_level as enum ('world','country','province','commune');
create type verify_level as enum ('P1','P2','P3');
create type fact_status as enum ('draft','pending_review','approved','rejected','superseded');

-- 1. Đơn vị địa lý và quan hệ phân cấp
create table locations (
  id uuid primary key default gen_random_uuid(),
  parent_id uuid references locations(id),
  level admin_level not null,
  name text not null,
  slug text not null unique,
  country_code text,
  admin_code text,
  boundary_version text not null,          -- ví dụ: 'NQ 202/2025/QH15, hiệu lực 01/7/2025'
  valid_from date not null,
  valid_to date,
  created_at timestamptz not null default now()
);

-- 2. Nguồn dữ liệu và bằng chứng
create table sources (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  publisher text not null,                  -- cơ quan/tổ chức ban hành
  url text,
  published_at date,
  retrieved_at timestamptz not null default now(),
  authority_rank int not null default 2,    -- 1 = văn bản chính thức, 2 = cơ quan nhà nước/báo chính thống, 3 = khác
  evidence_excerpt text,                    -- đoạn bằng chứng trực tiếp, không sao chép toàn văn có bản quyền
  licence_note text
);

-- 3. Thông tin / chỉ tiêu
create table facts (
  id uuid primary key default gen_random_uuid(),
  location_id uuid not null references locations(id),
  section int not null check (section between 1 and 5),  -- 5 phần bắt buộc
  indicator text not null,                  -- ví dụ: 'area_km2', 'population'
  value_text text,
  value_numeric numeric,
  unit text,
  period_label text not null,               -- ví dụ: '2025', '01/7/2025'
  scope text not null default 'provincial_boundary_2025',
  level verify_level not null default 'P3',
  status fact_status not null default 'draft',
  source_id uuid references sources(id),
  is_p1_locked boolean not null default false,  -- true khi đã là P1: AI không sửa/xóa/ghi đè
  supersedes_id uuid references facts(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (location_id, indicator, scope, period_label)
);

-- Chặn ghi đè P1 ở tầng dữ liệu: trigger từ chối UPDATE/DELETE khi is_p1_locked
-- (trừ khi quản trị viên thực hiện qua hàm riêng có kiểm tra quyền — bổ sung ở giai đoạn 4).
create or replace function protect_p1() returns trigger as $$
begin
  if old.is_p1_locked then
    raise exception 'P1 fact is locked: AI/system cannot modify or delete';
  end if;
  if tg_op = 'DELETE' then return old; end if;
  return new;
end; $$ language plpgsql;

create trigger facts_protect_p1_update before update on facts
  for each row execute function protect_p1();
create trigger facts_protect_p1_delete before delete on facts
  for each row execute function protect_p1();

-- 4. Kết quả xác minh
create table verifications (
  id uuid primary key default gen_random_uuid(),
  fact_id uuid not null references facts(id),
  rule_authority boolean not null,
  rule_direct_evidence boolean not null,
  rule_published_time boolean not null,
  rule_geo_scope boolean not null,
  rule_unit boolean not null,
  rule_cross_source_consistency boolean not null,
  result verify_level not null,             -- chỉ P2 khi cả 6 rule đều true
  checked_by text not null,                 -- 'ai' hoặc user id quản trị
  checked_at timestamptz not null default now(),
  note text,
  check (result <> 'P2' or (rule_authority and rule_direct_evidence and rule_published_time
        and rule_geo_scope and rule_unit and rule_cross_source_consistency))
);

-- 5. Nội dung trình bày theo 5 phần
create table profiles (
  id uuid primary key default gen_random_uuid(),
  location_id uuid not null references locations(id),
  version int not null default 1,
  title text not null,                      -- ví dụ: 'Đắk Lắk có gì?'
  five_things_to_remember jsonb not null default '[]',
  updated_at timestamptz not null default now(),
  unique (location_id, version)
);

-- 6. Hình ảnh / video và giấy phép
create table media_assets (
  id uuid primary key default gen_random_uuid(),
  location_id uuid references locations(id),
  url text not null,
  author text,
  source_name text,
  licence text not null,                    -- bắt buộc: không có giấy phép phù hợp thì không dùng
  credit_line text,
  created_at timestamptz not null default now()
);

-- 7. Lịch sử thay đổi (append-only)
create table update_history (
  id uuid primary key default gen_random_uuid(),
  entity_table text not null,
  entity_id uuid not null,
  action text not null,                     -- insert / propose_update / approve / reject / supersede
  actor text not null,                      -- 'ai', 'admin:<id>', 'system'
  old_value jsonb,
  new_value jsonb,
  created_at timestamptz not null default now()
);

-- RLS: bật ở giai đoạn 4 khi nối Supabase thật.
-- Công khai: chỉ đọc facts đã approved. Quản trị: đăng nhập + role admin mới duyệt/ghi P1.
-- Khóa service_role / AI API key chỉ ở server, tuyệt đối không đưa vào mã trình duyệt.
