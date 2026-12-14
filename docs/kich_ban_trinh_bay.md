# Kịch bản trình bày demo Ecommerce DW 2024-2026

Thời lượng dự kiến: 12 đến 15 phút. Mỗi phần gồm **Làm** (thao tác trên máy) và **Nói** (lời thoại gợi ý). Số liệu trong kịch bản được tính từ SQL trên kho `EcommerceDW_2024_2026` và trùng với phần "Ket qua doi chieu" trong `mdx/10_mdx_queries.mdx`. Trước buổi demo, chạy lại các câu MDX trên cube đã Process để chắc chắn số trên cube trùng với số ở đây.

## 0. Chuẩn bị trước giờ demo

1. Kiểm tra dịch vụ đang chạy: SQL Server (MSSQLSERVER) và SQL Server Analysis Services (SSAS_ENT).
2. Mở sẵn các cửa sổ, xếp theo thứ tự trình bày:
   1. SSMS, kết nối Database Engine `.` và Analysis Services `DESKTOP-AJ19VOT\SSAS_ENT`.
   2. Visual Studio với `ssis/Ecommerce_2024_2026_SSIS.slnx`, Connection Manager đã trỏ về máy này.
   3. Visual Studio với `ssas/EcommerceDW_2024_2026_ssas/EcommerceDW_2024_2026_ssas.slnx`, đã Deploy và Process.
   4. SSMS tab MDX đã mở `mdx/10_mdx_queries.mdx`.
   5. Power BI với `powerbi/Ecommerce_2024_2026.pbix` (lưu từ `.pbip`), đã Refresh.
   6. Excel với `excel/Ecommerce_2024_2026_report.xlsx`, đã Refresh (Data → Refresh All).
3. Chạy thử package SSIS một lần trước để chắc chắn không lỗi, vì lúc demo sẽ chạy lại. Package nạp hơn 1 triệu dòng nên mất vài phút; nếu thời gian trình bày ngắn, chỉ mở package, giải thích sơ đồ và cho xem kết quả của lần chạy thử.

## 1. Mở đầu (1 phút)

**Nói:** "Nhóm em xây kho dữ liệu cho dữ liệu đơn hàng thương mại điện tử toàn cầu giai đoạn 02/2024 đến 02/2026, gồm 1.000.123 đơn và 62 cột. Dữ liệu gốc không có người bán, nên nhóm mô phỏng thêm khoảng 2.000 seller theo đặc trưng của đơn, kèm quy tắc đơn giao trễ bị trừ điểm đánh giá. Quy trình gồm 4 bước: SSIS nạp dữ liệu vào kho, SSAS dựng cube, MDX truy vấn, và Excel cùng Power BI làm báo cáo."

## 2. Mô hình kho dữ liệu (1 phút)

**Làm:** SSMS, mở database `EcommerceDW_2024_2026`, mở rộng Tables.

**Nói:**
- "Kho gồm 1 bảng Fact_Sales và 8 bảng Dim: Time, Customer, Geography, Product, Seller, Shipping, Payment, Channel."
- "Mỗi dòng Fact là một đơn hàng, gồm số lượng, đơn giá, giảm giá, tổng tiền, giá vốn, lợi nhuận, thuế, phí ship, số ngày giao, cờ giao trễ và điểm đánh giá."
- "Đơn giá nằm ở Fact chứ không ở Dim_Product, vì cùng một sản phẩm có giá khác nhau giữa các đơn."
- "Dim_Customer nối sang Dim_Geography qua thành phố, tạo thành nhánh snowflake. Bộ dữ liệu chỉ có quốc gia và thành phố, nên phân cấp địa lý có hai cấp."

## 3. SSIS: nạp dữ liệu (2 phút)

**Làm:** Visual Studio SSIS, mở `Package.dtsx`, tab **Control Flow**.

**Nói:** "Control Flow có 2 bước. **Reset tables** là Execute SQL Task, xóa dữ liệu cũ của 9 bảng trong một transaction, để chạy lại nhiều lần không bị trùng. **Load DIM and FACT** là Data Flow nạp dữ liệu."

**Làm:** Mở tab **Data Flow**.

**Nói:** "Nguồn là file CSV UTF-8 đã tiền xử lý bằng notebook: cột ngày giờ được tách thành `order_date` và `order_time`, các cột tiền làm tròn 2 chữ số. Vì vậy Data Flow chỉ có Flat File Source và **Multicast**. Multicast chia luồng làm 9 nhánh. Mỗi nhánh Dim đi qua một bước **Sort** có bật loại trùng, để lấy danh sách giá trị không lặp, rồi ghi vào bảng Dim. Nhánh thứ 9 ghi thẳng toàn bộ 1.000.123 dòng vào Fact_Sales."

