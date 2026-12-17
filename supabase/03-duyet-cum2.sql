-- CHÚNG TA CÓ GÌ? — Duyệt công bố cụm 2 đồng bằng, trung du, miền núi phía Đông (35 xã Quảng Ngãi cũ còn lại)
-- Bảo duyệt cả cụm 17/12/2026, đưa lên như cụm ven biển.
-- THỨ TỰ CHẠY: (1) 01-seed-96-xa-phuong-dot1.sql (đã chạy), (2) 03-duyet-cum1-ven-bien.sql (đã chạy,
--              mốc dân số 31/12/2024 đã sửa), (3) 02-seed-cum2-dong-bang-mien-nui-dong-draft.sql,
--              (4) file này 03-duyet-cum2.sql.
-- Phạm vi: duyệt 494 facts cụm 2 (374 P2, 120 P3, giữ nguyên mức đề xuất) + diện tích/dân số draft P3
--          của đúng 35 xã cụm 2 + chèn "5 điều cần nhớ" 35 xã vào profiles.
--          KHÔNG duyệt 40 xã Kon Tum cũ, KHÔNG đụng P1 tỉnh.
-- Idempotent: chạy lại không duyệt trùng, không ghi trùng lịch sử, profiles cập nhật về đúng bản đã duyệt.
begin;

-- Danh sách 35 slug cụm 2 dùng chung cho các bước dưới (bảng tạm, tự xóa khi hết giao dịch)
create temp table cum2_slugs (slug text primary key) on commit drop;
insert into cum2_slugs values ('ba-dinh'), ('ba-dong'), ('ba-gia'), ('ba-to'), ('ba-to-2'), ('ba-vinh'), ('ba-vi'), ('ba-xa'), ('binh-chuong'), ('ca-dam'), ('dang-thuy-tram'), ('dinh-cuong'), ('dong-tra-bong'), ('minh-long'), ('mo-cay'), ('nghia-giang'), ('nghia-hanh'), ('nguyen-nghiem'), ('phuoc-giang'), ('son-ha'), ('son-ha-2'), ('son-ky'), ('son-linh'), ('son-mai'), ('son-tay'), ('son-tay-ha'), ('son-tay-thuong'), ('son-thuy'), ('tay-tra'), ('tay-tra-bong'), ('thanh-bong'), ('thien-tin'), ('tra-bong'), ('tra-giang'), ('truong-giang');

-- 1) Duyệt 494 facts cụm 2: nhận diện đúng các fact do seed cụm 2 chèn
--    (update_history action='insert_cum2_dong_bang_mien_nui_dong_draft'), giữ nguyên level P2/P3 đề xuất.
with approved as (
  update facts f
  set status = 'approved', updated_at = now()
  from locations l
  where f.location_id = l.id
    and l.slug in (select slug from cum2_slugs)
    and f.status = 'draft'
    and f.is_p1_locked = false
    and exists (select 1 from update_history h
                where h.entity_table = 'facts' and h.entity_id = f.id
                  and h.action = 'insert_cum2_dong_bang_mien_nui_dong_draft')
  returning f.id, f.indicator, f.level, l.slug
)
insert into update_history (entity_table, entity_id, action, actor, old_value, new_value)
select 'facts', a.id, 'approve_cum2_dong_bang_mien_nui_dong', 'admin:baoceoai@gmail.com',
       '{"status":"draft"}'::jsonb,
       jsonb_build_object('status','approved','level',a.level::text,'indicator',a.indicator,
                          'slug',a.slug,'cluster','cum2-dong-bang-mien-nui-dong',
                          'note','Bao duyet ca cum 2, dua len 17/12/2026')
from approved a
where not exists (select 1 from update_history h
                  where h.entity_table = 'facts' and h.entity_id = a.id
                    and h.action = 'approve_cum2_dong_bang_mien_nui_dong');

