# Hướng dẫn làm báo cáo Power BI từ 10 câu MDX

Yêu cầu của đề: ít nhất 3 report dạng Table, Matrix, Chart, ít nhất 2 report có group by, và **thực hiện cùng câu truy vấn như phần SSAS** trên Excel và Power BI. File Excel đã làm sẵn (`reports/olist_dw_excel_report.xlsx`, mỗi sheet là một câu). Power BI làm theo cách sau để dùng đúng cùng 10 câu MDX.

## 0. Cách nhanh: mở project có sẵn

Thư mục `reports/powerbi/` có một project Power BI hoàn chỉnh (10 bảng nạp bằng 10 câu MDX, 10 trang báo cáo, mỗi trang một visual). Đã kiểm tra: file đúng schema chính thức của Microsoft, mô hình đọc được bằng TOM, và Power BI Desktop 2.160 mở được project (hiện đủ 10 trang và 10 bảng Q01 đến Q10).

1. Mở `reports/powerbi/Olist_DW.pbip` bằng Power BI Desktop.
2. Nếu SSAS của bạn không phải `DESKTOP-AJ19VOT\SSAS_ENT` với database `SSAS`: **Transform data → Manage parameters**, sửa `ServerName` và `DatabaseName`.
3. Bấm **Refresh**. Power BI sẽ hỏi **Native Database Query** cho từng câu MDX: bấm **Run** (10 lần, mỗi câu một lần). Nếu hỏi thông tin đăng nhập nguồn Analysis Services, chọn **Windows → Use my current credentials**.
4. Xem từng trang, đối chiếu một con số với cột "Số để đối chiếu" ở mục 2.
5. **File → Save as** để lưu thành `.pbix` nếu cần nộp một file duy nhất, chụp ảnh từng trang, rồi xuất PDF.

Sinh lại project sau khi sửa MDX: `python reports/powerbi/build_pbip.py` (chạy từ thư mục gốc repo). Nếu project không mở được hoặc hiển thị lạ, làm theo mục 1 bên dưới để tự dựng từng câu.

## 1. Lấy dữ liệu bằng chính câu MDX

Làm lại các bước này cho từng câu trong bảng ở mục 2.

1. Power BI Desktop: **Get data → Analysis Services → Connect**.
2. Server: tên instance SSAS trên máy của bạn (trên máy Phu0c là `DESKTOP-AJ19VOT\SSAS_ENT`). Database: `SSAS`.
3. Chọn **Import** (không chọn Connect live, vì Connect live không cho dán MDX).
4. Mở **Advanced options**, dán **toàn bộ nội dung** file `Qxx.mdx` vào ô *MDX or DAX query*. File nằm trong `ssas/mdx/powerbi/`, đã bỏ chú thích và dấu `;` cuối câu. Bấm OK.
5. Cửa sổ xem trước hiện ra: bấm **Transform Data**.
6. Đổi tên cột theo bảng "Cột Power BI nhận được và tên nên đổi" ở mục 2, đổi kiểu số cho các cột giá trị (Decimal Number hoặc Whole Number), rồi **Close & Apply**.
7. Dựng visual theo cột "Visual", đặt tiêu đề có số câu (ví dụ "Q2 - Top 10 ngành hàng").
8. Chụp ảnh từng bước (chọn nguồn, dán MDX, xem trước, Transform, thiết kế, kết quả) cho báo cáo.
9. Xuất PDF: **File → Export → Export to PDF**.

Sau khi import, so một con số với cột "Số để đối chiếu" ở mục 2. Nếu lệch thì kiểm tra xem đã dán đủ cả câu MDX chưa.

## 2. Bảng 10 câu

| Câu | File | Thao tác OLAP | Visual | Số để đối chiếu |
|---|---|---|---|---|
| Q1 | `Q01.mdx` | Roll-up | Table | 2017: Price 6.155.806,98 |
| Q2 | `Q02.mdx` | Roll-up | Chart: cột, trục X là ngành, giá trị Price | beleza_saude: 1.258.681,34 |
| Q3 | `Q03.mdx` | Drill-down | Table | sao paulo: 1.914.924,54 |
| Q4 | `Q04.mdx` | Drill-down | Chart: cột hoặc đường theo tháng, giá trị Price | 2017-11: 1.010.271,37 |
| Q5 | `Q05.mdx` | Slice | Table | SP: 462.305,22 |
| Q6 | `Q06.mdx` | Dice | Matrix (xem mục 3) | SP, credit_card: 4.625.784,80 |
| Q7 | `Q07.mdx` | Pivot | Matrix (xem mục 3) | 2018, organic_search: 1.736 |
| Q8 | `Q08.mdx` | Roll-up + calculated member | Chart: cột Lead Count, đường tỷ lệ chuyển đổi | organic_search: 11,80% |
| Q9 | `Q09.mdx` | Nâng cao (time intelligence) | Table | 2018-01: YoY +689,63% |
| Q10 | `Q10.mdx` | Nâng cao (Pareto, đa Fact) | Table | SC: Cumulative 77,74% |