**Làm:** Nhấn **F5** (Start). Chờ các ô chuyển sang dấu tích xanh.

**Nói khi chạy xong:** "Tất cả các bước thành công. Số trên mũi tên cho biết số dòng chảy qua: nguồn 1.000.123 dòng, Fact nhận 1.000.123 dòng, còn mỗi Dim nhận số dòng không trùng của chiều đó."

**Làm:** SSMS, chạy:
```sql
SELECT COUNT(*) FROM EcommerceDW_2024_2026.dbo.Fact_Sales;   -- 1000123
SELECT SUM(Total_Price_USD) FROM EcommerceDW_2024_2026.dbo.Fact_Sales;   -- 403285857.00
```

**Nói:** "Fact có đủ 1.000.123 dòng, và tổng doanh thu khớp với tổng trong file CSV."

## 4. SSAS: cube (2 phút)

**Làm:** Visual Studio SSAS, mở **Ecommerce DW 2024-2026.dsv**.

**Nói:** "Data Source View lấy 9 bảng từ kho. Nhóm thêm cột tính `Is_Late_Int` để đổi cờ giao trễ từ bit sang số, nhờ vậy cộng được số đơn trễ."

**Làm:** Mở lần lượt **Dim Time**, **Dim Geography**, **Dim Product**, chỉ vào khung Hierarchies.

**Nói:** "Mỗi chiều chính có một phân cấp để roll-up và drill-down:"
- Time (Calendar): Order Year, Order Quarter, Order Month, Order Date.
- Geography: Customer Country, Customer City.
- Product (Category): Product Category, Product Subcategory, Product.
- Seller (Seller Location): Seller Country, Seller City, Seller ID.
- Channel (Marketing): Campaign Source, Device Type.

"Quý và tháng dùng khóa ghép với năm, vì dữ liệu có hai năm đầy đủ: quý 1 của 2024 và quý 1 của 2025 phải là hai thành viên khác nhau. Ngành con cũng dùng khóa ghép (ngành con, ngành), vì 'Accessories' thuộc 3 ngành."

**Làm:** Mở cube, tab **Calculations**.

**Nói:** "Cube có các measure tính toán: Discount Rate, Avg Delivery Days, Avg Rating, Profit Margin, Late Rate, Avg Order Value, Avg Ship Distance KM, cùng Avg Session Minutes, Avg Pages Visited, Avg Fraud Risk Score. Ví dụ, Late Rate bằng số đơn trễ chia tổng số đơn."

## 5. Thao tác tay trên cube: tab Browser (2 phút)

**Làm:** Cube, tab **Browser**. Kéo **Total Price USD** vào vùng dữ liệu.

| Thao tác | Làm | Nói |
|---|---|---|
| Roll-up, Drill-down | Kéo hierarchy **Calendar** vào lưới. Bấm mở năm 2025 xuống quý, rồi quý 4 xuống tháng. Sau đó thu lại. | "Mở xuống là drill-down, thu lên là roll-up. Doanh thu các quý trọn vẹn đều quanh 50 triệu USD." |
| Slice | Ở vùng filter: Dimension **Fact Sales**, Hierarchy **Order Status**, Operator **Equal**, chọn **Completed**. | "Cắt lát theo một chiều: chỉ xét các đơn đã hoàn tất." |
| Dice | Thêm filter **Customer Country** (United States, United Kingdom) và **Product Category** (Electronics, Home). | "Cắt khối con trên nhiều chiều cùng lúc." |
| Pivot | Kéo **Payment Method** vào hàng, **Customer Country** vào cột, rồi đổi chỗ hai chiều. | "Xoay trục: hàng thành cột và ngược lại, số liệu không đổi." |
| Lọc dòng, cột | Lọc Customer Country chỉ giữ vài nước. | "Giữ lại các dòng thỏa điều kiện." |

## 6. MDX: 10 truy vấn (3 phút)

**Làm:** SSMS, file `10_mdx_queries.mdx`. Bôi đen từng câu, từ đầu câu đến dấu `;`, rồi nhấn **F5**.

**Nói chung:** "Bộ 10 câu phủ đủ các loại: Roll-up, Drill-down, Slice, Dice, Pivot, và lọc dòng, lọc cột theo điều kiện."