-- 2) Duyệt diện tích + dân số draft (P3, nguồn thứ cấp dẫn Công văn 2896/BNV-CQĐP,
--    chưa đối chiếu văn bản gốc) của đúng 35 xã cụm 2 để hồ sơ có số cơ bản.
--    Dân số đã mang mốc 31/12/2024 từ bước sửa mốc của cụm 1; diện tích giữ mốc 2025.
with approved as (
  update facts f
  set status = 'approved', updated_at = now()
  from locations l
  where f.location_id = l.id
    and l.slug in (select slug from cum2_slugs)
    and f.status = 'draft'
    and f.level = 'P3'
    and f.is_p1_locked = false
    and f.indicator in ('area_km2', 'population')
  returning f.id, f.indicator, l.slug
)
insert into update_history (entity_table, entity_id, action, actor, old_value, new_value)
select 'facts', a.id, 'approve_cum2_dong_bang_mien_nui_dong', 'admin:baoceoai@gmail.com',
       '{"status":"draft"}'::jsonb,
       jsonb_build_object('status','approved','level','P3','indicator',a.indicator,
                          'slug',a.slug,'cluster','cum2-dong-bang-mien-nui-dong',
                          'note','Nguon thu cap dan Cong van 2896/BNV-CQDP, chua doi chieu van ban goc')
from approved a
where not exists (select 1 from update_history h
                  where h.entity_table = 'facts' and h.entity_id = a.id
                    and h.action = 'approve_cum2_dong_bang_mien_nui_dong');

