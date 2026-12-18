-- Kiểm chứng sau khi dọn câu hậu trường: kỳ vọng mọi cột = 0
-- (trừ tong_hop_trong_ten: tên riêng chứa "tổng hợp" như Trung tâm Dịch vụ tổng hợp).
select
 count(*) filter (where value_text ~* 'tự chốt|đã chốt|độ chắc|slug|draft|đào được|cần kiểm|cần đối chiếu|chưa đối chiếu|chưa kiểm|kiểm chứng|khi đăng|lần nạp|đợt nạp|chưa có nguồn chính thức thống nhất|nghi chính thức|hạt giống|nhập nhằng|chưa chắc|gộp trùng|social\.search') as con_hau_truong,
 count(*) filter (where value_text ~* 'fanpage') as con_fanpage
from facts where status='approved';
