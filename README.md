# Olist Data Warehouse: kho dữ liệu, OLAP và phân khúc nhà bán hàng cho sàn thương mại điện tử

Dự án xây dựng hệ thống phân tích end-to-end cho sàn thương mại điện tử [Olist (Brazil)](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) với khoảng 112 nghìn dòng hàng bán giai đoạn 2016 đến 2018. Hệ thống trả lời ba nhóm câu hỏi nghiệp vụ:

- Doanh thu tăng trưởng thế nào theo thời gian, ngành hàng và khu vực?
- Khách hàng thanh toán ra sao và kênh marketing nào tuyển được nhiều nhà bán hàng nhất?
- Nhà bán hàng chia thành những nhóm nào, và nhóm nào cần được hỗ trợ hoặc cảnh báo?

```text
Dữ liệu gốc (SQLite/CSV) → Tiền xử lý (Python) → ETL (SSIS) → SQL Server OlistDW
  → Cube SSAS Multidimensional → Truy vấn MDX → Báo cáo Excel & Power BI
  → Phân cụm nhà bán hàng (scikit-learn)
```

![Dashboard Power BI: doanh thu theo tháng](docs/images/powerbi_q9_monthly.png)

Báo cáo Power BI gồm 5 trang. Mỗi trang có 4 KPI, một thẻ insight do DAX tính từ dữ liệu cube và 2 visual. Bản PDF đầy đủ: [reports/Olist_DW_powerbi_report.pdf](reports/Olist_DW_powerbi_report.pdf).

<details>
<summary>Xem 4 trang còn lại</summary>

![Top 10 ngành hàng](docs/images/powerbi_q2_category.png)
![Bang và thành phố](docs/images/powerbi_q3_state_city.png)
![Hình thức thanh toán](docs/images/powerbi_q6_payment.png)
![Kênh marketing](docs/images/powerbi_q8_marketing.png)

</details>

## Phát hiện nghiệp vụ chính

### Doanh thu và tăng trưởng

- Tổng doanh thu hàng hoá đạt 13,591,643.70 BRL trên 112,650 dòng hàng bán.
- Doanh thu năm 2018 (dữ liệu đến tháng 9) đạt 7.39 triệu BRL, cao hơn cả năm 2017 khoảng 20%.
- Đỉnh doanh thu theo tháng rơi vào dịp Black Friday tháng 11/2017 với 1,010,271.37 BRL. Trong 8 tháng đầu năm 2018, doanh thu đi ngang quanh mức 845 nghìn đến 997 nghìn BRL mỗi tháng.
- Về ngành hàng, `beleza_saude` (làm đẹp, sức khoẻ) dẫn đầu doanh thu với 1.26 triệu BRL, còn `cama_mesa_banho` (chăn ga, đồ phòng tắm) dẫn đầu số lượng món bán ra.

### Tập trung địa lý và chi phí vận chuyển

- Theo phân tích Pareto, 6 trên 27 bang (`SP`, `RJ`, `MG`, `RS`, `PR`, `SC`) đóng góp 77.74% doanh thu; riêng `SP` chiếm 38.28%.
- Tỷ lệ phí vận chuyển trên giá hàng ở `SP` chỉ là 13.81%, nhưng tăng lên 26.35% ở `MA` và 28.55% ở `RR`. Chi phí giao hàng vì vậy là rào cản lớn khi mở rộng sang vùng Đông Bắc và Bắc Brazil.

### Thanh toán và tuyển nhà bán hàng

- Tại ba bang lớn nhất, doanh thu qua thẻ tín dụng gấp 4 đến 5 lần doanh thu qua Boleto.
- Trong phễu tuyển nhà bán hàng, `paid_search` (12.30%) và `organic_search` (11.80%) có tỷ lệ chuyển đổi cao gấp đôi `social` (5.56%) và gấp khoảng 4 lần `email` (3.04%). Kết quả này gợi ý nên ưu tiên ngân sách cho kênh tìm kiếm.