-- 3) Chèn "5 điều cần nhớ" của 35 xã vào profiles (schema: location_id, version, title,
--    five_things_to_remember jsonb, unique(location_id, version)).
--    Đã có profile version 1 thì cập nhật về đúng bản Bảo duyệt; chưa có thì chèn mới.
with src(slug, title, five) as (values
  ('ba-dinh', 'Xã Ba Dinh có gì?', '["Ba Dinh hợp nhất Ba Dinh và Ba Giang từ 1/7/2025, có 8 thôn, trụ sở tại thôn Nước Lang.", "Địa hình đồi núi thấp dần Tây sang Đông, Quốc lộ 24 chạy qua thôn Đồng Dinh.", "Mật độ tính từ draft khoảng 75 người/km²; xã thuộc khu vực III vùng đồng bào DTTS và miền núi.", "Nông nghiệp chiếm 72% cơ cấu kinh tế, chủ lực lúa, keo và chăn nuôi hộ.", "Hộ nghèo giảm từ 54,1% năm 2020 xuống 18,78% cuối 2024, mục tiêu đạt chuẩn NTM năm 2030."]'::jsonb),
  ('ba-dong', 'Xã Ba Động có gì?', '["Ba Động hợp nhất Ba Động, Ba Thành, Ba Liên từ 1/7/2025.", "Đất nông nghiệp chiếm 95,14% diện tích, mật độ tính từ draft khoảng 75 người/km².", "Quý III/2026 giá trị sản xuất ước 1.573 tỷ đồng, phần lớn từ công nghiệp.", "Thủy điện Sông Liên đóng điện vận hành tháng 9/2026, cụm công nghiệp Ba Động đã bàn giao đất cho 2 doanh nghiệp.", "Làng Teng giữ nghề dệt thổ cẩm, chiêng ba, Ta lêu, Ca choi của người Hrê."]'::jsonb),
  ('ba-gia', 'Xã Ba Gia có gì?', '["Ba Gia hợp nhất Tịnh Bắc, Tịnh Hiệp, Tịnh Trà từ 1/7/2025, trụ sở tại Tịnh Bắc cũ.", "Mật độ tính từ draft khoảng 325 người/km², cao nhất nhóm A.", "6 tháng đầu 2026 giá trị sản xuất ước 741,1 tỷ đồng, nông-lâm-thủy sản chiếm 48,85%.", "Xã có 7 sản phẩm OCOP và đã đạt chuẩn nông thôn mới.", "Tên Ba Gia gắn chiến thắng Ba Gia 1965, di tích lịch sử quốc gia từ 1991, nhưng tượng đài chính nay thuộc xã Sơn Tịnh."]'::jsonb),
  ('ba-to', 'Xã Ba Tô có gì?', '["Ba Tô hợp nhất Ba Lế, Ba Nam, Ba Tô cũ từ 1/7/2025, trụ sở tại thôn Làng Mạ — khác xã Ba Tơ.", "Diện tích 274,4 km² lớn nhất nhóm A, mật độ tính khoảng 35 người/km².", "Người Hrê chiếm 95,54% dân số theo văn bản xã 2026.", "Đất nông nghiệp chiếm 97,56%, chăn nuôi nông hộ là chính, HTX duy nhất đã ngừng hoạt động.", "Hồ chứa Thượng Sông Vệ khoảng 4.000 tỷ đồng dự kiến đặt tại Ba Lế cũ, kèm khu tái định cư."]'::jsonb),
  ('ba-to-2', 'Xã Ba Tơ có gì?', '["Ba Tơ hợp nhất thị trấn Ba Tơ, Ba Cung, Ba Bích từ 1/7/2025 — khác xã Ba Tô.", "Mật độ tính từ draft khoảng 101 người/km²; người Hrê chiếm 63,80%, Kinh 35,86%.", "9 tháng 2026 giá trị sản phẩm ước trên 838 tỷ đồng, thương mại-dịch vụ trên 508 tỷ.", "Khởi nghĩa Ba Tơ diễn ra đêm 11/3/1945, Đội du kích Ba Tơ ra mắt sáng 12/3/1945.", "Địa điểm khởi nghĩa gồm 11 điểm, là di tích quốc gia đặc biệt từ 2017, Bảo tàng đón khoảng 15.000 lượt khách từ đầu 2026."]'::jsonb),
  ('ba-vinh', 'Xã Ba Vinh có gì?', '["Ba Vinh hợp nhất Ba Điền và Ba Vinh cũ từ 1/7/2025, cả hai đều là xã đặc biệt khó khăn.", "Mật độ tính từ draft khoảng 56 người/km²; đồng bào Hrê chiếm trên 95% dân số.", "Núi Cao Muôn và bãi Hang Én là điểm di tích quốc gia đặc biệt về khởi nghĩa Ba Tơ.", "Tỷ lệ hộ nghèo còn khoảng 8,8% năm 2025.", "Vụ Đông Xuân 2025-2026 xã gieo trồng 491,35 ha lúa, đạt 100% kế hoạch."]'::jsonb),
  ('ba-vi', 'Xã Ba Vì có gì?', '["Ba Vì hợp nhất Ba Vì, Ba Tiêu, Ba Ngạc từ 1/7/2025.", "Xã cách trung tâm tỉnh khoảng 80 km, có Quốc lộ 24, 24B và đèo Viôlắc.", "Mật độ tính từ draft khoảng 91 người/km²; dân cư chủ yếu là đồng bào Hrê.", "Tổng giá trị sản phẩm 2025 ước 452,279 tỷ đồng, nông-lâm nghiệp là phần lớn nhất.", "Hộ nghèo sau rà soát cuối 2025 còn 218 hộ, chiếm 7,4%."]'::jsonb),
  ('ba-xa', 'Xã Ba Xa có gì?', '["Ba Xa giữ nguyên không sáp nhập từ 1/7/2025, trụ sở tại thôn Nước Như.", "Mật độ tính từ draft khoảng 53 người/km².", "Tổng giá trị sản xuất 9 tháng 2026 ước 112,7 tỷ đồng, tăng 5,56%.", "Xã còn 161 hộ nghèo, chiếm 11,32%; mới đạt 4 tiêu chí nông thôn mới 2026-2030.", "Suối Nước Lăng, Nước Vợt và nguy cơ sạt lở mùa mưa là thách thức hạ tầng chính."]'::jsonb),
  ('binh-chuong', 'Xã Bình Chương có gì?', '["Bình Chương hợp nhất Bình Chương và Bình Mỹ cũ từ 1/7/2025.", "Diện tích 30,79 km² nhỏ nhất nhóm B nhưng mật độ tính khoảng 538 người/km², cao nhất nhóm.", "Tên Bình Chương có từ tháng 2/1946.", "Cầu Thạch An 150 tỷ đồng qua sông Trà Bồng nối sang Bình Minh, hoàn thành năm 2025.", "Thu nhập bình quân 58 triệu đồng/người/năm, hộ nghèo còn 1,73% giữa 2026."]'::jsonb),
  ('ca-dam', 'Xã Cà Đam có gì?', '["Cà Đam gồm Trà Tân và một phần Trà Bùi, đặt tên theo núi Cà Đam.", "Mật độ tính từ draft khoảng 39 người/km², dân số 4.336 người chưa đạt tiêu chuẩn quy mô.", "Đồng bào dân tộc thiểu số chiếm trên 90% theo báo chí; thôn Quế chủ yếu là người Cor.", "Sinh kế chính là keo, mì, chè và quế dưới chân núi.", "Đường đi thôn Tang–Quế dễ sạt lở, từng chia cắt 150 hộ trong mưa lũ 2025."]'::jsonb),
  ('dang-thuy-tram', 'Xã Đặng Thùy Trâm có gì?', '["Đặng Thùy Trâm hợp nhất Ba Trang và Ba Khâm từ 1/7/2025, trụ sở tại Ba Trang cũ.", "Xã rộng 199,4 km², phía Nam giáp tỉnh Gia Lai, mật độ tính chỉ khoảng 23 người/km².", "Trên 99% dân số là đồng bào Hre, sống chủ yếu bằng nông, lâm nghiệp.", "Tên xã gắn bệnh xá và nơi hy sinh năm 1970 của bác sĩ Đặng Thùy Trâm ở thôn Nước Đang.", "Địa bàn biệt lập, còn thôn thiếu điện, đường, trường; đường vào di tích rất hiểm trở."]'::jsonb),
  ('dinh-cuong', 'Xã Đình Cương có gì?', '["Đình Cương hợp nhất Hành Đức, Hành Phước, Hành Thịnh, trụ sở tại Hành Phước cũ.", "Mật độ tính từ draft khoảng 669 người/km².", "Giá trị sản xuất 2025 ước 1.749,69 tỷ đồng, dịch vụ chiếm 43,53%.", "Cau khoảng 229 ha, sản lượng ước 3.200 tấn/năm bên cạnh lúa và ngô.", "Chiến thắng Đình Cương là di tích quốc gia từ 1993, địa bàn cả Đình Cương và Phước Giang."]'::jsonb),
  ('dong-tra-bong', 'Xã Đông Trà Bồng có gì?', '["Đông Trà Bồng hợp nhất Trà Bình, Trà Phú, Trà Giang, trụ sở tại Trà Bình cũ.", "Xã giáp TP Đà Nẵng (Tam Mỹ) ở phía Bắc, sông Trà Bồng chảy qua.", "Mật độ tính từ draft khoảng 150 người/km², 11 thôn.", "Thu nhập bình quân ước 56 triệu đồng/người/năm, hộ nghèo cuối 2025 khoảng 1,75-1,79%.", "Che phủ rừng gần 68%; sinh kế giảm nghèo dựa chăn nuôi bò, heo bản địa và trồng quế."]'::jsonb),
  ('minh-long', 'Xã Minh Long có gì?', '["Minh Long hợp nhất Long Hiệp, Thanh An, Long Môn, trụ sở tại trung tâm huyện cũ ở Long Hiệp.", "Mật độ tính từ draft khoảng 81 người/km².", "Tăng trưởng giá trị sản xuất 2020-2025 bình quân 8,82%/năm, thu nhập 47,72 triệu đồng/người/năm.", "OCOP nổi bật có Chè Minh Long, Bánh tráng Hoàng Long, Thịt heo ky Thành Tiến (3 sao).", "Thác Trắng và Không gian văn hóa Hrê là trục du lịch của xã."]'::jsonb),
  ('mo-cay', 'Xã Mỏ Cày có gì?', '["Mỏ Cày hợp nhất Đức Chánh, Đức Thạnh, Đức Minh, phía Đông giáp Biển Đông với 8,3 km bờ biển.", "Mật độ tính từ draft khoảng 861 người/km², cao nhất nhóm C.", "Kinh tế dựa nông nghiệp doanh thu cao, kinh tế biển và thương mại-dịch vụ.", "Nhà máy điện mặt trời Thiên Tân 19,2 MW ở Đạm Thủy Nam, Đức Minh cũ.", "Chiến thắng Mỏ Cày ngày 17/8/1945 trên Quốc lộ 1 là di tích với tượng đài tại Đức Chánh cũ."]'::jsonb),
  ('nghia-giang', 'Xã Nghĩa Giang có gì?', '["Nghĩa Giang hợp nhất Nghĩa Thuận, Nghĩa Kỳ, Nghĩa Điền từ 1/7/2025, trụ sở tại Nghĩa Kỳ cũ.", "Tên xã là tên đầu tiên của huyện Tư Nghĩa cũ, nghĩa “nghĩa khí như sông lớn”.", "Xã giáp phường Nghĩa Lộ ở phía Đông, cao tốc Đà Nẵng – Quảng Ngãi và Tỉnh lộ 623B qua địa bàn.", "Sản lượng lương thực 2025 đạt 16.011 tấn; mật mía/đường phèn là sản phẩm OCOP tiêu biểu đang đăng ký nâng hạng.", "Khu phức hợp An Phú 393,5 ha vừa công bố quy hoạch phân khu, hướng công nghiệp công nghệ cao."]'::jsonb),
  ('nghia-hanh', 'Xã Nghĩa Hành có gì?', '["Nghĩa Hành gồm Hành Thuận, thị trấn Chợ Chùa, Hành Trung; trụ sở tại UBND huyện cũ ở Chợ Chùa.", "Mật độ tính từ draft khoảng 1.292 người/km², cao nhất nhóm D.", "Kinh tế 2025 tăng 10,52%, dịch vụ chiếm 58,46%, thu nhập bình quân 62 triệu đồng/người/năm.", "Cụm công nghiệp Đồng Dinh có 7 dự án, khoảng 500 lao động; xã có 6 OCOP 3 sao.", "Xã phấn đấu lên phường trong nhiệm kỳ 2025–2030."]'::jsonb),
  ('nguyen-nghiem', 'Xã Nguyễn Nghiêm có gì?', '["Nguyễn Nghiêm hợp nhất Phổ Phong và Phổ Nhơn, trụ sở tại Phổ Nhơn cũ.", "Tên xã theo Bí thư Tỉnh ủy Quảng Ngãi đầu tiên, sinh tại Phổ Phong.", "Làng Tân Hội là nơi thành lập Chi bộ cộng sản đầu tiên của Đảng bộ tỉnh tháng 3/1930.", "Mật độ tính từ draft khoảng 189 người/km²; hai xã cũ chưa có đường liên kết trực tiếp sau sáp nhập.", "OCOP tiêu biểu: chổi đót Phổ Phong, dầu phụng Phổ Nhơn, dưa lưới."]'::jsonb),
  ('phuoc-giang', 'Xã Phước Giang có gì?', '["Phước Giang hợp nhất Hành Dũng, Hành Nhân, Hành Minh, trụ sở tại Hành Dũng cũ.", "Sông Phước Giang và các trục ĐT.621D, ĐT.622 là khung cảnh quan/giao thông chính trong quy hoạch.", "Sầu riêng hơn 45 ha ở Tân Lập là OCOP 3 sao, cây chủ lực mới ven sông.", "Đình An Định là di tích cấp quốc gia; đình Lâm Sơn cấp tỉnh còn tế Xuân, tế Thu.", "Cơ cấu kinh tế có hai cách ghi lệch nhau giữa báo cáo xã và bài báo Đảng, cần Bảo chọn mốc/định nghĩa khi đăng."]'::jsonb),
  ('son-ha', 'Xã Sơn Hà có gì?', '["Sơn Hà hợp nhất thị trấn Di Lăng, Sơn Bao, Sơn Thượng; trụ sở tại Di Lăng cũ, khác xã Sơn Hạ ở phía Đông.", "Diện tích 163,44 km² lớn nhất nhóm D, mật độ tính khoảng 124 người/km².", "Kinh tế 2025 ước 1.118,51 tỷ đồng, dịch vụ chiếm 48,1%; rừng hiện có 12.324 ha.", "Xã có 7 OCOP 3 sao, nổi bật cá lăng, cá thác lác, ớt xiêm Sơn Hà.", "Văn hóa Hrê được truyền dạy qua lớp chiêng ba, dân ca và phiên chợ văn hóa bản địa."]'::jsonb),
  ('son-ha-2', 'Xã Sơn Hạ có gì?', '["Sơn Hạ hợp nhất Sơn Hạ, Sơn Nham, Sơn Thành từ 1/7/2025, khác xã Sơn Hà.", "Xã nằm trên trục quốc lộ 24B, cách trung tâm tỉnh khoảng 33 km, mật độ tính khoảng 161 người/km².", "Người Hrê chiếm đa số trong 20 dân tộc; DTTS khoảng 81,24% (mốc 10/2025).", "Kinh tế 2025 ước 824,79 tỷ đồng, công nghiệp-xây dựng là ngành lớn nhất.", "Xã có OCOP từ thảo dược, nhang trầm Tú Hân và lễ mừng lúa mới của người Hrê."]'::jsonb),
  ('son-ky', 'Xã Sơn Kỳ có gì?', '["Sơn Kỳ hợp nhất Sơn Kỳ và Sơn Ba, rộng 188,07 km², lớn nhất nhóm E.", "Mật độ tính khoảng 64 người/km², thấp nhất nhóm E.", "Đồng bào DTTS chiếm trên 90%, cả 16 thôn là thôn đặc biệt khó khăn.", "Lúa và sắn là cây trồng chính; che phủ rừng 64,96% năm 2026.", "Xã có Trường THCS và THPT Phạm Kiệt và 1 OCOP 3 sao."]'::jsonb),
  ('son-linh', 'Xã Sơn Linh có gì?', '["Sơn Linh hợp nhất Sơn Giang, Sơn Cao, Sơn Linh, trụ sở tại Sơn Giang cũ.", "Xã nằm bên sông Trà Khúc, là cửa ngõ đồng bằng – miền núi với nông trại Phạm Văn Đồng xưa.", "Mật độ tính khoảng 135 người/km², người Hrê chiếm đa số.", "Gần 33 ha bưởi da xanh, ổi, dừa đang gắn với du lịch cộng đồng và OCOP.", "Trên địa bàn có các dự án thủy điện Trà Khúc 1, Trà Khúc 2 và Sơn Linh."]'::jsonb),
  ('son-mai', 'Xã Sơn Mai có gì?', '["Sơn Mai ghép từ Long Sơn và Long Mai, tên xã giữ cả hai địa danh cũ.", "Xã giáp Sơn Linh ở phía Tây, Minh Long ở phía Nam, có đường tỉnh 624 qua địa bàn.", "Người Hrê khoảng 74%, Kinh khoảng 25% theo giới thiệu của cổng xã.", "Hộ nghèo 2025 còn 4,62%, thấp hơn rõ các xã nhóm E có số liệu.", "OCOP 3 sao gồm rượu men lá, tinh dầu sả và bưởi da xanh."]'::jsonb),
  ('son-tay', 'Xã Sơn Tây có gì?', '["Sơn Tây hợp nhất Sơn Long, Sơn Tân, Sơn Dung, khác Sơn Tây Hạ và Sơn Tây Thượng.", "Tên xã giữ tên huyện Sơn Tây cũ, trụ sở tại Sơn Dung cũ.", "Hơn 89% dân số là đồng bào Ca Dong, hộ nghèo 20,13% năm 2025.", "Thủy điện Đakđrinh 125 MW là công trình lớn gắn với địa bàn.", "Trường THPT Đinh Tiên Hoàng ở thôn Huy Măng là điểm nhấn giáo dục vùng cao."]'::jsonb),
  ('son-tay-ha', 'Xã Sơn Tây Hạ có gì?', '["Sơn Tây Hạ hợp nhất Sơn Tinh, Sơn Lập, Sơn Màu từ 1/7/2025, trụ sở tại Sơn Tinh cũ.", "Mật độ tính từ draft khoảng 42 người/km², thấp nhất nhóm F.", "Hơn 93% dân số là đồng bào dân tộc thiểu số, chủ yếu người Ca Dong.", "Xã được công nhận An toàn khu, từng là nơi hoạt động của cơ quan Khu 5 và Tỉnh ủy.", "Nông nghiệp đang chuyển hướng dứa Queen liên kết bao tiêu và khoai lang Nhật."]'::jsonb),
  ('son-tay-thuong', 'Xã Sơn Tây Thượng có gì?', '["Sơn Tây Thượng hợp nhất Sơn Mùa, Sơn Liên, Sơn Bua, trụ sở tại trung tâm huyện Sơn Tây cũ.", "Hơn 90% dân số là người Ca Dong, cả 9 thôn đều đặc biệt khó khăn.", "Tên “Thượng” chỉ vùng đất cao đầu nguồn của huyện Sơn Tây cũ.", "Xã liên kết doanh nghiệp trồng cà phê, sầu riêng, chanh dây, bưởi, dứa và khoai lang Nhật.", "Cồng chiêng Ca Dong với bộ chiêng HaNâng, HLênh đang được lập hồ sơ di sản phi vật thể."]'::jsonb),
  ('son-thuy', 'Xã Sơn Thủy có gì?', '["Sơn Thủy hợp nhất Sơn Trung, Sơn Hải, Sơn Thủy, trụ sở tại Sơn Hải cũ.", "Mật độ tính từ draft khoảng 132 người/km², cao nhất nhóm F.", "Gần 88% dân số là đồng bào dân tộc thiểu số, chủ yếu người Hrê.", "Sông Xà Lò nhập vào sông Rinh tại Sơn Thủy, hợp thành sông Trà Khúc.", "6 tháng 2026 giá trị sản phẩm đạt 314,904 tỷ đồng, công nghiệp-xây dựng chiếm phần lớn nhất."]'::jsonb),
  ('tay-tra', 'Xã Tây Trà có gì?', '["Tây Trà hợp nhất Sơn Trà, Trà Phong, Trà Xinh, trụ sở tại Trà Phong cũ.", "Xã rộng 170,86 km², lớn nhất nhóm F, giáp TP Đà Nẵng ở phía Tây.", "Tên Tây Trà giữ lại tên huyện Tây Trà cũ giai đoạn 2004–2020.", "Gần 96% dân số là đồng bào dân tộc thiểu số, xã có 14 thôn.", "Rừng sản xuất khoảng 4.939 ha và OCOP 3 sao gừng gió là điểm kinh tế nổi bật."]'::jsonb),
  ('tay-tra-bong', 'Xã Tây Trà Bồng có gì?', '["Tây Trà Bồng hợp nhất Hương Trà, Trà Tây và thôn Nước Nia của Trà Bùi cũ.", "Đồng bào dân tộc thiểu số chiếm 97,4% dân số, xã có 14 thôn.", "Năm 2025 tổng giá trị sản phẩm đạt 248,972 tỷ đồng, tăng 4,4%.", "Quế Trà Bồng và chè Trà Nham là hai hướng sản phẩm chủ lực của xã.", "Đấu chiêng, múa cà đáo, cây nêu của người Cor được xã lập đề án bảo tồn 2026–2030."]'::jsonb),
  ('thanh-bong', 'Xã Thanh Bồng có gì?', '["Thanh Bồng hợp nhất Trà Lâm, Trà Hiệp, Trà Thanh từ 1/7/2025, trụ sở ở thôn Nguyên (Trà Hiệp cũ).", "Xã miền núi vùng cao, mật độ tính khoảng 55 người/km², thưa nhất nhóm G.", "Trên 97% dân là đồng bào dân tộc thiểu số, chủ yếu người Co.", "Rừng 7.365,75 ha, che phủ 67%, có trồng quế và rừng FSC 936,65 ha.", "Tỷ lệ hộ nghèo còn số lệch giữa nguồn (13,74% cuối 2025 và trên 40% tháng 8/2025), chưa chốt đăng."]'::jsonb),
  ('thien-tin', 'Xã Thiện Tín có gì?', '["Thiện Tín ghép Hành Thiện, Hành Tín Tây, Hành Tín Đông, trụ sở ở thôn Bàn Thới.", "Mật độ tính khoảng 175 người/km², dân cư chủ yếu làm nông nghiệp với 4.335 hộ.", "Tổng giá trị sản phẩm 2025 ước 1.404,13 tỷ đồng, thu nhập 57,91 triệu đồng/người/năm.", "Suối Chí ở Khánh Giang – Trường Lệ là Khu du lịch cấp tỉnh từ tháng 4/2025.", "Địa bàn có đoạn Trường Lũy, di tích quốc gia từ 2011."]'::jsonb),
  ('tra-bong', 'Xã Trà Bồng có gì?', '["Trà Bồng gồm thị trấn Trà Xuân, Trà Sơn, Trà Thủy, là trung tâm huyện cũ, rộng nhất nhóm G.", "Mật độ tính khoảng 136 người/km², khoảng một nửa dân là đồng bào thiểu số, đông nhất người Cor.", "Kinh tế gắn lúa, mì, keo, quế; có nghị quyết riêng phát triển cây quế đến 2030.", "Khởi nghĩa Trà Bồng 28/8/1959 là mốc mở đầu Đồng khởi miền Nam.", "Cồng chiêng Cor và múa Cà đáo đều là di sản văn hóa phi vật thể quốc gia."]'::jsonb),
  ('tra-giang', 'Xã Trà Giang có gì?', '["Trà Giang ghép Nghĩa Sơn, Nghĩa Lâm, Nghĩa Thắng của Tư Nghĩa cũ, khác Trà Giang cũ ở Trà Bồng.", "Mật độ tính khoảng 227 người/km², trụ sở ở thôn An Hòa Nam.", "Đất rừng chiếm 59,61% diện tích tự nhiên theo báo cáo xã 2025.", "Kinh tế có trên 18 doanh nghiệp, 215 hộ kinh doanh, 6 HTX và cá lồng bè sông Trà Khúc.", "Địa bàn có đoạn Trường Lũy, di tích quốc gia từ 2011."]'::jsonb),
  ('truong-giang', 'Xã Trường Giang có gì?', '["Trường Giang ghép Tịnh Giang, Tịnh Đông, Tịnh Minh, trụ sở ở Tịnh Đông cũ.", "Diện tích 51,3 km² nhỏ nhất nhóm G nhưng dân 22.047 người, mật độ tính khoảng 430 người/km².", "Làng rèn Minh Khánh hơn 300 năm là làng nghề truyền thống, sản phẩm OCOP 3 sao.", "Làng rèn làm trên 200.000 nông cụ mỗi năm, số hộ làm nghề còn lệch giữa nguồn.", "Địa bàn có đoạn Trường Lũy quốc gia và điểm Chiến thắng Ba Gia 1965."]'::jsonb)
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
select 'profiles', u.id, 'approve_cum2_dong_bang_mien_nui_dong', 'admin:baoceoai@gmail.com',
       jsonb_build_object('cluster','cum2-dong-bang-mien-nui-dong','slug',l.slug,
                          'note','5 dieu can nho, Bao duyet 17/12/2026')
from upserted u join locations l on l.id = u.location_id
where not exists (select 1 from update_history h
                  where h.entity_table = 'profiles' and h.entity_id = u.id
                    and h.action = 'approve_cum2_dong_bang_mien_nui_dong');

-- Kiểm chứng trong cùng giao dịch (kỳ vọng: cụm 2 approved = 494 + 70 = 564;
-- profiles cụm 2 = 35; facts draft còn lại = 80, thuộc 40 xã Kon Tum cũ, không bị duyệt).
select 'cum2_approved' as muc, count(*) as so_luong
from facts f join locations l on l.id = f.location_id
where l.slug in (select slug from cum2_slugs) and f.status = 'approved'
union all
select 'cum2_profiles', count(*)
from profiles p join locations l on l.id = p.location_id
where l.slug in (select slug from cum2_slugs)
union all
select 'draft_con_lai', count(*)
from facts f join locations l on l.id = f.location_id
where l.level = 'commune' and f.status = 'draft';

commit;
