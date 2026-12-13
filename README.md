# Ecommerce DW 2026 (IS217)

Kho dữ liệu cho bộ dữ liệu `ecommerce_orders_2026_with_seller.csv` (200.000 đơn hàng năm 2026): nạp bằng SSIS, phân tích bằng cube SSAS Multidimensional, truy vấn bằng MDX và trình bày bằng Power BI.

## Cấu trúc

| Thư mục | Nội dung |
|---|---|
| `data_prep/` | `gen_seller_2026.py`: sinh cột seller cho CSV gốc (dữ liệu seller là mô phỏng) |
| `sql/` | Tạo database `EcommerceDW_2026`, kiểm tra sau khi nạp, thêm cột cho database cũ, cấp quyền đọc cho SSAS |
| `ssis/` | Package SSIS nạp CSV vào 8 Dim và `Fact_Sales` (xem `ssis/README.md`) |
| `ssas/` | Project SSAS `EcommerceDW_2026_ssas` (cube `Ecommerce DW 2026`) và ảnh minh chứng |
| `mdx/` | 10 câu MDX (`10_mdx_queries.mdx`) và bản tách từng câu để dán vào Power BI (`powerbi/`) |
| `powerbi/` | Báo cáo Power BI (`Ecommerce_2026.pbip` để chỉnh sửa, `.pbix` để nộp) |
| `docs/` | Hướng dẫn làm báo cáo Power BI từ các câu MDX |

## Thứ tự chạy

1. Đặt `ecommerce_orders_transactions_2026.csv` vào `data_prep/`, chạy `python data_prep/gen_seller_2026.py` để có `ecommerce_orders_2026_with_seller.csv`. File CSV không đưa lên git.
2. Trong SSMS, chạy `sql/01_prepare_database.sql`.
3. Mở `ssis/Ecommerce_2026_SSIS.slnx`, trỏ Connection Manager về CSV và SQL Server của máy, nhấn F5. Chạy `sql/02_verify_load.sql` để kiểm tra: `Fact_Sales` phải có 200.000 dòng.
4. Chạy `sql/04_grant_ssas_read.sql` để tài khoản dịch vụ SSAS đọc được database.
5. Mở `ssas/EcommerceDW_2026_ssas/EcommerceDW_2026_ssas.slnx`, đặt Deployment Server là instance SSAS của máy, rồi Deploy và Process.
6. Chạy `mdx/10_mdx_queries.mdx` trong SSMS (kết nối Analysis Services): bôi đen từng câu, nhấn F5.
7. Mở `powerbi/Ecommerce_2026.pbip`, sửa Server trong Power Query nếu khác `DESKTOP-AJ19VOT\SSAS_ENT`, rồi Refresh.

## 10 câu MDX

| Loại | Câu |
|---|---|
| Roll-up | Q1, Q2, Q8 |
| Drill-down | Q3, Q4 |
| Slice | Q5 |
| Dice | Q6 |
| Pivot | Q7 |
| Lọc dòng theo điều kiện | Q9 |
| Lọc cột theo điều kiện | Q10 |

Báo cáo Power BI dùng 3 câu: Q2 (Table), Q3 (Matrix, group by châu lục), Q6 (Chart, group by ngành và quý).