### Chân dung 5 nhóm nhà bán hàng

Mô hình K-Means phân `2,129` nhà bán hàng (có từ 3 đơn giao thành công trở lên) thành 5 nhóm:

| Cụm | Tên gọi | Số seller | Tỷ trọng doanh số | Đặc điểm nổi bật | Hành động đề xuất |
|---|---|---:|---:|---|---|
| C0 | Chủ lực đa ngành | 540 | 67.8% | Trung vị 74 đơn mỗi seller, nhiều ngành hàng nhất, vẫn bán đều gần đây | Ưu tiên giữ chân, ưu đãi phí sàn |
| C1 | Giá cao, giao xa | 270 | 15.6% | Chỉ số giá, phí ship mỗi món và khoảng cách giao cao nhất | Hỗ trợ chi phí vận chuyển liên bang |
| C2 | Ngủ đông | 528 | 7.6% | Khoảng 208 ngày chưa có đơn mới dù đã tham gia lâu | Chiến dịch kích hoạt lại (voucher, nhắc bán) |
| C3 | Mới tham gia, bán gần | 576 | 5.7% | Thâm niên ngắn nhất, giao nhanh (khoảng 7.9 ngày), review cao (khoảng 4.40) | Hỗ trợ mở rộng danh mục và vùng giao |
| C4 | Rủi ro giao trễ | 215 | 3.3% | Tỷ lệ giao trễ khoảng 26.3%, thời gian giao khoảng 18 ngày, review thấp nhất (khoảng 3.50) | Cảnh báo SLA, kiểm soát chất lượng giao hàng |

<p align="center">
  <img src="artifacts/seller_clustering_v3/kmeans_radar.png" alt="Biểu đồ radar hồ sơ 5 cụm K-Means" width="48%">
  <img src="artifacts/seller_clustering_v3/pca_methods.png" alt="Phân bố cụm trên không gian PCA của ba thuật toán" width="48%">
</p>

## Kiến trúc và mô hình dữ liệu

![Lược đồ bông tuyết của OlistDW](docs/olist_snowflake_schema.png)

Kho `OlistDW` gồm 9 bảng trên SQL Server:

| Loại | Bảng |
|---|---|
| Bảng sự kiện | `fact_order_items`, `fact_order_payment`, `fact_seller_lead` |
| Bảng chiều | `dim_location`, `dim_product_category`, `dim_product`, `dim_customer`, `dim_seller`, `dim_review` |

Cube `[Olist DW]` trên SSAS Multidimensional có 10 dimension và 3 measure group (`Fact Order Items`, `Fact Order Payment`, `Fact Seller Lead`). Thiết kế chi tiết về grain, measure và hierarchy nằm tại [docs/ssas_cube_design.md](docs/ssas_cube_design.md).

<!-- TODO: chèn 1 ảnh SSIS Control Flow/Data Flow và 1 ảnh SSAS Dimension Usage, ví dụ:
![SSIS Data Flow](docs/images/ssis_data_flow.png)
![SSAS Dimension Usage](docs/images/ssas_dimension_usage.png)
-->

### Quyết định thiết kế

- **Lược đồ bông tuyết với `dim_location` dùng chung.** Cả `dim_customer` và `dim_seller` tham chiếu tới cùng một `dim_location`, nên vị trí địa lý chỉ được chuẩn hoá một lần. Trong cube, `Dim Location` đóng vai trò conformed dimension, cho phép một truy vấn đối chiếu doanh thu (`Fact Order Items`) với giá trị thanh toán (`Fact Order Payment`) theo từng bang.
- **Khoá ngoại được tạo sau khi nạp.** Script [sql/02_post_load_checks.sql](sql/02_post_load_checks.sql) gán khoá chính, khoá ngoại rồi kiểm tra số dòng và tính toàn vẹn tham chiếu. Cách làm này giữ cho bước nạp SSIS đơn giản mà vẫn phát hiện được dữ liệu mồ côi.
- **Đối chiếu số liệu giữa kho và cube.** Script [sql/03_compare_with_cube.sql](sql/03_compare_with_cube.sql) và [02_compare_with_sql.mdx](ssas/mdx/02_compare_with_sql.mdx) tính lại cùng chỉ số trên hai phía. Kết quả của Q1 đến Q4, Q6, Q8 và Q10 khớp với SQL. Mốc kiểm tra sau khi nạp là `fact_order_items` có 112,650 dòng, tổng `price` 13,591,643.70 và tổng `freight_value` 2,251,909.54.
- **Báo cáo Excel và Power BI dùng chung truy vấn MDX.** Hai công cụ đọc cùng một bộ truy vấn trong [ssas/mdx/powerbi/](ssas/mdx/powerbi/), vì vậy số liệu giữa chúng nhất quán. Phần định nghĩa báo cáo Power BI được sinh bằng script [build_pbip.py](reports/powerbi/build_pbip.py).

