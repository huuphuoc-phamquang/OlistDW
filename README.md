# Ecommerce DW 2024-2026 (IS217)

Kho dữ liệu cho bộ dữ liệu `ecommerce_orders_2024_2026.csv` (1.000.123 đơn hàng, từ 03/02/2024 đến 02/02/2026): nạp bằng SSIS, phân tích bằng cube SSAS Multidimensional, truy vấn bằng MDX và trình bày bằng Power BI và Excel.

## Nguồn dữ liệu

Bộ dữ liệu gốc là Kaggle `akrambelha/global-e-commerce-dataset-1m-records-20242026`. Notebook `data_prep/normalize_ecommerce_2024_2026.ipynb` chuẩn hóa dữ liệu này thành CSV 62 cột, giữ tên và giá trị gốc (kể cả các cột tiền).

| Bỏ 6 cột | Lý do | Thêm 6 cột |
|---|---|---|
| `currency` | chỉ có USD | `seller_id` |
| `shipping_country` | luôn bằng `country` | `seller_city` |
| `order_minute` | đã có trong `order_date` | `seller_country` |
| `order_second` | đã có trong `order_date` | `promised_delivery_days` |
| `stock_quantity` | số ngẫu nhiên theo dòng | `is_late` |
| `customer_feedback` | câu chữ tự do, đã có `rating` | `ship_distance_km` |

Các bước chuẩn hóa thêm, để nạp kho không lỗi khóa chính:

1. ID gốc sinh ngẫu nhiên nên bị trùng. Notebook đánh lại `order_id`, `customer_id` (mỗi bộ thuộc tính khách là một khách, nên có 1.000.123 khách, mỗi đơn một khách) và `product_id` (theo tên, ngành con và brand; giá bán vẫn theo từng đơn).
2. Điền giá trị rỗng: `return_reason` thành "No Return", `coupon_code` thành "No Coupon".
3. Seller là **dữ liệu mô phỏng**: 2.000 seller, gán theo ngành, trải nghiệm đơn, giá, phí ship và khoảng cách. Đơn đã giao bị trễ bị trừ `rating` (và tính lại `review_sentiment`) để trễ hạn ảnh hưởng đến đánh giá. Cần ghi rõ điều này trong báo cáo: các kết luận về seller (Q8, Q9) và về tác động của giao trễ lên rating (Q5) phản ánh quy tắc mô phỏng, không phải hành vi thật.

Bộ dữ liệu không có cột châu lục hay vùng, nên chiều địa lý chỉ có hai cấp Quốc gia và Thành phố (10 quốc gia, 50 thành phố).

## Cấu trúc

| Thư mục | Nội dung |
|---|---|
| `data_prep/` | `normalize_ecommerce_2024_2026.ipynb` tạo CSV 62 cột (chạy trên Kaggle); `preprocess_ssis_2024_2026.ipynb` tách ngày giờ, làm tròn tiền, tạo file 63 cột cho SSIS |
| `sql/` | `01_prepare_database.sql` tạo database `EcommerceDW_2024_2026`; `02_verify_load.sql` kiểm tra sau khi nạp; `04_grant_ssas_read.sql` cấp quyền đọc cho SSAS |
| `ssis/` | Package SSIS nạp CSV vào 8 Dim và `Fact_Sales` (xem `ssis/README.md`) |
| `ssas/` | Project SSAS `EcommerceDW_2024_2026_ssas` (cube `Ecommerce DW 2024-2026`) |
| `mdx/` | 10 câu MDX (`10_mdx_queries.mdx`) và bản tách từng câu để dán vào Power BI (`powerbi/`) |
| `powerbi/` | Báo cáo Power BI (`Ecommerce_2024_2026.pbip`, 3 trang: Q2, Q3, Q6) |
| `excel/` | Nơi đặt workbook Excel do nhóm tự dựng (xem `docs/huong_dan_excel.md`) |
| `docs/` | Hướng dẫn Power BI, hướng dẫn Excel, kịch bản trình bày |

