# Báo cáo 10 truy vấn MDX chính thức trên Cube `[Olist DW]`

> **Người thực hiện:** Tzy  
> **Nguồn cube:** Cube `SSAS` đang deploy trên `DESKTOP-AJ19VOT\SSAS_ENT` (không có `Dim Order Date`, `Seller Segment`, `Seller Region`). Q1, Q4, Q5, Q7, Q9 được viết lại ngày 30/11/2026 để chạy trên cube này.  
> **File truy vấn:** [`ssas/mdx/06_final_10_mdx_queries.mdx`](../ssas/mdx/06_final_10_mdx_queries.mdx)

---

## 1. Tổng quan độ phủ của 10 truy vấn

Bộ 10 câu gồm **8 câu cơ bản (Q1–Q8)** và **2 câu nâng cao (Q9–Q10)**, phủ đủ **5 thao tác OLAP** (Roll-up, Drill-down, Slice, Dice, Pivot) và đủ **3 Measure Group** (`Fact Order Items`, `Fact Order Payment`, `Fact Seller Lead`).

| Câu | Mức độ | Thao tác OLAP | Measure Group | Dimension chính |
|---|---|---|---|---|
| Q1 | Cơ bản | Roll-up | `Fact Order Payment` | `Dim Payment Type` |
| Q2 | Cơ bản | Roll-up | `Fact Order Items` | `Dim Product` (Product Category) |
| Q3 | Cơ bản | Drill-down | `Fact Order Items` | `Dim Location` (State → City) |
| Q4 | Cơ bản | Drill-down | `Fact Seller Lead` | `Dim Contact Date` (Year → Month) |
| Q5 | Cơ bản | Slice | `Fact Order Items` | `Dim Product` (beleza_saude) + `Dim Location` |
| Q6 | Cơ bản | Dice | `Fact Order Payment` | `Dim Payment Type` × `Dim Location` |
| Q7 | Cơ bản | Pivot | `Fact Seller Lead` | `Dim Lead Origin` × `Dim Contact Date` |
| Q8 | Cơ bản | Roll-up + Ratio | `Fact Seller Lead` | `Dim Lead Origin` |
| Q9 | Nâng cao | Time Intelligence + Cross-Dim Tuple | `Fact Seller Lead` | `Dim Contact Date` (Month) + `Dim Lead Origin` |
| Q10 | Nâng cao | Pareto ABC + Multi-Fact Conformed Dim | `Fact Order Items` + `Fact Order Payment` | `Dim Location` (Conformed Dimension) |

> **Lưu ý kiểm chứng:** Cả 10 câu đã chạy trên cube `SSAS` (`DESKTOP-AJ19VOT\SSAS_ENT`) ngày 30/11/2026, số liệu bên dưới lấy từ kết quả chạy. Q2, Q3, Q6, Q8, Q10 cho đúng số liệu Tzy đã đối chiếu bằng SQL. Trong SSMS, bôi đen từng câu trong `ssas/mdx/06_final_10_mdx_queries.mdx` rồi nhấn **F5** để chạy và chụp kết quả.

---

## 2. Kết quả đối chiếu và ý nghĩa nghiệp vụ

### Phần 1: 8 câu cơ bản (Q1–Q8)

#### Q1 – Giá trị thanh toán theo hình thức thanh toán (`Roll-up`)
| Payment Type | Payment Value (BRL) | Payment Count | Avg Payment (BRL) |
|---|---:|---:|---:|
| credit_card | 12,542,084.19 | 76,795 | 163.32 |
| boleto | 2,869,361.27 | 19,784 | 145.03 |
| voucher | 379,436.87 | 5,775 | 65.70 |
| debit_card | 217,989.79 | 1,529 | 142.57 |
| not_defined | 0.00 | 3 | 0.00 |

* **Ý nghĩa:** Thẻ tín dụng chiếm khoảng 78% tổng giá trị thanh toán và có giá trị mỗi lần cao nhất. Voucher có nhiều lượt nhưng giá trị mỗi lần chỉ khoảng 40% thẻ tín dụng, vì voucher thường dùng để trả một phần đơn.

#### Q2 – Top 10 nhóm sản phẩm có doanh thu cao nhất (`Roll-up`)
* Top 5 dẫn đầu: `beleza_saude` (`1,258,681.34` BRL; `9,670` món), `relogios_presentes` (`1,205,005.68`; `5,991`), `cama_mesa_banho` (`1,036,988.68`; `11,115`), `esporte_lazer` (`988,048.97`; `8,641`), `informatica_acessorios` (`911,954.32`; `7,827`).
* **Ý nghĩa:** Nhóm làm đẹp (`beleza_saude`) và đồng hồ/quà tặng (`relogios_presentes`) có giá trị đơn vị cao, trong khi `cama_mesa_banho` dẫn đầu về số lượng món bán ra.

