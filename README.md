# Olist Data Warehouse (IS217)

Kho dữ liệu, phân tích OLAP, báo cáo BI và khai phá dữ liệu cho bộ dữ liệu thương mại điện tử Olist (Brazil):
tiền xử lý (Python) → nạp SQL Server `OlistDW` (SSIS) → Cube SSAS Multidimensional → 10 truy vấn MDX → báo cáo Excel & Power BI → phân cụm nhà bán hàng (Data Mining).

* **Báo cáo 10 truy vấn MDX chính thức:** [docs/mdx_10_queries_report.md](docs/mdx_10_queries_report.md)
* **Báo cáo Excel & Power BI (5 report đồng bộ từ cùng truy vấn MDX: Q2, Q3, Q6, Q8, Q9):** [reports/olist_dw_excel_report.xlsx](reports/olist_dw_excel_report.xlsx), [reports/powerbi/Olist_DW.pbip](reports/powerbi/Olist_DW.pbip) — gồm **2 report có Group By** (`Q3` Bang → Thành phố, `Q9` Năm → Tháng) và đủ **3 dạng Table, Matrix, Chart** (`Q3, Q9` Table; `Q6` Matrix; `Q2, Q8` Chart). (Mở `Olist_DW.pbip` trong Power BI Desktop → Refresh → *File → Save as* nếu cần đóng gói thành `.pbix`.)
* **Data Mining — Phân cụm nhà bán hàng (v3, đọc từ `OlistDW`):** [notebooks/seller_clustering_v3.ipynb](notebooks/seller_clustering_v3.ipynb), [hướng dẫn mining](mining/README.md), [summary.json](artifacts/seller_clustering_v3/summary.json), [model_comparison.csv](artifacts/seller_clustering_v3/model_comparison.csv) — lọc cohort `2.129` seller (≥ 3 đơn delivered), chọn `10` đặc trưng, so sánh `3` thuật toán ở `k = 5` (**K-Means**, **Hierarchical Ward**, **GMM full**), chọn **K-Means (`k = 5`)** làm mô hình chính (`Silhouette = 0.169`, `DBI = 1.603`, `CHI = 356.22`, `ARI >= 0.986` qua 10 seed).

## Cấu trúc thư mục

```text
Olist_DW/
├── data/
│   ├── raw/                        olist.sqlite + csv/ (dữ liệu gốc Olist)
│   └── processed/                  9 file CSV sau tiền xử lý (dim_*, fact_*) - đầu vào của SSIS
├── notebooks/
│   ├── olist_preprocessing.ipynb     tiền xử lý dữ liệu kho (9 bảng, fact_order_items gồm 11 cột)
│   └── seller_clustering_v3.ipynb  Data Mining chính thức: K-Means, Hierarchical Ward, GMM (k = 5)
├── sql/
│   ├── 01_create_tables.sql        tạo database OlistDW và 9 bảng rỗng
│   ├── 02_post_load_checks.sql     khóa chính dim_location, khóa ngoại, kiểm tra đếm dòng & tham chiếu
│   └── 03_compare_with_cube.sql    đối chiếu số liệu SQL với 10 câu MDX (Q1–Q10)
├── ssis/
│   ├── Olist_SSIS.slnx             mở bằng Visual Studio
│   └── Project/Package.dtsx        nạp 9 CSV vào OlistDW
├── ssas/
│   ├── Olist_SSAS.slnx             mở bằng Visual Studio
│   ├── SSAS/                       Data Source, DSV, 10 dimension, cube [Olist DW]
│   └── mdx/
│       ├── 06_final_10_mdx_queries.mdx  10 truy vấn MDX chính thức (Q1–Q10)
│       ├── powerbi/Q02,Q03,Q06,Q08,Q09.mdx  5 câu MDX dùng cho Power BI & Excel
│       └── 02_compare_with_sql.mdx      đối chiếu tổng quát với SQL
├── reports/
│   ├── olist_dw_excel_report.xlsx  5 sheet PivotTable/PivotChart kết nối cube [Olist DW] (Q2, Q3, Q6, Q8, Q9)
│   └── powerbi/                    Olist_DW.pbip, build_pbip.py (5 trang Q02, Q03, Q06, Q08, Q09)
├── mining/                         module trích xuất đặc trưng từ OlistDW và unit test
├── artifacts/                      kết quả chạy thực tế (seller_segmentation_v3_dw/, seller_clustering_v3/)
└── docs/                           lược đồ, báo cáo LaTeX, mdx_10_queries_report.md, huong_dan_power_bi.md
```

## Thứ tự chạy

