# SSIS Ecommerce 2026

Package `Package.dtsx` nạp một CSV vào kho dữ liệu `EcommerceDW_2026` với 8 bảng Dim và một bảng `dbo.Fact_Sales`. Mỗi dòng Fact là một đơn hàng, khóa chính là `Order_ID`.

## Chạy trên máy khác

1. Trong SSMS, chạy [01_prepare_database.sql](../../sql/ecommerce_2026/01_prepare_database.sql) một lần để tạo database và các bảng đích. Nếu đã có database từ bản cũ, chạy [03_add_fact_sales_columns.sql](../../sql/ecommerce_2026/03_add_fact_sales_columns.sql) trước khi mở package mới. Lần nạp đầy đủ tiếp theo sẽ điền dữ liệu vào bảy cột bổ sung.
2. Mở `Ecommerce_2026_SSIS.slnx` trong Visual Studio có extension SQL Server Integration Services Projects. Project dùng target `SQLServer2025`.
3. Trong `Package.dtsx`, mở Connection Manager `FF_Ecommerce2026` và chọn đường dẫn đến bản `ecommerce_orders_2026.csv` của nhóm. CSV dùng UTF-8, dấu phẩy, CRLF và header ở dòng đầu.
4. Mở Connection Manager `CM_EcommerceDW_2026`. Chọn SQL Server của bạn, database `EcommerceDW_2026` và Windows Authentication. Kiểm tra kết nối trước khi chạy.
5. Chạy package bằng **F5**. `Reset tables` xóa dữ liệu ở chín bảng đích trước khi `Load DIM and FACT` nạp lại toàn bộ CSV.
6. Trong SSMS, chạy [02_verify_load.sql](../../sql/ecommerce_2026/02_verify_load.sql) để đối chiếu số dòng, tổng tiền và các liên kết Fact–Dim.

## Sơ đồ nạp

Control Flow có hai task, `Reset tables` → `Load DIM and FACT`.

Data Flow đọc một Flat File Source rồi chia qua Multicast. Nhánh Fact đi thẳng vào OLE DB Destination. Mỗi nhánh Dim đi qua Sort để bỏ trùng khóa trước khi nạp. `Dim_Channel` dùng cặp `Marketing_Channel` và `Device_Type`. `Dim_Time` chỉ nhận `Order_Date`, còn SQL Server tính năm, quý và tháng.