| Câu | Loại | Nói kết quả |
|---|---|---|
| Q1 | Roll-up | "Gộp ngày lên quý, 9 quý. Từ 2024 Q2 doanh thu ổn định quanh 50 triệu USD mỗi quý. 2024 Q1 và 2026 Q1 thấp hơn vì dữ liệu chỉ phủ một phần quý (từ 03/02/2024 và đến 02/02/2026)." |
| Q2 | Roll-up | "Gộp sản phẩm lên thương hiệu, lấy Top 10. Samsung dẫn đầu với 20,35 triệu, biên lợi nhuận 39,98%. Chênh lệch giữa các thương hiệu rất nhỏ vì dữ liệu phân bố đều." |
| Q3 | Drill-down | "Từ Netherlands và Italy khoan xuống Top 3 thành phố. Dòng quốc gia là tổng, 3 dòng dưới là chi tiết. Rotterdam dẫn đầu Netherlands (8,20 triệu), Florence dẫn đầu Italy (8,22 triệu)." |
| Q4 | Drill-down | "Khoan riêng quý 4 năm 2025 xuống tháng. Tháng 10 cao nhất: 17,24 triệu." |
| Q5 | Slice | "Mệnh đề WHERE cắt lát đơn Completed. Next Day trễ 92,9%, rating 1,68, thấp nhất. Economy trễ 28,6%, rating 2,74. Điều này do phương thức cam kết ngắn ngày nhưng thời gian giao thực tế đều khoảng 7,5 ngày, và quy tắc mô phỏng trừ điểm đánh giá khi giao trễ." |
| Q6 | Dice | "Khối con: 2 quốc gia, 2 ngành, 2 quý. Electronics doanh thu cao hơn Home khoảng 56 đến 61% ở cả hai thị trường." |
| Q7 | Pivot | "Quốc gia ra cột, thanh toán ra hàng. Các ô chỉ chênh nhau từ 7,87 đến 8,19 triệu, không có phương thức nào áp đảo. Muốn xoay thì đổi ON ROWS và ON COLUMNS." |
| Q8 | Roll-up | "Gộp seller lên quốc gia kho. Germany trễ ít nhất (38,7%, rating 3,10), Pakistan và India trễ trên 85%, rating dưới 1,7. Đây là dữ liệu seller mô phỏng." |
| Q9 | Lọc dòng | "FILTER trên hàng: chỉ giữ thành phố kho có tỷ lệ trễ trên 70%. Còn 3 thành phố: Karachi 85,3%, Mumbai 85,2%, Toronto 72,3%." |
| Q10 | Lọc cột | "FILTER trên cột: chỉ giữ tháng có doanh thu trên 17,2 triệu. Còn 4 tháng: 2024-05, 2025-07, 2025-10, 2026-01. United Kingdom tháng 2025-10 cao nhất: 1,82 triệu." |

Nếu thời gian ngắn, chỉ chạy Q1, Q3, Q5, Q6, Q7, Q9, Q10 (mỗi loại một câu) và nói tóm tắt các câu còn lại.

## 7. Báo cáo Excel và Power BI (2 phút)

**Nói:** "Báo cáo dùng cùng 3 truy vấn trên cả Excel và Power BI: Q2 là Table, Q3 là Matrix, Q6 là Chart. Trong đó Q3 và Q6 là report có group by."

**Làm, Excel:** Lần lượt mở sheet `Q2 Roll-up`, `Q3 Drill-down`, `Q6 Dice`.

**Nói:**
- "Excel kết nối trực tiếp tới cube SSAS. PivotTable dựng lại đúng truy vấn: Q2 lọc Top 10 thương hiệu, Q3 lọc Netherlands và Italy rồi Top 3 thành phố, Q6 lọc 2 quốc gia, 2 ngành, 2 quý."
- Bấm dấu trừ ở Netherlands, rồi dấu cộng: "Thu lên và mở xuống trực tiếp trên báo cáo."

**Làm, Power BI:** Lần lượt mở trang `Q2 Roll-up`, `Q3 Drill-down`, `Q6 Dice`.

**Nói:**
- "Power BI nạp dữ liệu bằng chính câu MDX của SSAS." Mở **Transform data → Advanced Editor** của bảng Q2 để chỉ câu MDX.
- "Q3 là Matrix, dòng quốc gia do Power BI tự cộng các thành phố con, nên khớp tổng MDX: Netherlands 40,55 triệu, Italy 40,48 triệu. Phần ngoài Top 3 được gộp thành 'Các thành phố khác'."
- "Q6 là chart cột. Mỗi cột là Power BI cộng United States và United Kingdom theo ngành và quý, đây là group by trên report."

