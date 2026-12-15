-- CHÚNG TA CÓ GÌ? — Duyệt công bố cụm 1 ven biển phía Đông (21 xã/phường/đặc khu)
-- Bảo duyệt mẫu Đông Sơn và nói "đưa lên đi" tối 15/12/2026.
-- THỨ TỰ CHẠY: (1) 01-seed-96-xa-phuong-dot1.sql (đã chạy), (2) 02-seed-cum1-ven-bien-draft.sql,
--              (3) file này 03-duyet-cum1-ven-bien.sql. KHÔNG cần chạy riêng 02-sua-moc-dan-so-96-xa.sql
--              (đã gộp bước sửa mốc vào mục 1 dưới đây).
-- Phạm vi: duyệt 289 facts cụm 1 (giữ nguyên P2/P3 đề xuất) + diện tích/dân số draft P3 của đúng 21 xã cụm 1
--          + chèn "5 điều cần nhớ" 21 xã vào profiles. KHÔNG duyệt 75 xã còn lại, KHÔNG đụng P1 tỉnh.
-- Idempotent: chạy lại không duyệt trùng, không ghi trùng lịch sử, profiles cập nhật về đúng bản đã duyệt.
begin;

-- Danh sách 21 slug cụm 1 dùng chung cho các bước dưới (bảng tạm, tự xóa khi hết phiên)
create temp table cum1_slugs (slug text primary key) on commit drop;
insert into cum1_slugs values ('dong-son'), ('binh-son'), ('van-tuong'), ('tho-phong'), ('binh-minh'), ('tinh-khe'), ('an-phu'), ('truong-quang-trong'), ('cam-thanh'), ('nghia-lo'), ('son-tinh'), ('tu-nghia'), ('ve-giang'), ('mo-duc'), ('long-phung'), ('lan-phong'), ('khanh-cuong'), ('duc-pho'), ('tra-cau'), ('sa-huynh'), ('ly-son');

-- 1) Sửa mốc dân số 96 xã: period_label '2025' -> '31/12/2024' (gộp từ 02-sua-moc-dan-so-96-xa.sql)
--    Căn cứ Công văn 2896/BNV-CQĐP ngày 27/5/2025 (qua nguồn dẫn): dân số tính đến 31/12/2024.
--    Chỉ sửa facts draft/P3 indicator='population' cấp commune; không tự nó duyệt/công khai xã nào.
with fixed as (
  update facts f
  set period_label = '31/12/2024',
      value_text = replace(f.value_text, 'Quy mô dân số năm 2025 là', 'Quy mô dân số tính đến 31/12/2024 là'),
      updated_at = now()
  from locations l
  where f.location_id = l.id
    and l.level = 'commune'
    and f.indicator = 'population'
    and f.status = 'draft'
    and f.level = 'P3'
    and f.period_label = '2025'
  returning f.id
)
insert into update_history (entity_table, entity_id, action, actor, old_value, new_value)
select 'facts', fixed.id, 'fix_population_period', 'admin:baoceoai@gmail.com',
       '{"period_label":"2025"}'::jsonb,
       '{"period_label":"31/12/2024","note":"Theo Cong van 2896/BNV-CQDP; duyet cum 1 ven bien 15/12/2026"}'::jsonb
from fixed
where not exists (select 1 from update_history h
                  where h.entity_table = 'facts' and h.entity_id = fixed.id
                    and h.action = 'fix_population_period');

