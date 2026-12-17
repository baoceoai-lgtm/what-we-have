-- CHÚNG TA CÓ GÌ? — Nạp diện tích đất chia theo loại của 96 xã/phường/đặc khu từ niên giám, đánh dấu P1
-- Bảo yêu cầu 17/12/2026: "Nhân tiện nạp luôn phần diện tích đất chia theo loại của từng xã".
-- Nguồn: Niên giám thống kê tỉnh Quảng Ngãi (Bảo cung cấp), Bảng 3 (tính đến 31/12/2025), đơn vị ha.
-- Tổng kiểm tra: 1.482.597,00 ha (= 14.825,97 km²); sản xuất nông nghiệp 456.013,70 ha;
-- lâm nghiệp 897.450,50 ha; chuyên dùng 54.545,60 ha; đất ở 21.068,10 ha.
-- Bốn loại cộng lại nhỏ hơn tổng (còn loại đất khác chưa liệt kê) nên câu hiển thị ghi "trong đó".
-- Số lẻ 2 chữ số. Chỉ nội dung này; fact đã khóa P1 không đụng. Chạy lại an toàn.
begin;

insert into sources (title, publisher, url, authority_rank, evidence_excerpt, licence_note)
select 'Niên giám thống kê tỉnh Quảng Ngãi (Bảo cung cấp) — Bảng 3. Hiện trạng sử dụng đất phân theo loại đất và phân theo đơn vị hành chính cấp xã (Tính đến 31/12/2025)',
       'Chủ sở hữu dự án CHÚNG TA CÓ GÌ? (Bảo)', null, 1,
       'Toàn tỉnh 1.482.597,00 ha, trong đó: sản xuất nông nghiệp 456.013,70 ha, lâm nghiệp 897.450,50 ha, chuyên dùng 54.545,60 ha, đất ở 21.068,10 ha.',
       'Dữ liệu chủ sở hữu cung cấp, đánh dấu P1 theo chỉ đạo của Bảo 17/12/2026.'
where not exists (select 1 from sources where title like 'Niên giám thống kê tỉnh Quảng Ngãi (Bảo cung cấp) — Bảng 3%');

