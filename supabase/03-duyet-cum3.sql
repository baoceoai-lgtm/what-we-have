-- CHÚNG TA CÓ GÌ? — Duyệt công bố cụm 3 Kon Tum cũ (40 đơn vị: 3 phường, 37 xã)
-- Bảo duyệt cả cụm 17/12/2026, đưa lên hoàn chỉnh 96/96 xã, phường, đặc khu.
-- THỨ TỰ CHẠY: (1) các cụm trước đã chạy, (2) 02-seed-cum3-phan1.sql đến phan6.sql
--              (hoặc 02-seed-cum3-kon-tum-cu-draft.sql nếu chạy trực tiếp), (3) file này 03-duyet-cum3.sql.
-- Phạm vi: duyệt 547 facts cụm 3 (395 P2, 152 P3, giữ nguyên mức đề xuất) + diện tích/dân số
--          draft P3 của đúng 40 đơn vị cụm 3 + chèn "5 điều cần nhớ" 40 đơn vị vào profiles.
--          KHÔNG đụng P1 tỉnh.
-- Idempotent: chạy lại không duyệt trùng, không ghi trùng lịch sử, profiles cập nhật về đúng bản đã duyệt.
begin;

-- Danh sách 40 slug cụm 3 dùng chung cho các bước dưới (bảng tạm, tự xóa khi hết giao dịch)
create temp table cum3_slugs (slug text primary key) on commit drop;
insert into cum3_slugs values ('dak-bla'), ('dak-cam'), ('kon-tum'), ('bo-y'), ('duc-nong'), ('dak-ha'), ('dak-koi'), ('dak-long'), ('dak-mar'), ('dak-mon'), ('dak-pek'), ('dak-plo'), ('dak-pxi'), ('dak-ro-wa'), ('dak-rve'), ('dak-sao'), ('dak-to'), ('dak-to-kan'), ('dak-ui'), ('ia-chim'), ('ia-dal'), ('ia-toi'), ('kon-braih'), ('kon-dao'), ('kon-plong'), ('mang-but'), ('mang-den'), ('mang-ri'), ('mo-rai'), ('ngoc-linh'), ('ngok-bay'), ('ngok-reo'), ('ngok-tu'), ('ro-koi'), ('sa-binh'), ('sa-loong'), ('sa-thay'), ('tu-mo-rong'), ('xop'), ('ya-ly');

-- 1) Duyệt 547 facts cụm 3: nhận diện đúng các fact do seed cụm 3 chèn
--    (update_history action='insert_cum3_kon_tum_cu_draft'), giữ nguyên level P2/P3 đề xuất.
with approved as (
  update facts f
  set status = 'approved', updated_at = now()
  from locations l
  where f.location_id = l.id
    and l.slug in (select slug from cum3_slugs)
    and f.status = 'draft'
    and f.is_p1_locked = false
    and exists (select 1 from update_history h
                where h.entity_table = 'facts' and h.entity_id = f.id
                  and h.action = 'insert_cum3_kon_tum_cu_draft')
  returning f.id, f.indicator, f.level, l.slug
)
insert into update_history (entity_table, entity_id, action, actor, old_value, new_value)
select 'facts', a.id, 'approve_cum3_kon_tum_cu', 'admin:baoceoai@gmail.com',
       '{"status":"draft"}'::jsonb,
       jsonb_build_object('status','approved','level',a.level::text,'indicator',a.indicator,
                          'slug',a.slug,'cluster','cum3-kon-tum-cu',
                          'note','Bao duyet ca cum 3, dua len 17/12/2026')
from approved a
where not exists (select 1 from update_history h
                  where h.entity_table = 'facts' and h.entity_id = a.id
                    and h.action = 'approve_cum3_kon_tum_cu');

-- 2) Duyệt diện tích + dân số draft (P3, nguồn thứ cấp dẫn Công văn 2896/BNV-CQĐP,
--    chưa đối chiếu văn bản gốc) của đúng 40 đơn vị cụm 3 để hồ sơ có số cơ bản.
--    Dân số mang mốc 31/12/2024 (đã sửa từ cụm 1); diện tích giữ mốc 2025.
with approved as (
  update facts f
  set status = 'approved', updated_at = now()
  from locations l
  where f.location_id = l.id
    and l.slug in (select slug from cum3_slugs)
    and f.status = 'draft'
    and f.level = 'P3'
    and f.is_p1_locked = false
    and f.indicator in ('area_km2', 'population')
  returning f.id, f.indicator, l.slug
)
insert into update_history (entity_table, entity_id, action, actor, old_value, new_value)
select 'facts', a.id, 'approve_cum3_kon_tum_cu', 'admin:baoceoai@gmail.com',
       '{"status":"draft"}'::jsonb,
       jsonb_build_object('status','approved','level','P3','indicator',a.indicator,
                          'slug',a.slug,'cluster','cum3-kon-tum-cu',
                          'note','Nguon thu cap dan Cong van 2896/BNV-CQDP, chua doi chieu van ban goc')
