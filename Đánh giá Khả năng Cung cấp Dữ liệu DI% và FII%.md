# Đánh giá Khả năng Cung cấp Dữ liệu DI% và FII%

Việc thu thập dữ liệu về tỷ trọng giao dịch của nhà đầu tư cá nhân (DI) và tổ chức nước ngoài (FII) là yếu tố then chốt để vận hành mô hình Turnover v2.1. Dưới đây là đánh giá chi tiết về khả năng cung cấp các loại dữ liệu này từ các nền tảng phổ biến tại Việt Nam.

## 1. Phân tích Khả năng Cung cấp Dữ liệu

| Nền tảng | Dữ liệu FII (Nước ngoài) | Dữ liệu DI (Cá nhân) | Dữ liệu Tự doanh | Hình thức cung cấp |
| :--- | :--- | :--- | :--- | :--- |
| **WiFeed (WiGroup)** | Rất đầy đủ (Mua/Bán ròng, Khối lượng/Giá trị) | Có sẵn thông qua các báo cáo tổng hợp và API | Có sẵn (Real-time/EOD) | API JSON, Web Dashboard |
| **FiinPro-X** | Chi tiết nhất (Phân loại theo từng quốc gia/quỹ) | Chi tiết nhất (Phân loại Cá nhân/Tổ chức) | Chi tiết nhất | Phần mềm chuyên dụng, API |
| **Vnstock (Python)** | Phụ thuộc vào nguồn (SSI, VND, TCBS) | Khó thu thập trực tiếp, cần tính toán từ tổng số | Có sẵn từ một số nguồn API | Thư viện Python (Mã nguồn mở) |
| **Vietstock Pro** | Đầy đủ dữ liệu lịch sử và real-time | Có trong các báo cáo phân tích dòng tiền | Có sẵn | Web, Datafeed |
| **Dstock (VNDirect)** | Cập nhật real-time trên bảng điện | Không cung cấp trực tiếp | Cập nhật real-time | Web Dashboard (Miễn phí) |

## 2. Đánh giá Chi tiết từng Nền tảng

### 2.1. WiFeed (Lựa chọn tối ưu cho Cá nhân/Team nhỏ)
WiFeed cung cấp API JSON rất dễ tích hợp. Điểm mạnh của WiFeed là dữ liệu được làm sạch và chuẩn hóa cao. Họ cung cấp các trường dữ liệu cụ thể cho giao dịch khối ngoại và tự doanh trong API `Dữ liệu giá EOD`, giúp việc tính toán `Turnover_DI` và `Turnover_FII` trở nên đơn giản hơn.

### 2.2. FiinPro-X (Lựa chọn cho Tổ chức/Quỹ đầu tư)
Đây là "tiêu chuẩn vàng" về dữ liệu tài chính tại Việt Nam. FiinPro cung cấp dữ liệu phân rã chi tiết nhất, cho phép bạn biết chính xác dòng tiền đến từ đâu. Tuy nhiên, rào cản lớn nhất là chi phí bản quyền rất cao (thường tính bằng nghìn USD/năm).

### 2.3. Vnstock (Lựa chọn cho Lập trình viên/Nghiên cứu)
Nếu bạn muốn xây dựng một hệ thống miễn phí hoặc chi phí thấp, Vnstock là công cụ tuyệt vời. Bạn có thể lấy dữ liệu giá và khối lượng real-time từ các công ty chứng khoán lớn. Tuy nhiên, để có dữ liệu DI% chính xác, bạn có thể phải thực hiện các phép tính thủ công: `DI = Tổng giao dịch - (FII + Tự doanh + Tổ chức trong nước)`.

## 3. Kết luận về Nguồn Dữ liệu cho Mô hình Turnover

Để vận hành mô hình Turnover v2.1 một cách ổn định, **WiFeed** là nền tảng cân bằng nhất giữa chi phí, độ tiện dụng của API và độ đầy đủ của dữ liệu DI/FII. Nếu ngân sách không phải là vấn đề, **FiinPro** sẽ cung cấp độ chính xác tuyệt đối cho các tham số của mô hình.