with src as (
  select id from sources
  where title like 'Niên giám thống kê tỉnh Quảng Ngãi (Bảo cung cấp) — Bảng 3%'
  order by retrieved_at desc limit 1
),
vals(slug, total_ha, value_text) as (
  values
    ('cam-thanh', 797.10, 'Đất theo loại đến 31/12/2025 (tổng 797,10 ha), trong đó: sản xuất nông nghiệp 71,10 ha, lâm nghiệp 0,00 ha, chuyên dùng 348,60 ha, đất ở 318,60 ha.'),
    ('nghia-lo', 1703.90, 'Đất theo loại đến 31/12/2025 (tổng 1.703,90 ha), trong đó: sản xuất nông nghiệp 409,40 ha, lâm nghiệp 0,00 ha, chuyên dùng 513,50 ha, đất ở 510,40 ha.'),
    ('truong-quang-trong', 3468.30, 'Đất theo loại đến 31/12/2025 (tổng 3.468,30 ha), trong đó: sản xuất nông nghiệp 1.614,50 ha, lâm nghiệp 197,10 ha, chuyên dùng 609,60 ha, đất ở 529,50 ha.'),
    ('an-phu', 3369.60, 'Đất theo loại đến 31/12/2025 (tổng 3.369,60 ha), trong đó: sản xuất nông nghiệp 1.489,40 ha, lâm nghiệp 18,70 ha, chuyên dùng 365,20 ha, đất ở 457,20 ha.'),
    ('tinh-khe', 4526.90, 'Đất theo loại đến 31/12/2025 (tổng 4.526,90 ha), trong đó: sản xuất nông nghiệp 2.337,20 ha, lâm nghiệp 260,20 ha, chuyên dùng 505,10 ha, đất ở 459,70 ha.'),
    ('tho-phong', 6664.10, 'Đất theo loại đến 31/12/2025 (tổng 6.664,10 ha), trong đó: sản xuất nông nghiệp 3.601,00 ha, lâm nghiệp 1.142,80 ha, chuyên dùng 1.298,60 ha, đất ở 353,10 ha.'),
    ('truong-giang', 5126.30, 'Đất theo loại đến 31/12/2025 (tổng 5.126,30 ha), trong đó: sản xuất nông nghiệp 3.021,90 ha, lâm nghiệp 1.125,40 ha, chuyên dùng 364,90 ha, đất ở 211,50 ha.'),
    ('ba-gia', 6612.70, 'Đất theo loại đến 31/12/2025 (tổng 6.612,70 ha), trong đó: sản xuất nông nghiệp 4.157,90 ha, lâm nghiệp 1.418,70 ha, chuyên dùng 579,60 ha, đất ở 246,30 ha.'),
    ('son-tinh', 5978.10, 'Đất theo loại đến 31/12/2025 (tổng 5.978,10 ha), trong đó: sản xuất nông nghiệp 3.903,00 ha, lâm nghiệp 576,50 ha, chuyên dùng 601,80 ha, đất ở 393,10 ha.'),
    ('binh-son', 10002.40, 'Đất theo loại đến 31/12/2025 (tổng 10.002,40 ha), trong đó: sản xuất nông nghiệp 5.479,70 ha, lâm nghiệp 805,30 ha, chuyên dùng 2.021,30 ha, đất ở 732,90 ha.'),
    ('van-tuong', 11071.70, 'Đất theo loại đến 31/12/2025 (tổng 11.071,70 ha), trong đó: sản xuất nông nghiệp 5.585,40 ha, lâm nghiệp 1.423,60 ha, chuyên dùng 2.836,00 ha, đất ở 522,40 ha.'),
    ('binh-minh', 12860.40, 'Đất theo loại đến 31/12/2025 (tổng 12.860,40 ha), trong đó: sản xuất nông nghiệp 6.822,10 ha, lâm nghiệp 4.967,20 ha, chuyên dùng 550,40 ha, đất ở 180,30 ha.'),
    ('binh-chuong', 3080.60, 'Đất theo loại đến 31/12/2025 (tổng 3.080,60 ha), trong đó: sản xuất nông nghiệp 1.935,40 ha, lâm nghiệp 570,50 ha, chuyên dùng 237,60 ha, đất ở 150,50 ha.'),
    ('dong-son', 11497.70, 'Đất theo loại đến 31/12/2025 (tổng 11.497,70 ha), trong đó: sản xuất nông nghiệp 7.033,80 ha, lâm nghiệp 2.152,50 ha, chuyên dùng 947,70 ha, đất ở 564,50 ha.'),
    ('tra-bong', 13942.50, 'Đất theo loại đến 31/12/2025 (tổng 13.942,50 ha), trong đó: sản xuất nông nghiệp 3.663,90 ha, lâm nghiệp 9.253,60 ha, chuyên dùng 526,10 ha, đất ở 102,70 ha.'),
    ('thanh-bong', 13387.40, 'Đất theo loại đến 31/12/2025 (tổng 13.387,40 ha), trong đó: sản xuất nông nghiệp 3.276,70 ha, lâm nghiệp 9.555,90 ha, chuyên dùng 162,60 ha, đất ở 53,60 ha.'),
    ('dong-tra-bong', 7482.20, 'Đất theo loại đến 31/12/2025 (tổng 7.482,20 ha), trong đó: sản xuất nông nghiệp 1.910,40 ha, lâm nghiệp 4.947,40 ha, chuyên dùng 172,50 ha, đất ở 72,70 ha.'),
    ('ca-dam', 11217.20, 'Đất theo loại đến 31/12/2025 (tổng 11.217,20 ha), trong đó: sản xuất nông nghiệp 1.895,60 ha, lâm nghiệp 8.958,00 ha, chuyên dùng 105,00 ha, đất ở 28,40 ha.'),
    ('tay-tra', 17082.60, 'Đất theo loại đến 31/12/2025 (tổng 17.082,60 ha), trong đó: sản xuất nông nghiệp 4.374,80 ha, lâm nghiệp 11.876,90 ha, chuyên dùng 480,60 ha, đất ở 80,70 ha.'),
    ('tay-tra-bong', 12927.00, 'Đất theo loại đến 31/12/2025 (tổng 12.927,00 ha), trong đó: sản xuất nông nghiệp 4.708,50 ha, lâm nghiệp 7.085,40 ha, chuyên dùng 839,70 ha, đất ở 52,50 ha.'),
    ('tu-nghia', 4193.70, 'Đất theo loại đến 31/12/2025 (tổng 4.193,70 ha), trong đó: sản xuất nông nghiệp 2.478,50 ha, lâm nghiệp 0,20 ha, chuyên dùng 558,70 ha, đất ở 527,60 ha.'),
    ('ve-giang', 2421.30, 'Đất theo loại đến 31/12/2025 (tổng 2.421,30 ha), trong đó: sản xuất nông nghiệp 1.480,40 ha, lâm nghiệp 29,60 ha, chuyên dùng 245,30 ha, đất ở 238,70 ha.'),
    ('tra-giang', 9169.00, 'Đất theo loại đến 31/12/2025 (tổng 9.169,00 ha), trong đó: sản xuất nông nghiệp 2.414,40 ha, lâm nghiệp 5.468,40 ha, chuyên dùng 412,30 ha, đất ở 301,70 ha.'),
    ('nghia-giang', 4773.90, 'Đất theo loại đến 31/12/2025 (tổng 4.773,90 ha), trong đó: sản xuất nông nghiệp 2.979,60 ha, lâm nghiệp 493,80 ha, chuyên dùng 526,70 ha, đất ở 298,90 ha.'),
    ('son-ha', 16348.00, 'Đất theo loại đến 31/12/2025 (tổng 16.348,00 ha), trong đó: sản xuất nông nghiệp 5.238,20 ha, lâm nghiệp 9.543,00 ha, chuyên dùng 835,50 ha, đất ở 205,40 ha.'),
    ('son-ha-2', 15430.40, 'Đất theo loại đến 31/12/2025 (tổng 15.430,40 ha), trong đó: sản xuất nông nghiệp 5.554,80 ha, lâm nghiệp 8.667,90 ha, chuyên dùng 319,10 ha, đất ở 250,60 ha.'),
    ('son-linh', 12668.30, 'Đất theo loại đến 31/12/2025 (tổng 12.668,30 ha), trong đó: sản xuất nông nghiệp 4.732,70 ha, lâm nghiệp 7.081,10 ha, chuyên dùng 200,70 ha, đất ở 197,90 ha.'),
    ('son-thuy', 9576.50, 'Đất theo loại đến 31/12/2025 (tổng 9.576,50 ha), trong đó: sản xuất nông nghiệp 4.510,40 ha, lâm nghiệp 4.172,10 ha, chuyên dùng 176,50 ha, đất ở 145,30 ha.'),
    ('son-ky', 18807.00, 'Đất theo loại đến 31/12/2025 (tổng 18.807,00 ha), trong đó: sản xuất nông nghiệp 4.842,30 ha, lâm nghiệp 13.060,30 ha, chuyên dùng 228,00 ha, đất ở 94,70 ha.'),
    ('son-tay-thuong', 12240.50, 'Đất theo loại đến 31/12/2025 (tổng 12.240,50 ha), trong đó: sản xuất nông nghiệp 3.350,90 ha, lâm nghiệp 8.235,60 ha, chuyên dùng 392,00 ha, đất ở 56,30 ha.'),
    ('son-tay', 12708.80, 'Đất theo loại đến 31/12/2025 (tổng 12.708,80 ha), trong đó: sản xuất nông nghiệp 4.258,40 ha, lâm nghiệp 7.352,60 ha, chuyên dùng 702,20 ha, đất ở 112,00 ha.'),
    ('son-tay-ha', 13614.70, 'Đất theo loại đến 31/12/2025 (tổng 13.614,70 ha), trong đó: sản xuất nông nghiệp 3.832,50 ha, lâm nghiệp 9.314,40 ha, chuyên dùng 213,70 ha, đất ở 48,00 ha.'),
    ('son-mai', 11256.50, 'Đất theo loại đến 31/12/2025 (tổng 11.256,50 ha), trong đó: sản xuất nông nghiệp 1.796,50 ha, lâm nghiệp 8.944,30 ha, chuyên dùng 156,40 ha, đất ở 92,20 ha.'),
    ('minh-long', 12474.20, 'Đất theo loại đến 31/12/2025 (tổng 12.474,20 ha), trong đó: sản xuất nông nghiệp 2.302,20 ha, lâm nghiệp 9.599,90 ha, chuyên dùng 214,70 ha, đất ở 89,20 ha.'),
    ('nghia-hanh', 2442.40, 'Đất theo loại đến 31/12/2025 (tổng 2.442,40 ha), trong đó: sản xuất nông nghiệp 1.712,20 ha, lâm nghiệp 0,00 ha, chuyên dùng 267,70 ha, đất ở 249,30 ha.'),
    ('phuoc-giang', 5701.10, 'Đất theo loại đến 31/12/2025 (tổng 5.701,10 ha), trong đó: sản xuất nông nghiệp 2.752,10 ha, lâm nghiệp 2.054,70 ha, chuyên dùng 332,00 ha, đất ở 292,40 ha.'),
    ('dinh-cuong', 5395.30, 'Đất theo loại đến 31/12/2025 (tổng 5.395,30 ha), trong đó: sản xuất nông nghiệp 2.564,10 ha, lâm nghiệp 1.383,90 ha, chuyên dùng 437,00 ha, đất ở 452,80 ha.'),
    ('thien-tin', 9911.00, 'Đất theo loại đến 31/12/2025 (tổng 9.911,00 ha), trong đó: sản xuất nông nghiệp 2.150,00 ha, lâm nghiệp 6.746,10 ha, chuyên dùng 273,50 ha, đất ở 145,20 ha.'),
    ('mo-duc', 7616.30, 'Đất theo loại đến 31/12/2025 (tổng 7.616,30 ha), trong đó: sản xuất nông nghiệp 3.063,50 ha, lâm nghiệp 3.219,10 ha, chuyên dùng 711,80 ha, đất ở 261,00 ha.'),
    ('long-phung', 3588.70, 'Đất theo loại đến 31/12/2025 (tổng 3.588,70 ha), trong đó: sản xuất nông nghiệp 2.080,00 ha, lâm nghiệp 345,00 ha, chuyên dùng 355,80 ha, đất ở 237,80 ha.'),
    ('mo-cay', 4455.80, 'Đất theo loại đến 31/12/2025 (tổng 4.455,80 ha), trong đó: sản xuất nông nghiệp 2.614,90 ha, lâm nghiệp 787,60 ha, chuyên dùng 407,00 ha, đất ở 203,80 ha.'),
    ('lan-phong', 5651.70, 'Đất theo loại đến 31/12/2025 (tổng 5.651,70 ha), trong đó: sản xuất nông nghiệp 3.114,30 ha, lâm nghiệp 1.307,60 ha, chuyên dùng 617,20 ha, đất ở 195,90 ha.'),
    ('duc-pho', 6958.70, 'Đất theo loại đến 31/12/2025 (tổng 6.958,70 ha), trong đó: sản xuất nông nghiệp 3.332,30 ha, lâm nghiệp 1.883,30 ha, chuyên dùng 857,80 ha, đất ở 308,00 ha.'),
    ('tra-cau', 5377.10, 'Đất theo loại đến 31/12/2025 (tổng 5.377,10 ha), trong đó: sản xuất nông nghiệp 3.340,50 ha, lâm nghiệp 472,40 ha, chuyên dùng 538,50 ha, đất ở 327,30 ha.'),
    ('sa-huynh', 4960.70, 'Đất theo loại đến 31/12/2025 (tổng 4.960,70 ha), trong đó: sản xuất nông nghiệp 941,40 ha, lâm nghiệp 3.045,30 ha, chuyên dùng 331,50 ha, đất ở 199,00 ha.'),
    ('nguyen-nghiem', 9565.80, 'Đất theo loại đến 31/12/2025 (tổng 9.565,80 ha), trong đó: sản xuất nông nghiệp 3.830,80 ha, lâm nghiệp 4.599,00 ha, chuyên dùng 595,90 ha, đất ở 135,30 ha.'),
    ('khanh-cuong', 10365.30, 'Đất theo loại đến 31/12/2025 (tổng 10.365,30 ha), trong đó: sản xuất nông nghiệp 3.511,20 ha, lâm nghiệp 4.992,00 ha, chuyên dùng 1.073,90 ha, đất ở 271,60 ha.'),
    ('ba-to-2', 12101.30, 'Đất theo loại đến 31/12/2025 (tổng 12.101,30 ha), trong đó: sản xuất nông nghiệp 1.967,80 ha, lâm nghiệp 9.365,40 ha, chuyên dùng 231,90 ha, đất ở 104,50 ha.'),
    ('ba-vinh', 11499.60, 'Đất theo loại đến 31/12/2025 (tổng 11.499,60 ha), trong đó: sản xuất nông nghiệp 2.264,10 ha, lâm nghiệp 8.759,60 ha, chuyên dùng 119,50 ha, đất ở 58,90 ha.'),
    ('ba-dong', 10300.70, 'Đất theo loại đến 31/12/2025 (tổng 10.300,70 ha), trong đó: sản xuất nông nghiệp 1.614,40 ha, lâm nghiệp 7.772,60 ha, chuyên dùng 545,60 ha, đất ở 72,80 ha.'),
    ('ba-dinh', 9694.80, 'Đất theo loại đến 31/12/2025 (tổng 9.694,80 ha), trong đó: sản xuất nông nghiệp 2.179,20 ha, lâm nghiệp 7.195,10 ha, chuyên dùng 70,60 ha, đất ở 62,00 ha.'),
    ('dang-thuy-tram', 19940.80, 'Đất theo loại đến 31/12/2025 (tổng 19.940,80 ha), trong đó: sản xuất nông nghiệp 1.645,50 ha, lâm nghiệp 17.854,20 ha, chuyên dùng 262,20 ha, đất ở 35,30 ha.'),
    ('ba-to', 27439.80, 'Đất theo loại đến 31/12/2025 (tổng 27.439,80 ha), trong đó: sản xuất nông nghiệp 2.367,90 ha, lâm nghiệp 24.386,40 ha, chuyên dùng 178,00 ha, đất ở 78,00 ha.'),
    ('ba-vi', 12540.30, 'Đất theo loại đến 31/12/2025 (tổng 12.540,30 ha), trong đó: sản xuất nông nghiệp 3.222,90 ha, lâm nghiệp 8.579,30 ha, chuyên dùng 237,90 ha, đất ở 100,40 ha.'),
    ('ba-xa', 10278.70, 'Đất theo loại đến 31/12/2025 (tổng 10.278,70 ha), trong đó: sản xuất nông nghiệp 1.043,50 ha, lâm nghiệp 8.896,30 ha, chuyên dùng 88,60 ha, đất ở 40,60 ha.'),
    ('ly-son', 1039.90, 'Đất theo loại đến 31/12/2025 (tổng 1.039,90 ha), trong đó: sản xuất nông nghiệp 513,90 ha, lâm nghiệp 105,80 ha, chuyên dùng 181,70 ha, đất ở 75,40 ha.'),
    ('dak-cam', 6638.80, 'Đất theo loại đến 31/12/2025 (tổng 6.638,80 ha), trong đó: sản xuất nông nghiệp 5.032,10 ha, lâm nghiệp 20,70 ha, chuyên dùng 738,60 ha, đất ở 520,30 ha.'),
    ('kon-tum', 1913.30, 'Đất theo loại đến 31/12/2025 (tổng 1.913,30 ha), trong đó: sản xuất nông nghiệp 634,30 ha, lâm nghiệp 1,00 ha, chuyên dùng 641,30 ha, đất ở 601,90 ha.'),
    ('dak-bla', 1488.70, 'Đất theo loại đến 31/12/2025 (tổng 1.488,70 ha), trong đó: sản xuất nông nghiệp 584,30 ha, lâm nghiệp 0,00 ha, chuyên dùng 357,50 ha, đất ở 505,30 ha.'),
    ('ngok-bay', 6183.20, 'Đất theo loại đến 31/12/2025 (tổng 6.183,20 ha), trong đó: sản xuất nông nghiệp 3.794,30 ha, lâm nghiệp 0,00 ha, chuyên dùng 1.888,20 ha, đất ở 380,00 ha.'),
    ('ia-chim', 11518.30, 'Đất theo loại đến 31/12/2025 (tổng 11.518,30 ha), trong đó: sản xuất nông nghiệp 8.803,60 ha, lâm nghiệp 326,90 ha, chuyên dùng 1.581,80 ha, đất ở 492,20 ha.'),
    ('dak-ro-wa', 15778.10, 'Đất theo loại đến 31/12/2025 (tổng 15.778,10 ha), trong đó: sản xuất nông nghiệp 9.895,00 ha, lâm nghiệp 2.568,00 ha, chuyên dùng 1.756,80 ha, đất ở 779,00 ha.'),
    ('dak-pek', 18244.70, 'Đất theo loại đến 31/12/2025 (tổng 18.244,70 ha), trong đó: sản xuất nông nghiệp 9.711,00 ha, lâm nghiệp 7.306,50 ha, chuyên dùng 500,50 ha, đất ở 181,10 ha.'),
    ('dak-plo', 43341.80, 'Đất theo loại đến 31/12/2025 (tổng 43.341,80 ha), trong đó: sản xuất nông nghiệp 4.208,80 ha, lâm nghiệp 37.567,20 ha, chuyên dùng 513,30 ha, đất ở 60,80 ha.'),
    ('xop', 26546.80, 'Đất theo loại đến 31/12/2025 (tổng 26.546,80 ha), trong đó: sản xuất nông nghiệp 3.548,40 ha, lâm nghiệp 22.155,80 ha, chuyên dùng 302,80 ha, đất ở 56,00 ha.'),
    ('ngoc-linh', 18031.90, 'Đất theo loại đến 31/12/2025 (tổng 18.031,90 ha), trong đó: sản xuất nông nghiệp 4.110,10 ha, lâm nghiệp 13.474,80 ha, chuyên dùng 158,30 ha, đất ở 55,20 ha.'),
    ('dak-long', 28052.80, 'Đất theo loại đến 31/12/2025 (tổng 28.052,80 ha), trong đó: sản xuất nông nghiệp 4.686,30 ha, lâm nghiệp 22.254,80 ha, chuyên dùng 347,90 ha, đất ở 56,90 ha.'),
    ('dak-mon', 15075.80, 'Đất theo loại đến 31/12/2025 (tổng 15.075,80 ha), trong đó: sản xuất nông nghiệp 8.877,60 ha, lâm nghiệp 5.333,30 ha, chuyên dùng 313,20 ha, đất ở 110,40 ha.'),
    ('bo-y', 24288.20, 'Đất theo loại đến 31/12/2025 (tổng 24.288,20 ha), trong đó: sản xuất nông nghiệp 11.386,60 ha, lâm nghiệp 10.677,60 ha, chuyên dùng 1.094,40 ha, đất ở 479,30 ha.'),
    ('duc-nong', 32098.40, 'Đất theo loại đến 31/12/2025 (tổng 32.098,40 ha), trong đó: sản xuất nông nghiệp 11.123,30 ha, lâm nghiệp 19.371,20 ha, chuyên dùng 584,30 ha, đất ở 118,50 ha.'),
    ('sa-loong', 27483.00, 'Đất theo loại đến 31/12/2025 (tổng 27.483,00 ha), trong đó: sản xuất nông nghiệp 13.098,20 ha, lâm nghiệp 12.623,50 ha, chuyên dùng 579,90 ha, đất ở 190,00 ha.'),
    ('dak-to', 21756.90, 'Đất theo loại đến 31/12/2025 (tổng 21.756,90 ha), trong đó: sản xuất nông nghiệp 13.475,20 ha, lâm nghiệp 4.370,20 ha, chuyên dùng 1.661,80 ha, đất ở 405,40 ha.'),
    ('ngok-tu', 16109.20, 'Đất theo loại đến 31/12/2025 (tổng 16.109,20 ha), trong đó: sản xuất nông nghiệp 6.207,50 ha, lâm nghiệp 9.038,80 ha, chuyên dùng 344,40 ha, đất ở 57,60 ha.'),
    ('kon-dao', 13017.30, 'Đất theo loại đến 31/12/2025 (tổng 13.017,30 ha), trong đó: sản xuất nông nghiệp 6.875,10 ha, lâm nghiệp 5.256,00 ha, chuyên dùng 375,00 ha, đất ở 120,70 ha.'),
    ('dak-sao', 17301.80, 'Đất theo loại đến 31/12/2025 (tổng 17.301,80 ha), trong đó: sản xuất nông nghiệp 5.034,30 ha, lâm nghiệp 11.751,50 ha, chuyên dùng 93,00 ha, đất ở 63,40 ha.'),
    ('dak-to-kan', 13394.00, 'Đất theo loại đến 31/12/2025 (tổng 13.394,00 ha), trong đó: sản xuất nông nghiệp 5.888,70 ha, lâm nghiệp 6.874,80 ha, chuyên dùng 194,00 ha, đất ở 67,80 ha.'),
    ('tu-mo-rong', 15230.20, 'Đất theo loại đến 31/12/2025 (tổng 15.230,20 ha), trong đó: sản xuất nông nghiệp 4.458,70 ha, lâm nghiệp 9.939,70 ha, chuyên dùng 399,60 ha, đất ở 101,30 ha.'),
    ('mang-ri', 39943.00, 'Đất theo loại đến 31/12/2025 (tổng 39.943,00 ha), trong đó: sản xuất nông nghiệp 8.146,50 ha, lâm nghiệp 30.704,20 ha, chuyên dùng 437,40 ha, đất ở 169,70 ha.'),
    ('mang-but', 41743.00, 'Đất theo loại đến 31/12/2025 (tổng 41.743,00 ha), trong đó: sản xuất nông nghiệp 4.752,30 ha, lâm nghiệp 35.661,70 ha, chuyên dùng 211,70 ha, đất ở 167,10 ha.'),
    ('mang-den', 39608.10, 'Đất theo loại đến 31/12/2025 (tổng 39.608,10 ha), trong đó: sản xuất nông nghiệp 6.490,10 ha, lâm nghiệp 30.678,20 ha, chuyên dùng 806,90 ha, đất ở 291,70 ha.'),
    ('kon-plong', 55851.80, 'Đất theo loại đến 31/12/2025 (tổng 55.851,80 ha), trong đó: sản xuất nông nghiệp 7.172,40 ha, lâm nghiệp 46.535,00 ha, chuyên dùng 931,00 ha, đất ở 222,60 ha.'),
    ('dak-rve', 21288.00, 'Đất theo loại đến 31/12/2025 (tổng 21.288,00 ha), trong đó: sản xuất nông nghiệp 4.036,50 ha, lâm nghiệp 16.312,90 ha, chuyên dùng 349,20 ha, đất ở 68,50 ha.'),
    ('dak-koi', 45070.30, 'Đất theo loại đến 31/12/2025 (tổng 45.070,30 ha), trong đó: sản xuất nông nghiệp 6.283,00 ha, lâm nghiệp 37.771,70 ha, chuyên dùng 307,60 ha, đất ở 43,90 ha.'),
    ('kon-braih', 25103.80, 'Đất theo loại đến 31/12/2025 (tổng 25.103,80 ha), trong đó: sản xuất nông nghiệp 14.444,80 ha, lâm nghiệp 8.616,70 ha, chuyên dùng 1.016,80 ha, đất ở 177,00 ha.'),
    ('dak-ha', 10422.00, 'Đất theo loại đến 31/12/2025 (tổng 10.422,00 ha), trong đó: sản xuất nông nghiệp 7.880,00 ha, lâm nghiệp 5,40 ha, chuyên dùng 1.900,60 ha, đất ở 392,10 ha.'),
    ('dak-pxi', 32543.40, 'Đất theo loại đến 31/12/2025 (tổng 32.543,40 ha), trong đó: sản xuất nông nghiệp 7.653,50 ha, lâm nghiệp 23.697,00 ha, chuyên dùng 699,20 ha, đất ở 59,00 ha.'),
    ('dak-ui', 13248.10, 'Đất theo loại đến 31/12/2025 (tổng 13.248,10 ha), trong đó: sản xuất nông nghiệp 5.762,80 ha, lâm nghiệp 6.262,20 ha, chuyên dùng 612,70 ha, đất ở 85,00 ha.'),
    ('dak-mar', 11262.60, 'Đất theo loại đến 31/12/2025 (tổng 11.262,60 ha), trong đó: sản xuất nông nghiệp 6.658,20 ha, lâm nghiệp 2.986,90 ha, chuyên dùng 1.062,00 ha, đất ở 243,50 ha.'),
    ('ngok-reo', 17046.30, 'Đất theo loại đến 31/12/2025 (tổng 17.046,30 ha), trong đó: sản xuất nông nghiệp 9.748,60 ha, lâm nghiệp 6.549,50 ha, chuyên dùng 304,80 ha, đất ở 84,00 ha.'),
    ('sa-thay', 13428.90, 'Đất theo loại đến 31/12/2025 (tổng 13.428,90 ha), trong đó: sản xuất nông nghiệp 7.682,30 ha, lâm nghiệp 4.783,60 ha, chuyên dùng 348,90 ha, đất ở 209,60 ha.'),
    ('ro-koi', 29809.90, 'Đất theo loại đến 31/12/2025 (tổng 29.809,90 ha), trong đó: sản xuất nông nghiệp 4.816,50 ha, lâm nghiệp 24.448,20 ha, chuyên dùng 247,60 ha, đất ở 51,40 ha.'),
    ('sa-binh', 14455.60, 'Đất theo loại đến 31/12/2025 (tổng 14.455,60 ha), trong đó: sản xuất nông nghiệp 9.962,80 ha, lâm nghiệp 1.389,90 ha, chuyên dùng 633,60 ha, đất ở 184,10 ha.'),
    ('mo-rai', 58048.30, 'Đất theo loại đến 31/12/2025 (tổng 58.048,30 ha), trong đó: sản xuất nông nghiệp 9.996,80 ha, lâm nghiệp 46.824,40 ha, chuyên dùng 407,80 ha, đất ở 166,50 ha.'),
    ('ya-ly', 27001.90, 'Đất theo loại đến 31/12/2025 (tổng 27.001,90 ha), trong đó: sản xuất nông nghiệp 13.160,10 ha, lâm nghiệp 10.668,00 ha, chuyên dùng 323,90 ha, đất ở 267,70 ha.'),
    ('ia-dal', 21844.80, 'Đất theo loại đến 31/12/2025 (tổng 21.844,80 ha), trong đó: sản xuất nông nghiệp 1.656,50 ha, lâm nghiệp 19.493,00 ha, chuyên dùng 407,70 ha, đất ở 62,50 ha.'),
    ('ia-toi', 76076.70, 'Đất theo loại đến 31/12/2025 (tổng 76.076,70 ha), trong đó: sản xuất nông nghiệp 9.386,60 ha, lâm nghiệp 61.100,10 ha, chuyên dùng 1.145,80 ha, đất ở 132,70 ha.')
),
targets as (
  select l.id as location_id, v.slug, v.total_ha, v.value_text
  from vals v join locations l on l.slug = v.slug
),
old as (
  select f.id, f.location_id, f.indicator, f.level::text as level, f.value_numeric, f.period_label
  from facts f join targets t on t.location_id = f.location_id
  where f.indicator = 'land_use_by_type' and f.status = 'approved' and f.is_p1_locked = false
),
upd as (
  update facts f
  set value_text = t.value_text, value_numeric = t.total_ha, unit = 'ha',
      period_label = '31/12/2025', section = 1,
      level = 'P1'::verify_level, is_p1_locked = true,
      source_id = (select id from src), updated_at = now()
  from targets t
  where f.location_id = t.location_id and f.indicator = 'land_use_by_type'
    and f.status = 'approved' and f.is_p1_locked = false
  returning f.id, f.location_id
),
ins as (
  insert into facts (location_id, section, indicator, value_text, value_numeric, unit,
                     period_label, scope, level, status, source_id, is_p1_locked)
  select t.location_id, 1, 'land_use_by_type', t.value_text, t.total_ha, 'ha',
         '31/12/2025', 'provincial_boundary_2025', 'P1'::verify_level, 'approved'::fact_status,
         (select id from src), true
  from targets t
  where not exists (select 1 from facts f
                    where f.location_id = t.location_id and f.indicator = 'land_use_by_type'
                      and f.status = 'approved')
  returning id, location_id
),
changed as (
  select id, location_id, 'update' as kind from upd
  union all
  select id, location_id, 'insert' as kind from ins
)
insert into update_history (entity_table, entity_id, action, actor, old_value, new_value)
select 'facts', c.id, 'update_commune_land_yearbook_p1', 'admin:baoceoai@gmail.com',
       coalesce((select jsonb_build_object('indicator', o.indicator, 'level', o.level,
                                           'value_numeric', o.value_numeric, 'period_label', o.period_label)
                 from old o where o.id = c.id),
                '{"note":"fact moi, chua co so cu"}'::jsonb),
       jsonb_build_object('level', 'P1', 'indicator', 'land_use_by_type', 'kind', c.kind,
                          'note', 'Bao yeu cau nap dien tich dat chia theo loai tung xa tu nien giam Bang 3, danh dau P1, 17/12/2026')
from changed c
where not exists (select 1 from update_history h
                  where h.entity_table = 'facts' and h.entity_id = c.id
                    and h.action = 'update_commune_land_yearbook_p1'
                    and h.created_at > now() - interval '1 day');

select count(*) as so_xa_p1_dat_theo_loai,
       sum(f.value_numeric) as tong_ha
from facts f join locations l on l.id = f.location_id
where f.indicator = 'land_use_by_type' and f.status = 'approved'
  and f.level = 'P1' and f.is_p1_locked = true and l.slug <> 'quang-ngai';

select l.slug, f.level, f.is_p1_locked, f.value_numeric, f.unit, f.period_label, f.value_text
from facts f join locations l on l.id = f.location_id
where f.indicator = 'land_use_by_type' and f.status = 'approved'
  and l.slug in ('dong-son', 'binh-son', 'cam-thanh')
order by l.slug;

commit;
