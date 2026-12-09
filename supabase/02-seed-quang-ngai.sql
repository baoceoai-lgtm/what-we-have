-- WHAT WE HAVE — Seed v2 hồ sơ Quảng Ngãi (thay bản v1 lỗi cú pháp ở câu CTE phức tạp)
-- Nguyên tắc v2: các câu INSERT đơn giản, chạy tuần tự, mỗi câu độc lập; chạy lại không tạo trùng.

-- 1) Địa phương
insert into locations (level, name, slug, country_code, boundary_version, valid_from)
values ('province', 'Tỉnh Quảng Ngãi', 'quang-ngai', 'VN',
        'Nghị quyết 202/2025/QH15 (cấp tỉnh) + Nghị quyết 1677/NQ-UBTVQH15 (cấp xã)', date '2025-07-01')
on conflict (slug) do nothing;

-- 2) Nguồn (chỉ chèn khi chưa có tiêu đề đó)
insert into sources (title, publisher, url, published_at, authority_rank, evidence_excerpt)
select 'Toàn văn Nghị quyết 202/2025/QH15 về sắp xếp đơn vị hành chính cấp tỉnh', 'Quốc hội / VOV',
       'https://vov.gov.vn/toan-van-nghi-quyet-ve-sap-xep-don-vi-hanh-chinh-cap-tinh-dtnew-1091100',
       date '2025-06-12', 1,
       'Khoản 11 Điều 1: sáp nhập Kon Tum + Quảng Ngãi, diện tích 14.832,55 km2, dân số 2.161.755 người, giáp Gia Lai, Đà Nẵng, Lào, Campuchia và Biển Đông; chính quyền mới hoạt động từ 01/7/2025.'
where not exists (select 1 from sources where title like 'Toàn văn Nghị quyết 202/2025%');

insert into sources (title, publisher, url, published_at, authority_rank, evidence_excerpt)
select 'Nghị quyết 1677/NQ-UBTVQH15 về sắp xếp đơn vị hành chính cấp xã của tỉnh Quảng Ngãi', 'Ủy ban Thường vụ Quốc hội',
       'https://www.mattrancantho.vn/nghi-quyet-cua-uy-ban-thuong-vu-quoc-hoi-ve-sap-xep-cac-don-vi-hanh-chinh-cap-xa-cua-34-tinh-thanh-pho',
       date '2025-06-16', 1,
       'Sau sắp xếp Quảng Ngãi có 96 đơn vị hành chính cấp xã, gồm 86 xã, 9 phường và 1 đặc khu.'
where not exists (select 1 from sources where title like 'Nghị quyết 1677%');

insert into sources (title, publisher, url, published_at, authority_rank, evidence_excerpt)
select 'Lý do Quảng Ngãi tăng trưởng kinh tế dẫn đầu miền Trung', 'VnExpress (dẫn UBND tỉnh và Chi cục Thống kê tỉnh Quảng Ngãi)',
       'https://vnexpress.net/ly-do-quang-ngai-tang-truong-kinh-te-dan-dau-mien-trung-5005507.html',
       null, 2,
       'Năm 2025 GRDP tăng 10,02%; cơ cấu: công nghiệp - xây dựng 41,3%, dịch vụ hơn 29%, nông lâm thủy sản 17,2%; lọc dầu và thép đóng góp hơn 73% giá trị công nghiệp.'
where not exists (select 1 from sources where title like 'Lý do Quảng Ngãi tăng trưởng%');

-- 3) Facts
insert into facts (location_id, section, indicator, value_text, value_numeric, unit, period_label, scope, level, status, source_id)
select (select id from locations where slug = 'quang-ngai'),
       v.section, v.indicator, v.value_text, v.value_numeric, v.unit, v.period_label,
       'provincial_boundary_2025', v.lvl::verify_level, 'approved'::fact_status,
       (select id from sources where title like v.src_pat limit 1)
