# WHAT WE HAVE – Chúng ta có gì?

Website khám phá tri thức địa lý theo hồ sơ thống nhất: **Hiểu nhanh – Nhớ lâu – Nhận thức toàn diện**.
Mỗi địa phương được trình bày trong 3–5 phút qua 5 phần cố định (Diện tích và địa lý · Dân số · Kinh tế · Văn hóa – xã hội · Đặc điểm nổi bật), kèm “5 điều cần nhớ”, nguồn dữ liệu và thời gian cập nhật.

## Kiến trúc (đã thống nhất)

| Thành phần | Nơi quản lý | Vai trò |
|---|---|---|
| Dữ liệu | **Supabase** (PostgreSQL) | 7 bảng: locations, facts, sources, verifications, profiles, media_assets, update_history; đăng nhập quản trị; lưu trữ media |
| Thành phần website | **Git** (repo này) | Code giao diện, file SQL thiết kế/nạp dữ liệu, tài liệu, lịch sử phiên bản |
| Nơi chạy web | Host tĩnh (hiện tại: Muse; sau này: GitHub Pages / Vercel / Netlify / Cloudflare Pages) | Chỉ bày trang web; trang web tự gọi API của Supabase để lấy và ghi dữ liệu. Không cần PHP/ASP. |

## Độ tin cậy 3 mức

- **P1** — Dữ liệu do chủ sở hữu phê duyệt. Đã khóa (`is_p1_locked`): không ai (kể cả AI và giao diện web) được sửa/xóa/ghi đè; chỉ chủ sở hữu thay đổi qua Supabase Dashboard.
- **P2** — Đã xác minh theo 6 quy tắc: nguồn có thẩm quyền, chứng cứ trực tiếp, thời gian công bố, phạm vi địa lý, đơn vị, đối chiếu chéo giữa các nguồn.
- **P3** — Suy luận chưa đủ chứng cứ, luôn gắn nhãn rõ ràng, không trình bày như sự thật chính thức.

## Chạy trang web

Trang `index.html` là web tĩnh một file: mở trực tiếp hoặc đặt lên bất kỳ host tĩnh nào.
Trang tự kết nối tới Supabase bằng **khóa Publishable (khóa công khai)** — khóa này được Supabase thiết kế để dùng ở phía trình duyệt, an toàn khi đã bật RLS. Mọi thao tác sửa trên web chỉ áp dụng cho thông tin P2/P3 chưa khóa và đều được ghi vào bảng `update_history`.

> **Tuyệt đối không** đưa khóa `service_role`/Secret key, mật khẩu database hay mật khẩu tài khoản vào repo này (xem `.gitignore`).

## Thư mục `supabase/` — dựng lại dữ liệu từ đầu

Chạy lần lượt trong SQL Editor của project Supabase:

1. `01-schema.sql` — tạo 7 bảng, ràng buộc chống trùng, trigger khóa P1.
2. `02-seed-quang-ngai.sql` — nạp hồ sơ Quảng Ngãi (địa giới từ 01/7/2025).
3. `03-p1-population.sql` — phê duyệt P1 của chủ sở hữu: dân số “2 triệu dân” (số làm tròn, khóa P1).
4. `04-rls-policies.sql` — bật RLS và phân quyền cho web.

## Trạng thái hiện tại

- Địa phương đầu tiên: **Quảng Ngãi** (“Quảng Ngãi có gì?”) — 18 thông tin (1 P1, 9 P2, 8 P3), 4 nguồn.
- Web hỗ trợ: xem hồ sơ 5 phần, lọc theo mức độ tin cậy, sửa thông tin P2/P3, thêm thông tin mới — tất cả ghi thẳng vào Supabase.
