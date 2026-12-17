-- CHÚNG TA CÓ GÌ? — Duyệt công bố 313 dự án cấp xã của 96 xã, phường, đặc khu
-- Bảo duyệt 17/12/2026, gắn bảng dự án vào hồ sơ từng xã.
-- THỨ TỰ CHẠY: (1) seed-du-an-cap-xa-phan1.sql, (2) seed-du-an-cap-xa-phan2.sql,
--              (3) seed-du-an-cap-xa-phan3.sql, (4) seed-du-an-cap-xa-phan4.sql,
--              (5) file này duyet-du-an-cap-xa.sql.
-- Phạm vi: duyệt đúng 313 facts draft do seed dự án cấp xã chèn
--          (update_history action='insert_du_an_cap_xa_draft', indicator du_an_*,
--          section 3 Kinh tế), giữ nguyên mức P2/P3 đề xuất (293 P2, 20 P3).
--          KHÔNG đụng P1, không duyệt facts draft nào khác.
-- Idempotent: chạy lại không duyệt trùng, không ghi trùng lịch sử.
begin;

with approved as (
  update facts f
  set status = 'approved', updated_at = now()
  from locations l
  where f.location_id = l.id
    and f.section = 3
    and f.indicator like 'du_an_%'
    and f.status = 'draft'
    and f.is_p1_locked = false
    and exists (select 1 from update_history h
                where h.entity_table = 'facts' and h.entity_id = f.id
                  and h.action = 'insert_du_an_cap_xa_draft')
  returning f.id, f.indicator, f.level, l.slug
)
insert into update_history (entity_table, entity_id, action, actor, old_value, new_value)
select 'facts', a.id, 'approve_du_an_cap_xa', 'admin:baoceoai@gmail.com',
       '{"status":"draft"}'::jsonb,
       jsonb_build_object('status','approved','level',a.level::text,'indicator',a.indicator,
                          'slug',a.slug,'cluster','du-an-cap-xa',
                          'note','Bao duyet 313 du an cap xa, 17/12/2026')
from approved a
where not exists (select 1 from update_history h
                  where h.entity_table = 'facts' and h.entity_id = a.id
                    and h.action = 'approve_du_an_cap_xa');

-- Kiểm chứng trong cùng giao dịch (kỳ vọng: du_an_cap_xa_approved = 313;
-- du_an_cap_xa_draft_con_lai = 0).
select 'du_an_cap_xa_approved' as muc, count(*) as so_luong
from facts f
where f.status = 'approved'
  and f.section = 3
  and f.indicator like 'du_an_%'
  and exists (select 1 from update_history h
              where h.entity_table = 'facts' and h.entity_id = f.id
                and h.action = 'insert_du_an_cap_xa_draft')
union all
select 'du_an_cap_xa_draft_con_lai', count(*)
from facts f
where f.status = 'draft'
  and f.section = 3
  and f.indicator like 'du_an_%'
  and exists (select 1 from update_history h
              where h.entity_table = 'facts' and h.entity_id = f.id
                and h.action = 'insert_du_an_cap_xa_draft');

commit;
