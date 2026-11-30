# Báo cáo 10 truy vấn MDX chính thức trên Cube `[Olist DW]`

> **Người thực hiện:** Tzy  
> **Nguồn cube:** Cube `SSAS` đang deploy trên `DESKTOP-AJ19VOT\SSAS_ENT`, có `Dim Order Date` nhưng không có `Seller Segment` và `Seller Region`. Q5, Q7 được viết lại ngày 30/11/2026 để chạy trên cube này; Q9 bỏ cột `C0 Share %`.  
> **File truy vấn:** [`ssas/mdx/06_final_10_mdx_queries.mdx`](../ssas/mdx/06_final_10_mdx_queries.mdx)

---

## 1. Tổng quan độ phủ của 10 truy vấn

Bộ 10 câu gồm **8 câu cơ bản (Q1–Q8)** và **2 câu nâng cao (Q9–Q10)**, phủ đủ **5 thao tác OLAP** (Roll-up, Drill-down, Slice, Dice, Pivot) và đủ **3 Measure Group** (`Fact Order Items`, `Fact Order Payment`, `Fact Seller Lead`), có chiều thời gian `Dim Order Date`.

| Câu | Mức độ | Thao tác OLAP | Measure Group | Dimension chính |
|---|---|---|---|---|
| Q1 | Cơ bản | Roll-up | `Fact Order Items` | `Dim Order Date` (Order Year) |
| Q2 | Cơ bản | Roll-up | `Fact Order Items` | `Dim Product` (Product Category) |
| Q3 | Cơ bản | Drill-down | `Fact Order Items` | `Dim Location` (State → City) |
| Q4 | Cơ bản | Drill-down | `Fact Order Items` | `Dim Order Date` (Year → Month) |
| Q5 | Cơ bản | Slice | `Fact Order Items` | `Dim Product` (beleza_saude) + `Dim Location` |
| Q6 | Cơ bản | Dice | `Fact Order Payment` | `Dim Payment Type` × `Dim Location` |
| Q7 | Cơ bản | Pivot | `Fact Seller Lead` | `Dim Lead Origin` × `Dim Contact Date` |
| Q8 | Cơ bản | Roll-up + Ratio | `Fact Seller Lead` | `Dim Lead Origin` |
| Q9 | Nâng cao | Time Intelligence | `Fact Order Items` | `Dim Order Date` (Month) |
| Q10 | Nâng cao | Pareto ABC + Multi-Fact Conformed Dim | `Fact Order Items` + `Fact Order Payment` | `Dim Location` (Conformed Dimension) |

> **Lưu ý kiểm chứng:** Cả 10 câu đã chạy trên cube `SSAS` (`DESKTOP-AJ19VOT\SSAS_ENT`) ngày 30/11/2026. Q1 đến Q4, Q6, Q8, Q10 cho đúng số liệu Tzy đã đối chiếu bằng SQL; Q5, Q7 là bản viết lại và Q9 bỏ một cột, số liệu lấy từ kết quả chạy. Trong SSMS, bôi đen từng câu trong `ssas/mdx/06_final_10_mdx_queries.mdx` rồi nhấn **F5** để chạy và chụp kết quả.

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

#### Q5 – Lát cắt ngành `beleza_saude`, Top 5 bang khách hàng (`Slice`)
| Bang | Price (BRL) | Freight Value (BRL) | Fact Order Items Count |
|---|---:|---:|---:|
| SP | 462,305.22 | 57,341.58 | 4,204 |
| MG | 157,558.30 | 21,053.80 | 1,086 |
| RJ | 145,298.62 | 19,340.92 | 1,064 |
| PR | 54,949.36 | 7,788.93 | 425 |
| BA | 51,367.91 | 8,886.16 | 350 |

* **Ý nghĩa:** Riêng SP chiếm khoảng 37% doanh thu của ngành làm đẹp và sức khỏe (`1,258,681.34` BRL, xem Q2). Ở BA, phí ship bằng `17.3%` giá hàng, cao hơn SP (`12.4%`), phù hợp với khoảng cách giao xa hơn.