### Phân tích OLAP bằng MDX

Mười truy vấn trong [ssas/mdx/06_final_10_mdx_queries.mdx](ssas/mdx/06_final_10_mdx_queries.mdx) được nhóm theo chủ đề nghiệp vụ:

| Chủ đề | Truy vấn | Kỹ thuật MDX |
|---|---|---|
| Doanh thu và tăng trưởng | Q1 (theo năm), Q4 (theo tháng), Q9 (MoM, YoY, trung bình trượt 3 tháng, luỹ kế từ đầu năm) | Roll-up, Drill-down, `PREVMEMBER`, `PARALLELPERIOD`, `LASTPERIODS`, `PERIODSTODATE` |
| Ngành hàng | Q2 (top 10 ngành), Q5 (ngành làm đẹp theo bang) | Roll-up, Slice |
| Điểm nóng địa lý | Q3 (bang → thành phố), Q10 (Pareto, phân hạng ABC, đối chiếu doanh thu và thanh toán) | Drill-down, `RANK`, `HEAD`, `ROOT`, kết hợp hai measure group |
| Hành vi thanh toán | Q6 (phương thức thanh toán × bang) | Dice |
| Phễu tuyển nhà bán hàng | Q7 (kênh × năm), Q8 (tỷ lệ chuyển đổi theo kênh) | Pivot, calculated member |

Kết quả chi tiết và diễn giải của từng truy vấn nằm tại [docs/mdx_10_queries_report.md](docs/mdx_10_queries_report.md). Năm báo cáo trực quan (Q2, Q3, Q6, Q8, Q9) có ở cả [Excel](reports/olist_dw_excel_report.xlsx) và [Power BI](reports/powerbi/Olist_DW.pbip) (bản [PDF](reports/Olist_DW_powerbi_report.pdf)).

### Phân cụm nhà bán hàng

Quy trình nằm tại [notebooks/seller_clustering_v3.ipynb](notebooks/seller_clustering_v3.ipynb) và đọc trực tiếp từ `OlistDW`:

- Mười đặc trưng cấp seller được trích từ kho: `order_count`, `recency_days`, `tenure_days`, `late_delivery_rate`, `review_score_mean`, `category_count`, `avg_ship_distance_km`, `delivery_days_mean`, `price_index`, `freight_per_item`.
- Dữ liệu được xử lý theo chuỗi `median` + `log1p` + `StandardScaler`; logic trích xuất và chuẩn hoá có unit test trong [mining/](mining/).
- Ba thuật toán được so sánh ở `k = 5`:

| Thuật toán | Silhouette | Davies-Bouldin | Calinski-Harabasz | Ghi chú |
|---|---:|---:|---:|---|
| **K-Means** (mô hình chọn) | **0.169** | **1.603** | **356.22** | `ARI >= 0.986` qua 10 seed |
| Hierarchical Ward | 0.129 | 1.800 | 284.78 | `Cophenetic = 0.342`; `ARI` với K-Means = `0.473` |
| GMM (`full`) | 0.057 | 2.581 | 167.56 | `ARI` với K-Means = `0.257` |