Chưa có file `.pbix` và workbook Excel cho bộ dữ liệu này: `.pbix` cần tạo bằng **File → Save as** từ `.pbip` sau khi Refresh, workbook Excel dựng theo `docs/huong_dan_excel.md`.

## Mô hình kho dữ liệu

Một bảng `Fact_Sales` (mỗi dòng là một đơn hàng, khóa chính `Order_ID`) và 8 bảng Dim, không khai báo khóa ngoại:

| Bảng | Khóa | Thuộc tính | Số dòng |
|---|---|---|---|
| `Dim_Time` | `Order_Date` | Năm, Quý, Tháng (cột tính), tên quý `2025 Q1`, tên tháng `2025-03` | 731 |
| `Dim_Geography` | `Customer_City` | `Customer_Country` | 50 |
| `Dim_Customer` | `Customer_ID` | tên, tuổi, giới tính, segment, `Customer_City` (nối sang Dim_Geography, tạo nhánh snowflake) | 1.000.123 |
| `Dim_Product` | `Product_ID` | tên, ngành, ngành con, brand (không có giá) | 4.680 |
| `Dim_Seller` | `Seller_ID` | thành phố, quốc gia | 1.953 |
| `Dim_Shipping` | `Shipping_Method` | `Promised_Delivery_Days` | 4 |
| `Dim_Payment` | `Payment_Method` | không | 5 |
| `Dim_Channel` | `Campaign_Source` + `Device_Type` | không | 18 |

Giá bán (`Unit_Price_USD`) nằm ở Fact vì mỗi đơn một giá khác nhau cho cùng sản phẩm. Ngành con "Accessories" thuộc 3 ngành, nên khóa của cấp ngành con trong cube là cặp (Subcategory, Category).

**Cột được nạp vào Fact:** mã khóa, ngày và giờ đặt, 13 thuộc tính suy biến (trạng thái đơn, thanh toán, giao hàng, lý do trả, cảm xúc đánh giá, mức ưu tiên, nguồn truy cập, kho, dùng coupon, trả góp, cuối tuần, bỏ giỏ trước đó, tạo ticket hỗ trợ) và 17 độ đo (số lượng, đơn giá, % giảm, giảm giá, tổng tiền, giá vốn, lợi nhuận, thuế, phí ship, biên lợi nhuận, số ngày giao, rating, cờ trễ, khoảng cách, thời gian phiên, số trang, điểm rủi ro gian lận).

**Cột không nạp:** `order_year`, `order_month`, `order_day`, `order_hour` (suy ra từ ngày giờ), `customer_loyalty_score`, `total_orders_by_customer`, `account_creation_date`, `product_rating_avg`, `product_reviews_count`, `coupon_code` (46.657 giá trị: một nửa số đơn là "No Coupon", còn lại là 46.656 mã dùng tối đa 26 lần mỗi mã; đã có `coupon_used`), `country` (đã nằm ở Dim_Geography) và `promised_delivery_days` (nằm ở Dim_Shipping). Nếu cần các cột chưa nạp, bổ sung vào `Fact_Sales`, package SSIS và DSV.

`total_price_usd = unit_price_usd × quantity − discount_amount_usd` và `profit_usd = total_price_usd − cost_usd`. Tổng `total_price_usd` toàn bộ dữ liệu là **403.285.857,00**. Cột `cost_usd` trong CSV có nhiễu dấu phẩy động (ví dụ 827.0699999999999), package làm tròn về 2 chữ số khi nạp.

## Thứ tự chạy