#### Q6 – Ma trận 2 phương thức thanh toán × 3 bang lớn (`Dice`)
| Bang | `credit_card` (BRL) | `boleto` (BRL) |
|---|---:|---:|
| SP | 4,625,784.80 | 1,071,968.52 |
| RJ | 1,719,332.62 | 326,296.49 |
| MG | 1,460,905.12 | 338,448.17 |

* **Ý nghĩa:** Thẻ tín dụng vượt trội gấp 4–5 lần Boleto tại cả 3 bang trọng điểm; riêng MG có tỷ lệ dùng Boleto tương đối cao hơn RJ, cần tối ưu nhắc thanh toán hạn chế hủy đơn.

#### Q7 – Ma trận kênh marketing × năm liên hệ (`Pivot`)
Xoay trục so với Q8: kênh marketing đưa lên cột, năm liên hệ đưa xuống dòng, giá trị là `Lead Count`.

| Năm | organic_search | paid_search | social | unknown | direct_traffic | email | referral | other | display | other_publicities |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2017 | 560 | 404 | 299 | 298 | 119 | 146 | 73 | 36 | 43 | 24 |
| 2018 | 1,736 | 1,182 | 1,051 | 861 | 380 | 347 | 211 | 114 | 75 | 41 |

* **Ý nghĩa:** Mọi kênh đều tăng mạnh sang 2018, nhanh nhất là `social` (gấp khoảng 3.5 lần). `organic_search` vẫn là kênh mang lại nhiều lead nhất ở cả hai năm.

#### Q8 – Hiệu quả chuyển đổi phễu MQL theo kênh marketing (`Roll-up + Calculated Member`)
* Kênh dẫn đầu lưu lượng: `organic_search` (`2,296` leads / `271` won / `11.80%`), `paid_search` (`1,586` / `195` / `12.30%`), `social` (`1,350` / `75` / `5.56%`).
* **Ý nghĩa:** `paid_search` và `organic_search` có tỷ lệ chuyển đổi cao gấp đôi `social` và gấp 4 lần `email` (`3.04%`), gợi ý tái phân bổ ngân sách tuyển seller B2B.

---

### Phần 2: 2 câu nâng cao (Q9–Q10)

#### Q9 – Time Intelligence theo tháng đặt hàng (`2017-01` → `2018-08`)
* **Kỹ thuật MDX nâng cao:** Kết hợp `PREVMEMBER` (MoM), `PARALLELPERIOD` theo `Order Year` (YoY), `LASTPERIODS(3, ...)` (trung bình trượt 3 tháng) và `PERIODSTODATE([Order Year], ...)` (lũy kế từ đầu năm). Bỏ qua MoM của `2017-01` vì `2016-12` chỉ có 1 đơn 10.90 BRL.
* **Số liệu tiêu biểu:**

| Order Month | Price (BRL) | MoM Growth % | YoY Growth % | 3M Moving Avg | YTD Revenue |
|---|---:|---:|---:|---:|---:|
| 2017-01 | 120,312.87 | – | – | 56,610.48 | 120,312.87 |
| 2017-07 | 498,031.48 | +15.01% | – | 479,047.07 | 2,539,028.64 |
| 2017-11 | 1,010,271.37 | +52.10% | – | 766,297.50 | 5,411,892.81 |
| 2017-12 | 743,914.17 | -26.36% | – | 806,134.99 | 6,155,806.98 |
| 2018-01 | 950,030.36 | +27.71% | **+689.63%** | 901,405.30 | 950,030.36 |
| 2018-04 | 996,647.75 | +1.37% | +176.90% | 941,346.63 | 3,774,070.26 |
| 2018-08 | 854,686.33 | -4.56% | +48.91% | 871,772.62 | 7,385,905.80 |

* **Insight quản trị:** Doanh thu năm 2018 duy trì đà tăng so với cùng kỳ năm 2017 (`+48.91%` đến `+689.63%`). Đỉnh theo tháng là `2017-11` (Black Friday) với `1,010,271.37` BRL, sau đó doanh thu đi ngang quanh `845k` đến `997k` BRL mỗi tháng trong 8 tháng đầu 2018.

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