**Về giá trị Silhouette thấp.** Dữ liệu hành vi nhà bán hàng phân bố liên tục trong không gian 10 chiều, không tách thành các khối rời nhau; hệ số `Cophenetic = 0.342` của Ward cũng cho thấy dữ liệu không có cấu trúc phân tầng rõ. Vì vậy Silhouette ở mức thấp là điều có thể dự đoán, và mô hình được chọn dựa trên bốn tiêu chí kết hợp:

1. K-Means tốt nhất trên cả ba chỉ số nội tại so với hai thuật toán còn lại.
2. Kết quả rất ổn định khi đổi seed (`ARI >= 0.986` qua 10 lần chạy).
3. Các nhóm lớn của Hierarchical Ward trùng phần lớn với K-Means, nên phân khúc không phụ thuộc vào một thuật toán.
4. Năm cụm khác biệt rõ về nghiệp vụ và dẫn tới các hành động khác nhau (xem bảng chân dung ở trên).

## Công nghệ sử dụng

| Tầng | Công cụ |
|---|---|
| Lưu trữ | SQL Server 2025 |
| ETL | SQL Server Integration Services (SSIS) |
| OLAP | SQL Server Analysis Services (SSAS) Multidimensional, MDX |
| Báo cáo | Power BI Desktop (`.pbip`), Excel PivotTable/PivotChart |
| Tiền xử lý và khai phá dữ liệu | Python, pandas, scikit-learn, Jupyter Notebook, `unittest` |

## Cấu trúc thư mục

```text
Olist_DW/
├── data/                           (không đưa lên Git, xem mục Hướng dẫn chạy)
├── notebooks/
│   ├── olist_preprocessing.ipynb   tiền xử lý dữ liệu nguồn thành 9 bảng của kho
│   └── seller_clustering_v3.ipynb  phân cụm nhà bán hàng: K-Means, Hierarchical Ward, GMM
├── sql/
│   ├── 01_create_tables.sql        tạo database OlistDW và 9 bảng
│   ├── 02_post_load_checks.sql     khoá chính, khoá ngoại, kiểm tra đếm dòng và tham chiếu
│   └── 03_compare_with_cube.sql    đối chiếu số liệu SQL với các truy vấn MDX
├── ssis/
│   ├── Olist_SSIS.slnx             solution Visual Studio
│   └── Project/Package.dtsx        package nạp 9 CSV vào OlistDW
├── ssas/
│   ├── Olist_SSAS.slnx             solution Visual Studio
│   ├── SSAS/                       Data Source, DSV, 10 dimension, cube [Olist DW]
│   └── mdx/                        10 truy vấn phân tích, 5 truy vấn cho báo cáo, truy vấn đối chiếu
├── reports/
│   ├── olist_dw_excel_report.xlsx  báo cáo Excel kết nối cube
│   ├── Olist_DW_powerbi_report.pdf bản xuất PDF của báo cáo Power BI
│   └── powerbi/                    báo cáo Power BI (Olist_DW.pbip) và script build_pbip.py
├── mining/                         module trích xuất đặc trưng và unit test
├── artifacts/                      kết quả phân cụm: biểu đồ, hồ sơ cụm, summary.json
└── docs/                           lược đồ dữ liệu, thiết kế cube và báo cáo kết quả MDX
```

## Hướng dẫn chạy

### Yêu cầu

- SQL Server 2025 và SSAS **Multidimensional** bản **Enterprise Developer**; bản Standard Developer báo lỗi `StandardDeveloper64` với client của Visual Studio.
- Visual Studio với hai extension *SQL Server Integration Services Projects* và *Analysis Services Projects*.
- Python và các thư viện trong [mining/requirements.txt](mining/requirements.txt).
- Dữ liệu gốc tải từ [Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) và đặt vào `data/raw/`. Thư mục `data/` không có trên GitHub vì tệp `olist.sqlite` vượt giới hạn 100 MB.

### Các bước

