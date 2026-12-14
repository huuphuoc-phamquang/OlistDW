-- CHẠY BỞI NGƯỜI DÙNG (quyền sysadmin). Cho phép tài khoản dịch vụ SSAS đọc database nguồn.
-- Đổi tên tài khoản nếu instance SSAS khác SSAS_ENT.
USE EcommerceDW_2024_2026;
CREATE USER [NT Service\MSOLAP$SSAS_ENT] FOR LOGIN [NT Service\MSOLAP$SSAS_ENT];
ALTER ROLE db_datareader ADD MEMBER [NT Service\MSOLAP$SSAS_ENT];
