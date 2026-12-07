# Phân khúc nhà bán hàng Olist (Data Mining)

Quy trình Data Mining chính thức của đồ án nằm tại [notebooks/seller_clustering_v3.ipynb](../notebooks/seller_clustering_v3.ipynb), đọc dữ liệu trực tiếp từ SQL Server `OlistDW` (`fact_order_items` 11 cột, `dim_seller`, `dim_product`, `dim_location`, `dim_review`).

## Thành phần chính

- [mining/seller_features_extended.py](seller_features_extended.py): trích xuất bảng đặc trưng cấp `seller_id` trực tiếp từ kho `OlistDW` (hỗ trợ `--warehouse`) hoặc nguồn CSV/SQLite gốc.
- [mining/seller_segmentation.py](seller_segmentation.py): các hàm dùng chung chuẩn hóa, tiền xử lý và kiểm tra chất lượng dữ liệu.
- [notebooks/seller_clustering_v3.ipynb](../notebooks/seller_clustering_v3.ipynb): chọn 10 đặc trưng, chuẩn hóa (`median` + `log1p` + `StandardScaler`), chạy và so sánh 3 thuật toán ở `k = 5`.
- [artifacts/seller_segmentation_v3_dw/](../artifacts/seller_segmentation_v3_dw/): tập đặc trưng trích từ `OlistDW` (`2.970` seller delivered, cohort mô hình `2.129` seller `>= 3` đơn).
- [artifacts/seller_clustering_v3/](../artifacts/seller_clustering_v3/): kết quả phân cụm, biểu đồ PCA/Dendrogram/Silhouette/Radar/Boxplots, bảng hồ sơ cụm và `summary.json`.

## Cách chạy

```bash
python -m pip install -r mining/requirements.txt

# 1. Trích xuất đặc trưng từ OlistDW (tùy chọn, notebook đã tự gọi khi FROM_WAREHOUSE = True)
python mining/seller_features_extended.py --warehouse "Driver={ODBC Driver 18 for SQL Server};Server=.;Database=OlistDW;Trusted_Connection=yes;TrustServerCertificate=yes" --output artifacts/seller_segmentation_v3_dw --min-orders 3

# 2. Chạy unit test kiểm tra logic trích xuất & chuẩn hóa
python -m unittest discover -s mining -p "test_*.py" -v
```

Sau đó mở [notebooks/seller_clustering_v3.ipynb](../notebooks/seller_clustering_v3.ipynb) và chạy toàn bộ notebook (nếu chưa kết nối SQL Server, đặt `FROM_WAREHOUSE = False` để đọc trực tiếp [seller_features.csv](../artifacts/seller_segmentation_v3_dw/seller_features.csv)).

## Tóm tắt kết quả v3 (`2.129` seller, 10 đặc trưng, `k = 5`)

- **10 đặc trưng giữ lại:** `order_count`, `recency_days`, `tenure_days`, `late_delivery_rate`, `review_score_mean`, `category_count`, `avg_ship_distance_km`, `delivery_days_mean`, `price_index`, `freight_per_item` (loại 5 biến từ v2 là `cancel_rate`, `repeat_customer_rate`, `avg_order_value`, `hot_score`, `interstate_rate`).
- **So sánh 3 thuật toán ở `k = 5`:**
  - **K-Means (`k = 5`, mô hình chọn chính):** `Silhouette = 0.169`, `Davies-Bouldin = 1.603`, `Calinski-Harabasz = 356.22`, kích thước `[540, 270, 528, 576, 215]`, độ ổn định qua 10 seed `ARI >= 0.986`.
  - **Hierarchical Ward (`k = 5`, kiểm chứng chéo):** `Silhouette = 0.129`, `Davies-Bouldin = 1.800`, `Calinski-Harabasz = 284.78`, `Cophenetic = 0.342`, `ARI` với K-Means = `0.473`.
  - **GMM (`full`, `k = 5`):** `Silhouette = 0.057`, `Davies-Bouldin = 2.581`, `Calinski-Harabasz = 167.56`, `ARI` với K-Means = `0.257`.