| Bước | Việc | File |
|---|---|---|
| 1 | Sinh `data/processed/*.csv` từ dữ liệu gốc | [notebooks/olist_preprocessing.ipynb](notebooks/olist_preprocessing.ipynb) |
| 2 | Tạo database `OlistDW` và 9 bảng | [sql/01_create_tables.sql](sql/01_create_tables.sql) |
| 3 | Nạp dữ liệu bằng SSIS | [ssis/Project/Package.dtsx](ssis/Project/Package.dtsx) |
| 4 | Gán khoá, kiểm tra toàn vẹn | [sql/02_post_load_checks.sql](sql/02_post_load_checks.sql) |
| 5 | Deploy cube `[Olist DW]` | [ssas/Olist_SSAS.slnx](ssas/Olist_SSAS.slnx) |
| 6 | Chạy truy vấn MDX và đối chiếu với SQL | [06_final_10_mdx_queries.mdx](ssas/mdx/06_final_10_mdx_queries.mdx), [03_compare_with_cube.sql](sql/03_compare_with_cube.sql) |
| 7 | Làm mới báo cáo Excel và Power BI | [olist_dw_excel_report.xlsx](reports/olist_dw_excel_report.xlsx), [Olist_DW.pbip](reports/powerbi/Olist_DW.pbip) |
| 8 | Phân cụm nhà bán hàng | [notebooks/seller_clustering_v3.ipynb](notebooks/seller_clustering_v3.ipynb), xem thêm [mining/README.md](mining/README.md) |

### Cấu hình

Thay các giá trị sau theo môi trường của bạn:

- **SSIS, Flat File Connection:** trỏ 9 kết nối tới `<REPO_ROOT>\data\processed\*.csv`, đặt `LocaleID = 1033` và code page `65001`.
- **SSIS, kết nối SQL Server:** `Data Source=<YOUR_SQL_SERVER>;Initial Catalog=OlistDW`.
- **SSAS:** sửa Connection String trong `ssas/SSAS/Olist DW.ds` thành `<YOUR_SQL_SERVER>`, và server triển khai trong Project Properties → Deployment thành `<YOUR_SSAS_INSTANCE>`. Tài khoản dịch vụ SSAS cần quyền `db_datareader` trên `OlistDW`.
- **Power BI:** trong *Transform data → Manage parameters*, đặt `ServerName = <YOUR_SSAS_INSTANCE>` và `DatabaseName` theo tên database SSAS đã deploy.
- **Notebook phân cụm:** đặt biến môi trường `OLIST_DW_CONN` thành chuỗi kết nối tới `OlistDW`.

## Giới hạn và hướng phát triển

- **Nạp toàn bộ (full load):** package SSIS hiện nạp lại toàn bộ từ CSV, và muốn chạy lại thì phải tạo lại bảng bằng `01_create_tables.sql`. Bước tiếp theo là chuyển sang nạp tăng dần (incremental load) qua tầng staging.
- **Chưa lưu lịch sử thay đổi:** `dim_seller` và `dim_customer` chỉ lưu một phiên bản cho mỗi đối tượng. Áp dụng SCD Type 2 sẽ giúp phân tích theo đúng trạng thái tại thời điểm phát sinh đơn hàng.
- **Cấu hình còn gắn với máy phát triển:** chuỗi kết nối và đường dẫn tệp đang nằm trong Connection Manager. Hướng cải thiện là chuyển chúng sang SSIS Project Parameters hoặc environment trong SSIS Catalog.
- **Chưa tự động hoá:** pipeline đang chạy thủ công. Có thể lập lịch ETL và xử lý cube bằng SQL Server Agent.
- **Phân cụm tĩnh:** mô hình hiện huấn luyện một lần trên dữ liệu lịch sử. Khi có dữ liệu mới, cần chạy lại định kỳ và theo dõi sự dịch chuyển của seller giữa các cụm.

---

<sub>Dự án thực hiện trong khuôn khổ môn Kho dữ liệu và OLAP (IS217), Trường Đại học Công nghệ Thông tin, ĐHQG-HCM.</sub>
