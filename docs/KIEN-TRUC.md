# Kiến trúc WHAT WE HAVE

## Phân chia trách nhiệm (thống nhất ngày 09/12/2026)

- **Supabase quản lý DATA**: PostgreSQL (7 bảng), Auth cho quản trị, Storage cho media, API (PostgREST) sinh sẵn để web gọi qua HTTPS.
- **Git quản lý các thành phần của website**: code giao diện, file SQL (schema/seed/RLS) với vai trò bản thiết kế + bản sao lưu của dữ liệu, tài liệu, lịch sử phiên bản.
- **Host chỉ bày trang web**: hiện tại là host của Muse; sau này chuyển sang host tĩnh (GitHub Pages/Vercel/Netlify/Cloudflare Pages) mà không đổi dữ liệu, vì dữ liệu nằm ở Supabase.

## Vì sao không cần PHP/ASP

Mô hình truyền thống: trình duyệt → host chạy PHP/ASP → database.
Mô hình của dự án: trình duyệt → host tĩnh → API của Supabase → PostgreSQL.
Phần việc PHP/ASP từng làm (nhận yêu cầu, truy vấn database, trả kết quả) do API có sẵn của Supabase đảm nhiệm, nên host không cần hỗ trợ PHP/ASP.

## Luồng dữ liệu

1. Người đọc mở web → web gọi `GET /rest/v1/facts...` bằng khóa Publishable → hiển thị hồ sơ 5 phần theo mức P1/P2/P3.
2. Chủ sở hữu bấm “Sửa” trên một thông tin P2/P3 → web gửi `PATCH /rest/v1/facts?id=eq...` → ghi thêm một dòng `update_history` (ai sửa, trước/sau thế nào).
3. RLS ở Supabase là lớp bảo vệ thật: vai công khai chỉ đọc + sửa/thêm thông tin không khóa, không tạo được P1, không xóa được gì.
4. P1 chỉ thay đổi qua Supabase Dashboard bởi chủ sở hữu (quy trình đã dùng cho P1 dân số “2 triệu dân” ngày 09/12/2026).

## An toàn khóa

- Khóa Publishable (anon) được phép xuất hiện trong code web — nó chỉ mở đúng quyền RLS đã cấp.
- Khóa service_role/Secret và mật khẩu database không bao giờ xuất hiện trong repo, trong chat hay trong code phía trình duyệt.
