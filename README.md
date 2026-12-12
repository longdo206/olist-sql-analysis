\# Phân tích dữ liệu bán hàng Olist



Dự án thực hành SQL (window function) và Python (pandas) trên bộ dữ liệu

thương mại điện tử Olist (Brazil), lấy từ Kaggle: "Brazilian E-Commerce

Public Dataset by Olist". File dữ liệu CSV không được đưa lên repo.



\## Công cụ

\- Oracle Database XE, SQL Developer

\- Python, pandas, matplotlib, Jupyter Notebook



\## Nội dung

\- `learner.sql`: các bài SQL (ROW\_NUMBER, RANK/DENSE\_RANK, SUM OVER, LAG)

\- `01\_khach\_quay\_lai.ipynb`: làm lại các bài trên bằng pandas và đối chiếu kết quả với SQL



\## Phát hiện chính (chỉ tính đơn đã giao)

1\. \*\*Khách quay lại ít:\*\* 2.997 trên 96.096 khách (khoảng 3,12%) mua từ lần thứ hai.

2\. \*\*Đỉnh Black Friday:\*\* ngày 24/11/2017 có 1.147 đơn, gấp 4 đến 5 lần ngày thường.

&#x20;  Doanh thu tháng 11/2017 tăng 53,6% so với tháng trước, chủ yếu do số đơn tăng,

&#x20;  giá trị đơn trung bình gần như không đổi.

3\. \*\*Người bán tập trung theo bang:\*\* bang BA có 18 người bán nhưng một người

&#x20;  chiếm 78,4% doanh thu bang; ở SP, người đứng đầu chỉ chiếm 2,7%.



\## Lưu ý về dữ liệu

\- Dữ liệu năm 2016 và tháng cuối (08/2018) có thể chưa đầy đủ, nên phân tích

&#x20; tăng trưởng bắt đầu từ 01/2017.

\- 8 đơn `delivered` thiếu ngày giao tới khách.

\- "Doanh thu người bán" tính theo giá sản phẩm, chưa gồm phí vận chuyển.

