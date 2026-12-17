-- CHÚNG TA CÓ GÌ? — Duyệt công bố 182 dự án thủy điện + điện mặt trời theo xã
-- Bảo duyệt 17/12/2026: đăng hết, ghi chú bên cạnh, dự án mới ghi 'Mới chuẩn bị đầu tư'.
-- THỨ TỰ CHẠY: seed-dien-nang-luong-phan1.sql, seed-dien-nang-luong-phan2.sql, cuối cùng file này duyet-dien-nang-luong.sql.
-- Phạm vi: duyệt đúng 182 facts draft do seed điện năng lượng chèn
--          (update_history action='insert_dien_nang_luong_draft', indicator nang_luong_%,
--          section 3 Kinh tế), giữ nguyên mức P2/P3 (148 P2, 34 P3).
--          KHÔNG đụng P1, không duyệt facts draft nào khác.
-- Idempotent: chạy lại không duyệt trùng, không ghi trùng lịch sử.
begin;

with approved as (
  update facts f
  set status = 'approved', updated_at = now()
  from locations l
  where f.location_id = l.id
    and f.section = 3
    and f.indicator like 'nang_luong_%'
    and f.status = 'draft'
    and f.is_p1_locked = false
    and exists (select 1 from update_history h
                where h.entity_table = 'facts' and h.entity_id = f.id
                  and h.action = 'insert_dien_nang_luong_draft')
  returning f.id, f.indicator, f.level, l.slug
)
insert into update_history (entity_table, entity_id, action, actor, old_value, new_value)
select 'facts', a.id, 'approve_dien_nang_luong', 'admin:baoceoai@gmail.com',
       '{"status":"draft"}'::jsonb,
       jsonb_build_object('status','approved','level',a.level::text,'indicator',a.indicator,
                          'slug',a.slug,'cluster','dien-nang-luong',
                          'note','Bao duyet dang het 182 thuy dien/dien mat troi, 17/12/2026')
from approved a
where not exists (select 1 from update_history h
                  where h.entity_table = 'facts' and h.entity_id = a.id
                    and h.action = 'approve_dien_nang_luong');

-- Kiểm chứng trong cùng giao dịch (kỳ vọng: dien_nang_luong_approved = 182;
-- dien_nang_luong_draft_con_lai = 0).
select 'dien_nang_luong_approved' as muc, count(*) as so_luong
from facts f
where f.status = 'approved'
  and f.section = 3
  and f.indicator like 'nang_luong_%'
  and exists (select 1 from update_history h
              where h.entity_table = 'facts' and h.entity_id = f.id
                and h.action = 'insert_dien_nang_luong_draft')
union all
select 'dien_nang_luong_draft_con_lai', count(*)
from facts f
where f.status = 'draft'
  and f.section = 3
  and f.indicator like 'nang_luong_%'
  and exists (select 1 from update_history h
              where h.entity_table = 'facts' and h.entity_id = f.id
                and h.action = 'insert_dien_nang_luong_draft');

commit;
