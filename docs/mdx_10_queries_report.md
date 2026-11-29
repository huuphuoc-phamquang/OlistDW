# Báo cáo 10 truy vấn MDX chính thức trên Cube `[Olist DW]`

> **Người thực hiện:** Tzy  
> **Nguồn cube:** Nhánh `feat/cube-order-date-segment` (đã tích hợp `Dim Order Date` và `Dim Seller.[Seller Segment]`, `Dim Seller.[Seller Region]`)  
> **File truy vấn:** [`ssas/mdx/06_final_10_mdx_queries.mdx`](../ssas/mdx/06_final_10_mdx_queries.mdx)

---

## 1. Tổng quan độ phủ của 10 truy vấn

Bộ 10 câu gồm **8 câu cơ bản (Q1–Q8)** và **2 câu nâng cao (Q9–Q10)**, phủ đủ **5 thao tác OLAP** (Roll-up, Drill-down, Slice, Dice, Pivot), đủ **3 Measure Group** (`Fact Order Items`, `Fact Order Payment`, `Fact Seller Lead`) và cả **2 thành phần mới của cube** (`Dim Order Date`, `Dim Seller`).

| Câu | Mức độ | Thao tác OLAP | Measure Group | Dimension chính |
|---|---|---|---|---|
| Q1 | Cơ bản | Roll-up | `Fact Order Items` | `Dim Order Date` (Order Year) |
| Q2 | Cơ bản | Roll-up | `Fact Order Items` | `Dim Product` (Product Category) |
| Q3 | Cơ bản | Drill-down | `Fact Order Items` | `Dim Location` (State → City) |
| Q4 | Cơ bản | Drill-down | `Fact Order Items` | `Dim Order Date` (Year → Month) |
| Q5 | Cơ bản | Slice | `Fact Order Items` | `Dim Seller` (Seller Segment) + `Dim Location` |
| Q6 | Cơ bản | Dice | `Fact Order Payment` | `Dim Payment Type` × `Dim Location` |
| Q7 | Cơ bản | Pivot | `Fact Order Items` | `Dim Seller` (Seller Region × Seller Segment) |
| Q8 | Cơ bản | Roll-up + Ratio | `Fact Seller Lead` | `Dim Lead Origin` |
| Q9 | Nâng cao | Time Intelligence + Cross-Dim Tuple | `Fact Order Items` | `Dim Order Date` (Month) + `Dim Seller` |
| Q10 | Nâng cao | Pareto ABC + Multi-Fact Conformed Dim | `Fact Order Items` + `Fact Order Payment` | `Dim Location` (Conformed Dimension) |

> **Lưu ý kiểm chứng:** Máy hiện tại không cài SQL Server Analysis Services (`msmdsrv.exe`), do đó toàn bộ số liệu đối chiếu bên dưới được kiểm chứng trực tiếp bằng SQL trên database `OlistDW` (SQL Server cục bộ), `data/raw/olist.sqlite` và file gán nhãn `artifacts/seller_clustering_v3/load_seller_segments.sql`. Khi mở trên máy có instance SSAS (`DESKTOP-AJ19VOT\SSAS_ENT`), bôi đen từng câu trong `ssas/mdx/06_final_10_mdx_queries.mdx` rồi nhấn **F5** trong SSMS để chạy và chụp kết quả.

---

## 2. Kết quả đối chiếu và ý nghĩa nghiệp vụ

### Phần 1: 8 câu cơ bản (Q1–Q8)

#### Q1 – Doanh thu và sản lượng theo năm đặt hàng (`Roll-up`)
| Order Year | Price (BRL) | Freight Value (BRL) | Fact Order Items Count |
|---|---:|---:|---:|
| 2016 | 49,785.92 | 7,397.29 | 370 |
| 2017 | 6,155,806.98 | 986,865.45 | 50,864 |
| 2018 | 7,386,050.80 | 1,257,646.80 | 61,416 |
| **Tổng** | **13,591,643.70** | **2,251,909.54** | **112,650** |

* **Ý nghĩa:** Doanh thu năm 2018 (dù mới có dữ liệu đến 09/2018) đã vượt cả năm 2017 khoảng 20%, cho thấy tốc độ mở rộng quy mô nhanh của sàn Olist.

#### Q2 – Top 10 nhóm sản phẩm có doanh thu cao nhất (`Roll-up`)
* Top 5 dẫn đầu: `beleza_saude` (`1,258,681.34` BRL; `9,670` món), `relogios_presentes` (`1,205,005.68`; `5,991`), `cama_mesa_banho` (`1,036,988.68`; `11,115`), `esporte_lazer` (`988,048.97`; `8,641`), `informatica_acessorios` (`911,954.32`; `7,827`).
* **Ý nghĩa:** Nhóm làm đẹp (`beleza_saude`) và đồng hồ/quà tặng (`relogios_presentes`) có giá trị đơn vị cao, trong khi `cama_mesa_banho` dẫn đầu về số lượng món bán ra.

