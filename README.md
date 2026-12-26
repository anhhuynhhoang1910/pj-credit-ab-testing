# DỰ ÁN: PHÂN TÍCH A/B TESTING: TỐI ƯU CHIẾN DỊCH NHẮC NỢ SỚM THẺ TÍN DỤNG BẰNG NÚT THANH TOÁN 1 CHẠM

## 1. Bài toán & Dữ liệu

Dự án mô phỏng thử nghiệm **A/B Testing trong 14 ngày** (`01/11/2026 – 14/11/2026`), nhắc nợ trước hạn 3 ngày:

* **Bản A (`A_control`):** Tin nhắn văn bản chuẩn cũ.
* **Bản B (`B_treatment`):** Tin nhắn kèm nút **"Thanh toán ngay" (1 chạm)**.
* **Thiết kế:** $H_0: p_B = p_A$ vs $H_1: p_B \neq p_A$ • $\alpha = 0,05$ (tin cậy 95%) • `Power = 80%` • `MDE = +2,5 pp`.

> *Lưu ý:* Do ngân hàng bảo mật dữ liệu nhắc nợ thực tế, 15.000 chủ thẻ được mô phỏng (cố định `seed = 42` để tái lập 100%) nhằm chứng minh trọn quy trình kỹ thuật.

## 2. Kết quả kiểm định chính (`N = 14.822` chủ thẻ sạch)

| Chỉ số / Phân khúc | Quy mô | Bản A | Bản B | Chênh lệch | $Z$ / $\chi^2$ | `p-value` | Tiền đúng hạn tăng thêm/kỳ | Kết luận |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :--- |
| **SRM (Cân bằng mẫu)** | 14.822 | 7.489 | 7.333 | — | $\chi^2 = 1,64$ | `0,200` | — | **Đạt** (chia đều 50/50) |
| **Trả đúng hạn (toàn mẫu)** | 14.822 | 71,89% | 76,30% | **+4,41 pp** | $Z = 6,12$ | **`< 0,001`** | — | **Đạt** (CI 95%: `[3,00%; 5,82%]` > MDE) |
| **Khiếu nại / chặn tin** | 14.822 | 1,22% | 1,31% | +0,09 pp | $Z = 0,51$ | `0,608` | — | **An toàn** (không tăng bất thường) |
| Nhóm **`Low`** | 5.841 | 90,00% | 93,05% | **+3,05 pp** | $Z = 4,17$ | **`< 0,001`** | **~1,42 tỷ đ** | Áp dụng Bản B |
| Nhóm **`Medium`** | 6.022 | 67,15% | 75,49% | **+8,34 pp** | $Z = 7,16$ | **`< 0,001`** | **~4,01 tỷ đ** | **Ưu tiên áp dụng Bản B** |
| Nhóm **`High`** | 2.922 | 44,23% | 45,37% | +1,14 pp | $Z = 0,62$ | `0,536` | `0 đ` | Gọi điện hỗ trợ riêng |

*(37 khách `Unknown` được giữ ở kiểm định toàn cục và tách riêng khỏi bảng 3 tầng rủi ro.)*

## 3. Khuyến nghị kinh doanh

[assets/dashboard_pj_ab_testing.png]

* **Áp dụng ngay Bản B** cho nhóm **`Low` & `Medium` (11.863 khách)** → thu hồi đúng hạn thêm **~5,43 tỷ VNĐ/kỳ** mà không làm tăng khiếu nại (`p = 0,608`).
* **Tách nhóm `High` (2.922 khách)** khỏi tin nhắn tự động để chuyển sang bộ phận gọi điện tư vấn hoặc cơ cấu lại lịch trả nợ.

## 4. Hướng dẫn tải & chạy lại Pipeline

1. **Tải mã nguồn:**

   ```bash
   git clone [https://github.com/anhhuynhhoang1910/pj-credit-ab-testing.git](https://github.com/anhhuynhhoang1910/pj-credit-ab-testing.git)
   ```

   *(Hoặc bấm nút **Code → Download ZIP** trên GitHub rồi giải nén.)*

2. **Chạy 3 sổ tay trên Google Colab (theo thứ tự):**

   * `notebooks/generate_data_pj_ab_testing.ipynb` → sinh `15.250` dòng thô (5 lỗi thực tế).
   * `notebooks/cleaning_pj_ab_testing.ipynb` → làm sạch còn **`14.822`** dòng sạch (`data/processed/clean_credit_pj_ab_testing.csv`).
   * `notebooks/analysis_pj_ab_testing.ipynb` → kiểm định SRM, Z-test, CI 95% và xuất `summary_by_tier_pj_ab_testing.csv`.

3. **Nạp SQL Server:** Tạo database `CreditCardAB`, import 2 tệp CSV trong `data/processed/` và chạy `sql/load_and_view_pj_ab_testing.sql` để tạo View `dbo.vw_ab_powerbi`.

4. **Mở báo cáo Power BI:** Mở `powerbi/dashboard_pj_ab_testing.pbix` → vào `Transform data → Data source settings` đổi tên SQL Server thành tên máy bạn rồi bấm **Refresh**.

## 5. Cấu trúc thư mục

```text
├── assets/dashboard_pj_ab_testing.png
├── data/
│   ├── raw/         (raw_data_pj_credit_ab_testing.csv)
│   └── processed/   (clean_credit_pj_ab_testing.csv, summary_by_tier_pj_ab_testing.csv)
├── notebooks/       (generate_data_pj_ab_testing.ipynb, cleaning_pj_ab_testing.ipynb, analysis_pj_ab_testing.ipynb)
├── powerbi/         (dashboard_pj_ab_testing.pbix)
├── sql/             (load_and_view_pj_ab_testing.sql)
├── .gitignore
└── README.md
```

**Công cụ:** Python (`pandas`, `numpy`, `scipy`, `statsmodels`) • SQL Server (SSMS) • Power BI Desktop
