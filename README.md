# DỰ ÁN: PHÂN TÍCH A/B TESTING: TỐI ƯU CHIẾN DỊCH NHẮC NỢ SỚM THẺ TÍN DỤNG BẰNG NÚT THANH TOÁN 1 CHẠM

Dự án phân tích thử nghiệm **A/B Testing tối ưu chiến dịch nhắc nợ sớm thẻ tín dụng** theo quy trình End-to-End trong 14 ngày (`01/11/2026 – 14/11/2026`), nhắc nợ trước hạn 3 ngày: từ mô phỏng dữ liệu có lỗi thực tế, làm sạch bằng Python, kiểm định thống kê, nạp dữ liệu lên SQL Server đến trực quan hóa trên Power BI Dashboard.

* **Bản A (`A_control`):** Tin nhắn văn bản chuẩn cũ.
* **Bản B (`B_treatment`):** Tin nhắn kèm nút **"Thanh toán ngay" (1 chạm)**.
* **Thiết kế kiểm định:** $H_0: p_B = p_A$ vs $H_1: p_B \neq p_A$ | $\alpha = 0,05$ (tin cậy 95%) | `Power = 80%` | `MDE = +2,5 pp`.

> *Lưu ý:* Do ngân hàng bảo mật dữ liệu nhắc nợ thực tế, 15.000 chủ thẻ được mô phỏng (cố định `seed = 42` để tái lập 100%) nhằm chứng minh trọn quy trình kỹ thuật.

## Cấu trúc thư mục

```text
pj-credit-ab-testing/
├── assets/                                   # Ảnh chụp giao diện Power BI Dashboard
│   └── dashboard_pj_ab_testing.png
├── data/
│   ├── raw/                                  # Dữ liệu mô phỏng gốc (chứa 5 nhóm lỗi thực tế)
│   │   └── raw_data_pj_credit_ab_testing.csv
│   └── processed/                            # Dữ liệu sạch & bảng tổng hợp theo tầng rủi ro
│       ├── clean_credit_pj_ab_testing.csv
│       └── summary_by_tier_pj_ab_testing.csv
├── notebooks/                                # Jupyter Notebooks cho từng giai đoạn xử lý
│   ├── generate_data_pj_ab_testing.ipynb
│   ├── cleaning_pj_ab_testing.ipynb
│   └── analysis_pj_ab_testing.ipynb
├── powerbi/                                  # File báo cáo Power BI (.pbix)
│   └── dashboard_pj_ab_testing.pbix
├── sql/                                      # Script SQL Server tạo View phục vụ Power BI
│   └── load_and_view_pj_ab_testing.sql
├── .gitignore
└── README.md
```

## Quy trình thực hiện

### 1. Sinh dữ liệu mô phỏng
- **Notebook:** [`notebooks/generate_data_pj_ab_testing.ipynb`](notebooks/generate_data_pj_ab_testing.ipynb)
- **Đầu ra:** [`data/raw/raw_data_pj_credit_ab_testing.csv`](data/raw/raw_data_pj_credit_ab_testing.csv) (`15.250` dòng thô, cố tình cấy 5 lỗi thực tế: trùng ID lẫn hai nhóm A/B, trùng hoàn toàn, thiếu giá trị `NaN`, dư nợ `balance_vnd <= 0`, sai định dạng chữ hoa/thường và khoảng trắng thừa).

### 2. Làm sạch dữ liệu
- **Notebook:** [`notebooks/cleaning_pj_ab_testing.ipynb`](notebooks/cleaning_pj_ab_testing.ipynb)
- **Đầu vào:** [`data/raw/raw_data_pj_credit_ab_testing.csv`](data/raw/raw_data_pj_credit_ab_testing.csv)
- **Đầu ra:** [`data/processed/clean_credit_pj_ab_testing.csv`](data/processed/clean_credit_pj_ab_testing.csv) (`14.822` dòng × `7` cột; không còn giá trị thiếu, trùng `customer_id` hay `balance_vnd <= 0`).
- *(37 khách hàng thiếu `risk_tier` được gắn nhãn `Unknown`, giữ lại trong kiểm định toàn cục và tách riêng khỏi bảng 3 tầng rủi ro.)*

### 3. Kiểm định thống kê & Đánh giá hiệu quả
- **Notebook:** [`notebooks/analysis_pj_ab_testing.ipynb`](notebooks/analysis_pj_ab_testing.ipynb)
- Thực hiện kiểm định cân bằng mẫu (SRM), kiểm định Z hai tỷ lệ cho chỉ số chính (`paid_on_time`), chỉ số bảo vệ (`complaint_or_optout`), khoảng tin cậy 95% và phân rã theo 3 tầng rủi ro (`Low`, `Medium`, `High`).
- **Đầu ra:** [`data/processed/summary_by_tier_pj_ab_testing.csv`](data/processed/summary_by_tier_pj_ab_testing.csv)