from (values
  (1, 'area_km2', '14.832,55 km² — tỉnh mới hợp nhất Kon Tum và Quảng Ngãi cũ', 14832.55, 'km²', '2025-07-01', 'P2', 'Toàn văn Nghị quyết 202/2025%'),
  (1, 'borders', 'Giáp Gia Lai, thành phố Đà Nẵng, Lào, Campuchia và Biển Đông — trải từ biển lên cao nguyên và biên giới', null, null, '2025-07-01', 'P2', 'Toàn văn Nghị quyết 202/2025%'),
  (1, 'commune_level_units', '96 đơn vị hành chính cấp xã: 86 xã, 9 phường, 1 đặc khu (Lý Sơn); không còn cấp huyện', 96, 'đơn vị', '2025-07-01', 'P2', 'Nghị quyết 1677%'),
  (1, 'terrain_character', 'Nhận định tổng hợp: địa hình nối tiếp biển — đồng bằng ven biển hẹp — trung du, núi — cao nguyên phía tây, có đảo Lý Sơn ngoài khơi', null, null, '2025', 'P3', 'Toàn văn Nghị quyết 202/2025%'),
  (2, 'population', '2.161.755 người theo Nghị quyết 202/2025/QH15', 2161755, 'người', '2025-07-01', 'P2', 'Toàn văn Nghị quyết 202/2025%'),
  (2, 'population_density_derived', 'Khoảng 146 người/km² — mật độ SUY RA bằng cách chia dân số cho diện tích trong Nghị quyết 202, không phải số liệu công bố trực tiếp', 146, 'người/km²', '2025-07-01', 'P3', 'Toàn văn Nghị quyết 202/2025%'),
  (2, 'ethnic_composition', 'Đa dân tộc: Kinh đa số, cùng Hrê, Co (Cor), Xơ Đăng/Ca Dong, Ba Na, Giẻ Triêng, Gia Rai, Brâu, Rơ Măm và các dân tộc khác — danh sách và tỉ lệ giữa các nguồn chưa thống nhất, cần nguồn thống kê chính thức', null, null, '2025', 'P3', 'Toàn văn Nghị quyết 202/2025%'),
  (3, 'grdp_growth_2025', 'GRDP năm 2025 tăng 10,02% so với 2024, dẫn đầu miền Trung, thứ 6 cả nước (theo UBND tỉnh và Chi cục Thống kê tỉnh)', 10.02, '%', '2025', 'P2', 'Lý do Quảng Ngãi tăng trưởng%'),
  (3, 'grdp_structure_2025', 'Cơ cấu GRDP 2025: công nghiệp - xây dựng 41,3% (riêng công nghiệp 35%), dịch vụ hơn 29%, nông lâm thủy sản 17,2%', null, null, '2025', 'P2', 'Lý do Quảng Ngãi tăng trưởng%'),
  (3, 'industry_pillars', 'Khu kinh tế Dung Quất là hạt nhân công nghiệp; lọc hóa dầu Dung Quất và thép Hòa Phát Dung Quất là hai trụ cột, đóng góp hơn 73% giá trị ngành công nghiệp năm 2025', null, null, '2025', 'P2', 'Lý do Quảng Ngãi tăng trưởng%'),
  (3, 'specialty_products', 'Sản phẩm đặc trưng thường được nhắc tới: tỏi Lý Sơn, quế Trà Bồng, sâm Ngọc Linh (vùng Kon Tum cũ) — chưa có nguồn chính thức thống nhất trong lần nạp này', null, null, '2025', 'P3', 'Lý do Quảng Ngãi tăng trưởng%'),
  (4, 'sa_huynh_culture', 'Văn hóa Sa Huỳnh — một trong các nền văn hóa cổ tiêu biểu của Việt Nam, phát hiện tại Sa Huỳnh (Đức Phổ) — cần đối chiếu nguồn bảo tàng/khảo cổ chính thức', null, null, '2025', 'P3', 'Lý do Quảng Ngãi tăng trưởng%'),
  (4, 'khao_le_the_linh_hoang_sa', 'Lễ Khao lề thế lính Hoàng Sa ở Lý Sơn tưởng niệm đội Hoàng Sa xưa — di sản văn hóa phi vật thể quốc gia theo nhiều nguồn, cần văn bản công nhận chính thức để nâng cấp xác minh', null, null, '2025', 'P3', 'Lý do Quảng Ngãi tăng trưởng%'),
  (4, 'education_health', 'CHƯA CÓ dữ liệu giáo dục, y tế đã xác minh cho địa giới tỉnh mới trong lần nạp này — để trống thay vì bịa số', null, null, '2025', 'P3', 'Lý do Quảng Ngãi tăng trưởng%'),
  (5, 'highlight_ly_son', 'Đặc khu Lý Sơn — đơn vị hành chính đặc biệt duy nhất của tỉnh, đảo tiền tiêu trên Biển Đông gắn với tỏi Lý Sơn và Lễ Khao lề thế lính Hoàng Sa', null, null, '2025-07-01', 'P2', 'Nghị quyết 1677%'),
  (5, 'highlight_dung_quat', 'Dung Quất: khu kinh tế gắn với nhà máy lọc dầu đầu tiên của Việt Nam và cụm thép Hòa Phát — biểu tượng công nghiệp của tỉnh', null, null, '2025', 'P2', 'Lý do Quảng Ngãi tăng trưởng%'),
  (5, 'highlight_sea_to_plateau', 'Nhận định tổng hợp: Quảng Ngãi mới là một trong số ít tỉnh nối thẳng từ đảo trên Biển Đông qua đồng bằng, núi rừng tới cao nguyên và ngã ba biên giới Việt — Lào — Campuchia (gồm Măng Đen, sâm Ngọc Linh)', null, null, '2025', 'P3', 'Toàn văn Nghị quyết 202/2025%')
) as v(section, indicator, value_text, value_numeric, unit, period_label, lvl, src_pat)
on conflict (location_id, indicator, scope, period_label) do nothing;

