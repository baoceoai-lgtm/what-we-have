-- CHÚNG TA CÓ GÌ? — Cập nhật diện tích, dân số, mật độ 96 xã/phường/đặc khu từ niên giám, đánh dấu P1
-- Bảo yêu cầu 17/12/2026. Nguồn: Niên giám thống kê tỉnh Quảng Ngãi (Bảo cung cấp), Bảng 6.
-- Tổng kiểm tra: diện tích 14.825,97 km²; dân số trung bình 2025: 1.881.239 người. Số lẻ 2 chữ số.
-- Chỉ sửa 3 chỉ tiêu này; fact đã khóa P1 không đụng. Chạy lại an toàn.
begin;

with src as (
  select id from sources
  where title like 'Niên giám thống kê tỉnh Quảng Ngãi (Bảo cung cấp) — Bảng 6%'
  order by retrieved_at desc limit 1
),
vals(slug, area_km2, population, density, area_text, pop_text, dens_text) as (
  values
    ('cam-thanh', 7.97, 46141, 5788.38, 'Diện tích tự nhiên 7,97 km².', 'Dân số trung bình năm 2025: 46.141 người.', 'Mật độ dân số năm 2025: 5.788,38 người/km².'),
    ('nghia-lo', 17.04, 69373, 4071.54, 'Diện tích tự nhiên 17,04 km².', 'Dân số trung bình năm 2025: 69.373 người.', 'Mật độ dân số năm 2025: 4.071,54 người/km².'),
    ('truong-quang-trong', 34.68, 43163, 1244.48, 'Diện tích tự nhiên 34,68 km².', 'Dân số trung bình năm 2025: 43.163 người.', 'Mật độ dân số năm 2025: 1.244,48 người/km².'),
    ('an-phu', 33.70, 55655, 1651.67, 'Diện tích tự nhiên 33,70 km².', 'Dân số trung bình năm 2025: 55.655 người.', 'Mật độ dân số năm 2025: 1.651,67 người/km².'),
    ('tinh-khe', 45.27, 45037, 994.88, 'Diện tích tự nhiên 45,27 km².', 'Dân số trung bình năm 2025: 45.037 người.', 'Mật độ dân số năm 2025: 994,88 người/km².'),
    ('tho-phong', 66.64, 25100, 376.64, 'Diện tích tự nhiên 66,64 km².', 'Dân số trung bình năm 2025: 25.100 người.', 'Mật độ dân số năm 2025: 376,64 người/km².'),
    ('truong-giang', 51.26, 19846, 387.14, 'Diện tích tự nhiên 51,26 km².', 'Dân số trung bình năm 2025: 19.846 người.', 'Mật độ dân số năm 2025: 387,14 người/km².'),
    ('ba-gia', 66.13, 16948, 256.29, 'Diện tích tự nhiên 66,13 km².', 'Dân số trung bình năm 2025: 16.948 người.', 'Mật độ dân số năm 2025: 256,29 người/km².'),
    ('son-tinh', 59.78, 35950, 601.36, 'Diện tích tự nhiên 59,78 km².', 'Dân số trung bình năm 2025: 35.950 người.', 'Mật độ dân số năm 2025: 601,36 người/km².'),
    ('binh-son', 100.02, 72394, 723.77, 'Diện tích tự nhiên 100,02 km².', 'Dân số trung bình năm 2025: 72.394 người.', 'Mật độ dân số năm 2025: 723,77 người/km².'),
    ('van-tuong', 110.72, 49744, 449.29, 'Diện tích tự nhiên 110,72 km².', 'Dân số trung bình năm 2025: 49.744 người.', 'Mật độ dân số năm 2025: 449,29 người/km².'),
    ('binh-minh', 128.60, 15040, 116.95, 'Diện tích tự nhiên 128,60 km².', 'Dân số trung bình năm 2025: 15.040 người.', 'Mật độ dân số năm 2025: 116,95 người/km².'),
    ('binh-chuong', 30.81, 13523, 438.97, 'Diện tích tự nhiên 30,81 km².', 'Dân số trung bình năm 2025: 13.523 người.', 'Mật độ dân số năm 2025: 438,97 người/km².'),
    ('dong-son', 114.98, 44657, 388.40, 'Diện tích tự nhiên 114,98 km².', 'Dân số trung bình năm 2025: 44.657 người.', 'Mật độ dân số năm 2025: 388,40 người/km².'),
    ('tra-bong', 139.42, 17112, 122.73, 'Diện tích tự nhiên 139,42 km².', 'Dân số trung bình năm 2025: 17.112 người.', 'Mật độ dân số năm 2025: 122,73 người/km².'),
    ('thanh-bong', 133.87, 7028, 52.50, 'Diện tích tự nhiên 133,87 km².', 'Dân số trung bình năm 2025: 7.028 người.', 'Mật độ dân số năm 2025: 52,50 người/km².'),
    ('dong-tra-bong', 74.82, 9694, 129.56, 'Diện tích tự nhiên 74,82 km².', 'Dân số trung bình năm 2025: 9.694 người.', 'Mật độ dân số năm 2025: 129,56 người/km².'),
    ('ca-dam', 112.17, 4106, 36.60, 'Diện tích tự nhiên 112,17 km².', 'Dân số trung bình năm 2025: 4.106 người.', 'Mật độ dân số năm 2025: 36,60 người/km².'),
    ('tay-tra', 170.83, 11243, 65.82, 'Diện tích tự nhiên 170,83 km².', 'Dân số trung bình năm 2025: 11.243 người.', 'Mật độ dân số năm 2025: 65,82 người/km².'),
    ('tay-tra-bong', 129.27, 7796, 60.31, 'Diện tích tự nhiên 129,27 km².', 'Dân số trung bình năm 2025: 7.796 người.', 'Mật độ dân số năm 2025: 60,31 người/km².'),
    ('tu-nghia', 41.94, 47773, 1139.15, 'Diện tích tự nhiên 41,94 km².', 'Dân số trung bình năm 2025: 47.773 người.', 'Mật độ dân số năm 2025: 1.139,15 người/km².'),
    ('ve-giang', 24.21, 33943, 1401.83, 'Diện tích tự nhiên 24,21 km².', 'Dân số trung bình năm 2025: 33.943 người.', 'Mật độ dân số năm 2025: 1.401,83 người/km².'),
    ('tra-giang', 91.69, 17177, 187.34, 'Diện tích tự nhiên 91,69 km².', 'Dân số trung bình năm 2025: 17.177 người.', 'Mật độ dân số năm 2025: 187,34 người/km².'),
    ('nghia-giang', 47.74, 32872, 688.58, 'Diện tích tự nhiên 47,74 km².', 'Dân số trung bình năm 2025: 32.872 người.', 'Mật độ dân số năm 2025: 688,58 người/km².'),
    ('son-ha', 163.48, 19183, 117.34, 'Diện tích tự nhiên 163,48 km².', 'Dân số trung bình năm 2025: 19.183 người.', 'Mật độ dân số năm 2025: 117,34 người/km².'),
    ('son-ha-2', 154.30, 22251, 144.20, 'Diện tích tự nhiên 154,30 km².', 'Dân số trung bình năm 2025: 22.251 người.', 'Mật độ dân số năm 2025: 144,20 người/km².'),
    ('son-linh', 126.68, 15548, 122.73, 'Diện tích tự nhiên 126,68 km².', 'Dân số trung bình năm 2025: 15.548 người.', 'Mật độ dân số năm 2025: 122,73 người/km².'),
    ('son-thuy', 95.77, 11765, 122.85, 'Diện tích tự nhiên 95,77 km².', 'Dân số trung bình năm 2025: 11.765 người.', 'Mật độ dân số năm 2025: 122,85 người/km².'),
    ('son-ky', 188.07, 11172, 59.40, 'Diện tích tự nhiên 188,07 km².', 'Dân số trung bình năm 2025: 11.172 người.', 'Mật độ dân số năm 2025: 59,40 người/km².'),
    ('son-tay-thuong', 122.40, 7004, 57.22, 'Diện tích tự nhiên 122,40 km².', 'Dân số trung bình năm 2025: 7.004 người.', 'Mật độ dân số năm 2025: 57,22 người/km².'),
    ('son-tay', 127.09, 9833, 77.37, 'Diện tích tự nhiên 127,09 km².', 'Dân số trung bình năm 2025: 9.833 người.', 'Mật độ dân số năm 2025: 77,37 người/km².'),
    ('son-tay-ha', 136.15, 5397, 39.64, 'Diện tích tự nhiên 136,15 km².', 'Dân số trung bình năm 2025: 5.397 người.', 'Mật độ dân số năm 2025: 39,64 người/km².'),
    ('son-mai', 112.57, 9861, 87.60, 'Diện tích tự nhiên 112,57 km².', 'Dân số trung bình năm 2025: 9.861 người.', 'Mật độ dân số năm 2025: 87,60 người/km².'),
    ('minh-long', 124.74, 9629, 77.19, 'Diện tích tự nhiên 124,74 km².', 'Dân số trung bình năm 2025: 9.629 người.', 'Mật độ dân số năm 2025: 77,19 người/km².'),
    ('nghia-hanh', 24.42, 24032, 983.96, 'Diện tích tự nhiên 24,42 km².', 'Dân số trung bình năm 2025: 24.032 người.', 'Mật độ dân số năm 2025: 983,96 người/km².'),
    ('phuoc-giang', 57.01, 16934, 297.03, 'Diện tích tự nhiên 57,01 km².', 'Dân số trung bình năm 2025: 16.934 người.', 'Mật độ dân số năm 2025: 297,03 người/km².'),
    ('dinh-cuong', 53.95, 28034, 519.60, 'Diện tích tự nhiên 53,95 km².', 'Dân số trung bình năm 2025: 28.034 người.', 'Mật độ dân số năm 2025: 519,60 người/km².'),
    ('thien-tin', 99.11, 14590, 147.21, 'Diện tích tự nhiên 99,11 km².', 'Dân số trung bình năm 2025: 14.590 người.', 'Mật độ dân số năm 2025: 147,21 người/km².'),
    ('mo-duc', 76.16, 26014, 341.56, 'Diện tích tự nhiên 76,16 km².', 'Dân số trung bình năm 2025: 26.014 người.', 'Mật độ dân số năm 2025: 341,56 người/km².'),
    ('long-phung', 35.89, 31354, 873.68, 'Diện tích tự nhiên 35,89 km².', 'Dân số trung bình năm 2025: 31.354 người.', 'Mật độ dân số năm 2025: 873,68 người/km².'),
    ('mo-cay', 44.56, 30346, 681.04, 'Diện tích tự nhiên 44,56 km².', 'Dân số trung bình năm 2025: 30.346 người.', 'Mật độ dân số năm 2025: 681,04 người/km².'),
    ('lan-phong', 56.52, 27158, 480.53, 'Diện tích tự nhiên 56,52 km².', 'Dân số trung bình năm 2025: 27.158 người.', 'Mật độ dân số năm 2025: 480,53 người/km².'),
    ('duc-pho', 69.59, 31376, 450.89, 'Diện tích tự nhiên 69,59 km².', 'Dân số trung bình năm 2025: 31.376 người.', 'Mật độ dân số năm 2025: 450,89 người/km².'),
    ('tra-cau', 53.77, 34209, 636.20, 'Diện tích tự nhiên 53,77 km².', 'Dân số trung bình năm 2025: 34.209 người.', 'Mật độ dân số năm 2025: 636,20 người/km².'),
    ('sa-huynh', 49.61, 28146, 567.38, 'Diện tích tự nhiên 49,61 km².', 'Dân số trung bình năm 2025: 28.146 người.', 'Mật độ dân số năm 2025: 567,38 người/km².'),
    ('nguyen-nghiem', 95.66, 13238, 138.39, 'Diện tích tự nhiên 95,66 km².', 'Dân số trung bình năm 2025: 13.238 người.', 'Mật độ dân số năm 2025: 138,39 người/km².'),
    ('khanh-cuong', 103.65, 18009, 173.74, 'Diện tích tự nhiên 103,65 km².', 'Dân số trung bình năm 2025: 18.009 người.', 'Mật độ dân số năm 2025: 173,74 người/km².'),
    ('ba-to-2', 121.01, 11785, 97.39, 'Diện tích tự nhiên 121,01 km².', 'Dân số trung bình năm 2025: 11.785 người.', 'Mật độ dân số năm 2025: 97,39 người/km².'),
    ('ba-vinh', 115.00, 6323, 54.98, 'Diện tích tự nhiên 115,00 km².', 'Dân số trung bình năm 2025: 6.323 người.', 'Mật độ dân số năm 2025: 54,98 người/km².'),
    ('ba-dong', 103.01, 7539, 73.19, 'Diện tích tự nhiên 103,01 km².', 'Dân số trung bình năm 2025: 7.539 người.', 'Mật độ dân số năm 2025: 73,19 người/km².'),
    ('ba-dinh', 96.95, 7052, 72.74, 'Diện tích tự nhiên 96,95 km².', 'Dân số trung bình năm 2025: 7.052 người.', 'Mật độ dân số năm 2025: 72,74 người/km².'),
    ('dang-thuy-tram', 199.41, 4376, 21.94, 'Diện tích tự nhiên 199,41 km².', 'Dân số trung bình năm 2025: 4.376 người.', 'Mật độ dân số năm 2025: 21,94 người/km².'),
    ('ba-to', 274.40, 9431, 34.37, 'Diện tích tự nhiên 274,40 km².', 'Dân số trung bình năm 2025: 9.431 người.', 'Mật độ dân số năm 2025: 34,37 người/km².'),
    ('ba-vi', 125.40, 10902, 86.94, 'Diện tích tự nhiên 125,40 km².', 'Dân số trung bình năm 2025: 10.902 người.', 'Mật độ dân số năm 2025: 86,94 người/km².'),
    ('ba-xa', 102.79, 5123, 49.84, 'Diện tích tự nhiên 102,79 km².', 'Dân số trung bình năm 2025: 5.123 người.', 'Mật độ dân số năm 2025: 49,84 người/km².'),
    ('ly-son', 10.40, 19788, 1902.95, 'Diện tích tự nhiên 10,40 km².', 'Dân số trung bình năm 2025: 19.788 người.', 'Mật độ dân số năm 2025: 1.902,95 người/km².'),
    ('dak-cam', 66.39, 28958, 436.19, 'Diện tích tự nhiên 66,39 km².', 'Dân số trung bình năm 2025: 28.958 người.', 'Mật độ dân số năm 2025: 436,19 người/km².'),
    ('kon-tum', 19.13, 68881, 3600.12, 'Diện tích tự nhiên 19,13 km².', 'Dân số trung bình năm 2025: 68.881 người.', 'Mật độ dân số năm 2025: 3.600,12 người/km².'),
    ('dak-bla', 14.89, 21086, 1416.40, 'Diện tích tự nhiên 14,89 km².', 'Dân số trung bình năm 2025: 21.086 người.', 'Mật độ dân số năm 2025: 1.416,40 người/km².'),
    ('ngok-bay', 61.83, 23592, 381.55, 'Diện tích tự nhiên 61,83 km².', 'Dân số trung bình năm 2025: 23.592 người.', 'Mật độ dân số năm 2025: 381,55 người/km².'),
    ('ia-chim', 115.18, 20973, 182.08, 'Diện tích tự nhiên 115,18 km².', 'Dân số trung bình năm 2025: 20.973 người.', 'Mật độ dân số năm 2025: 182,08 người/km².'),
    ('dak-ro-wa', 157.78, 24685, 156.45, 'Diện tích tự nhiên 157,78 km².', 'Dân số trung bình năm 2025: 24.685 người.', 'Mật độ dân số năm 2025: 156,45 người/km².'),
    ('dak-pek', 182.45, 17276, 94.69, 'Diện tích tự nhiên 182,45 km².', 'Dân số trung bình năm 2025: 17.276 người.', 'Mật độ dân số năm 2025: 94,69 người/km².'),
    ('dak-plo', 433.42, 5561, 12.83, 'Diện tích tự nhiên 433,42 km².', 'Dân số trung bình năm 2025: 5.561 người.', 'Mật độ dân số năm 2025: 12,83 người/km².'),
    ('xop', 265.47, 6163, 23.22, 'Diện tích tự nhiên 265,47 km².', 'Dân số trung bình năm 2025: 6.163 người.', 'Mật độ dân số năm 2025: 23,22 người/km².'),
    ('ngoc-linh', 180.32, 6375, 35.35, 'Diện tích tự nhiên 180,32 km².', 'Dân số trung bình năm 2025: 6.375 người.', 'Mật độ dân số năm 2025: 35,35 người/km².'),
    ('dak-long', 280.53, 6664, 23.76, 'Diện tích tự nhiên 280,53 km².', 'Dân số trung bình năm 2025: 6.664 người.', 'Mật độ dân số năm 2025: 23,76 người/km².'),
    ('dak-mon', 150.76, 11948, 79.25, 'Diện tích tự nhiên 150,76 km².', 'Dân số trung bình năm 2025: 11.948 người.', 'Mật độ dân số năm 2025: 79,25 người/km².'),
    ('bo-y', 242.88, 38974, 160.46, 'Diện tích tự nhiên 242,88 km².', 'Dân số trung bình năm 2025: 38.974 người.', 'Mật độ dân số năm 2025: 160,46 người/km².'),
    ('duc-nong', 320.98, 15894, 49.52, 'Diện tích tự nhiên 320,98 km².', 'Dân số trung bình năm 2025: 15.894 người.', 'Mật độ dân số năm 2025: 49,52 người/km².'),
    ('sa-loong', 274.83, 12557, 45.69, 'Diện tích tự nhiên 274,83 km².', 'Dân số trung bình năm 2025: 12.557 người.', 'Mật độ dân số năm 2025: 45,69 người/km².'),
    ('dak-to', 217.57, 33985, 156.20, 'Diện tích tự nhiên 217,57 km².', 'Dân số trung bình năm 2025: 33.985 người.', 'Mật độ dân số năm 2025: 156,20 người/km².'),
    ('ngok-tu', 161.09, 7518, 46.67, 'Diện tích tự nhiên 161,09 km².', 'Dân số trung bình năm 2025: 7.518 người.', 'Mật độ dân số năm 2025: 46,67 người/km².'),
    ('kon-dao', 130.17, 12725, 97.75, 'Diện tích tự nhiên 130,17 km².', 'Dân số trung bình năm 2025: 12.725 người.', 'Mật độ dân số năm 2025: 97,75 người/km².'),
    ('dak-sao', 173.02, 6844, 39.56, 'Diện tích tự nhiên 173,02 km².', 'Dân số trung bình năm 2025: 6.844 người.', 'Mật độ dân số năm 2025: 39,56 người/km².'),
    ('dak-to-kan', 133.94, 8940, 66.75, 'Diện tích tự nhiên 133,94 km².', 'Dân số trung bình năm 2025: 8.940 người.', 'Mật độ dân số năm 2025: 66,75 người/km².'),
    ('tu-mo-rong', 152.30, 6406, 42.06, 'Diện tích tự nhiên 152,30 km².', 'Dân số trung bình năm 2025: 6.406 người.', 'Mật độ dân số năm 2025: 42,06 người/km².'),
    ('mang-ri', 399.43, 9089, 22.75, 'Diện tích tự nhiên 399,43 km².', 'Dân số trung bình năm 2025: 9.089 người.', 'Mật độ dân số năm 2025: 22,75 người/km².'),
    ('mang-but', 417.43, 9532, 22.83, 'Diện tích tự nhiên 417,43 km².', 'Dân số trung bình năm 2025: 9.532 người.', 'Mật độ dân số năm 2025: 22,83 người/km².'),
    ('mang-den', 396.08, 10309, 26.03, 'Diện tích tự nhiên 396,08 km².', 'Dân số trung bình năm 2025: 10.309 người.', 'Mật độ dân số năm 2025: 26,03 người/km².'),
    ('kon-plong', 558.52, 10113, 18.11, 'Diện tích tự nhiên 558,52 km².', 'Dân số trung bình năm 2025: 10.113 người.', 'Mật độ dân số năm 2025: 18,11 người/km².'),
    ('dak-rve', 212.88, 8322, 39.09, 'Diện tích tự nhiên 212,88 km².', 'Dân số trung bình năm 2025: 8.322 người.', 'Mật độ dân số năm 2025: 39,09 người/km².'),
    ('dak-koi', 450.70, 6199, 13.75, 'Diện tích tự nhiên 450,70 km².', 'Dân số trung bình năm 2025: 6.199 người.', 'Mật độ dân số năm 2025: 13,75 người/km².'),
    ('kon-braih', 251.04, 18270, 72.78, 'Diện tích tự nhiên 251,04 km².', 'Dân số trung bình năm 2025: 18.270 người.', 'Mật độ dân số năm 2025: 72,78 người/km².'),
    ('dak-ha', 104.22, 32796, 314.68, 'Diện tích tự nhiên 104,22 km².', 'Dân số trung bình năm 2025: 32.796 người.', 'Mật độ dân số năm 2025: 314,68 người/km².'),
    ('dak-pxi', 325.43, 10120, 31.10, 'Diện tích tự nhiên 325,43 km².', 'Dân số trung bình năm 2025: 10.120 người.', 'Mật độ dân số năm 2025: 31,10 người/km².'),
    ('dak-ui', 132.48, 11318, 85.43, 'Diện tích tự nhiên 132,48 km².', 'Dân số trung bình năm 2025: 11.318 người.', 'Mật độ dân số năm 2025: 85,43 người/km².'),
    ('dak-mar', 112.63, 18420, 163.55, 'Diện tích tự nhiên 112,63 km².', 'Dân số trung bình năm 2025: 18.420 người.', 'Mật độ dân số năm 2025: 163,55 người/km².'),
    ('ngok-reo', 170.46, 11020, 64.65, 'Diện tích tự nhiên 170,46 km².', 'Dân số trung bình năm 2025: 11.020 người.', 'Mật độ dân số năm 2025: 64,65 người/km².'),
    ('sa-thay', 134.29, 19041, 141.79, 'Diện tích tự nhiên 134,29 km².', 'Dân số trung bình năm 2025: 19.041 người.', 'Mật độ dân số năm 2025: 141,79 người/km².'),
    ('ro-koi', 298.10, 6055, 20.31, 'Diện tích tự nhiên 298,10 km².', 'Dân số trung bình năm 2025: 6.055 người.', 'Mật độ dân số năm 2025: 20,31 người/km².'),
    ('sa-binh', 144.56, 15873, 109.81, 'Diện tích tự nhiên 144,56 km².', 'Dân số trung bình năm 2025: 15.873 người.', 'Mật độ dân số năm 2025: 109,81 người/km².'),
    ('mo-rai', 580.48, 5962, 10.27, 'Diện tích tự nhiên 580,48 km².', 'Dân số trung bình năm 2025: 5.962 người.', 'Mật độ dân số năm 2025: 10,27 người/km².'),
    ('ya-ly', 270.02, 10225, 37.87, 'Diện tích tự nhiên 270,02 km².', 'Dân số trung bình năm 2025: 10.225 người.', 'Mật độ dân số năm 2025: 37,87 người/km².'),
    ('ia-dal', 218.45, 5755, 26.34, 'Diện tích tự nhiên 218,45 km².', 'Dân số trung bình năm 2025: 5.755 người.', 'Mật độ dân số năm 2025: 26,34 người/km².'),
    ('ia-toi', 760.77, 8098, 10.64, 'Diện tích tự nhiên 760,77 km².', 'Dân số trung bình năm 2025: 8.098 người.', 'Mật độ dân số năm 2025: 10,64 người/km².')
),
targets as (
  select l.id as location_id, v.slug, k.kind, k.section, k.indicator, k.value_text, k.value_numeric, k.unit
  from vals v
  join locations l on l.slug = v.slug
  cross join lateral (values
    ('area', 1, 'area_km2', v.area_text, v.area_km2::numeric, 'km²'),
    ('population', 2, 'population', v.pop_text, v.population::numeric, 'người'),
    ('density', 2, 'population_density_calc', v.dens_text, v.density::numeric, 'người/km²')
  ) as k(kind, section, indicator, value_text, value_numeric, unit)
),
old_facts as (
  select t.location_id, t.slug, t.kind, f.id as fact_id,
         f.indicator as old_indicator, f.value_text as old_text,
         f.value_numeric as old_numeric, f.period_label as old_period, f.level::text as old_level
  from targets t
  join facts f on f.location_id = t.location_id
    and f.status = 'approved'
    and f.is_p1_locked = false
    and ((t.kind = 'area' and f.indicator = 'area_km2')
      or (t.kind = 'population' and f.indicator = 'population')
      or (t.kind = 'density' and f.indicator in ('population_density_calc','population_density','mat_do_dan_so_tinh')))
),
upd as (
  update facts f
  set value_text = t.value_text,
      value_numeric = t.value_numeric,
      unit = t.unit,
      period_label = '2025',
      level = 'P1'::verify_level,
      is_p1_locked = true,
      source_id = (select id from src),
      updated_at = now()
  from targets t
  join old_facts o on o.location_id = t.location_id and o.kind = t.kind
  where f.id = o.fact_id
  returning f.id, t.slug, t.kind, t.indicator, t.value_numeric,
            o.old_indicator, o.old_text, o.old_numeric, o.old_period, o.old_level
),
ins as (
  insert into facts (location_id, section, indicator, value_text, value_numeric, unit,
                     period_label, scope, level, status, source_id, is_p1_locked)
  select t.location_id, t.section, t.indicator, t.value_text, t.value_numeric, t.unit,
         '2025', 'provincial_boundary_2025', 'P1'::verify_level, 'approved'::fact_status,
         (select id from src), true
  from targets t
  where not exists (
    select 1 from facts f
    where f.location_id = t.location_id and f.status = 'approved'
      and ((t.kind = 'area' and f.indicator = 'area_km2')
        or (t.kind = 'population' and f.indicator = 'population')
        or (t.kind = 'density' and f.indicator in ('population_density_calc','population_density','mat_do_dan_so_tinh','population_density_derived')))
  )
  returning id, indicator, value_numeric
)
insert into update_history (entity_table, entity_id, action, actor, old_value, new_value)
select 'facts', u.id, 'update_commune_yearbook_p1', 'admin:baoceoai@gmail.com',
       jsonb_build_object('indicator', u.old_indicator, 'value_text', u.old_text,
                          'value_numeric', u.old_numeric, 'period_label', u.old_period, 'level', u.old_level),
       jsonb_build_object('slug', u.slug, 'kind', u.kind, 'level', 'P1',
                          'value_numeric', u.value_numeric,
                          'note', 'Cap nhat dien tich/dan so/mat do 96 xa tu Nien giam Bang 6, P1, 17/12/2026')