| Chỉ số / Phân khúc | Quy mô | Bản A | Bản B | Chênh lệch | $Z$ / $\chi^2$ | `p-value` | Tiền đúng hạn tăng thêm/kỳ | Kết luận |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :--- |
| **SRM (Cân bằng mẫu)** | 14.822 | 7.489 | 7.333 | — | $\chi^2 = 1,64$ | `0,200` | — | **Đạt** (chia đều 50/50) |
| **Trả đúng hạn (toàn mẫu)** | 14.822 | 71,89% | 76,30% | **+4,41 pp** | $Z = 6,12$ | **`< 0,001`** | — | **Đạt** (CI 95%: `[3,00%; 5,82%]` > MDE) |
| **Khiếu nại / chặn tin** | 14.822 | 1,22% | 1,31% | +0,09 pp | $Z = 0,51$ | `0,608` | — | **An toàn** (không tăng bất thường) |
| Nhóm **`Low`** | 5.841 | 90,00% | 93,05% | **+3,05 pp** | $Z = 4,17$ | **`< 0,001`** | **~1,42 tỷ đ** | Áp dụng Bản B |
| Nhóm **`Medium`** | 6.022 | 67,15% | 75,49% | **+8,34 pp** | $Z = 7,16$ | **`< 0,001`** | **~4,01 tỷ đ** | **Ưu tiên áp dụng Bản B** |
| Nhóm **`High`** | 2.922 | 44,23% | 45,37% | +1,14 pp | $Z = 0,62$ | `0,536` | `0 đ` | Gọi điện hỗ trợ riêng |

**Khuyến nghị kinh doanh:**
- **Áp dụng ngay Bản B** cho nhóm `Low` và `Medium` (`11.863` khách) để thu hồi đúng hạn thêm **~5,43 tỷ VNĐ/kỳ** mà không làm tăng khiếu nại (`p = 0,608`).
- **Tách nhóm `High`** (`2.922` khách) khỏi luồng tin nhắn tự động để chuyển sang bộ phận gọi điện tư vấn hoặc cơ cấu lại lịch trả nợ.

### 4. SQL Server & Analytical View
- **Script:** [`sql/load_and_view_pj_ab_testing.sql`](sql/load_and_view_pj_ab_testing.sql)
- Tạo database `CreditCardAB`, nạp 2 bảng `ab_clean_customers` (khóa chính `customer_id`) và `ab_summary_by_tier` (khóa chính `risk_tier`) từ `data/processed/`, đồng thời xây dựng View `dbo.vw_ab_powerbi` phục vụ trực tiếp cho Power BI.

### 5. Power BI Dashboard
- **File báo cáo:** [`powerbi/dashboard_pj_ab_testing.pbix`](powerbi/dashboard_pj_ab_testing.pbix)
- Tổng hợp kết quả toàn mẫu, kiểm định SRM & chỉ số bảo vệ, biểu đồ so sánh theo ngày và ma trận hiệu quả theo từng tuần và tầng rủi ro.

![Dashboard](assets/dashboard_pj_ab_testing.png)

## Hướng dẫn chạy lại dự án

1. **Tải mã nguồn:**

   ```bash
   git clone [https://github.com/anhhuynhhoang1910/pj-credit-ab-testing.git](https://github.com/anhhuynhhoang1910/pj-credit-ab-testing.git)
   ```

   *(Hoặc bấm nút **Code → Download ZIP** trên GitHub rồi giải nén.)*

2. **Chạy Notebooks (Google Colab / Python):**
   Mở và chạy lần lượt 3 sổ tay trong thư mục `notebooks/`:
   - `generate_data_pj_ab_testing.ipynb`
   - `cleaning_pj_ab_testing.ipynb`
   - `analysis_pj_ab_testing.ipynb`

3. **Nạp dữ liệu vào SQL Server:**
   - Tạo database `CreditCardAB` trong SSMS.
   - Import 2 tệp CSV trong `data/processed/` vào 2 bảng `ab_clean_customers` và `ab_summary_by_tier` (chỉnh cột `diff_pp` sang kiểu `float` nếu trình import tự nhận nhầm).
   - Chạy `sql/load_and_view_pj_ab_testing.sql` để tạo View `dbo.vw_ab_powerbi`.

4. **Mở Dashboard:**
   - Mở `powerbi/dashboard_pj_ab_testing.pbix` bằng **Power BI Desktop**.
   - Vào `Transform data → Data source settings`, đổi tên SQL Server thành tên máy bạn rồi bấm **Refresh**.

**Công cụ:** Python (`pandas`, `numpy`, `scipy`, `statsmodels`) | SQL Server (SSMS) | Power BI Desktop