## 8. Kết (30 giây)

**Nói:** "Tóm lại, dữ liệu đi từ CSV qua SSIS vào kho, SSAS dựng cube có phân cấp và measure tính toán, MDX trả lời các câu hỏi kinh doanh, và Excel cùng Power BI trình bày lại đúng các truy vấn đó. Số liệu khớp ở mọi tầng, ví dụ tổng doanh thu 403.285.857,00 USD."

## 9. Câu hỏi giáo viên có thể hỏi

| Câu hỏi | Trả lời gợi ý |
|---|---|
| Bấm Start SSIS thì kết quả là gì? | Xóa dữ liệu cũ của 9 bảng, rồi nạp lại 8 Dim (giá trị không trùng) và 1.000.123 dòng Fact. Kiểm tra bằng COUNT và SUM trong SSMS. |
| Sao Customer không có cột Country, còn Seller có? | Địa lý khách hàng tách ra Dim_Geography (snowflake), nối qua thành phố. Seller ít thuộc tính nên giữ City và Country ngay trong Dim_Seller. |
| Sao Dim_Customer có hơn 1 triệu dòng? | Dữ liệu gốc sinh khách ngẫu nhiên theo từng đơn, nên mỗi bộ thuộc tính khách là một khách và mỗi đơn có một khách riêng. Vì vậy không phân tích được hành vi mua lặp lại. |
| Sao không có chiều châu lục? | Bộ dữ liệu này chỉ có quốc gia và thành phố; nhóm không tự thêm châu lục để tránh dữ liệu ngoài nguồn. |
| Roll-up khác Drill-down thế nào? | Roll-up gộp lên cấp cao hơn (ngày lên quý). Drill-down đi xuống cấp chi tiết hơn (quý xuống tháng). Cùng một phân cấp, ngược chiều nhau. |
| Slice khác Dice thế nào? | Slice cố định một giá trị trên một chiều (Order Status = Completed). Dice chọn nhiều giá trị trên nhiều chiều, tạo khối con. |
| Pivot là gì? | Đổi chỗ trục hàng và cột. Q7 đưa quốc gia ra cột, đổi ON ROWS và ON COLUMNS là xoay ngược. |
| Lọc dòng, lọc cột khác Slice ở đâu? | Slice lọc theo giá trị của chiều. Q9 và Q10 lọc theo điều kiện trên measure (Late Rate > 70%, Total Price > 17,2 triệu), dùng hàm FILTER. |
| Late Rate tính thế nào? | Tổng Is_Late_Int chia số đơn. Is_Late_Int là cột tính trong DSV, đổi bit thành 0 và 1. Tỷ lệ trễ chung là 62,6% (625.568 trên 1.000.123 đơn). |
| Sao Quarter cần khóa ghép? | Nếu chỉ dùng số quý, quý 1 các năm sẽ bị gộp. Khóa (Quý, Năm) giữ mỗi quý riêng theo năm. |
| Sao tỷ lệ trễ cao như vậy (62,6%)? | Thời gian giao thực tế trong dữ liệu gốc xấp xỉ nhau giữa các phương thức (khoảng 7,5 ngày), trong khi hạn cam kết là 1, 3, 7 và 10 ngày. Cột `is_late` và hạn cam kết do nhóm thêm khi chuẩn hóa, so sánh thời gian giao với hạn cam kết. |
| Excel có dùng cùng câu truy vấn không? | PivotTable kết nối thẳng cube và chọn đúng chiều, measure, bộ lọc như câu MDX, nên kết quả khớp. Power BI dán nguyên văn câu MDX. |
| Dữ liệu seller lấy ở đâu? | Dữ liệu gốc không có seller. Nhóm mô phỏng trong notebook `data_prep/normalize_ecommerce_2024_2026.ipynb`, gán seller theo ngành hàng và đặc trưng của đơn. Điểm đánh giá của đơn giao trễ cũng bị trừ theo quy tắc mô phỏng, nên các kết luận về seller và về tác động của giao trễ lên rating phản ánh quy tắc đó. |
| Coupon có làm giảm giá không? | Không dùng coupon để phân tích. Cột `coupon_code` không được nạp vào kho (46.657 giá trị), chỉ giữ `coupon_used` (Yes/No). |
