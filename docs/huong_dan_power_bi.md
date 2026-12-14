# Hướng dẫn làm báo cáo Power BI từ 10 câu MDX (Ecommerce DW 2024-2026)

Yêu cầu của đề: ít nhất 3 report gồm đủ Table, Matrix và Chart, ít nhất 2 report có group by, và dùng **cùng câu truy vấn như phần SSAS**. Vì vậy Power BI lấy dữ liệu bằng chính 10 câu MDX trong `../mdx/10_mdx_queries.mdx`. Bản dán sẵn (đã bỏ chú thích và dấu `;`) nằm ở `../mdx/powerbi/Q01.mdx` đến `Q10.mdx`.

Project `../powerbi/Ecommerce_2024_2026.pbip` đã dựng sẵn 3 trang (Q2, Q3, Q6) với 3 bảng nạp bằng đúng MDX của `Q02.mdx`, `Q03.mdx`, `Q06.mdx`. Cần Deploy và Process cube trước, rồi mở `.pbip` và bấm **Refresh**. Phần dưới hướng dẫn tự dựng lại từng câu (nếu cần thêm trang cho các câu còn lại).

**Lưu ý trạng thái:** mô hình `.pbip` đã được kiểm tra cú pháp (nạp được bằng TOM, JSON hợp lệ) nhưng chưa Refresh vì cube chưa Process. Tên cột và thứ tự cột trong mục 3 là dự kiến theo cách Power BI đặt tên cột từ MDX; sau lần Refresh đầu tiên, nếu bước đổi tên cột báo lỗi thì kiểm tra lại thứ tự cột của câu tương ứng.

## 1. Nạp một câu MDX

Làm lại các bước sau cho từng câu.

1. Mở Power BI Desktop, chọn **Get data → More... → Database → SQL Server Analysis Services database → Connect**.
2. Điền **Server** là `DESKTOP-AJ19VOT\SSAS_ENT` và **Database** là `EcommerceDW_2024_2026_ssas`.
3. Chọn **Import**. Không chọn Connect live, vì chế độ đó không cho dán MDX.
4. Mở **MDX or DAX query (optional)**, dán toàn bộ nội dung file `Qxx.mdx` rồi bấm **OK**.
5. Nếu được hỏi đăng nhập, chọn **Windows → Use my current credentials**. Nếu hiện hộp thoại **Native Database Query**, bấm **Run**.
6. Khi bảng xem trước hiện ra, bấm **Transform Data**.
7. Trong Power Query:
   1. Đổi tên bảng thành `Q01`, `Q02`,... ở ô Name bên phải.
   2. Đổi tên cột theo mục 3.
   3. Đặt kiểu dữ liệu: cột số là Decimal Number, cột đếm là Whole Number, cột chữ là Text.
8. Bấm **Close & Apply**.
9. Dựng visual theo mục 5 và đặt tiêu đề có số câu, ví dụ "Q2 - Top 10 thương hiệu".
10. So một con số trên visual với cột "Số để đối chiếu". Nếu lệch, kiểm tra lại xem đã dán đủ câu chưa.

Để báo cáo có đủ minh chứng, chụp ảnh các bước: chọn nguồn, dán MDX, xem trước, Transform, visual hoàn chỉnh. Cuối cùng chọn **File → Save as** để lưu `.pbix` vào `../powerbi/` (chưa có file này), rồi **File → Export → Export to PDF**.

## 2. Bảng 10 câu

Bộ 10 câu chỉ gồm truy vấn cơ bản: Roll-up, Drill-down, Slice, Dice, Pivot, cùng lọc dòng (Q9) và lọc cột (Q10) theo điều kiện. Báo cáo trong `../powerbi/Ecommerce_2024_2026.pbip` dùng 3 câu có dấu ★: Q2 (Table, kèm combo chart), Q3 (Matrix, group by quốc gia), Q6 (Chart, group by ngành và quý). Excel dựng lại đúng 3 câu này bằng PivotTable nối cube (xem `huong_dan_excel.md`).

Số để đối chiếu được tính từ SQL, chưa chạy trên cube.

| Câu | Thao tác | Visual | Số để đối chiếu |
|---|---|---|---|
| Q1 | Roll-up | Table | 2025 Q4: Total Price 50.899.872,43 |
| ★ Q2 | Roll-up | Table, kèm chart: cột là Total Price USD, đường là Profit Margin (Line and clustered column) | Samsung: 20.352.188,40 và 39,98% |
| ★ Q3 | Drill-down | Matrix (Rows: Country → City) | Netherlands: 40.545.046,49; Rotterdam: 8.196.505,11 |
| Q4 | Drill-down | Chart cột theo tháng | 2025-10: 17.237.914,96 |
| Q5 | Slice | Chart cột: Late Rate theo phương thức vận chuyển | Next Day: 92,9%, Economy: 28,6% |
| ★ Q6 | Dice | Chart cột theo ngành, chia màu theo quý, kèm Matrix (Rows: Country, Product Category; Columns: Order Quarter) | United States, Electronics, 2025 Q1: 1.727.348,94 |
| Q7 | Pivot | Matrix (cần Unpivot, xem mục 4) | Netherlands, Bank Transfer: 8.188.280,35 |
| Q8 | Roll-up | Table | Germany: Late 38,7%; Pakistan: Late 85,3% |
| Q9 | Lọc dòng (FILTER trên hàng) | Chart thanh ngang: Late Rate theo thành phố kho, kèm Table | 3 thành phố, Karachi: 85,3% |
| Q10 | Lọc cột (FILTER trên cột) | Matrix: quốc gia × tháng, kèm chart cột | 4 tháng, United Kingdom 2025-10: 1.816.991,51 |