| Bước | Việc | Công cụ / File |
|---|---|---|
| 0 | Tạo `data/processed/*.csv` từ `data/raw` (đã có sẵn) | [notebooks/olist_preprocessing.ipynb](notebooks/olist_preprocessing.ipynb) |
| 1 | Tạo database `OlistDW` và 9 bảng | SSMS: chạy [sql/01_create_tables.sql](sql/01_create_tables.sql) |
| 2 | Nạp dữ liệu vào `OlistDW` | Visual Studio: mở [ssis/Olist_SSIS.slnx](ssis/Olist_SSIS.slnx), chạy [Package.dtsx](ssis/Project/Package.dtsx) |
| 3 | Gán khóa chính `dim_location`, khóa ngoại và kiểm tra | SSMS: chạy [sql/02_post_load_checks.sql](sql/02_post_load_checks.sql) |
| 4 | Triển khai Cube `[Olist DW]` (10 dimension, 3 measure group) | Visual Studio: mở [ssas/Olist_SSAS.slnx](ssas/Olist_SSAS.slnx) → Deploy |
| 5 | Chạy 10 truy vấn MDX chính thức (Q1–Q10) | SSMS (Analysis Services): chạy từng câu trong [06_final_10_mdx_queries.mdx](ssas/mdx/06_final_10_mdx_queries.mdx) |
| 6 | Đối chiếu số liệu SQL vs Cube | [sql/03_compare_with_cube.sql](sql/03_compare_with_cube.sql) và [02_compare_with_sql.mdx](ssas/mdx/02_compare_with_sql.mdx) |
| 7 | Mở / làm mới 5 report BI (Q2, Q3, Q6, Q8, Q9) | Excel ([olist_dw_excel_report.xlsx](reports/olist_dw_excel_report.xlsx)) và Power BI ([Olist_DW.pbip](reports/powerbi/Olist_DW.pbip) → Refresh → Save as `.pbix`) |
| 8 | Trích xuất đặc trưng & phân cụm seller từ `OlistDW` | [notebooks/seller_clustering_v3.ipynb](notebooks/seller_clustering_v3.ipynb) (xem [mining/README.md](mining/README.md)) |

Kết quả chuẩn của `fact_order_items` (11 cột, gồm `order_status` và 3 mốc thời gian đơn hàng): **112.650** dòng, tổng `price` **13.591.643,70**, `freight_value` **2.251.909,54**.

## Đường dẫn và tên server cần chỉnh khi chuyển máy

| Ở đâu | Giá trị hiện tại | Cách sửa |
|---|---|---|
| SSIS: 9 Flat File Connection (`ssis/Project/Package.dtsx`, `Project.dtproj`) | `D:\2_Tai_lieu\UIT\IS217\0.Do_an\Olist_DW\data\processed\*.csv` | Trong Visual Studio, từng Connection Manager → *ConnectionString*; hoặc tìm và thay đường dẫn thư mục trong hai file |
| SSIS: kết nối SQL Server | `Data Source=.;Initial Catalog=OlistDW` | Connection Manager `TZY.OlistDWH` |
| SSAS: Data Source | `Data Source=DESKTOP-AJ19VOT` | `ssas/SSAS/Olist DW.ds` → Connection String |
| SSAS: server triển khai | `DESKTOP-AJ19VOT\SSAS_ENT`, database `SSAS` | Project SSAS → Properties → Deployment |
| Power BI (`reports/powerbi/Olist_DW.pbip`) | `ServerName = DESKTOP-AJ19VOT\SSAS_ENT`, `DatabaseName = SSAS` | Power BI Desktop → *Transform data → Manage parameters* |
| Data Mining (`seller_clustering_v3.ipynb`) | `Server=.;Database=OlistDW` (biến môi trường `OLIST_DW_CONN`) | Đặt biến môi trường `OLIST_DW_CONN` hoặc sửa biến `conn` trong notebook |

## Yêu cầu và lưu ý

- SQL Server 2025 và SSAS **Multidimensional**, edition **Enterprise Developer** (Standard Developer báo lỗi `StandardDeveloper64` với client của Visual Studio). Extension: *SQL Server Integration Services Projects* và *Analysis Services Projects*.
- Tài khoản chạy SSAS (`NT Service\MSOLAP$<instance>`) cần quyền `db_datareader` trên `OlistDW`, và Data Source dùng *Use the service account*.
- Flat File Connection phải đặt `LocaleID = 1033` (English - US) và code page `65001`.
- Chạy lại package SSIS trên database đã có dữ liệu sẽ lỗi trùng khóa ở các task `DIM_*`; chạy lại [sql/01_create_tables.sql](sql/01_create_tables.sql) trước.
- Hướng dẫn Power BI chi tiết: [docs/huong_dan_power_bi.md](docs/huong_dan_power_bi.md); tài liệu thiết kế cube tham khảo: [docs/huong_dan_ssas_mdx.md](docs/huong_dan_ssas_mdx.md).
