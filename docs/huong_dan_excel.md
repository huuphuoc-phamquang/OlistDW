# Hướng dẫn dựng báo cáo Excel nối cube (Ecommerce DW 2024-2026)

Workbook Excel của bộ dữ liệu này chưa được tạo sẵn. Nhóm tự dựng 3 báo cáo trên cùng một workbook, lưu tại `../excel/Ecommerce_2024_2026_report.xlsx`. Cả 3 báo cáo dựng lại đúng các câu MDX Q2, Q3, Q6 (cùng ba câu với Power BI), nên số liệu phải khớp với phần "Ket qua doi chieu" trong `../mdx/10_mdx_queries.mdx`.

Điều kiện: cube `Ecommerce DW 2024-2026` đã Deploy và Process (xem README, bước 4 và 5).

## 1. Kết nối cube

1. Mở Excel, tạo workbook mới.
2. Chọn **Data → Get Data → From Database → From Analysis Services**.
3. Điền **Server name** là `DESKTOP-AJ19VOT\SSAS_ENT`, chọn **Use Windows Authentication**, rồi **Next**.
4. Chọn database `EcommerceDW_2024_2026_ssas`, chọn cube `Ecommerce DW 2024-2026`, rồi **Next → Finish**.
5. Ở hộp **Import Data**, chọn **PivotTable Report**, đặt vào **New worksheet** (đặt tên sheet ở mỗi mục dưới), bấm **OK**.

Mỗi báo cáo dùng một PivotTable riêng nên lặp lại bước 2 đến 5 cho từng sheet (hoặc sao chép PivotTable sang sheet mới rồi đổi field).

## 2. Q2 Table: Top 10 thương hiệu (sheet `Q2 Roll-up`)

1. Rows: **Dim Product → Brand** (attribute hierarchy Brand).
2. Values: **Total Price USD**, **Profit Margin**, **Fact Sales Count**.
3. Ở **Design → Report Layout**, chọn **Show in Tabular Form**.
4. Bấm mũi tên ở tiêu đề cột **Row Labels** (hoặc **Brand**) → **Value Filters → Top 10...**. Chọn **Top**, **10**, **Items**, **by** `Total Price USD`, rồi **OK**.
5. Sắp giảm dần: mũi tên ở tiêu đề cột → **More Sort Options → Descending (Z to A) by** `Total Price USD`.
6. Định dạng: `Total Price USD` là Number 2 chữ số thập phân có dấu phân cách nghìn, `Profit Margin` là Percentage 1 chữ số thập phân, `Fact Sales Count` là Number 0 chữ số thập phân.
7. (Tùy chọn) **PivotTable Analyze → PivotChart → Combo**: cột `Total Price USD`, đường `Profit Margin` trên trục phụ.

Kết quả đối chiếu (từ SQL): Samsung 20.352.188,40 (39,98%, 49.914 đơn), Dell 20.341.707,57, Fitbit 20.283.215,09.

## 3. Q3 Matrix: Top 3 thành phố của Netherlands và Italy (sheet `Q3 Drill-down`)

1. Rows: **Dim Geography → Geography** (hierarchy: Customer Country, rồi Customer City).
2. Values: **Total Price USD**, **Fact Sales Count**.
3. Ở **Design → Report Layout**, chọn **Show in Outline Form**.
4. Lọc 2 quốc gia (mẹo dùng hierarchy ở vùng Filters): kéo **Dim Geography → Customer Country** (attribute hierarchy, không phải Geography) vào vùng **Filters**. Mở bộ lọc, bật **Select Multiple Items**, chỉ chọn `Netherlands` và `Italy`.
5. Lọc Top 3 thành phố: bấm mũi tên ở nhãn **Customer City** (cấp con của hierarchy trong Rows) → **Value Filters → Top 10...** → **Top 3 Items by** `Total Price USD`.
6. Kiểm tra: mỗi quốc gia chỉ còn 3 thành phố. Nếu Excel áp Top 3 trên toàn bộ thành phố thay vì theo từng quốc gia, làm lần lượt: chọn chỉ `Netherlands` ở bộ lọc, áp Top 3, ghi lại; rồi đổi sang `Italy`. Cách này không đẹp bằng nhưng cho đúng số.
7. Bấm dấu `+` và `-` bên cạnh quốc gia để thu lên (roll-up) hoặc mở xuống (drill-down) ngay trên báo cáo.

Kết quả đối chiếu (từ SQL): Netherlands: Rotterdam 8.196.505,11, Utrecht 8.139.855,02, The Hague 8.113.707,39 (tổng quốc gia 40.545.046,49 gồm 5 thành phố); Italy: Florence 8.215.361,36, Turin 8.180.346,05, Milan 8.049.299,60 (tổng quốc gia 40.476.034,00).

Lưu ý: tổng của quốc gia trong PivotTable là tổng cả 5 thành phố, không phải tổng 3 thành phố hiển thị, giống như Matrix trong Power BI (ở đó phần còn lại được gộp thành "Các thành phố khác").

## 4. Q6 Chart: PivotChart cột theo ngành và quý (sheet `Q6 Dice`)

1. Vùng Filters: **Dim Geography → Customer Country** (chọn `United States`, `United Kingdom`) và **Dim Product → Product Category** (chọn `Electronics`, `Home`). Cả hai đều bật **Select Multiple Items**.
2. Vùng Filters hoặc Columns: **Dim Time → Order Quarter** (chọn `2025 Q1`, `2025 Q2`). Nếu dùng Columns, đưa **Order Quarter** vào Columns.
3. Rows: **Dim Product → Product Category**.
4. Values: **Total Price USD** và **Fact Sales Count**.
5. **PivotTable Analyze → PivotChart → Clustered Column**. Trục ngang là Product Category, mỗi quý một màu (chính là group by theo ngành và quý). Bật **Data Labels** và chỉ để `Total Price USD` trên biểu đồ.
6. Đặt tiêu đề biểu đồ có số câu, ví dụ "Q6 - Doanh thu theo ngành hàng và quý".

Kết quả đối chiếu (từ SQL, cộng hai quốc gia): Electronics 2025 Q1 = 1.727.348,94 + 1.709.155,61 = 3.436.504,55; 2025 Q2 = 1.739.900,91 + 1.752.280,07 = 3.492.180,98. Home 2025 Q1 = 1.092.742,93 + 1.080.280,29 = 2.173.023,22; 2025 Q2 = 1.081.675,78 + 1.121.018,23 = 2.202.694,01.

## 5. Lưu và cập nhật

1. Lưu workbook vào `../excel/Ecommerce_2024_2026_report.xlsx`.
2. Khi cube được Process lại, chọn **Data → Refresh All** để cập nhật. Trước buổi demo nên Refresh một lần để chắc chắn kết nối còn hoạt động.
3. Nếu Excel báo không kết nối được, kiểm tra dịch vụ `SQL Server Analysis Services (SSAS_ENT)` đang chạy và tài khoản Windows có quyền đọc cube.