## 3. Cột Power BI nhận được và tên nên đổi

Power BI đặt tên cột dài theo dạng `[Dim ...].[...].[MEMBER_CAPTION]` hoặc `[Measures].[...]`. Với phân cấp có nhiều cấp (Calendar, Geography, Seller Location), mỗi cấp từ trên xuống cấp được dùng thành một cột. Đổi tên theo đúng thứ tự cột.

| Câu | Thứ tự cột gốc (rút gọn) | Đổi thành |
|---|---|---|
| Q1 | Order Year, Order Quarter, Total Price USD, Profit USD, Fact Sales Count | Order Year, Order Quarter, Total Price USD, Profit USD, Fact Sales Count |
| Q2 | Brand, Total Price USD, Profit Margin, Fact Sales Count | giữ nguyên |
| Q3 | Customer Country, Customer City, Total Price USD, Fact Sales Count | Country, City, Total Price USD, Fact Sales Count |
| Q4 | Order Year, Order Quarter, Order Month, Total Price USD, Fact Sales Count | Order Year, Order Quarter, Order Month, Total Price USD, Fact Sales Count |
| Q5 | Shipping Method, Fact Sales Count, Late Rate, Avg Delivery Days, Avg Rating | giữ nguyên |
| Q6 | Customer Country, Product Category, Order Year, Order Quarter, Fact Sales Count, Total Price USD, Late Rate | Country, Product Category, Order Year, Order Quarter, Fact Sales Count, Total Price USD, Late Rate |
| Q7 | Payment Method, rồi 10 cột quốc gia `&[Australia]` đến `&[United States]` | Payment Method, rồi tên quốc gia |
| Q8 | Seller Country, Fact Sales Count, Total Price USD, Late Rate, Avg Rating | giữ nguyên |
| Q9 | Seller Country, Seller City, Late Rate, Fact Sales Count, Total Price USD | giữ nguyên |
| Q10 | Customer Country, rồi 4 cột tháng `&[5]&[2024]`, `&[7]&[2025]`, `&[10]&[2025]`, `&[1]&[2026]` | Country, rồi 2024-05, 2025-07, 2025-10, 2026-01 (Unpivot giống Q7) |

Tên quý và tháng trong cube là `2025 Q1` và `2025-03` (cột tính trong `Dim_Time`), nên nhãn trên visual đọc được trực tiếp mà không cần ghép năm với quý.

## 4. Lưu ý khi dựng visual

1. **Q3 và Q4 có dòng tổng.** Ở Q3, dòng có `City` trống là tổng của cả quốc gia, ví dụ Netherlands 40.545.046,49 (gồm 5 thành phố). Bảng `Q3` trong `.pbip` đã đổi dòng này thành "Các thành phố khác" bằng tổng quốc gia trừ Top 3 thành phố (Group By rồi Merge với chính bảng), nên subtotal của Matrix khớp tổng MDX. Ở Q4, dòng có `Order Month` trống là tổng của từng quý, kể cả 2025 Q4; ba dòng tháng là chi tiết của quý đó. Với biểu đồ chi tiết, kéo `Order Month` vào Filters và bỏ chọn **(Blank)**.
2. **Q7 là bảng chéo.** MDX đưa quốc gia ra cột, nên Power BI nhận về 10 cột số. Cách dựng Matrix:
   1. Trong Power Query, chọn cột `Payment Method`, bấm **Transform → Unpivot Other Columns**.
   2. Đổi tên hai cột mới thành `Country` và `Total Price USD`, rồi đặt `Total Price USD` là Decimal Number.
   3. Dựng Matrix với Rows là Payment Method, Columns là Country, Values là Total Price USD.
3. **Cột tỷ lệ là số thập phân**, ví dụ Late Rate 0,929. Các cột này gồm Profit Margin và Late Rate. Chọn cột, rồi ở thẻ **Column tools** đặt **Format** là **Percentage**.
4. **Giữ thứ tự Top 10 (Q2) và thứ tự lọc (Q9).** Power BI tự sắp xếp lại các dòng. Để giữ thứ tự, chọn visual, bấm **...** → **Sort axis** hoặc **Sort by**, chọn Total Price USD hoặc Late Rate giảm dần.
5. **Q10 là bảng chéo có số cột thay đổi.** Số cột tháng phụ thuộc điều kiện lọc, nên Unpivot các cột tháng thành `Month` và `Total Price USD` như Q7.
6. **Cột tổng tự động.** Với Table, Power BI tự cộng các cột tỷ lệ ở dòng Total, cho ra số vô nghĩa. Chọn cột tỷ lệ trong ô Values, bấm mũi tên → **Don't summarize**, hoặc tắt Total ở **Format → Totals**.
7. **Lỗi "dimension was not found" hoặc "cube not found"** có nghĩa là cube chưa deploy hoặc chưa process bản mới nhất. Vào Visual Studio, chọn Deploy và Process lại project SSAS.
8. **Lỗi đăng nhập SQL khi Process** (`Login failed for user 'NT Service\MSOLAP$SSAS_ENT'`) nghĩa là chưa chạy `../sql/04_grant_ssas_read.sql`.