Đề cần tối thiểu 3 loại Table, Matrix, Chart và 2 report có group by. Bảng trên có Table (Q1, Q3, Q5, Q9, Q10), Matrix (Q6, Q7), Chart (Q2, Q4, Q8). Mọi câu đều group by.

### Cột Power BI nhận được và tên nên đổi

Đây là tên cột lấy từ kết quả chạy thật của từng câu (cùng cơ chế mà Power BI dùng khi nhận câu MDX). Đổi tên theo đúng thứ tự cột.

| Câu | Cột theo thứ tự | Đổi thành |
|---|---|---|
| Q1 | `...[Order Year].[MEMBER_CAPTION]`, `[Measures].[Price]`, `[Measures].[Freight Value]`, `[Measures].[Fact Order Items Count]` | Nam, Price, Freight, Items |
| Q2 | `...[Product Category Name].[MEMBER_CAPTION]`, Price, Items | Nganh, Price, Items |
| Q3 | `...[Geolocation State].[MEMBER_CAPTION]`, `...[Geolocation City].[MEMBER_CAPTION]`, Price, Items | Bang, Thanh_pho, Price, Items |
| Q4 | `...[Order Year].[MEMBER_CAPTION]`, `...[Order Month].[MEMBER_CAPTION]`, Price, Items | Nam, Thang, Price, Items |
| Q5 | `...[Geolocation State].[MEMBER_CAPTION]`, Price, Freight Value, Items | Bang, Price, Freight, Items |
| Q6 | `...[Geolocation State].[MEMBER_CAPTION]`, `...&[credit_card]`, `...&[boleto]` | Bang, credit_card, boleto |
| Q7 | `...[Contact Year].[MEMBER_CAPTION]`, rồi 10 cột kênh `...&[organic_search]` đến `...&[other_publicities]` | Nam, rồi giữ tên kênh |
| Q8 | `...[Origin].[MEMBER_CAPTION]`, Lead Count, Won Leads, Ty Le Chuyen Doi | Kenh, Lead Count, Won Leads, Ty le chuyen doi |
| Q9 | `...[Order Year].[MEMBER_CAPTION]`, `...[Order Month].[MEMBER_CAPTION]`, Price, MoM Growth %, YoY Growth %, 3M Moving Avg, YTD Revenue | Nam, Thang, Price, MoM, YoY, TB truot 3 thang, YTD |
| Q10 | `...[Geolocation State].[MEMBER_CAPTION]`, Price, State Share %, Cumulative Share %, ABC Tier, Freight Ratio %, Payment Value, Payment vs Order Gap | Bang, Price, Ty trong, Luy ke, Hang ABC, Ty le phi ship, Payment Value, Chenh lech |

## 3. Lưu ý khi import

1. **Q3, Q4 có dòng tổng.** Ở Q3, dòng có `Thanh_pho` trống là tổng của cả bang (ví dụ SP 5.202.955,05), còn các dòng có thành phố là chi tiết. Ở Q4, dòng có `Thang` trống là tổng của cả năm. Khi vẽ biểu đồ chi tiết, lọc `Thanh_pho` hoặc `Thang` **is not blank**. Khi cần tổng, lọc ngược lại. Q9 không có dòng tổng, mỗi dòng là một tháng.
2. **Q6 và Q7 là bảng chéo.** MDX đưa nhóm ra cột (loại thanh toán, kênh), nên Power BI nhận thành nhiều cột số. Để dựng Matrix thật: trong Transform Data, chọn các cột chữ ở đầu, bấm **Unpivot Other Columns**, đổi hai cột mới thành "Nhóm" và "Giá trị". Sau đó dựng Matrix với Rows là bang (hoặc năm), Columns là Nhóm, Values là Giá trị.
3. **Phần trăm.** Các cột tỷ lệ (Q8, Q9, Q10) về Power BI là số thập phân, ví dụ 0,1180. Chọn cột rồi đặt **Format: Percentage** ở thẻ Column tools.
4. **Cột chữ ở Q10.** `ABC Tier` là chữ, đặt kiểu Text, không đổi sang số.
5. **Thứ tự.** Power BI tự sắp xếp lại khi vẽ. Muốn giữ thứ tự như MDX (ví dụ Top 10 giảm dần), chọn visual, bấm **...** rồi **Sort by** cột giá trị, giảm dần.
6. **Q4 có tháng 2018-09 chỉ với 145 BRL (1 món).** Đây là dữ liệu cuối kỳ nên biểu đồ sẽ rơi xuống ở điểm cuối. Có thể ghi chú trên báo cáo thay vì bỏ.

## 4. Chạy lại khi cube đổi

Cube phải có chiều `Dim Order Date` (Q1, Q4, Q9 dùng chiều này). Nếu Import báo lỗi "dimension was not found", cube chưa được deploy bản mới nhất: xem `README.md` mục thứ tự chạy, bước tạo cube.