1. Có `ecommerce_orders_2024_2026.csv` (chạy `data_prep/normalize_ecommerce_2024_2026.ipynb` trên Kaggle nếu chưa có), rồi chạy `data_prep/preprocess_ssis_2024_2026.ipynb` để tạo `ecommerce_orders_2024_2026_ssis.csv` ở đường dẫn mà Connection Manager SSIS trỏ tới. File CSV không đưa lên git.
2. Trong SSMS, chạy `sql/01_prepare_database.sql`.
3. Mở `ssis/Ecommerce_2024_2026_SSIS.slnx`, trỏ Connection Manager `FF_Ecommerce2024_2026` về CSV của máy, nhấn F5. Chạy `sql/02_verify_load.sql` để kiểm tra: `Fact_Sales` phải có 1.000.123 dòng và tổng `Total_Price_USD` là 403.285.857,00.
4. Chạy `sql/04_grant_ssas_read.sql` (cần quyền sysadmin) để tài khoản dịch vụ SSAS đọc được database.
5. Mở `ssas/EcommerceDW_2024_2026_ssas/EcommerceDW_2024_2026_ssas.slnx`, trong Project Properties đặt Deployment Server là `DESKTOP-AJ19VOT\SSAS_ENT`, rồi Deploy và Process (Process Full).
6. Chạy `mdx/10_mdx_queries.mdx` trong SSMS (kết nối Analysis Services): bôi đen từng câu, nhấn F5, đối chiếu với phần "Ket qua doi chieu" trên mỗi câu.
7. Mở `powerbi/Ecommerce_2024_2026.pbip`, sửa Server trong Power Query nếu khác `DESKTOP-AJ19VOT\SSAS_ENT`, Refresh, rồi **File → Save as** để tạo `.pbix` nộp bài.

## 10 câu MDX

| Loại | Câu | Nội dung |
|---|---|---|
| Roll-up | Q1 | Doanh thu, lợi nhuận, số đơn theo quý (9 quý) |
| Roll-up | Q2 | Top 10 thương hiệu theo doanh thu, kèm biên lợi nhuận |
| Drill-down | Q3 | Từ 2 quốc gia lớn nhất (Netherlands, Italy) xuống Top 3 thành phố |
| Drill-down | Q4 | Quý 4 năm 2025 xuống tháng |
| Slice | Q5 | Đơn Completed: tỷ lệ trễ, số ngày giao, rating theo phương thức vận chuyển |
| Dice | Q6 | (United States, United Kingdom) × (Electronics, Home) × (2025 Q1, 2025 Q2) |
| Pivot | Q7 | Phương thức thanh toán × quốc gia khách hàng |
| Roll-up | Q8 | Seller gộp lên quốc gia kho: số đơn, doanh thu, tỷ lệ trễ, rating |
| Lọc dòng theo điều kiện | Q9 | Thành phố kho seller có Late Rate trên 70% |
| Lọc cột theo điều kiện | Q10 | Các tháng có doanh thu trên 17,2 triệu USD, chia theo quốc gia |

Báo cáo Power BI dùng 3 câu: Q2 (Table), Q3 (Matrix, group by quốc gia), Q6 (Chart, group by ngành và quý). Excel dựng lại đúng 3 câu này.

## Trạng thái kiểm chứng

- Đã kiểm chứng trên SQL: nạp đủ 1.000.123 dòng Fact và các Dim, tổng tiền khớp CSV, không có dòng Fact thiếu Dim (`sql/02_verify_load.sql`). Việc nạp kiểm chứng dùng Python và bcp vì máy phát triển không chạy được Data Flow của SSIS ngoài Visual Studio.
- Package SSIS đã qua bước validate của `dtexec` (không lỗi, không cảnh báo về cấu trúc) nhưng chưa chạy trọn Data Flow; cần nhấn F5 trong Visual Studio.
- Project SSAS đã được deploy thành công (chỉ metadata) lên `DESKTOP-AJ19VOT\SSAS_ENT`, chưa Process do thiếu quyền đọc cho tài khoản dịch vụ SSAS (xem bước 4). Các số "Ket qua doi chieu" trong file MDX được tính từ SQL, chưa chạy trên cube.
- Mô hình Power BI (TMDL) đã nạp được bằng TOM và JSON báo cáo hợp lệ; chưa Refresh vì cube chưa Process.