## 5. Cách đặt chart cho từng câu

### Thao tác chung

1. Mỗi câu làm trên một trang riêng. Bấm dấu **+** ở thanh trang phía dưới để tạo trang mới, nhấp đúp vào tên trang để đổi tên, ví dụ "Q2 Roll-up".
2. Bấm vào chỗ trống trên canvas, rồi chọn biểu tượng visual trong khung **Visualizations**.
3. Kéo cột từ khung **Data** (bảng Qxx) vào các ô (well) của visual theo bảng dưới.
4. Bấm biểu tượng cọ vẽ **Format visual**:
   1. Ở **General → Title**, đặt tiêu đề có số câu.
   2. Ở **Visual → Data labels**, bật On để hiện số trên cột.
5. Kéo góc visual cho rộng gần hết trang, để ảnh chụp dễ đọc.
6. Sắp xếp: bấm **...** ở góc visual → **Sort axis**, chọn cột cần sắp, rồi chọn **Sort descending** hoặc **Sort ascending**.

Khi kéo vào ô giá trị, cột số mặc định hiện là **Sum of ...**. Vì mỗi dòng MDX đã là một nhóm, Sum vẫn ra đúng số, kể cả với cột tỷ lệ. Riêng ở Table, xem lại lưu ý 6 mục 4.

### Bảng đặt field

| Câu | Visual (tên trong Power BI) | Đặt field | Bộ lọc và định dạng |
|---|---|---|---|
| Q1 | Table | Columns: Order Quarter, Total Price USD, Profit USD, Fact Sales Count | Format → Totals On |
| Q2 | Line and clustered column chart, kèm Table | X-axis: Brand. Column y-axis: Total Price USD. Line y-axis: Profit Margin | Sort axis theo Total Price USD giảm dần; Profit Margin dạng % |
| Q3 | Matrix | Rows: Country, rồi City bên dưới. Values: Total Price USD, Fact Sales Count | Power Query: đổi dòng null (tổng quốc gia) thành "Các thành phố khác" = tổng quốc gia trừ Top 3 để subtotal của Matrix khớp tổng MDX; bấm ⇊ để mở rộng |
| Q4 | Clustered column chart | X-axis: Order Month. Y-axis: Total Price USD | Filters: Order Month bỏ chọn (Blank) |
| Q5 | Line and clustered column chart | X-axis: Shipping Method. Column y-axis: Late Rate. Line y-axis: Avg Rating | Late Rate dạng %; Rating nằm ở trục phải (1 đến 5) |
| Q6 | Clustered column chart, kèm Matrix | Chart: X-axis Product Category, Legend Order Quarter, Y-axis Total Price USD. Matrix: Rows Country, Product Category; Columns Order Quarter | Mở rộng toàn bộ dòng của Matrix |
| Q7 | Matrix (sau khi Unpivot) | Rows: Payment Method. Columns: Country. Values: Total Price USD | Tô màu dạng heatmap: chuột phải Total Price USD trong ô Values → **Conditional formatting → Background color** |
| Q8 | Table | Columns: Seller Country, Fact Sales Count, Total Price USD, Late Rate, Avg Rating | Chuột phải Late Rate → **Conditional formatting → Data bars** |
| Q9 | Clustered bar chart | Y-axis: Seller City. X-axis: Late Rate | Sort axis theo Late Rate giảm dần; thêm Table gồm Seller Country, Seller City, Late Rate, Fact Sales Count, Total Price USD |
| Q10 | Matrix (sau khi Unpivot) | Rows: Country. Columns: Month. Values: Total Price USD | Thêm Clustered column chart: X-axis Month, Y-axis Total Price USD |

Quy ước trình bày của báo cáo `.pbip`: font Calibri (theme tùy chỉnh), mỗi trang một dòng tiêu đề, mỗi visual có tiêu đề riêng, bật data labels, tên trường tiếng Anh, tiền dạng `#,##0.00`, số đếm dạng `#,##0`, tỷ lệ dạng `0.0%`.

### Ghi chú

- **Trục tháng.** `Order Month` là chuỗi `2025-03` nên tự sắp theo thứ tự thời gian; không cần đặt kiểu Categorical.
- **Q4 sau khi lọc chỉ còn 3 tháng của 2025 Q4.** Câu này khoan riêng quý 4 năm 2025, nên đó là kết quả đúng.
- **Đổi màu.** Vào **Format → Visual → Columns → Colors** (hoặc **Lines**) để đổi màu từng series. Nên dùng một màu cho doanh thu ở mọi trang.