#### Q3 – Khoan sâu từ 3 bang trọng điểm xuống Top 3 thành phố (`Drill-down`)
* **SP** (`5,202,955.05`): `sao paulo` (`1,914,924.54`), `campinas` (`187,844.53`), `guarulhos` (`144,268.39`).
* **RJ** (`1,824,092.67`): `rio de janeiro` (`992,538.86`), `niteroi` (`117,907.12`), `nova iguacu` (`60,234.09`).
* **MG** (`1,585,308.03`): `belo horizonte` (`355,611.13`), `juiz de fora` (`65,140.77`), `contagem` (`49,542.22`).
* **Ý nghĩa:** Xác định chính xác các đô thị lõi cần ưu tiên đặt kho trung chuyển và tuyến giao hàng nội vùng.

#### Q4 – Khoan sâu theo tháng giai đoạn 2017–2018 (`Drill-down`)
* Doanh thu tăng đều từ `120,312.87` BRL (`2017-01`) lên đỉnh Black Friday `1,010,271.37` BRL (`2017-11`, `8,665` món), sau đó duy trì quanh `844k–997k` BRL/tháng trong 8 tháng đầu năm 2018.

#### Q5 – Lát cắt phân khúc rủi ro `C4 Giao trễ, review thấp` theo bang khách hàng (`Slice`)
* Tổng doanh thu nhóm `C4`: `444,355.59` BRL (`3,090` món). Tập trung nhiều nhất tại `SP` (`166,346.06`), `RJ` (`66,407.33`), `MG` (`49,907.85`), `RS` (`24,025.05`), `BA` (`21,495.17`).
* **Ý nghĩa:** Khoanh vùng ngay các thị trường khách hàng chịu ảnh hưởng lớn nhất từ nhóm nhà bán hàng giao trễ để áp dụng cảnh báo SLA và hỗ trợ vận chuyển.

#### Q6 – Ma trận 2 phương thức thanh toán × 3 bang lớn (`Dice`)
| Bang | `credit_card` (BRL) | `boleto` (BRL) |
|---|---:|---:|
| SP | 4,625,784.80 | 1,071,968.52 |
| RJ | 1,719,332.62 | 326,296.49 |
| MG | 1,460,905.12 | 338,448.17 |

* **Ý nghĩa:** Thẻ tín dụng vượt trội gấp 4–5 lần Boleto tại cả 3 bang trọng điểm; riêng MG có tỷ lệ dùng Boleto tương đối cao hơn RJ, cần tối ưu nhắc thanh toán hạn chế hủy đơn.

#### Q7 – Ma trận Vùng người bán × Phân khúc người bán (`Pivot`)
| Seller Region | C0 Chủ lực đa ngành | C1 Giá cao, giao xa | C2 Ngưng hoạt động | C3 Mới, bán gần | C4 Giao trễ, review thấp |
|---|---:|---:|---:|---:|---:|
| Sudeste | 7,365,597.19 | 1,343,005.03 | 742,759.90 | 651,917.16 | 344,819.24 |
| Sul | 1,152,714.88 | 617,474.94 | 245,921.08 | 79,778.81 | 84,342.57 |
| Nordeste | 333,313.63 | 104,593.34 | 10,495.44 | 2,052.48 | 8,033.30 |
| Centro-Oeste | 92,981.56 | 40,576.57 | 20,360.00 | 19,269.93 | 5,983.48 |
| Norte | – | 4,762.20 | 1,238.00 | – | 1,177.00 |

* **Ý nghĩa:** `Sudeste` chiếm `78.41%` tổng doanh thu phía người bán (`10,656,634.78` BRL), riêng nhóm `C0` tại `Sudeste` đạt `7.37M` BRL (`54.2%` toàn sàn).

#### Q8 – Hiệu quả chuyển đổi phễu MQL theo kênh marketing (`Roll-up + Calculated Member`)
* Kênh dẫn đầu lưu lượng: `organic_search` (`2,296` leads / `271` won / `11.80%`), `paid_search` (`1,586` / `195` / `12.30%`), `social` (`1,350` / `75` / `5.56%`).
* **Ý nghĩa:** `paid_search` và `organic_search` có tỷ lệ chuyển đổi cao gấp đôi `social` và gấp 4 lần `email` (`3.04%`), gợi ý tái phân bổ ngân sách tuyển seller B2B.

---

### Phần 2: 2 câu nâng cao (Q9–Q10)

#### Q9 – Time Intelligence đa chỉ số & Tỷ trọng phân khúc chủ lực `C0` theo tháng (`2017-01` → `2018-08`)
* **Kỹ thuật MDX nâng cao:** Kết hợp `PREVMEMBER`, `PARALLELPERIOD`, `LASTPERIODS(3, ...)`, `PERIODSTODATE([Order Year], ...)` và tuple chéo dimension `([Dim Seller].[Seller Segment].&[C0 Chủ lực đa ngành], [Measures].[Price])`.
* **Số liệu tiêu biểu:**