from approved a
where not exists (select 1 from update_history h
                  where h.entity_table = 'facts' and h.entity_id = a.id
                    and h.action = 'approve_cum3_kon_tum_cu');

-- 3) Chèn "5 điều cần nhớ" của 40 đơn vị vào profiles (schema: location_id, version, title,
--    five_things_to_remember jsonb, unique(location_id, version)).
--    Tiêu đề đúng loại đơn vị: 3 phường (Đăk Bla, Đăk Cấm, Kon Tum), 37 xã.
--    Đã có profile version 1 thì cập nhật về đúng bản Bảo duyệt; chưa có thì chèn mới.
with src(slug, title, five) as (values
  ('dak-bla', 'Phường Đăk Bla có gì?', '["Đăk Bla hợp nhất Trần Hưng Đạo, Lê Lợi, Nguyễn Trãi từ 1/7/2025, trụ sở 54 Đặng Tiến Đông.", "Sông Đăk Bla là ranh phía Bắc/Đông Bắc với Ngọk Bay và phường Kon Tum.", "Mật độ tính từ draft khoảng 1.455 người/km²; số 60.996 trên Wikipedia là số lệch nghi lỗi, không dùng.", "Hộ nghèo còn 0,09% năm 2026.", "Điểm nhấn phát triển là mở rộng không gian đô thị và Chợ Khu vực phía Nam định hướng chợ đầu mối."]'::jsonb),
  ('dak-cam', 'Phường Đăk Cấm có gì?', '["Đăk Cấm hợp nhất Ngô Mây, Duy Tân, xã Đăk Cấm từ 1/7/2025, Quốc lộ 14 đi qua.", "Diện tích 66,33 km², mật độ tính từ draft khoảng 449 người/km².", "Dân số trung bình 2025 phường ghi 30.175 người, lệch draft 29.799, giữ draft làm mốc 31/12/2024.", "Cây công nghiệp 1.652 ha, 8 OCOP, thu nhập ước 68 triệu đồng/người/năm.", "Hộ nghèo còn 12 hộ (0,15%) cuối 11/2025; 3 thôn DTTS đạt/phấn đấu chuẩn thôn NTM vùng DTTS."]'::jsonb),
  ('kon-tum', 'Phường Kon Tum có gì?', '["Kon Tum hợp nhất 5 phường trung tâm thành phố Kon Tum cũ từ 1/7/2025.", "Mật độ tính từ draft khoảng 4.047 người/km², cao nhất nhóm A.", "Dịch vụ chiếm 80,89% cơ cấu kinh tế, thu nhập ước 75 triệu đồng/người/năm.", "Phường có 32 OCOP, 3.404 hộ kinh doanh (6 tháng 2026).", "Nhà thờ gỗ 1913-1918 và Ngục Kon Tum là hai điểm di sản tiêu biểu bên sông Đăk Bla."]'::jsonb),
  ('bo-y', 'Xã Bờ Y có gì?', '["Bờ Y hợp nhất thị trấn Plei Kần, Đăk Xú, Pờ Y từ 1/7/2025.", "Xã giáp cả Lào và Campuchia tại ngã ba Đông Dương, biên giới hơn 20 km do Đồn Biên phòng cửa khẩu quản lý.", "Mật độ tính từ draft khoảng 146 người/km²; DTTS chiếm trên 48%, 15 dân tộc cùng sinh sống.", "Cà phê 3.236 ha, cao su 3.492 ha; thu cân đối xuất nhập khẩu qua cửa khẩu đạt 152,3 tỷ đồng đến 25/5/2026.", "Hộ nghèo còn 1,18% năm 2025, đã xóa nhà tạm, nhà dột nát."]'::jsonb),
  ('duc-nong', 'Xã Dục Nông có gì?', '["Dục Nông hợp nhất Đăk Ang, Đăk Dục, Đăk Nông từ 1/7/2025.", "Diện tích 321,99 km² rộng nhất nhóm A, biên giới Lào 14,92 km với 5 cột mốc 777-781.", "Mật độ tính từ draft khoảng 49 người/km²; DTTS chiếm 90,8%, tín đồ 3 tôn giáo chiếm 28%.", "Năm 2025 giá trị sản xuất 112,367 tỷ đồng, thu ngân sách đạt 103% kế hoạch.", "Xã có 8 OCOP 3 sao, nổi bật thịt heo gác bếp Gié Triêng và tinh dầu sả Java."]'::jsonb),
  ('dak-ha', 'Xã Đăk Hà có gì?', '["Đăk Hà hợp nhất thị trấn Đăk Hà, Hà Mòn, Đăk La từ 1/7/2025.", "Mật độ tính từ draft khoảng 347 người/km², cao nhất nhóm B; xã nằm trên Quốc lộ 14.", "Cà phê khoảng 3.692 ha, cao su hơn 2.200 ha; cà phê là ngành hàng chủ lực có chỉ dẫn địa lý.", "Tổng giá trị sản phẩm ước 3.600 tỷ đồng năm 2025, thu nhập bình quân 60 triệu đồng/người.", "Hộ nghèo còn 0,69% đầu 2026, mục tiêu không còn hộ nghèo đến 2030."]'::jsonb),
  ('dak-koi', 'Xã Đăk Kôi có gì?', '["Đăk Kôi hợp nhất Đăk Tơ Lung và Đăk Kôi cũ từ 1/7/2025, có 17 thôn.", "Diện tích 450,48 km² lớn nhất nhóm B, mật độ tính khoảng 13 người/km², che phủ rừng 75,84%.", "DTTS chiếm 94,34%, chủ yếu Xơ Đăng và Tơ-Đra; hộ nghèo 8,98% cuối 2024.", "Tổng giá trị sản xuất 592,68 tỷ đồng, nông-lâm-thủy sản là phần lớn nhất.", "Thác Kôi Tó, lễ cúng máng nước, mừng nhà rông là hướng du lịch cộng đồng của xã."]'::jsonb),
  ('dak-long', 'Xã Đăk Long có gì?', '["Đăk Long (Đăk Glei cũ) giữ nguyên, không sắp xếp năm 2025 — khác Đăk Long cũ đã nhập vào Đăk Pxi.", "Đường biên với Lào dài 53,787 km, 9 thôn đều thuộc khu vực biên giới, mật độ tính khoảng 19 người/km².", "Thu nhập bình quân tăng từ 14 triệu đồng năm 2017 lên 38 triệu đồng năm 2025, hộ nghèo còn hơn 7%.", "Cà phê, cao su là cây công nghiệp thế mạnh; cửa khẩu phụ Đăk Long – Văng Tắt được kiến nghị nâng cấp.", "Bản sắc Giẻ Triêng, Xê Đăng là nền cho du lịch cộng đồng thôn Dục Lang đến 2030."]'::jsonb),
  ('dak-mar', 'Xã Đăk Mar có gì?', '["Đăk Mar hợp nhất Đăk Hring và Đăk Mar cũ từ 1/7/2025, ban đầu có 16 thôn.", "Mật độ tính từ draft khoảng 174 người/km²; DTTS chiếm 53,12%, tôn giáo 51,4%.", "Tổng giá trị sản xuất 2025 ước hơn 1.197 tỷ đồng, thu nhập bình quân 62,5 triệu đồng/người.", "Cây lâu năm 5.868,2 ha với cà phê, cao su, mắc ca là chủ lực; xã có 8 OCOP theo cổng xã.", "Xã đã đạt chuẩn nông thôn mới, hướng tới NTM nâng cao và thông minh."]'::jsonb),
  ('dak-mon', 'Xã Đăk Môn có gì?', '["Đăk Môn hợp nhất Đăk Kroong và Đăk Môn cũ từ 1/7/2025.", "Mật độ tính từ draft khoảng 91 người/km².", "Chỉ tiêu 2025 sắn 2.180 ha, cao su 1.545 ha, cà phê 215 ha; che phủ rừng 38,179%.", "Nghèo đa chiều 3,5% theo bảng NTM, nhưng thu nhập và lao động qua đào tạo chưa đạt ngưỡng, chưa có OCOP xếp hạng.", "Dệt thổ cẩm Gié-Triêng ở thôn Ri Mẹt là nghề truyền thống được hỗ trợ tổ hợp tác từ 2022."]'::jsonb),
  ('dak-pek', 'Xã Đăk Pék có gì?', '["Đăk Pék hợp nhất thị trấn Đăk Glei và xã Đăk Pék từ 1/7/2025, trụ sở tại 450 Hùng Vương, thôn Đăk Xanh.", "Mật độ tính từ draft khoảng 95 người/km²; DTTS chiếm 74,63%, chủ yếu Gié-Triêng và Xơ Đăng.", "Thu nhập bình quân hơn 54 triệu đồng/người/năm, 390 hộ kinh doanh và 2 chợ trung tâm.", "Thế mạnh là sâm Ngọc Linh, sâm dây, cà phê xứ lạnh, mắc ca với 9 sản phẩm OCOP 3 sao.", "Cầu 16/5 đầu tư 86,5 tỷ đồng thông xe kỹ thuật trước Tết Bính Ngọ 2026."]'::jsonb),
  ('dak-plo', 'Xã Đăk Plô có gì?', '["Đăk Plô hợp nhất Đăk Nhoong, Đăk Man, Đăk Plô từ 1/7/2025, là xã biên giới giáp Lào với 65,972 km đường biên.", "Diện tích 433,41 km² lớn nhất nhóm C, mật độ tính khoảng 13 người/km².", "DTTS chiếm 96,6%, chủ yếu người Giẻ-Triêng; 103 hộ nghèo (6,33%).", "Rừng và đất lâm nghiệp chiếm hơn 95% diện tích; cà phê khoảng 514,9 ha, sâm Ngọc Linh khoảng 5,9 ha.", "Thu nhập bình quân 2025 khoảng 30,8 triệu đồng/người/năm; tục Cha Chaih còn ở thôn Đăk Nớ và Đăk Ga."]'::jsonb),
  ('dak-pxi', 'Xã Đăk Pxi có gì?', '["Đăk Pxi hợp nhất Đăk Long (Đăk Hà cũ) và Đăk Pxi từ 1/7/2025, có 10 thôn — khác xã Đăk Long của Đăk Glei cũ.", "Mật độ tính từ draft khoảng 34 người/km²; DTTS chiếm hơn 92% với 17 thành phần dân tộc.", "Năm 2025 giá trị sản phẩm ước 798 tỷ đồng, thu nhập bình quân gần 48 triệu đồng/người/năm.", "Hộ nghèo còn 72 hộ (3,48%), mục tiêu giảm 100% hộ nghèo đến 2030.", "7/10 thôn bảo vệ rừng nhận chi trả dịch vụ môi trường rừng, năm 2025 được chi 4,69 tỷ đồng."]'::jsonb),
  ('dak-ro-wa', 'Xã Đăk Rơ Wa có gì?', '["Đăk Rơ Wa hợp nhất Hòa Bình, Chư Hreng, Đăk Blà, Đăk Rơ Wa từ 1/7/2025; thôn tinh gọn từ 28 xuống 14 năm 2026.", "Mật độ tính từ draft khoảng 160 người/km², cao nhất nhóm C; DTTS chiếm 59,46%.", "Hộ nghèo giảm xuống 63 hộ (1,07%), thu nhập bình quân 53 triệu đồng/người/năm.", "Sinh kế giảm nghèo nổi bật là bò sinh sản và chuyển sang mắc ca, cây ăn quả.", "Làng cổ Ba Na Kon Jơ Dri giữ nhà rông từ 1977, Kon Kơ Tu có nhà sàn cổ bên sông Đăk Bla."]'::jsonb),
  ('dak-rve', 'Xã Đăk Rve có gì?', '["Đăk Rve hợp nhất thị trấn Đăk Rve và xã Đăk Pne từ 1/7/2025; thôn sắp xếp từ 11 xuống 9 năm 2026.", "Mật độ tính từ draft khoảng 39 người/km²; DTTS chiếm 61,6%, chủ yếu Ba Na, Xơ Đăng, Hrê.", "Đất nông nghiệp chiếm 95,96% diện tích, thu nhập bình quân khoảng 46,85 triệu đồng/người/năm.", "Xã có 2 thủy điện Đăk Pô Ne và Đăk Pô Ne 2AB, tổng công suất 8,7 MW.", "Nông thôn mới đạt 13/19 tiêu chí năm 2025, có 4 sản phẩm OCOP 3 sao."]'::jsonb),
  ('dak-sao', 'Xã Đăk Sao có gì?', '["Đăk Sao hợp nhất Đăk Sao cũ và Đăk Na từ 1/7/2025, trụ sở HCC tại thôn Đăk Riếp 2.", "Mật độ tính từ draft khoảng 39 người/km², thưa nhất nhóm D; người Xơ Đăng gần 98%.", "Cà phê 349,2 ha, cao su 95,3 ha, sâm Ngọc Linh 8,45 ha đến 30/9/2026.", "Hộ nghèo còn 10,4% năm 2025, dự kiến 6,59% cuối 2026 theo chuẩn cũ.", "Xã có 2 trường mầm non, 2 trường TH-THCS và 1 trạm y tế."]'::jsonb),
  ('dak-to', 'Xã Đăk Tô có gì?', '["Đăk Tô hợp nhất thị trấn Đăk Tô, Tân Cảnh, Pô Kô, Diên Bình từ 1/7/2025.", "Mật độ tính từ draft khoảng 161 người/km², 19 dân tộc, DTTS hơn 38%, Quốc lộ 14 qua xã khoảng 20 km.", "Cao su 4.861 ha, cà phê 2.093 ha năm 2025; 2 cụm công nghiệp 24/4 và phía Tây.", "Thu nhập bình quân 2025 đạt 72 triệu đồng theo báo cáo xã; hộ nghèo còn 1,57% cuối 2025.", "Chiến thắng Đăk Tô – Tân Cảnh 24/4/1972, điểm cao 1015 và 1049 là di tích quốc gia đặc biệt."]'::jsonb),
  ('dak-to-kan', 'Xã Đăk Tờ Kan có gì?', '["Đăk Tờ Kan hợp nhất Đăk Rơ Ông và Đăk Tờ Kan cũ từ 1/7/2025, HCC tại thôn Măng Lỡ.", "Mật độ tính từ draft khoảng 68 người/km²; người Xơ Đăng chiếm 99,16%.", "Địa hình đồi núi dốc, chia cắt mạnh, là xã vùng sâu vùng xa.", "Hơn 300 ha cà phê, hơn 200 ha cao su; thu nhập 2025 ước 34,5 triệu đồng/người.", "Hộ nghèo 191 hộ (10,68%), mục tiêu giảm 65 hộ trong 2026."]'::jsonb),
  ('dak-ui', 'Xã Đăk Ui có gì?', '["Đăk Ui hợp nhất Đăk Ngọk và Đăk Ui cũ từ 1/7/2025, nay có 7 thôn.", "Mật độ tính từ draft khoảng 91 người/km², phần lớn dân là đồng bào DTTS.", "Gieo trồng 5.308 ha năm 2025, chủ lực cà phê và lúa nước; rừng và đất lâm nghiệp 8.754 ha.", "Còn 40 hộ nghèo, 74 hộ cận nghèo; thu nhập 2025 là 58,5 triệu đồng theo báo cáo xã.", "Làng Đăk Kơ Đêm của người Xơ Đăng Tơ Đrá giữ cây nêu, nhà rông, cồng chiêng dịp Tết."]'::jsonb),
  ('ia-chim', 'Xã Ia Chim có gì?', '["Ia Chim hợp nhất Đoàn Kết, Đăk Năng, Ia Chim cũ từ 1/7/2025, nay có 12 thôn.", "Mật độ tính từ draft khoảng 183 người/km², cao nhất nhóm D; DTTS khoảng 59-60%.", "Cao su 3.610 ha, cà phê 1.299 ha, 7 hợp tác xã và 11 sản phẩm OCOP.", "Thu nhập bình quân 2024 đạt 55 triệu đồng/người; tháng 6/2026 còn 12 hộ nghèo.", "Văn hóa Gia Rai-Ba Na nổi bật với lễ hội mừng lúa mới, cồng chiêng, múa xoang, nghề dệt."]'::jsonb),
  ('ia-dal', 'Xã Ia Đal có gì?', '["Ia Đal giữ nguyên, không sáp nhập theo NQ 1677, có 11 thôn, trụ sở tại thôn Ia Đal.", "Xã ở cực Tây tỉnh, giáp Campuchia, mật độ tính từ draft khoảng 23 người/km².", "Cao su hơn 9.197 ha là cây chủ lực, có nhà máy chế biến mủ trên địa bàn.", "Thu nhập bình quân 50 triệu đồng/năm, hộ nghèo còn 4,22%.", "Xã đạt chuẩn nông thôn mới cuối 2023, cửa khẩu phụ Hồ Le đang được đầu tư."]'::jsonb),
  ('ia-toi', 'Xã Ia Tơi có gì?', '["Ia Tơi hợp nhất Ia Dom và Ia Tơi từ 1/7/2025, có 10 thôn.", "Diện tích 762,1 km² rộng nhất tỉnh, mật độ tính khoảng 9,5 người/km².", "Biên giới Campuchia hơn 35 km, hai sông chính Sa Thầy và Sê San.", "Cao su 14.000 ha là cây chủ lực; thu nhập bình quân 52 triệu đồng/năm, hộ nghèo 3,8%.", "Thủy điện Sê San 3A, Sê San 4 trên địa bàn, lòng hồ hướng tới du lịch sinh thái."]'::jsonb),
  ('kon-braih', 'Xã Kon Braih có gì?', '["Kon Braih hợp nhất Đăk Tờ Re, Đăk Ruồng, Tân Lập từ 1/7/2025, trung tâm tại thôn 1.", "Dân số draft 18.373 người đông nhất nhóm E, DTTS khoảng 64%.", "Quốc lộ 24 qua xã; giá trị sản xuất 2025 đạt 1.134,47 tỷ đồng, thu nhập 55,79 triệu đồng/người.", "Cây chủ lực cao su, cà phê, mắc ca, cây ăn quả; có 7 OCOP 3 sao theo báo cáo xã 2025.", "Văn hóa Xơ Đăng ở làng Kon Bưu và Lễ Ét Đông Bahnar Giơ Lâng là điểm nhấn."]'::jsonb),
  ('kon-dao', 'Xã Kon Đào có gì?', '["Kon Đào hợp nhất Văn Lem, Đăk Trăm, Kon Đào từ 1/7/2025, từ 19 thôn còn 10 thôn năm 2026.", "Mật độ tính từ draft khoảng 103 người/km², cao nhất nhóm E; DTTS khoảng 75-80%.", "Cây lâu năm 2.724 ha với cao su, cà phê, mắc ca là chủ lực.", "Hộ nghèo 2025 còn 10,85%, mục tiêu 2030 thu nhập 95 triệu đồng/người và đạt chuẩn NTM.", "Lễ hội Lúa non, Mừng lúa mới Xơ Đăng và suối nước nóng là điểm nhấn văn hóa-du lịch."]'::jsonb),
  ('kon-plong', 'Xã Kon Plông có gì?', '["Kon Plông hợp nhất Ngọk Tem, Hiếu, Pờ Ê từ 1/7/2025 — không gồm Măng Đen.", "Diện tích 556,8 km², mật độ tính khoảng 17 người/km², khoảng 80% rừng tự nhiên.", "Dân chủ yếu Mơ Nâm, Ca Dong; hộ nghèo 8,19%, thu nhập 43,7 triệu đồng/người/năm.", "Quốc lộ 24, đường Trường Sơn Đông và đèo Vi Ô Lắc qua xã.", "Ba điểm du lịch cộng đồng-sinh thái mở năm 2026, mục tiêu 1 triệu lượt khách/năm vào 2030."]'::jsonb),
  ('mang-but', 'Xã Măng Bút có gì?', '["Măng Bút hợp nhất Đăk Nên, Đăk Ring, Măng Bút từ 1/7/2025, trụ sở HCC tại thôn Vác Y Nhông.", "Mật độ tính từ draft khoảng 22 người/km²; DTTS chiếm 95,5%.", "Hộ nghèo cuối 2025 còn 13,73%.", "Cà phê xứ lạnh 99 ha và gạo đỏ OCOP 3 sao trên khoảng 150 ha là hai sản phẩm chủ lực.", "Tỉnh lộ 676 Măng Đen–Măng Bút đang nâng cấp, xã còn 12 thôn lõm sóng."]'::jsonb),
  ('mang-den', 'Xã Măng Đen có gì?', '["Măng Đen hợp nhất thị trấn Măng Đen, Măng Cành, Đăk Tăng từ 1/7/2025.", "Cao nguyên 1.000-1.200 m, khí hậu mát quanh năm, Quốc lộ 24 chạy qua.", "Mật độ tính từ draft khoảng 24 người/km²; DTTS trên 72-80% tùy mốc.", "Du lịch là ngành kinh tế trọng điểm, trên 1,3 triệu lượt khách, 170 cơ sở lưu trú.", "Cà phê Arabica 720 ha, trên 40 OCOP, mục tiêu Khu du lịch Quốc gia năm 2030."]'::jsonb),
  ('mang-ri', 'Xã Măng Ri có gì?', '["Măng Ri hợp nhất 5 xã cũ từ 1/7/2025, trụ sở tại thôn Tân Ba.", "Độ cao 1.200-1.500 m, mật độ tính từ draft khoảng 22 người/km².", "Người Xơ Đăng chiếm 95-98% dân số.", "Sâm Ngọc Linh và dược liệu dưới tán rừng là kinh tế chủ lực, kèm cà phê xứ lạnh.", "Lễ hội sâm Ngọc Linh tháng 10/2026 đón hơn 8.000 lượt khách."]'::jsonb),
  ('mo-rai', 'Xã Mô Rai có gì?', '["Mô Rai không sáp nhập, giữ nguyên, HCC tại làng Kđin.", "Rộng 583,92 km², mật độ tính từ draft khoảng 11 người/km², giáp Campuchia phía Tây.", "Có 3 thôn, 7 làng; DTTS 71,5-74,65% tùy mốc.", "Người Rơ Măm rất ít người sống chủ yếu làng Le.", "Cao su Đoàn KT-QP 78 hơn 3.219 ha tạo việc làm cho hơn 1.300 người, xã đạt 14/19 tiêu chí NTM."]'::jsonb),
  ('ngoc-linh', 'Xã Ngọc Linh có gì?', '["Ngọc Linh hợp nhất Mường Hoong và Ngọc Linh cũ từ 1/7/2025, trụ sở tại thôn Làng Mới.", "Diện tích 180,35 km² nhỏ nhất nhóm F, mật độ tính từ draft khoảng 36 người/km².", "DTTS chiếm 97,4%, chủ yếu người Xơ Đăng.", "Định hướng địa bàn trọng điểm dược liệu, thêm 290 ha dược liệu đến 2030, gồm 70 ha sâm Ngọc Linh.", "Tên xã gắn khối núi Ngọc Linh và sâm Ngọc Linh, nhưng đỉnh cao nhất thuộc địa phận Đà Nẵng."]'::jsonb),
  ('ngok-bay', 'Xã Ngọk Bay có gì?', '["Ngọk Bay hợp nhất Kroong, Vinh Quang, Ngọk Bay cũ từ 1/7/2025, nay 15 thôn.", "Mật độ tính từ draft khoảng 377 người/km², cao nhất nhóm G.", "Đồng bào DTTS trên 54%, chủ yếu Ba Na; hộ nghèo chỉ 0,55% năm 2025.", "Thu ngân sách 9 tháng 2026 ước 37,109 tỷ đồng, vượt dự toán.", "Điểm du lịch A Biu ở Plei Klech giữ nhà rông, cồng chiêng Ba Na, OCOP 3 sao từ 2021."]'::jsonb),
  ('ngok-reo', 'Xã Ngọk Réo có gì?', '["Ngọk Réo hợp nhất Ngọk Wang và Ngọk Réo cũ từ 1/7/2025, nay 9 thôn.", "Mật độ tính từ draft khoảng 70 người/km²; DTTS trên 89% theo báo.", "Giá trị sản xuất 2025 ước 540,06 tỷ đồng, nông-lâm-thủy sản trên 76%.", "Cao su 3.433 ha và cà phê 1.701 ha là cây chủ lực; hộ nghèo còn 0,86%.", "Suối Đăk Lôi ở Kon Jong là điểm du lịch cộng đồng Xơ Đăng với cồng chiêng, rượu cần, OCOP."]'::jsonb),
  ('ngok-tu', 'Xã Ngọk Tụ có gì?', '["Ngọk Tụ hợp nhất Đăk Rơ Nga và Ngọk Tụ cũ từ 1/7/2025, nay 7 thôn.", "Mật độ tính từ draft khoảng 53 người/km²; xã khu vực III, DTTS trên 93%.", "Hộ nghèo 12,95% đầu 2026, cao nhất nhóm G; thu nhập khoảng 40 triệu đồng/người/năm.", "Sinh kế chuyển từ sắn sang cà phê, cao su, mắc ca; Đăk Tăng là thôn Xơ Đăng điển hình.", "Rượu thốt nốt Đoak từ cây long ta vea là nét văn hóa Xơ Đăng phía Bắc xã."]'::jsonb),
  ('ro-koi', 'Xã Rờ Kơi có gì?', '["Rờ Kơi giữ nguyên, không sáp nhập từ 1/7/2025, có 6 thôn, trụ sở tại thôn Rờ Kơi.", "Diện tích 298,29 km² lớn nhất nhóm G, mật độ tính khoảng 21 người/km².", "Xã biên giới giáp Campuchia với 8 cột mốc; độ dài biên nguồn ghi hơn 8 km và hơn 11 km.", "DTTS khoảng 92%, chủ yếu người Hà Lăng; hộ nghèo còn khoảng 1,33%.", "Đồi Charlie (cao điểm 1015) và trường nội trú liên cấp gần 217 tỷ đồng là hai điểm nhấn."]'::jsonb),
  ('sa-binh', 'Xã Sa Bình có gì?', '["Sa Bình hợp nhất Sa Nghĩa, Hơ Moong, Sa Bình cũ từ 1/7/2025, nay 10 thôn.", "Mật độ tính từ draft khoảng 119 người/km²; DTTS khoảng 67-68%.", "Cây lâu năm khoảng 5.189 ha, chủ lực cà phê, cao su, mắc ca ven lòng hồ Ia Ly, Plei Krông.", "Thu nhập bình quân 52,72 triệu đồng/người/năm, còn 31 hộ nghèo cuối 2025.", "Mục tiêu đạt chuẩn xã nông thôn mới năm 2028; 85,64% hồ sơ HCC nộp trực tuyến."]'::jsonb),
  ('sa-loong', 'Xã Sa Loong có gì?', '["Sa Loong hợp nhất Đăk Kan và Sa Loong cũ từ 1/7/2025, có 11 thôn, Trung tâm HCC tại thôn Tân Bình.", "Xã giáp Campuchia ở phía Tây, Bun Ngai là thôn biên giới; chiều dài biên giới còn lệch 16,5/17,8 km giữa nguồn.", "Mật độ tính từ draft khoảng 46 người/km², 15 dân tộc cùng sinh sống.", "Cà phê 2.595 ha và cao su 5.379 ha là cây chủ lực, thu nhập 2025 đạt 62,75 triệu đồng/người.", "Xã có 4 OCOP 3 sao, NTM đạt 4/10 tiêu chí, phấn đấu đạt chuẩn năm 2029."]'::jsonb),
  ('sa-thay', 'Xã Sa Thầy có gì?', '["Sa Thầy hợp nhất thị trấn Sa Thầy, Sa Sơn, Sa Nhơn từ 1/7/2025, Trung tâm HCC tại 02 Nguyễn Văn Cừ, thôn 2.", "Mật độ tính từ draft khoảng 145 người/km², cao nhất nhóm H; DTTS chiếm 45%.", "Giá trị sản xuất 2025 đạt 2.976 tỷ đồng, công nghiệp-xây dựng chiếm 57,25%, thu nhập 66 triệu đồng/người.", "Xã có 59 doanh nghiệp, 642 hộ kinh doanh, 10 OCOP 3 sao và đã đạt chuẩn nông thôn mới.", "Hộ nghèo 2025 chỉ 38 hộ (0,74%), định hướng đô thị loại IV và du lịch cộng đồng nối Vườn quốc gia Chư Mom Ray."]'::jsonb),
  ('tu-mo-rong', 'Xã Tu Mơ Rông có gì?', '["Tu Mơ Rông hợp nhất Đăk Hà và Tu Mơ Rông cũ từ 1/7/2025 — chỉ một phần huyện Tu Mơ Rông cũ, có 17 thôn nhỏ.", "Địa hình núi cao từ khoảng 1.000 m, mật độ tính từ draft khoảng 44 người/km², trên 95% là người Xơ Đăng.", "Hộ nghèo 2025 còn 215 hộ (16,18%), ngân sách tự cân đối chỉ 0,13%.", "Cà phê xứ lạnh là chủ lực, sâm Ngọc Linh 15,46 ha và dược liệu khác khoảng 317 ha, 6 OCOP 3 sao.", "Nhà rông, cồng chiêng, múa xoang là bản sắc Xơ Đăng; quy hoạch 2050 hướng tới dược liệu, cà phê xứ lạnh, du lịch sinh thái."]'::jsonb),
  ('xop', 'Xã Xốp có gì?', '["Xốp hợp nhất Đăk Choong và Xốp cũ từ 1/7/2025, giáp cả thành phố Đà Nẵng, Trung tâm HCC tại thôn Mô Mam.", "Mật độ tính từ draft khoảng 25 người/km², thấp nhất nhóm H; DTTS hơn 93%, đa số Gié-Triêng và Xơ Đăng.", "Thu nhập 34,5 triệu đồng/người/năm, nghèo đa chiều 12,41%, NTM đạt 14/19 tiêu chí, xã chưa có chợ.", "Cà phê, mắc ca, sâm Ngọc Linh là hướng chuyên canh; 3 OCOP 3 sao về cà phê và mắc ca.", "Làng Xốp Dùi là nguyên mẫu làng Xô Man trong “Rừng xà nu”, gắn Ngục Đăk Glei và Khu bảo tồn Ngọc Linh."]'::jsonb),
  ('ya-ly', 'Xã Ya Ly có gì?', '["Ya Ly hợp nhất Ya Xiêr, Ya Tăng, Ya Ly cũ từ 1/7/2025, giáp tỉnh Gia Lai ở phía Nam, Trung tâm HCC tại thôn Ya De.", "Mật độ tính từ draft khoảng 40 người/km², đồng bào DTTS chiếm hơn 83%.", "Che phủ rừng 39,35%, đất sản xuất nông nghiệp 12.672 ha.", "Cây chủ lực là cao su, cà phê, sắn, cây ăn trái, mắc ca; thu nhập 46,3 triệu đồng/người, hộ nghèo 3,73% cuối 2024.", "Xã có 3 làng đạt chuẩn thôn NTM vùng DTTS và gắn với thủy điện Sê San 3 (260 MW, số cần đối chiếu nguồn chính thống)."]'::jsonb)
),
upserted as (
  insert into profiles (location_id, version, title, five_things_to_remember, updated_at)
  select l.id, 1, src.title, src.five, now()
  from src join locations l on l.slug = src.slug
  on conflict (location_id, version) do update
    set title = excluded.title,
        five_things_to_remember = excluded.five_things_to_remember,
        updated_at = now()
  returning id, location_id
)
insert into update_history (entity_table, entity_id, action, actor, new_value)
select 'profiles', u.id, 'approve_cum3_kon_tum_cu', 'admin:baoceoai@gmail.com',
       jsonb_build_object('cluster','cum3-kon-tum-cu','slug',l.slug,
                          'note','5 dieu can nho, Bao duyet 17/12/2026')
from upserted u join locations l on l.id = u.location_id
where not exists (select 1 from update_history h
                  where h.entity_table = 'profiles' and h.entity_id = u.id
                    and h.action = 'approve_cum3_kon_tum_cu');

-- Kiểm chứng trong cùng giao dịch (kỳ vọng: cụm 3 approved = 547 + 80 = 627;
-- profiles cụm 3 = 40; facts draft cấp xã còn lại = 0, hoàn chỉnh 96/96 đơn vị).
select 'cum3_approved' as muc, count(*) as so_luong
from facts f join locations l on l.id = f.location_id
where l.slug in (select slug from cum3_slugs) and f.status = 'approved'
union all
select 'cum3_profiles', count(*)
from profiles p join locations l on l.id = p.location_id
where l.slug in (select slug from cum3_slugs)
union all
select 'draft_con_lai', count(*)
from facts f join locations l on l.id = f.location_id
where l.level = 'commune' and f.status = 'draft';

commit;
