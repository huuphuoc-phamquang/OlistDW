# Kịch bản trình bày demo Ecommerce DW 2026

Thời lượng dự kiến: 12 đến 15 phút. Mỗi phần gồm **Làm** (thao tác trên máy) và **Nói** (lời thoại gợi ý). Số liệu trong kịch bản đều đã chạy thật trên cube, dùng để đối chiếu khi giáo viên hỏi.

## 0. Chuẩn bị trước giờ demo

1. Kiểm tra dịch vụ đang chạy: SQL Server (MSSQLSERVER) và SQL Server Analysis Services (SSAS_ENT).
2. Mở sẵn các cửa sổ, xếp theo thứ tự trình bày:
   1. SSMS, kết nối Database Engine `.` và Analysis Services `DESKTOP-AJ19VOT\SSAS_ENT`.
   2. Visual Studio với `ssis/Ecommerce_2026_SSIS.slnx`, Connection Manager đã trỏ về máy này.
   3. Visual Studio với `ssas/EcommerceDW_2026_ssas/EcommerceDW_2026_ssas.slnx`, đã Deploy và Process.
   4. SSMS tab MDX đã mở `mdx/10_mdx_queries.mdx`.
   5. Power BI với `powerbi/Ecommerce_2026.pbix`, đã Refresh.
   6. Excel với `excel/Ecommerce_2026_report.xlsx`, đã Refresh (Data → Refresh All).
3. Chạy thử package SSIS một lần trước để chắc chắn không lỗi, vì lúc demo sẽ chạy lại.

## 1. Mở đầu (1 phút)

**Nói:** "Nhóm em xây kho dữ liệu cho dữ liệu đơn hàng thương mại điện tử năm 2026, gồm 200.000 đơn và 56 cột. Dữ liệu gốc không có người bán, nên nhóm mô phỏng thêm khoảng 2.000 seller theo đặc trưng của đơn. Quy trình gồm 4 bước: SSIS nạp dữ liệu vào kho, SSAS dựng cube, MDX truy vấn, và Excel cùng Power BI làm báo cáo."

## 2. Mô hình kho dữ liệu (1 phút)

**Làm:** SSMS, mở database `EcommerceDW_2026`, mở rộng Tables.

**Nói:**
- "Kho gồm 1 bảng Fact_Sales và 8 bảng Dim: Time, Customer, Geography, Product, Seller, Shipping, Payment, Channel."
- "Mỗi dòng Fact là một đơn hàng, gồm số lượng, doanh thu, giảm giá, thuế, phí ship, lợi nhuận, số ngày giao, cờ giao trễ và điểm đánh giá."
- "Dim_Customer nối sang Dim_Geography qua thành phố, tạo thành nhánh snowflake. Nhờ vậy địa lý khách hàng có phân cấp Châu lục, Quốc gia, Vùng, Thành phố mà không lặp lại trong bảng khách hàng."

## 3. SSIS: nạp dữ liệu (2 phút)

**Làm:** Visual Studio SSIS, mở `Package.dtsx`, tab **Control Flow**.

**Nói:** "Control Flow có 2 bước. **Reset tables** là Execute SQL Task, xóa dữ liệu cũ của 9 bảng trong một transaction, để chạy lại nhiều lần không bị trùng. **Load DIM and FACT** là Data Flow nạp dữ liệu."

**Làm:** Mở tab **Data Flow**.

**Nói:** "Nguồn là file CSV UTF-8. **Multicast** chia luồng làm 9 nhánh. Mỗi nhánh Dim đi qua một bước **Sort** có bật loại trùng, để lấy danh sách giá trị không lặp, rồi ghi vào bảng Dim. Nhánh thứ 9 ghi thẳng toàn bộ 200.000 dòng vào Fact_Sales."

**Làm:** Nhấn **F5** (Start). Chờ các ô chuyển sang dấu tích xanh.

**Nói khi chạy xong:** "Tất cả các bước thành công. Số trên mũi tên cho biết số dòng chảy qua: nguồn 200.000 dòng, Fact nhận 200.000 dòng, còn mỗi Dim nhận số dòng không trùng của chiều đó."

**Làm:** SSMS, chạy:
```sql
SELECT COUNT(*) FROM EcommerceDW_2026.dbo.Fact_Sales;   -- 200000
SELECT SUM(Net_Sales_USD) FROM EcommerceDW_2026.dbo.Fact_Sales;   -- 105739089.34
```

**Nói:** "Fact có đủ 200.000 dòng, và tổng doanh thu khớp với tổng trong file CSV."

## 4. SSAS: cube (2 phút)

**Làm:** Visual Studio SSAS, mở **Ecommerce DW 2026.dsv**.