| Order Month | Price (BRL) | MoM Growth % | YoY Growth % | 3M Moving Avg | YTD Revenue | C0 Share % |
|---|---:|---:|---:|---:|---:|---:|
| 2017-01 | 120,312.87 | – | – | 120,312.87 | 120,312.87 | 61.48% |
| 2017-07 | 498,031.48 | +15.01% | – | 479,047.07 | 2,539,028.64 | **75.77%** |
| 2017-11 | 1,010,271.37 | +52.10% | – | 766,297.50 | 5,411,892.81 | 71.30% |
| 2017-12 | 743,914.17 | -26.36% | – | 806,134.99 | 6,155,806.98 | 71.40% |
| 2018-01 | 950,030.36 | +27.71% | **+689.63%** | 901,405.30 | 950,030.36 | 70.43% |
| 2018-04 | 996,647.75 | +1.37% | +176.90% | 941,346.63 | 3,774,070.26 | 64.01% |
| 2018-08 | 854,686.33 | -4.56% | +48.91% | 871,772.62 | 7,385,905.80 | **51.21%** |

* **Insight quản trị:** Doanh thu năm 2018 duy trì đà tăng YoY rất cao (`+48.91%` đến `+689.63%`), nhưng **tỷ trọng phụ thuộc vào nhóm `C0` giảm đều từ `75.77%` (`2017-07`) xuống `51.21%` (`2018-08`)** — minh chứng sàn Olist đang đa dạng hóa nguồn cung sang nhóm seller mới (`C3`) và nhóm hàng giá trị cao (`C1`).

#### Q10 – Phân tích Pareto 80/20, phân hạng ABC và đối chiếu đa Fact qua Conformed Dimension `Dim Location`
* **Kỹ thuật MDX nâng cao:** `WITH SET`, `HEAD(..., RANK(...))` tính tổng lũy kế Pareto, `ROOT([Dim Location])` lấy tổng toàn quốc bất biến theo ngữ cảnh, phân tầng `ABC Tier`, kết hợp hai Measure Group (`Fact Order Items` và `Fact Order Payment`) trên cùng Conformed Dimension `Dim Location`.
* **Số liệu tiêu biểu (Top 10 bang):**

| Hạng | Bang | Price (BRL) | State Share % | Cumulative Share % | ABC Tier | Freight Ratio % | Payment Value (BRL) | Payment vs Order Gap |
|---:|---|---:|---:|---:|---|---:|---:|---:|
| 1 | SP | 5,202,955.05 | 38.28% | 38.28% | A (Top 80%) | 13.81% | 5,922,248.07 | +569.95 |
| 2 | RJ | 1,824,092.67 | 13.42% | 51.70% | A (Top 80%) | 16.75% | 2,130,002.87 | +320.89 |
| 3 | MG | 1,585,308.03 | 11.66% | 63.37% | A (Top 80%) | 17.09% | 1,856,547.43 | +385.94 |
| 4 | RS | 750,304.02 | 5.52% | 68.89% | A (Top 80%) | 18.06% | 886,156.37 | +329.61 |
| 5 | PR | 683,083.76 | 5.03% | 73.91% | A (Top 80%) | 17.25% | 801,146.18 | +210.74 |
| 6 | SC | 520,553.34 | 3.83% | 77.74% | A (Top 80%) | 17.22% | 610,294.22 | +80.62 |
| 7 | BA | 511,349.99 | 3.76% | 81.50% | B (80%-95%) | 19.59% | 611,639.46 | +132.79 |
| 8 | DF | 302,603.94 | 2.23% | 83.73% | B (80%-95%) | 16.73% | 353,252.26 | +22.82 |
| 9 | GO | 294,591.95 | 2.17% | 85.90% | B (80%-95%) | 18.03% | 347,788.80 | +81.87 |
| 10 | ES | 275,037.31 | 2.02% | 87.92% | B (80%-95%) | 18.09% | 324,826.63 | +24.72 |

* **Insight quản trị:**
  * Chỉ **6/27 bang nhóm A** (`SP, RJ, MG, RS, PR, SC`) đóng góp `77.74%` tổng doanh thu toàn quốc; `9` bang nhóm B đóng góp tới `94.87%`, còn lại `12` bang nhóm C chỉ chiếm `5.13%`.
  * Tỷ lệ phí ship/giá hàng ở `SP` chỉ `13.81%`, nhưng vọt lên `26.35%` ở `MA` và `28.55%` ở `RR` — là rào cản mở rộng thị trường Đông Bắc/Bắc Brazil.
  * Tổng `Payment Value` khớp sát `Price + Freight Value` ở mọi bang (chênh lệch dương nhỏ do làm tròn và phí trả góp thẻ tín dụng).
