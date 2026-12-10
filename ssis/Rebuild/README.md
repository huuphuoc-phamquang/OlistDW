# Olist SSIS rebuild

Mở `Olist_SSIS_Rebuild.slnx` trong Visual Studio có extension SQL Server Integration Services Projects. Project nhắm SQL Server 2022. Chạy `sql/ssis_rebuild/01_prepare_database.sql` một lần để tạo bảng trong `OlistDW_SSIS_Rebuild` trước khi chạy package.

`CM_OlistDW_Rebuild` mặc định trỏ đến instance cục bộ bằng Windows Authentication. Nếu đặt repo ở vị trí khác, cập nhật đường dẫn CSV trong các Flat File Connection Managers. Các nguồn thô nằm trong `data/csv` và các DIM đã tiền xử lý nằm trong `data/processed`.

Chạy `Package.dtsx` bằng **F5**. Package nạp lại toàn bộ bảng DIM, staging và FACT, sau đó tạo sáu khóa ngoại. Dùng `sql/ssis_rebuild/04_verify_load.sql` để đối soát. Để thử thay đổi nguồn payment, trỏ `FF_order_payments` sang bản sao CSV đã bỏ một dòng, chạy lại, rồi trỏ về CSV đầy đủ và chạy lần cuối.