**Nói:** "Data Source View lấy 9 bảng từ kho. Nhóm thêm cột tính `Is_Late_Int` để đổi cờ giao trễ từ bit sang số, nhờ vậy cộng được số đơn trễ."

**Làm:** Mở lần lượt **Dim Time**, **Dim Geography**, **Dim Product**, chỉ vào khung Hierarchies.

**Nói:** "Mỗi chiều chính có một phân cấp để roll-up và drill-down:"
- Time: Order Year, Order Quarter, Order Month, Order Date.
- Geography: Customer Continent, Customer Country, Customer Region, Customer City.
- Product: Product Category, Product Subcategory, Product.
- Seller: Seller Country, Seller City, Seller ID.

"Quý và tháng dùng khóa ghép với năm, để quý 1 của các năm khác nhau không bị gộp chung."

**Làm:** Mở cube, tab **Calculations**.

**Nói:** "Cube có 7 measure tính toán: Discount Rate, Avg Delivery Days, Avg Rating, Profit Margin, Late Rate, Avg Order Value, Avg Ship Distance KM. Ví dụ, Late Rate bằng số đơn trễ chia tổng số đơn."

## 5. Thao tác tay trên cube: tab Browser (2 phút)

**Làm:** Cube, tab **Browser**. Kéo **Net Sales USD** vào vùng dữ liệu.

| Thao tác | Làm | Nói |
|---|---|---|
| Roll-up, Drill-down | Kéo hierarchy **Calendar** vào lưới. Bấm mở năm 2026 xuống quý, rồi quý 4 xuống tháng. Sau đó thu lại. | "Mở xuống là drill-down, thu lên là roll-up. Quý 4 cao nhất, trong đó tháng 11 đạt 11,62 triệu USD." |
| Slice | Ở vùng filter: Dimension **Fact Sales**, Hierarchy **Order Status**, Operator **Equal**, chọn **Delivered**. | "Cắt lát theo một chiều: chỉ xét các đơn đã giao." |
| Dice | Thêm filter **Customer Continent** (Asia, Europe) và **Product Category** (Electronics, Mobile Phones). | "Cắt khối con trên nhiều chiều cùng lúc." |
| Pivot | Kéo **Payment Method** vào hàng, **Customer Continent** vào cột, rồi đổi chỗ hai chiều. | "Xoay trục: hàng thành cột và ngược lại, số liệu không đổi." |
| Lọc dòng, cột | Lọc Customer Country chỉ giữ vài nước. | "Giữ lại các dòng thỏa điều kiện." |

## 6. MDX: 10 truy vấn (3 phút)

**Làm:** SSMS, file `10_mdx_queries.mdx`. Bôi đen từng câu, từ đầu câu đến dấu `;`, rồi nhấn **F5**.

**Nói chung:** "Bộ 10 câu phủ đủ các loại: Roll-up, Drill-down, Slice, Dice, Pivot, và lọc dòng, lọc cột theo điều kiện."

| Câu | Loại | Nói kết quả |
|---|---|---|
| Q1 | Roll-up | "Gộp ngày lên quý. Doanh thu tăng đều, quý 4 đạt 33,74 triệu, gấp 1,68 lần quý 1." |
| Q2 | Roll-up | "Gộp sản phẩm lên ngành, lấy Top 10. Electronics dẫn đầu với 28,54 triệu, biên lợi nhuận 30,7%." |
| Q3 | Drill-down | "Từ Europe và Asia khoan xuống Top 3 quốc gia. Dòng châu lục là tổng, 3 dòng dưới là chi tiết. Switzerland dẫn đầu châu Âu, Pakistan dẫn đầu châu Á." |
| Q4 | Drill-down | "Khoan riêng quý 4 xuống tháng. Tháng 11 cao nhất: 11,62 triệu." |
| Q5 | Slice | "Mệnh đề WHERE cắt lát đơn Delivered. Express trễ 33,2%, rating 3,97, thấp nhất. Same Day không trễ, rating 4,25." |
| Q6 | Dice | "Khối con: 2 châu lục, 2 ngành, 2 quý. Quý 2 tăng so với quý 1 ở cả 4 tổ hợp." |
| Q7 | Pivot | "Châu lục ra cột, thanh toán ra hàng. Credit Card dẫn đầu mọi châu lục. Muốn xoay thì đổi ON ROWS và ON COLUMNS." |
| Q8 | Roll-up | "Gộp seller lên quốc gia kho. UK trễ ít nhất (10,9%), Australia trễ nhiều nhất (27,7%)." |
| Q9 | Lọc dòng | "FILTER trên hàng: chỉ giữ quốc gia có tỷ lệ trễ trên 21%. Còn 8 nước, cao nhất là Kenya (21,8%)." |
| Q10 | Lọc cột | "FILTER trên cột: chỉ giữ tháng có doanh thu trên 9 triệu. Còn 5 tháng từ tháng 8 đến 12. Europe đóng góp nhiều nhất." |