-- 2a) Duyệt 289 facts cụm 1: nhận diện đúng các fact do seed cụm 1 chèn
--     (update_history action='insert_cum1_ven_bien_draft'), giữ nguyên level P2/P3 đề xuất.
with approved as (
  update facts f
  set status = 'approved', updated_at = now()
  from locations l
  where f.location_id = l.id
    and l.slug in (select slug from cum1_slugs)
    and f.status = 'draft'
    and f.is_p1_locked = false
    and exists (select 1 from update_history h
                where h.entity_table = 'facts' and h.entity_id = f.id
                  and h.action = 'insert_cum1_ven_bien_draft')
  returning f.id, f.indicator, f.level, l.slug
)
insert into update_history (entity_table, entity_id, action, actor, old_value, new_value)
select 'facts', a.id, 'approve_cum1_ven_bien', 'admin:baoceoai@gmail.com',
       '{"status":"draft"}'::jsonb,
       jsonb_build_object('status','approved','level',a.level::text,'indicator',a.indicator,
                          'slug',a.slug,'cluster','cum1-ven-bien',
                          'note','Bao duyet mau Dong Son, dua len 15/12/2026')
from approved a
where not exists (select 1 from update_history h
                  where h.entity_table = 'facts' and h.entity_id = a.id
                    and h.action = 'approve_cum1_ven_bien');

-- 2b) Duyệt diện tích + dân số draft (P3, nguồn thứ cấp dẫn Công văn 2896/BNV-CQĐP,
--     chưa đối chiếu văn bản gốc) của đúng 21 xã cụm 1 để hồ sơ có số cơ bản.
--     Dân số lúc này đã mang mốc 31/12/2024 nhờ bước 1; diện tích giữ mốc 2025.
with approved as (
  update facts f
  set status = 'approved', updated_at = now()
  from locations l
  where f.location_id = l.id
    and l.slug in (select slug from cum1_slugs)
    and f.status = 'draft'
    and f.level = 'P3'
    and f.is_p1_locked = false
    and f.indicator in ('area_km2', 'population')
  returning f.id, f.indicator, l.slug
)
insert into update_history (entity_table, entity_id, action, actor, old_value, new_value)
select 'facts', a.id, 'approve_cum1_ven_bien', 'admin:baoceoai@gmail.com',
       '{"status":"draft"}'::jsonb,
       jsonb_build_object('status','approved','level','P3','indicator',a.indicator,
                          'slug',a.slug,'cluster','cum1-ven-bien',
                          'note','Nguon thu cap dan Cong van 2896/BNV-CQDP, chua doi chieu van ban goc')
from approved a
where not exists (select 1 from update_history h
                  where h.entity_table = 'facts' and h.entity_id = a.id
                    and h.action = 'approve_cum1_ven_bien');

