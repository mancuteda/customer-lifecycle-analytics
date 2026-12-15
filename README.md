# Customer Lifecycle Analytics

Phân tích vòng đời khách hàng trên bộ dữ liệu e-commerce **mô phỏng**
(5.000 khách hàng, 40.000 đơn, 01/2023 – 12/2025) bằng SQL Server và Power BI.

> Lưu ý: dữ liệu được sinh ngẫu nhiên, các chỉ số không phản ánh thị trường thực tế.

## Câu hỏi kinh doanh
Doanh thu tăng đến từ khách mới hay từ khách quay lại? Nhóm khách nào tạo ra
nhiều giá trị nhất và nhóm nào có nguy cơ rời đi?

## Dashboard
![Customer Overview](docs/images/01_overview.png)
![RFM](docs/images/02_rfm.png)
![Retention](docs/images/03_retention.png)
![Cohort](docs/images/04_cohort.png)

## Phát hiện chính
- Doanh thu hợp lệ tăng từ 7,6 tỷ (2023) lên 61,8 tỷ VND (2025); AOV ổn định ~3,03 triệu VND.
- Champions chiếm 17,5% khách nhưng tạo 36,9% doanh thu.
- Repeat Rate 96,4% nhưng Churn Rate (90 ngày) vẫn 41,0%.
- Retention trung bình của các cohort lớn: Month 1 = 29,0%, Month 12 = 23,5%.

## Công cụ
SQL Server (T-SQL), Power BI

## Cấu trúc thư mục
- `data/`: script tạo database và dữ liệu mẫu
- `sql/`: các truy vấn phân tích (Overview, RFM, Retention, Cohort)
- `powerbi/`: file báo cáo Power BI
- `docs/`: tài liệu phương pháp và case study (PDF)

## Cách chạy lại
1. Chạy `data/ecommerce_schema.sql` trong SSMS hoặc Azure Data Studio.
2. Chạy lần lượt các file trong `sql/`.

## Giả định và giới hạn
- Đơn hợp lệ: Completed, Shipped, Processing.
- Churn: không mua trong hơn 90 ngày (giả định ban đầu, cần kiểm định thêm).
- Không có dữ liệu chi phí marketing nên chưa đánh giá hiệu quả kênh.
