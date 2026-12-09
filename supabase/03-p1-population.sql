-- WHAT WE HAVE — P1 do CHỦ SỞ HỮU trực tiếp phê duyệt (Bảo yêu cầu ngày 09/12/2026)
-- Nội dung: dân số Quảng Ngãi "2 triệu dân" đưa vào P1.
-- Cách lưu đúng quy tắc: tạo fact P1 RIÊNG (indicator population_p1_owner), is_p1_locked = true,
-- KHÔNG sửa/xóa/ghi đè fact P2 dân số chính xác 2.161.755 người đang có.
-- Ghi rõ trong value_text đây là số LÀM TRÒN do chủ sở hữu phê duyệt.

insert into sources (title, publisher, url, published_at, authority_rank, evidence_excerpt)
select 'Phê duyệt P1 của chủ sở hữu — dân số Quảng Ngãi 2 triệu dân',
       'Chủ sở hữu dự án WHAT WE HAVE (Bảo)', null, date '2026-12-09', 1,
       'Chủ sở hữu trực tiếp yêu cầu đưa thông tin dân số Quảng Ngãi "2 triệu dân" vào phần thông tin đã xác minh P1 trong cuộc trao đổi ngày 09/12/2026.'
where not exists (select 1 from sources where title like 'Phê duyệt P1 của chủ sở hữu%');

insert into facts (location_id, section, indicator, value_text, value_numeric, unit, period_label, scope, level, status, source_id, is_p1_locked)
select (select id from locations where slug = 'quang-ngai'),
       2, 'population_p1_owner',
       '2 triệu dân — thông tin do chủ sở hữu phê duyệt (P1). Đây là số làm tròn; số chính xác 2.161.755 người theo Nghị quyết 202/2025/QH15 được lưu riêng ở mức P2.',
       2000000, 'người', '2025', 'provincial_boundary_2025', 'P1', 'approved',
       (select id from sources where title like 'Phê duyệt P1 của chủ sở hữu%' limit 1),
       true
on conflict (location_id, indicator, scope, period_label) do nothing;

insert into verifications (fact_id, rule_authority, rule_direct_evidence, rule_published_time, rule_geo_scope, rule_unit, rule_cross_source_consistency, result, checked_by, note)
select f.id, true, true, true, true, true, false, 'P1', 'owner',
       'P1 theo phê duyệt trực tiếp của chủ sở hữu, không phải kết quả xác minh P2. Số làm tròn 2 triệu dân; chưa đối chiếu làm tròn này với nguồn thống kê riêng.'
from facts f
where f.location_id = (select id from locations where slug = 'quang-ngai')
  and f.indicator = 'population_p1_owner'
  and not exists (select 1 from verifications v where v.fact_id = f.id);

insert into update_history (entity_table, entity_id, action, actor, new_value)
select 'facts', f.id, 'owner_approve_p1_population', 'owner',
       '{"indicator":"population_p1_owner","value":"2 triệu dân","note":"P1 do chủ sở hữu phê duyệt, is_p1_locked=true, không ghi đè fact P2 dân số chính xác"}'::jsonb
from facts f
where f.location_id = (select id from locations where slug = 'quang-ngai')
  and f.indicator = 'population_p1_owner';