-- 3) Chèn "5 điều cần nhớ" của 21 xã vào profiles (schema: location_id, version, title,
--    five_things_to_remember jsonb, unique(location_id, version)).
--    Đã có profile version 1 thì cập nhật về đúng bản Bảo duyệt; chưa có thì chèn mới.
with src(slug, title, five) as (values
  ('dong-son', 'Xã Đông Sơn có gì?', '["Đông Sơn hợp nhất 5 xã ven biển Bình Hiệp, Bình Thanh, Bình Tân Phú, Bình Châu, Tịnh Hòa từ 1/7/2025.", "Xã giáp biển Đông ở phía Đông và phía Nam, phía Bắc giáp Vạn Tường và Bình Sơn.", "Cảng cá Tịnh Hòa đang nâng cấp 460 tỷ đồng, hướng cảng loại 1 cho hơn 1.000 tàu neo trú.", "Cảng Sa Kỳ và Bình Châu là cảng cá loại III; Sa Kỳ cũng là cửa ngõ đi Lý Sơn.", "Mũi Ba Làng An với hải đăng và đá núi lửa là danh thắng được bảo vệ từ 1993."]'::jsonb),
  ('binh-son', 'Xã Bình Sơn có gì?', '["Bình Sơn gồm Châu Ổ và 6 xã cũ, là trung tâm hành chính cũ của huyện Bình Sơn.", "Mật độ tính từ draft khoảng 890 người/km², cao nhất nhóm A.", "Quốc lộ 1 và cầu Châu Ổ qua sông Trà Bồng chạy qua xã.", "Nghề gốm Mỹ Thiện là di sản văn hóa phi vật thể quốc gia từ 2025.", "Xã đặt mục tiêu đô thị loại III vào 2028, hiện có 2 cụm công nghiệp hoạt động."]'::jsonb),
  ('van-tuong', 'Xã Vạn Tường có gì?', '["Vạn Tường hợp nhất 6 xã ven biển Bình Thuận, Bình Đông, Bình Trị, Bình Hải, Bình Hòa, Bình Phước.", "Xã giáp biển Đông ở phía Đông và phía Bắc.", "Đây là vùng lõi KKT Dung Quất với lọc dầu, thép Hòa Phát và cảng nước sâu.", "Tổng giá trị sản xuất 2025 ước trên 5.000 tỷ đồng.", "Chiến thắng Vạn Tường 18/8/1965 là di tích lịch sử quốc gia từ 1982."]'::jsonb),
  ('tho-phong', 'Xã Thọ Phong có gì?', '["Thọ Phong ghép từ Tịnh Phong và Tịnh Thọ, tên xã giữ cả hai địa danh cũ.", "Xã không giáp biển, giáp Đông Sơn ở phía Đông/Bắc và phường Trương Quang Trọng ở phía Nam.", "VSIP 1 quy hoạch 660 ha ngay trên địa bàn xã.", "VSIP 1 đã thu hút 44 dự án, gần 1,5 tỷ USD FDI, khoảng 40.000 việc làm.", "VSIP II hơn 497 ha đã động thổ tháng 3/2025."]'::jsonb),
  ('binh-minh', 'Xã Bình Minh có gì?', '["Bình Minh hợp nhất Bình Minh, Bình An, Bình Khương từ 1/7/2025.", "Xã giáp TP Đà Nẵng ở phía Bắc và Bình Sơn ở phía Đông, không giáp biển.", "Diện tích 128,6 km² lớn nhất nhóm A nhưng mật độ tính chỉ khoảng 153 người/km².", "Sản phẩm chủ lực là keo, lúa, đậu, ngô và chăn nuôi bò, heo, gà.", "Xã có 2 OCOP 3 sao: bánh tráng gạo Kim Ngọc và ốc nhồi ống nứa Hoàng Lê."]'::jsonb),
  ('tinh-khe', 'Xã Tịnh Khê có gì?', '["Tịnh Khê là xã ven biển Đông Bắc Quảng Ngãi, hợp nhất từ 5 xã cũ, hoạt động từ 01/7/2025.", "Bãi biển Mỹ Khê và rừng dừa nước sông Kinh Giang là cảnh quan tiêu biểu.", "Khu chứng tích Sơn Mỹ là địa chỉ tưởng niệm, giáo dục lịch sử gắn với vụ thảm sát Mỹ Lai.", "Kinh tế dựa vào nông nghiệp, khai thác/nuôi trồng thủy sản và du lịch biển đang phát triển.", "Làng Mỹ Khê xưa có truyền thống khoa cử, gắn với Trương Đăng Quế và Trương Định."]'::jsonb),
  ('an-phu', 'Xã An Phú có gì?', '["An Phú là xã ven biển hợp nhất từ Nghĩa Hà, Nghĩa Dõng, Nghĩa Dũng và An Phú cũ.", "Nông–lâm–thủy sản chiếm hơn nửa cơ cấu kinh tế, với đội tàu cá hơn một nghìn chiếc.", "Cầu Cổ Lũy và đường ven biển Dung Quất–Sa Huỳnh là hạ tầng động lực.", "Làng hoa lay ơn Nghĩa Hà là nét đặc trưng mỗi dịp Tết.", "Lễ hội Don An Phú quảng bá ẩm thực don và sản phẩm OCOP địa phương."]'::jsonb),
  ('truong-quang-trong', 'Phường Trương Quang Trọng có gì?', '["Trương Quang Trọng hợp nhất từ phường cũ cùng tên và ba xã Tịnh Ấn Tây, Tịnh Ấn Đông, Tịnh An.", "Phường nằm bắc sông Trà Khúc, có Quốc lộ 1A và ba cầu lớn qua sông.", "Công nghiệp–xây dựng chiếm hơn nửa cơ cấu kinh tế năm 2025.", "Chùa Thiên Ấn trên núi Thiên Ấn là di tích lịch sử cấp quốc gia.", "Mộ Huỳnh Thúc Kháng nằm phía Tây Nam chùa Thiên Ấn."]'::jsonb),
  ('cam-thanh', 'Phường Cẩm Thành có gì?', '["Cẩm Thành hợp nhất từ bốn phường trung tâm của thành phố Quảng Ngãi cũ.", "Đây là phường trung tâm hành chính, thương mại và dịch vụ của tỉnh.", "Dịch vụ chiếm hơn 70% cơ cấu kinh tế năm 2025.", "Mật độ dân số khoảng 7.692 người/km², cao nhất trong sáu đơn vị nhóm B.", "Tên phường gợi nhớ thành cổ Quảng Ngãi xưa, còn gọi là Cẩm thành."]'::jsonb),
  ('nghia-lo', 'Phường Nghĩa Lộ có gì?', '["Nghĩa Lộ hợp nhất từ Lê Hồng Phong, Trần Phú, Quảng Phú và Nghĩa Lộ cũ.", "Dân cư chủ yếu là người Kinh, sống bằng thương mại, dịch vụ và tiểu thủ công nghiệp.", "Công nghiệp–xây dựng và dịch vụ cùng chiếm gần toàn bộ cơ cấu kinh tế.", "Bờ Nam sông Trà Khúc có phố đêm Sông Trà thí điểm từ 2026.", "Phường có 25 sản phẩm OCOP 3 sao và 1 sản phẩm OCOP 5 sao."]'::jsonb),
  ('son-tinh', 'Xã Sơn Tịnh có gì?', '["Sơn Tịnh hợp nhất từ thị trấn Tịnh Hà và hai xã Tịnh Bình, Tịnh Sơn.", "Đây là đơn vị rộng nhất nhóm B nhưng mật độ dân số thấp nhất nhóm.", "Tịnh Hà cũ ở bờ Bắc sông Trà Khúc là hạt nhân đô thị mới Sơn Tịnh.", "Địa bàn gắn với di tích Chiến thắng Ba Gia và Điểm cao 62 – Đông Giáp.", "Nuôi cá lồng trên sông Trà Khúc và sản phẩm OCOP là sinh kế đáng chú ý."]'::jsonb),
  ('tu-nghia', 'Xã Tư Nghĩa có gì?', '["Xã mới từ thị trấn La Hà + Nghĩa Trung, Nghĩa Thương, Nghĩa Hòa, hoạt động từ 01/7/2025.", "Dân đông, mật độ khoảng 1.411 người/km² (tính từ số 31/12/2024).", "Công nghiệp – xây dựng là ngành lớn nhất (46,76%), với cụm công nghiệp La Hà 18 doanh nghiệp.", "Thu Xà là phố cảng cổ: chùa Ông (di tích quốc gia 1993), khu lưu niệm Bích Khê, kẹo gương.", "Mục tiêu đến 2030 trở thành phường."]'::jsonb),
  ('ve-giang', 'Xã Vệ Giang có gì?', '["Xã mới từ thị trấn Sông Vệ + Nghĩa Hiệp, Nghĩa Phương, từ 01/7/2025; sông Vệ là ranh giới phía Đông – Nam với Long Phụng.", "Mật độ dân số cao nhất nhóm C: khoảng 1.598 người/km² (tính từ số 31/12/2024).", "Làng hoa Nghĩa Hiệp khoảng 30 ha, trên 500 hộ, nhãn hiệu hoa được cấp năm 2023.", "Nghề truyền thống: hoa – cây cảnh, mộc mỹ nghệ (khoảng 150 hộ), bún bánh.", "Định hướng thương mại – dịch vụ làm động lực, phấn đấu lên phường vào 2030."]'::jsonb),
  ('mo-duc', 'Xã Mộ Đức có gì?', '["Xã mới từ thị trấn Mộ Đức + Đức Hòa, Đức Phú, Đức Tân, từ 01/7/2025; diện tích lớn nhất nhóm C (76,17 km²) nhưng mật độ thấp nhất (khoảng 471 người/km², tính).", "Đồng bằng ven biển, phía Tây có núi; sông Thoa chảy qua gắn cây đa di sản.", "Kinh tế 2025: tổng giá trị sản phẩm hơn 1.491 tỷ đồng, thương mại – dịch vụ chiếm 39,04%, thu nhập bình quân 56 triệu đồng/người/năm.", "Quê hương Thủ tướng Phạm Văn Đồng, có khu lưu niệm của ông.", "Lễ hội ngày mùa, lễ hội úp nơm và các điểm Hố Vực, Đồng Kén gắn du lịch nông thôn."]'::jsonb),
  ('long-phung', 'Xã Long Phụng có gì?', '["Xã ven biển từ Thắng Lợi + Đức Nhuận + Đức Hiệp, từ 01/7/2025, bờ biển dài 7,4 km.", "Mật độ khoảng 1.107 người/km² (tính từ số 31/12/2024).", "Nghề biển lâu đời: 113 tàu thuyền, khai thác hơn 2.000 tấn hải sản năm 2025.", "Nước mắm Đức Lợi là làng nghề truyền thống; xã có 20 sản phẩm OCOP.", "Lễ hội cầu ngư đầu xuân với hát bả trạo là nét văn hóa biển tiêu biểu."]'::jsonb),
  ('lan-phong', 'Xã Lân Phong có gì?', '["Xã ven biển từ Đức Phong + Đức Lân, từ 01/7/2025, phía Đông giáp Biển Đông.", "Mật độ khoảng 634 người/km² (tính từ số 31/12/2024).", "Tiểu thủ công nghiệp mạnh: trên 200 cơ sở, hơn 7.000 lao động, hai cụm công nghiệp Thạch Trụ (20 ha) và An Sơn (50,4 ha đang xây dựng).", "Nông nghiệp liên kết chuỗi lúa – đậu phụng; 7 sản phẩm OCOP 3 sao, 355 ha rừng FSC.", "Giàu di tích lịch sử cấp tỉnh; mục tiêu xây dựng Thạch Trụ thành đô thị loại V vào 2030."]'::jsonb),
  ('khanh-cuong', 'Xã Khánh Cường có gì?', '["Khánh Cường hợp nhất từ Phổ Khánh và Phổ Cường, hoạt động từ 01/7/2025.", "Xã ven biển khoảng 8,5 km bờ biển, có đầm An Khê và đầm Lâm Bình.", "Nơi đây có điểm Phú Khương thuộc Di tích quốc gia đặc biệt Văn hóa Sa Huỳnh.", "Nghề làm gốm Sa Huỳnh là di sản văn hóa phi vật thể quốc gia.", "Kinh tế nhiệm kỳ 2021–2025 nghiêng về công nghiệp – xây dựng và thương mại – dịch vụ hơn nông nghiệp."]'::jsonb),
  ('duc-pho', 'Phường Đức Phổ có gì?', '["Phường Đức Phổ hợp nhất từ 5 phường của thị xã Đức Phổ cũ.", "Phía Đông phường giáp Biển Đông, phía Bắc giáp phường Trà Câu.", "Thương mại – dịch vụ là khu vực kinh tế lớn nhất của phường (6 tháng đầu 2026).", "Phường có 2 cụm công nghiệp Đồng Làng và Phổ Hòa.", "Mộ và đền thờ Huỳnh Công Thiệu là di tích lịch sử cấp quốc gia trên địa bàn."]'::jsonb),
  ('tra-cau', 'Phường Trà Câu có gì?', '["Trà Câu hợp nhất từ Phổ Văn, Phổ Quang, Phổ An và Phổ Thuận.", "Phường giáp Biển Đông ở phía Đông và là nơi có cửa biển Mỹ Á.", "Hậu cần nghề cá tập trung tại cửa biển Mỹ Á.", "Nước mắm Mỹ Á là một trong 5 sản phẩm OCOP 3 sao của phường.", "Ngư dân vạn chài Mỹ Á mở biển bằng Lễ khai chánh sáng mùng 2 Tết."]'::jsonb),
  ('sa-huynh', 'Phường Sa Huỳnh có gì?', '["Sa Huỳnh hợp nhất từ Phổ Thạnh và Phổ Châu, giáp tỉnh Gia Lai ở phía Tây và phía Nam.", "Đây là nơi phát hiện đầu tiên Văn hóa Sa Huỳnh năm 1909.", "Di tích Văn hóa Sa Huỳnh là Di tích quốc gia đặc biệt từ năm 2022.", "Nghề làm muối Sa Huỳnh là di sản văn hóa phi vật thể quốc gia từ năm 2024.", "Sản lượng thủy sản đánh bắt năm 2025 của phường ước đạt 65.100 tấn."]'::jsonb),
  ('ly-son', 'Đặc khu Lý Sơn có gì?', '["Lý Sơn chuyển nguyên trạng từ huyện đảo thành đặc khu từ 01/7/2025.", "Đặc khu gồm đảo Lớn, đảo Bé và hòn Mù Cu, cách đất liền khoảng 15 hải lý.", "Đảo hình thành từ núi lửa cổ, nổi tiếng với Cổng Tò Vò, Hang Câu, Chùa Hang.", "Tỏi Lý Sơn có chỉ dẫn địa lý, đảo được gọi là \"Vương quốc tỏi\".", "Lễ Khao lề thế lính Hoàng Sa là di sản văn hóa phi vật thể quốc gia."]'::jsonb)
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
select 'profiles', u.id, 'approve_cum1_ven_bien', 'admin:baoceoai@gmail.com',
       jsonb_build_object('cluster','cum1-ven-bien','slug',l.slug,
                          'note','5 dieu can nho, Bao duyet 15/12/2026')
from upserted u join locations l on l.id = u.location_id
where not exists (select 1 from update_history h
                  where h.entity_table = 'profiles' and h.entity_id = u.id
                    and h.action = 'approve_cum1_ven_bien');

-- Kiểm chứng trong cùng giao dịch (kỳ vọng: cụm 1 approved = 289 + 42 = 331;
-- profiles cụm 1 = 21; dân số commune mốc 31/12/2024 = 96, mốc 2025 = 0;
-- facts draft còn lại thuộc 75 xã ngoài cụm 1, không bị duyệt).
select 'cum1_approved' as muc, count(*) as so_luong
from facts f join locations l on l.id = f.location_id
where l.slug in (select slug from cum1_slugs) and f.status = 'approved'
union all
select 'cum1_profiles', count(*)
from profiles p join locations l on l.id = p.location_id
where l.slug in (select slug from cum1_slugs)
union all
select 'dan_so_31_12_2024', count(*)
from facts f join locations l on l.id = f.location_id
where l.level = 'commune' and f.indicator = 'population' and f.period_label = '31/12/2024'
union all
select 'dan_so_con_moc_2025', count(*)
from facts f join locations l on l.id = f.location_id
where l.level = 'commune' and f.indicator = 'population' and f.period_label = '2025'
union all
select 'draft_ngoai_cum1', count(*)
from facts f join locations l on l.id = f.location_id
where l.level = 'commune' and f.status = 'draft'
  and l.slug not in (select slug from cum1_slugs);

commit;
