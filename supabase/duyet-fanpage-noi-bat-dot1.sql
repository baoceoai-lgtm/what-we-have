-- CHÚNG TA CÓ GÌ? — Duyệt công bố 106 thông tin nổi bật fanpage đợt 1 (44/56 xã Quảng Ngãi cũ)
-- Bảo duyệt 17/12/2026, đưa bổ sung vào hồ sơ xã.
-- THỨ TỰ CHẠY: (1) seed-fanpage-noi-bat-phan1.sql, (2) seed-fanpage-noi-bat-phan2.sql,
--              (3) file này duyet-fanpage-noi-bat-dot1.sql.
--              (Seed gốc 311KB vượt giới hạn SQL Editor nên đã chia 2 phần, nội dung giữ nguyên.)
-- Phạm vi: duyệt đúng 106 facts draft do seed fanpage nổi bật đợt 1 chèn
--          (update_history action='insert_fanpage_noi_bat_dot1_draft'), giữ nguyên mức
--          P2/P3 đề xuất (21 P2 đã đối chiếu cổng xã/báo, 85 P3 chỉ từ fanpage).
--          KHÔNG đụng P1, không duyệt facts draft nào khác.
-- Idempotent: chạy lại không duyệt trùng, không ghi trùng lịch sử.
begin;

with approved as (
  update facts f
  set status = 'approved', updated_at = now()
  from locations l
  where f.location_id = l.id
    and f.status = 'draft'
    and f.is_p1_locked = false
    and exists (select 1 from update_history h
                where h.entity_table = 'facts' and h.entity_id = f.id
                  and h.action = 'insert_fanpage_noi_bat_dot1_draft')
  returning f.id, f.indicator, f.level, l.slug
)
insert into update_history (entity_table, entity_id, action, actor, old_value, new_value)
select 'facts', a.id, 'approve_fanpage_noi_bat_dot1', 'admin:baoceoai@gmail.com',
       '{"status":"draft"}'::jsonb,
       jsonb_build_object('status','approved','level',a.level::text,'indicator',a.indicator,
                          'slug',a.slug,'cluster','fanpage-noi-bat-dot1',
                          'note','Bao duyet 106 thong tin noi bat fanpage dot 1, 17/12/2026')
from approved a
where not exists (select 1 from update_history h
                  where h.entity_table = 'facts' and h.entity_id = a.id
                    and h.action = 'approve_fanpage_noi_bat_dot1');

-- Kiểm chứng trong cùng giao dịch (kỳ vọng: fanpage_noi_bat_approved = 106;
-- fanpage_noi_bat_draft_con_lai = 0).
select 'fanpage_noi_bat_approved' as muc, count(*) as so_luong
from facts f
where f.status = 'approved'
  and exists (select 1 from update_history h
              where h.entity_table = 'facts' and h.entity_id = f.id
                and h.action = 'insert_fanpage_noi_bat_dot1_draft')
union all
select 'fanpage_noi_bat_draft_con_lai', count(*)
from facts f
where f.status = 'draft'
  and exists (select 1 from update_history h
              where h.entity_table = 'facts' and h.entity_id = f.id
                and h.action = 'insert_fanpage_noi_bat_dot1_draft');

commit;
