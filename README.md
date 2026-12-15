# Customer Lifecycle Analytics

Phân tích vòng đời khách hàng trên bộ dữ liệu e-commerce **mô phỏng** (5.000 khách hàng, 40.000 đơn, 01/2023 – 12/2025) bằng **SQL Server (T-SQL)** và **Power BI**.

> **Lưu ý:** dữ liệu được sinh ngẫu nhiên. Các chỉ số (ví dụ Repeat Rate ~96%) không phản ánh thị trường thực tế. Dự án minh họa phương pháp phân tích, không phải kết quả kinh doanh thật.

## Câu hỏi kinh doanh

Doanh thu tăng mạnh qua ba năm, nhưng tăng trưởng đó đến từ việc có thêm khách hàng và đơn hàng, hay từ việc khách hàng quay lại và chi tiêu nhiều hơn? Khách hàng nào tạo ra giá trị, nhóm nào có nguy cơ rời đi?

## Dashboard

<!-- Sau khi upload ảnh vào docs/images/, xóa dòng "<!--" và "-->" bao quanh phần này để ảnh hiển thị.

![Customer Overview](customer-lifecycle-analytics/docs/images/01_overview.png)
![RFM Analysis](customer-lifecycle-analytics/docs/images/02_rfm.png)
![Customer Retention](customer-lifecycle-analytics/docs/images/03_retention.png)
![Cohort Analysis](customer-lifecycle-analytics/docs/images/04_cohort.png)

-->
Báo cáo Power BI gồm 4 trang: Customer Overview, RFM Analysis, Customer Retention, Cohort Analysis (file: `powerbi/Customer_segment.pbix`).

## Phát hiện chính

- **Doanh thu tăng nhờ quy mô, không phải giá trị đơn:** doanh thu hợp lệ tăng từ 7,6 tỷ (2023) lên 28,7 tỷ (2024) và 61,8 tỷ VND (2025), trong khi AOV toàn kỳ ổn định quanh 3,03 triệu VND/đơn.
- **Một nhóm nhỏ tạo phần lớn doanh thu:** Champions chiếm 17,5% khách nhưng đóng góp 36,9% doanh thu. Nhóm At Risk (16,2% khách) vẫn đóng góp 18,1% doanh thu.
- **Repeat Rate cao không có nghĩa là khách còn gắn bó:** Repeat Rate lịch sử là 96,4%, nhưng Churn Rate (ngưỡng 90 ngày) vẫn là 41,0%.
- **Retention theo cohort:** trung bình các cohort đã quan sát đủ tháng, retention ở Month 1 là 27,6%, Month 3 là 28,1%, Month 6 là 26,7% và Month 12 là 23,5%.

## Phạm vi và cách đo lường

- **Đơn hợp lệ:** `Completed`, `Shipped`, `Processing`. Các đơn `Cancelled`, `Returned`, `Pending` bị loại. Sau lọc còn 32.335 đơn, 4.968 khách và 98,10 tỷ VND doanh thu.
- **RFM:** chấm điểm theo quintile (`NTILE(5)`), ngày tham chiếu là 01/01/2026.
- **Churn:** khách đủ điều kiện là người có lần mua đầu cách ngày cuối dữ liệu ít nhất 90 ngày; churn là không mua trong hơn 90 ngày tính đến 31/12/2025.
- **Cohort:** cohort là tháng mua hợp lệ đầu tiên; Month 0 là tháng mua đầu tiên. Retention trung bình được tính trên các cohort đã quan sát đủ số tháng tương ứng.

## Công cụ

SQL Server (T-SQL), Power BI

## Cấu trúc thư mục

```
├── data/    # script tạo database và dữ liệu mẫu
├── sql/     # các truy vấn phân tích (Overview, RFM, Retention, Cohort)
├── powerbi/ # file báo cáo Power BI
└── docs/    # tài liệu phương pháp và case study (PDF)
```

## Cách chạy lại

1. Chạy `data/ecommerce_schema.sql` trong SSMS hoặc Azure Data Studio để tạo database `EcommerceDB`.
2. Chạy lần lượt các file trong thư mục `sql/`.

## Tài liệu

- [Case study](customer-lifecycle-analytics/docs/Customer_Analytics_Portfolio_Story.pdf): câu chuyện kinh doanh, phát hiện và đề xuất.
- [Tài liệu phương pháp và kết quả chi tiết](customer-lifecycle-analytics/docs/customer_analysis.pdf): định nghĩa, câu lệnh T-SQL và bảng kết quả.

## Giả định và giới hạn

- Ngưỡng churn 90 ngày là giả định ban đầu, cần so sánh với chu kỳ mua thực tế (thử thêm 120 và 180 ngày) trước khi dùng làm KPI vận hành.
- Chưa có chi phí acquisition (CAC) nên chưa đánh giá được hiệu quả tài chính theo kênh.
- Các cohort cuối kỳ vừa nhỏ vừa chưa đủ thời gian quan sát, nên retention dài hạn của chúng không so sánh trực tiếp được với cohort cũ.
- Các đề xuất hành động trong case study là giả thuyết cần thử nghiệm với nhóm đối chứng, không phải kết quả đã triển khai.