#### Q3 – Khoan sâu từ 3 bang trọng điểm xuống Top 3 thành phố (`Drill-down`)
* **SP** (`5,202,955.05`): `sao paulo` (`1,914,924.54`), `campinas` (`187,844.53`), `guarulhos` (`144,268.39`).
* **RJ** (`1,824,092.67`): `rio de janeiro` (`992,538.86`), `niteroi` (`117,907.12`), `nova iguacu` (`60,234.09`).
* **MG** (`1,585,308.03`): `belo horizonte` (`355,611.13`), `juiz de fora` (`65,140.77`), `contagem` (`49,542.22`).
* **Ý nghĩa:** Xác định chính xác các đô thị lõi cần ưu tiên đặt kho trung chuyển và tuyến giao hàng nội vùng.

#### Q4 – Khoan sâu số lead từ năm xuống tháng liên hệ (`Drill-down`)
* **2017** (`2017-06` đến `2017-12`): `2,002` leads, `61` hợp đồng thắng.
* **2018** (`2018-01` đến `2018-05`): `5,998` leads, `781` hợp đồng thắng. Tháng cao nhất là `2018-04` với `1,352` leads.
* **Ý nghĩa:** Chỉ trong 5 tháng đầu 2018, số lead đã gấp 3 lần cả nửa cuối 2017, và số hợp đồng chốt được gấp gần 13 lần: hoạt động tuyển seller được đẩy mạnh rõ rệt từ đầu 2018.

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

#### Q9 – Time Intelligence trên phễu marketing theo tháng liên hệ (`2017-07` → `2018-05`)
* **Kỹ thuật MDX nâng cao:** Kết hợp `PREVMEMBER` (MoM), `LASTPERIODS(3, ...)` (trung bình trượt 3 tháng), `PERIODSTODATE([Contact Year], ...)` (lũy kế từ đầu năm) và tuple chéo dimension `([Dim Lead Origin].[Origin].&[organic_search], [Measures].[Lead Count])`. Bỏ tháng `2017-06` vì chỉ có 4 lead.

| Contact Month | Lead Count | Won Leads | Conversion % | MoM Lead Growth % | 3M Moving Avg Leads | YTD Won Leads | Organic Share % |
|---|---:|---:|---:|---:|---:|---:|---:|
| 2017-07 | 239 | 2 | 0.84% | – | 121.5 | 2 | 22.59% |
| 2017-08 | 386 | 9 | 2.33% | 61.51% | 209.7 | 11 | 31.61% |
| 2017-09 | 312 | 7 | 2.24% | -19.17% | 312.3 | 18 | 25.00% |
| 2017-10 | 416 | 14 | 3.37% | 33.33% | 371.3 | 32 | 30.05% |
| 2017-11 | 445 | 18 | 4.04% | 6.97% | 391.0 | 50 | 27.19% |
| 2017-12 | 200 | 11 | 5.50% | -55.06% | 353.7 | 61 | 30.00% |
| 2018-01 | 1,141 | 152 | 13.32% | 470.50% | 595.3 | 152 | 36.11% |
| 2018-02 | 1,028 | 149 | 14.49% | -9.90% | 789.7 | 301 | 28.31% |
| 2018-03 | 1,174 | 167 | 14.22% | 14.20% | 1,114.3 | 468 | 28.96% |
| 2018-04 | 1,352 | 183 | 13.54% | 15.16% | 1,184.7 | 651 | 25.81% |
| 2018-05 | 1,303 | 130 | 9.98% | -3.62% | 1,276.3 | 781 | 26.40% |

* **Insight quản trị:** Tỷ lệ chuyển đổi tăng từ `0.84%` (`2017-07`) lên đỉnh `14.49%` (`2018-02`), rồi giảm còn `9.98%` (`2018-05`) dù số lead vẫn ở mức cao. Số lead nhảy vọt vào `2018-01` (`+470.50%`). Kênh `organic_search` ổn định ở mức `22%` đến `36%` số lead mỗi tháng.
* Trung bình trượt 3 tháng của `2017-07` chỉ tính trên các tháng có dữ liệu (`2017-06` và `2017-07`).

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
