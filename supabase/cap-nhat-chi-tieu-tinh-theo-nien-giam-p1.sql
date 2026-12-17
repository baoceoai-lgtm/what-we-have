-- CHÚNG TA CÓ GÌ? — Chỉ tiêu tỉnh có trong niên giám thì lấy theo niên giám (Bảo chỉ đạo 17/12/2026)
-- Cập nhật 2 chỉ tiêu đã có trên trang tỉnh: cơ cấu GRDP (Bảng 35) và giáo dục - y tế (Bảng 277, 283, 302).
-- Đánh dấu P1 khóa, nguồn niên giám tên sạch, ghi update_history. Rerun-safe: chỉ cập nhật dòng chưa khóa P1.
begin;

insert into sources (title, publisher, url, authority_rank, evidence_excerpt, licence_note)
select 'Niên giám thống kê tỉnh Quảng Ngãi — Bảng 35. Tổng sản phẩm trên địa bàn theo giá hiện hành phân theo khu vực kinh tế',
       'Niên giám thống kê tỉnh Quảng Ngãi', null, 1,
       'Cơ cấu GRDP ước tính 2025: nông, lâm nghiệp và thủy sản 17,20%; công nghiệp và xây dựng 41,13% (riêng công nghiệp 34,97%); dịch vụ 29,10%; thuế sản phẩm trừ trợ cấp sản phẩm 12,57%.',
       'Số liệu niên giám, đánh dấu P1 theo chỉ đạo của quản lý trang 17/12/2026.'
where not exists (select 1 from sources
                  where title = 'Niên giám thống kê tỉnh Quảng Ngãi — Bảng 35. Tổng sản phẩm trên địa bàn theo giá hiện hành phân theo khu vực kinh tế');

insert into sources (title, publisher, url, authority_rank, evidence_excerpt, licence_note)
select 'Niên giám thống kê tỉnh Quảng Ngãi — Bảng 277, 283, 302. Giáo dục và y tế',
       'Niên giám thống kê tỉnh Quảng Ngãi', null, 1,
       'Năm học 2025-2026: 340 trường mầm non, 579 trường phổ thông các cấp. Sơ bộ 2025: 35,78 giường bệnh và 10,78 bác sĩ trên 10.000 dân; tiêm chủng đầy đủ trẻ dưới 1 tuổi 95,60%.',
       'Số liệu niên giám, đánh dấu P1 theo chỉ đạo của quản lý trang 17/12/2026.'
where not exists (select 1 from sources
                  where title = 'Niên giám thống kê tỉnh Quảng Ngãi — Bảng 277, 283, 302. Giáo dục và y tế');

with upd as (
  update facts f
  set value_text = v.value_text,
      value_numeric = v.value_numeric,
      unit = v.unit,
      period_label = v.period_label,
      level = 'P1'::verify_level,
      is_p1_locked = true,
      source_id = (select id from sources where title = v.source_title order by retrieved_at desc limit 1),
      updated_at = now()
  from locations l,
  (values
    ('grdp_structure_2025',
     'Cơ cấu GRDP ước tính năm 2025 (giá hiện hành): công nghiệp - xây dựng 41,13% (riêng công nghiệp 34,97%), dịch vụ 29,10%, nông, lâm nghiệp và thủy sản 17,20%, thuế sản phẩm trừ trợ cấp sản phẩm 12,57%',
     null::numeric, null, '2025 (ước tính)',
     'Niên giám thống kê tỉnh Quảng Ngãi — Bảng 35. Tổng sản phẩm trên địa bàn theo giá hiện hành phân theo khu vực kinh tế'),
    ('education_health',
     'Giáo dục năm học 2025-2026: 340 trường mầm non và 579 trường phổ thông các cấp. Y tế sơ bộ năm 2025: 35,78 giường bệnh và 10,78 bác sĩ trên 10.000 dân; 95,60% trẻ dưới 1 tuổi được tiêm chủng đầy đủ; 100,00% trạm y tế xã/phường/đặc khu có bác sĩ',
     null::numeric, null, '2025-2026 / sơ bộ 2025',
     'Niên giám thống kê tỉnh Quảng Ngãi — Bảng 277, 283, 302. Giáo dục và y tế')
  ) as v(indicator, value_text, value_numeric, unit, period_label, source_title)
  where f.location_id = l.id
    and l.slug = 'quang-ngai'
    and f.indicator = v.indicator
    and f.status = 'approved'
    and f.is_p1_locked = false
  returning f.id, f.indicator
)
insert into update_history (entity_table, entity_id, action, actor, old_value, new_value)
select 'facts', u.id, 'update_indicator_yearbook_p1', 'admin',
       '{"note":"so cu nguon khac truoc khi doi chieu nien giam"}'::jsonb,
       jsonb_build_object('level', 'P1', 'indicator', u.indicator,
                          'note', 'Chi tieu co trong nien giam thi lay theo nien giam, chi dao 17/12/2026')
from upd u
where not exists (select 1 from update_history h
                  where h.entity_table = 'facts' and h.entity_id = u.id
                    and h.action = 'update_indicator_yearbook_p1');

select f.indicator, f.level, f.is_p1_locked, f.period_label, f.value_text
from facts f join locations l on l.id = f.location_id
where l.slug = 'quang-ngai'
  and f.indicator in ('grdp_structure_2025', 'education_health')
order by f.section, f.indicator;

commit;
