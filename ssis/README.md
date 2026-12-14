# SSIS Ecommerce 2024-2026

Package `Package.dtsx` nạp file `ecommerce_orders_2024_2026_ssis.csv` (đầu ra của notebook [preprocess_ssis_2024_2026.ipynb](../data_prep/preprocess_ssis_2024_2026.ipynb)) vào kho dữ liệu `EcommerceDW_2024_2026` với 8 bảng Dim và một bảng `dbo.Fact_Sales`. Mỗi dòng Fact là một đơn hàng, khóa chính là `Order_ID`.

## Chạy trên máy khác

1. Chạy notebook [preprocess_ssis_2024_2026.ipynb](../data_prep/preprocess_ssis_2024_2026.ipynb) để có `ecommerce_orders_2024_2026_ssis.csv`.
1. Trong SSMS, chạy [01_prepare_database.sql](../sql/01_prepare_database.sql) một lần để tạo database và các bảng đích.
2. Mở `Ecommerce_2024_2026_SSIS.slnx` trong Visual Studio có extension SQL Server Integration Services Projects. Project dùng target `SQLServer2025`.
3. Trong `Package.dtsx`, mở Connection Manager `FF_Ecommerce2024_2026` và chọn đường dẫn đến `ecommerce_orders_2024_2026_ssis.csv` (mặc định `D:\2_Tai_lieu\UIT\IS217\0.Do_an\ecommerce_orders_2024_2026_ssis.csv`). CSV dùng UTF-8 không BOM, dấu phẩy, dòng kết thúc **LF** (không phải CRLF) và header ở dòng đầu. Package đã đặt sẵn Header row delimiter là `{LF}`. Nếu mở file bằng trình soạn thảo và lưu lại thành CRLF, đổi Header row delimiter thành `{CR}{LF}` trong Flat File Connection Manager.
4. Mở Connection Manager `CM_EcommerceDW_2024_2026`. Mặc định là SQL Server `.` (máy hiện tại), database `EcommerceDW_2024_2026`, Windows Authentication và `Trust Server Certificate=True` (cần khi SQL Server dùng chứng chỉ tự ký). Đổi sang SQL Server của bạn nếu cần, rồi kiểm tra kết nối trước khi chạy.
5. Chạy package bằng **F5**. `Reset tables` xóa dữ liệu ở chín bảng đích trước khi `Load DIM and FACT` nạp lại toàn bộ CSV.
6. Trong SSMS, chạy [02_verify_load.sql](../sql/02_verify_load.sql) để đối chiếu số dòng (Fact 1.000.123), tổng tiền (403.285.857,00) và các liên kết Fact và Dim.

## Sơ đồ nạp

Control Flow có hai task, `Reset tables` → `Load DIM and FACT`.

Data Flow đọc một Flat File Source (63 cột) rồi chia thẳng qua Multicast, không có bước biến đổi nào. Nhánh Fact đi thẳng vào OLE DB Destination. Mỗi nhánh Dim đi qua Sort để bỏ trùng khóa trước khi nạp. `Dim_Channel` dùng cặp `Campaign_Source` và `Device_Type`. `Dim_Time` chỉ nhận `Order_Date`, còn SQL Server tính năm, quý, tháng và tên hiển thị.

Các bước trước đây cần Derived Column đã chuyển sang notebook tiền xử lý:

| Cột trong file `_ssis.csv` | Notebook làm gì | Lý do |
|---|---|---|
| `order_date` | Giữ phần ngày `2024-02-03` | Chuỗi gốc là `2024-02-03 04:31:57.621140`; Flat File đọc thẳng thành `DT_DBDATE` cho `Dim_Time` và `Fact_Sales.Order_Date` |
| `order_time` (cột mới, ngay sau `order_date`) | Giữ phần giờ `04:31:57` | Flat File đọc thành `DT_DBTIME2` cho `Fact_Sales.Order_Time` |
| Các cột số thực, trong đó có `cost_usd` | Làm tròn 2 chữ số | `cost_usd` có nhiễu dấu phẩy động (827.0699999999999), không đọc được thành `numeric(18,2)` |

Các cột Yes/No (`is_weekend`, `coupon_used`, `installment_plan`, `abandoned_cart_before`, `support_ticket_created`) được nạp nguyên dạng chuỗi; riêng `is_late` (True/False) được đọc thành kiểu boolean và nạp vào cột `bit`.

## Trạng thái kiểm chứng

- `dtexec /F Package.dtsx /Validate` trả về `DTSER_SUCCESS` với file đã tiền xử lý. Lệnh này không chạy hết Data Flow trên máy phát triển vì SQL Server Integration Services chưa cài bản Standard trở lên ("To run a SSIS package outside of SQL Server Data Tools you must install Standard Edition"), nên Data Flow chỉ chạy được trong Visual Studio bằng F5.
- Dữ liệu trong `EcommerceDW_2024_2026` hiện được nạp bằng Python và bcp theo đúng cách tách cột của package, để kiểm tra trước. Khi bạn nhấn F5, bước `Reset tables` xóa toàn bộ rồi package nạp lại.