Nếu thời gian ngắn, chỉ chạy Q1, Q3, Q5, Q6, Q7, Q9, Q10 (mỗi loại một câu) và nói tóm tắt các câu còn lại.

## 7. Báo cáo Excel và Power BI (2 phút)

**Nói:** "Báo cáo dùng cùng 3 truy vấn trên cả Excel và Power BI: Q2 là Table, Q3 là Matrix, Q6 là Chart. Trong đó Q3 và Q6 là report có group by."

**Làm, Excel:** Lần lượt mở sheet `Q2 Roll-up`, `Q3 Drill-down`, `Q6 Dice`.

**Nói:**
- "Excel kết nối trực tiếp tới cube SSAS. PivotTable dựng lại đúng truy vấn: Q2 lọc Top 10 ngành, Q3 lọc Asia và Europe rồi Top 3 quốc gia, Q6 lọc 2 châu lục, 2 ngành, 2 quý."
- Bấm dấu trừ ở Asia, rồi dấu cộng: "Thu lên và mở xuống trực tiếp trên báo cáo."

**Làm, Power BI:** Lần lượt mở trang `Q2 Roll-up`, `Q3 Drill-down`, `Q6 Dice`.

**Nói:**
- "Power BI nạp dữ liệu bằng chính câu MDX của SSAS." Mở **Transform data → Advanced Editor** của bảng Q2 để chỉ câu MDX.
- "Q3 là Matrix, dòng châu lục do Power BI tự cộng các nước con, nên khớp tổng MDX: Asia 37,18 triệu, Europe 39,27 triệu."
- "Q6 là chart cột. Mỗi cột là Power BI cộng Asia và Europe theo ngành và quý, đây là group by trên report."

## 8. Kết (30 giây)

**Nói:** "Tóm lại, dữ liệu đi từ CSV qua SSIS vào kho, SSAS dựng cube có phân cấp và measure tính toán, MDX trả lời các câu hỏi kinh doanh, và Excel cùng Power BI trình bày lại đúng các truy vấn đó. Số liệu khớp ở mọi tầng, ví dụ tổng doanh thu 105.739.089,34 USD."

## 9. Câu hỏi giáo viên có thể hỏi

| Câu hỏi | Trả lời gợi ý |
|---|---|
| Bấm Start SSIS thì kết quả là gì? | Xóa dữ liệu cũ của 9 bảng, rồi nạp lại 8 Dim (giá trị không trùng) và 200.000 dòng Fact. Kiểm tra bằng COUNT và SUM trong SSMS. |
| Sao Customer không có cột Country, còn Seller có? | Địa lý khách hàng tách ra Dim_Geography (snowflake), nối qua thành phố. Seller ít thuộc tính nên giữ City và Country ngay trong Dim_Seller. |
| Roll-up khác Drill-down thế nào? | Roll-up gộp lên cấp cao hơn (ngày lên quý). Drill-down đi xuống cấp chi tiết hơn (quý xuống tháng). Cùng một phân cấp, ngược chiều nhau. |
| Slice khác Dice thế nào? | Slice cố định một giá trị trên một chiều (Order Status = Delivered). Dice chọn nhiều giá trị trên nhiều chiều, tạo khối con. |
| Pivot là gì? | Đổi chỗ trục hàng và cột. Q7 đưa châu lục ra cột, đổi ON ROWS và ON COLUMNS là xoay ngược. |
| Lọc dòng, lọc cột khác Slice ở đâu? | Slice lọc theo giá trị của chiều. Q9 và Q10 lọc theo điều kiện trên measure (Late Rate > 21%, Net Sales > 9 triệu), dùng hàm FILTER. |
| Late Rate tính thế nào? | Tổng Is_Late_Int chia số đơn. Is_Late_Int là cột tính trong DSV, đổi bit thành 0 và 1. |
| Sao Quarter cần khóa ghép? | Nếu chỉ dùng số quý, quý 1 các năm sẽ bị gộp. Khóa (Quý, Năm) giữ mỗi quý riêng theo năm. |
| Excel có dùng cùng câu truy vấn không? | PivotTable kết nối thẳng cube và chọn đúng chiều, measure, bộ lọc như câu MDX, nên kết quả khớp. Power BI dán nguyên văn câu MDX. |
| Dữ liệu seller lấy ở đâu? | Dữ liệu gốc không có seller. Nhóm mô phỏng bằng script `data_prep/gen_seller_2026.py`, gán seller theo ngành hàng và đặc trưng của đơn. |
| Coupon có làm giảm giá không? | Không, trong dữ liệu này Coupon_Code không ảnh hưởng mức giảm giá (dữ liệu tổng hợp), nên nhóm không dùng coupon để phân tích. |