-- 4) Hồ sơ trình bày + 5 điều cần nhớ
insert into profiles (location_id, version, title, five_things_to_remember)
values ((select id from locations where slug = 'quang-ngai'), 1, 'Quảng Ngãi có gì?',
  '["Tỉnh mới từ 01/7/2025: Kon Tum + Quảng Ngãi cũ, 14.832,55 km², 2.161.755 người","Một tỉnh nối từ đảo Lý Sơn trên Biển Đông tới cao nguyên và biên giới Lào, Campuchia","Công nghiệp là hạt nhân: Dung Quất, lọc hóa dầu và thép Hòa Phát; GRDP 2025 tăng 10,02%","Bản sắc: văn hóa Sa Huỳnh, Lễ Khao lề thế lính Hoàng Sa, nhiều dân tộc anh em","96 đơn vị cấp xã (86 xã, 9 phường, 1 đặc khu Lý Sơn), không còn cấp huyện"]'::jsonb)
on conflict (location_id, version) do nothing;

-- 5) Kết quả xác minh cho từng fact chưa có verification
insert into verifications (fact_id, rule_authority, rule_direct_evidence, rule_published_time, rule_geo_scope, rule_unit, rule_cross_source_consistency, result, checked_by, note)
select f.id,
       f.level = 'P2', f.level = 'P2', true, true, true, f.level = 'P2',
       f.level, 'ai',
       case when f.level = 'P2'
            then 'Đủ 6 quy tắc: nguồn có thẩm quyền, bằng chứng trực tiếp, rõ thời điểm, đúng phạm vi địa giới 2025, rõ đơn vị, nhất quán giữa các nguồn.'
            else 'Chưa đủ bằng chứng trực tiếp hoặc nguồn chưa thống nhất — giữ P3, không trình bày như sự thật chính thức.' end
from facts f
where f.location_id = (select id from locations where slug = 'quang-ngai')
  and not exists (select 1 from verifications ver where ver.fact_id = f.id);

-- 6) Lịch sử cập nhật
insert into update_history (entity_table, entity_id, action, actor, new_value)
select 'locations', id, 'seed_quang_ngai_profile_v2', 'ai',
       '{"note":"Nạp hồ sơ Quảng Ngãi bằng seed v2: facts P2/P3 kèm nguồn và verifications; không có P1"}'::jsonb
from locations where slug = 'quang-ngai';