from upd u
union all
select 'facts', i.id, 'update_commune_yearbook_p1', 'admin:baoceoai@gmail.com',
       '{"note":"fact chua co, tao moi"}'::jsonb,
       jsonb_build_object('indicator', i.indicator, 'level', 'P1', 'value_numeric', i.value_numeric,
                          'note', 'Tao moi dien tich/dan so/mat do xa tu Nien giam Bang 6, P1, 17/12/2026')
from ins i;

-- Kiểm chứng: kỳ vọng 96 diện tích P1 + 96 dân số P1 + 96 mật độ P1 (không tính tỉnh),
-- tổng dân số 1.881.239, tổng diện tích 14.825,98 (lệch 0,01 so với tổng tỉnh 14.825,97 do làm tròn 2 số lẻ từng xã).
select
  count(*) filter (where f.indicator = 'area_km2') as dien_tich_p1,
  count(*) filter (where f.indicator = 'population') as dan_so_p1,
  count(*) filter (where f.indicator in ('population_density_calc','population_density','mat_do_dan_so_tinh')) as mat_do_p1,
  sum(f.value_numeric) filter (where f.indicator = 'population') as tong_dan_so,
  round(sum(f.value_numeric) filter (where f.indicator = 'area_km2'), 2) as tong_dien_tich
from facts f
join locations l on l.id = f.location_id
where l.slug <> 'quang-ngai'
  and f.status = 'approved' and f.level = 'P1' and f.is_p1_locked = true
  and f.indicator in ('area_km2','population','population_density_calc','population_density','mat_do_dan_so_tinh');

select l.slug, f.indicator, f.level, f.is_p1_locked, f.value_numeric, f.unit, f.period_label, f.value_text
from facts f join locations l on l.id = f.location_id
where l.slug in ('dong-son','binh-son','ly-son')
  and f.indicator in ('area_km2','population','population_density_calc','population_density','mat_do_dan_so_tinh')
order by l.slug, f.section, f.indicator;

commit;
