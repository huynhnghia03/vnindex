# Phân tích Tổng hợp Mô hình Turnover v2.1 và Phương pháp Backtest

## I. Mô hình Turnover v2.1: Tổng quan và Các thành phần cốt lõi

Mô hình Turnover v2.1 là một hệ thống phân tích thị trường VNIndex, tập trung vào hành vi dòng tiền để đưa ra các quyết định giao dịch (ACCUMULATE / HOLD / REDUCE / EXIT). Mô hình này được xây dựng dựa trên ba nhóm yếu tố chính:

1.  **Turnover (DI, FII):** Phân tích đối tượng giao dịch (nhà đầu tư cá nhân - DI, tổ chức nước ngoài - FII).
2.  **Price (MA50):** Đánh giá phản ứng thị trường thông qua đường trung bình động 50 tuần.
3.  **Volatility + Persistence:** Đánh giá độ tin cậy của tín hiệu thị trường dựa trên biến động và sự bền vững của xu hướng.

### Các chỉ số và khái niệm chính:

*   **Tỷ lệ Turnover (TR):** `TR = (Volume tháng / Tổng số lượng cổ phiếu niêm yết) * 12`
*   **Turnover_DI & Turnover_FII:** Biểu thị dòng tiền của nhà đầu tư cá nhân và tổ chức nước ngoài.
*   **RoC_FII:** Tốc độ thay đổi của FII, dùng làm chỉ báo cảnh báo sớm.
*   **MA50:** Đường trung bình động 50 tuần, dùng để xác định các tín hiệu như `price_above`, `breakdown`, `reclaim`, `fail_rally`.
*   **ATR (Average True Range):** Đo lường độ biến động của giá, phản ánh mức độ stress thị trường.
*   **Persistence:** Số tuần liên tiếp một điều kiện đúng, giúp phân biệt nhiễu và tín hiệu.
*   **Mô hình Chu kỳ (Cycle Model):** Phân loại thị trường thành 5 giai đoạn: Accumulation, Expansion, Euphoria, Distribution, Collapse.
*   **Hàm `detect_phase`:** Xác định giai đoạn thị trường dựa trên các chỉ số DI, FII, RoC, `price_above`, `vol_spike`.
*   **Điểm Tự tin (Confidence Score):** Đánh giá độ tin cậy của tín hiệu dựa trên persistence, volatility, price, và cycle alignment (thang điểm 0-4).
*   **Quản lý Vị thế (Sizing):** Sử dụng target AUM (Asset Under Management) để quản lý vị thế (ví dụ: ACCUMULATE: 70–90% AUM, EXIT: 0–20% AUM).
*   **Quy trình cuối cùng (Final Pipeline):** `Data → Indicator → Validation → Price → Regime → Cycle → Decision`.

## II. Phương pháp Backtest cho Mô hình Turnover Rate

Backtest là một bước không thể thiếu để xác nhận tính hiệu quả của mô hình định lượng. Mục tiêu chính là xác nhận các ngưỡng, đo lường precision/recall, tính toán lợi nhuận thực tế, phát hiện lookahead bias, và tìm ra điều kiện mô hình thất bại.

### 1. Nguyên tắc vàng trước khi Backtest

| Nguyên tắc             | Giải thích                                                               | Hậu quả nếu vi phạm                                |
| :---------------------- | :----------------------------------------------------------------------- | :------------------------------------------------- |
| **No lookahead bias**   | Tại tuần `t` chỉ dùng dữ liệu đến `t-1`.                                | Return ảo, không thể replicate.                    |
| **Walk-forward split**  | Train trên 70%, test trên 30% out-of-sample.                            | Overfitting, model không generalize.               |
| **Freeze thresholds**   | Khóa ngưỡng trước khi test.                                             | Cherry-picking kết quả.                            |
| **Consistent frequency**| Chỉ dùng dữ liệu weekly, không trộn daily.                               | Persistence count sai, false signal.               |
| **HOSE-only scope**     | Không trộn HNX/UPCOM.                                                    | Turnover bị pha loãng, tín hiệu sai.               |

### 2. Phân loại các thành phần cần Backtest

Các thành phần của mô hình được phân loại thành ba nhóm dựa trên yêu cầu kiểm chứng:

*   **Nhóm A – BẮT BUỘC backtest:** Các thành phần chứa giả định chưa kiểm chứng bằng dữ liệu thực (ví dụ: ngưỡng DI, FII, Vol ratio, Persistence, Regime, Cycle, Return sau Action, Sizing AUM).
*   **Nhóm B – CẦN VALIDATE LOGIC:** Các thành phần đúng về mặt thiết kế logic nhưng cần kiểm tra trong các edge case (ví dụ: FII Quality Filter, MA50 weekly vs daily, Cycle ↔ Regime mapping, Confidence score, RoC_FII k=1w vs k=4w, Higher_low lookback).
*   **Nhóm C – KHÔNG CẦN backtest:** Các thành phần là định nghĩa toán học, kiến trúc hệ thống, hoặc nguyên tắc phòng thủ (ví dụ: công thức TR, công thức ATR True Range, logic `count_persistence()`, Pipeline 8 bước, HOSE-only scope, TRANSITION = no-action).

### 3. Thiết kế Backtest chi tiết

#### 3.1. Giai đoạn dữ liệu và phân chia Train/Test

| Giai đoạn        | Mục đích               | Đặc điểm thị trường                                                              | Dùng cho                                                              |
| :--------------- | :--------------------- | :------------------------------------------------------------------------------- | :-------------------------------------------------------------------- |
| **2015–2018**    | Build indicator history| Thị trường phát triển ổn định, thanh khoản thấp.                                 | Tạo rolling baseline cho ATR, MA50.                                   |
| **2019–2021**    | Calibrate thresholds   | COVID crash + recovery + F0 euphoria + 2021 đỉnh DI/FII.                         | Tìm ngưỡng tốt nhất cho DI/FII/Vol.                                   |
| **2022**         | Test model (stress)    | Lạm phát, bắt lãnh đạo, -43% crash.                                              | Kiểm tra DISTRIBUTION crash và EXIT signal.                           |
| **2023**         | Test accumulation      | Phục hồi, thanh khoản thấp → tăng dần.                                           | Kiểm tra ACCUMULATE signal.                                           |
| **2024**         | Out-of-sample TEST     | FII bán ròng kỷ lục, VNI +40%. (Model không được nhìn thấy trước khi test).      | Kiểm chứng cuối cùng.                                                 |

#### 3.2. Backtest Layer 1 – Kiểm chứng Ngưỡng Tín hiệu

Mục tiêu là tìm ngưỡng DI/FII tối ưu bằng grid search và đo `win rate`, `precision`, `recall`, `false positive rate`.

#### 3.3. Backtest Layer 2 – Kiểm chứng Volatility

Kiểm tra ngưỡng `vol_ratio > 1.3` có đủ chính xác để phân biệt bull vs distribution thông qua các test case lịch sử (ví dụ: 2021 Q3-Q4, 2022 Q1-Q2).

#### 3.4. Backtest Layer 3 – Kiểm chứng Persistence

Đánh giá `persistence` 2-3 tuần có đủ để lọc nhiễu mà không quá trễ, bằng cách so sánh `false positive rate` và `signal lag` với các window khác nhau (1, 2, 3, 4 tuần).

#### 3.5. Backtest Layer 4 – Kiểm chứng Cycle Detection

Đây là lớp khó nhất, yêu cầu tạo `ground truth label` thủ công cho các giai đoạn VNIndex lịch sử, sau đó chạy `detect_phase()` và đo `accuracy` (overall phase accuracy, precision/recall của Phase 4 và Phase 1, transition rate).

#### 3.6. Backtest Layer 5 – Return & Risk-Adjusted Performance

Bài test tổng hợp cuối cùng để xác định toàn bộ pipeline có tạo ra alpha không, so sánh với benchmark Buy & Hold VN-Index. Các metric bao gồm CAGR, Sharpe Ratio, Max Drawdown, Calmar Ratio, Win rate monthly, Hit rate EXIT, Hit rate ACCUMULATE.

### 4. Backtest theo Episode Lịch sử

Kiểm chứng mô hình trên 5 episode quan trọng nhất của thị trường VN, mỗi episode là một test case đặc biệt:

*   **COVID Crash (Feb–Mar 2020):** Crash cực nhanh, không có distribution signal trước.
*   **2020 Recovery (Apr–Jun 2020):** Accumulation nhanh chóng, DI thấp, FII quay lại.
*   **F0 Euphoria (2020 Q3 – 2021 Q4):** DI rất cao nhưng giá vẫn tăng.
*   **2022 Crash Q1–Q3 (-43%):** Vụ bắt lãnh đạo + lạm phát toàn cầu, FII bán mạnh.
*   **2024 Paradox (Cả năm):** FII bán ròng kỷ lục nhưng VNI tăng +40%.

### 5. Nội dung cần cập nhật theo thời gian

*   **Cập nhật LIÊN TỤC hàng tuần (Operational updates):** Dữ liệu đầu vào như Vm, Sm, DI%, FII%, VNIndex OHLC weekly, FII net flow.
*   **Cập nhật ĐỊNH KỲ 6 tháng (Threshold recalibration):** Các ngưỡng DI/FII, Vol ratio 1.3, Persistence 2-3 tuần, Sizing AUM %.
*   **Cập nhật KHI CÓ THAY ĐỔI CẤU TRÚC (Event-driven updates):** Ví dụ: FTSE Emerging Market upgrade, thay đổi T+2 → T+0 settlement, quy định mới về margin call.
*   **KHÔNG được cập nhật (khóa vĩnh viễn):** Công thức TR, HOSE-only scope, công thức ATR True Range, logic `count_persistence()`, Weekly frequency lock.

### 6. Lỗi phổ biến và Checklist vận hành

#### 6.1. Các lỗi backtest nguy hiểm nhất

| Lỗi                 | Mô tả                                                               | Cách phát hiện                                     | Cách tránh                                        |
| :------------------ | :------------------------------------------------------------------ | :------------------------------------------------- | :------------------------------------------------ |
| **Lookahead bias**  | Dùng data tuần `t` để tính tín hiệu tuần `t` (thay vì `t-1`).       | Check: MA50 tại tuần `t` có dùng `close_t` không? | Tất cả indicator phải `shift(-1)` – dùng data đã biết. |
| **Data snooping bias**| Điều chỉnh ngưỡng sau khi nhìn kết quả test.                       | Có dùng out-of-sample test không?                 | Chia train/test trước, không nhìn test set.       |
| **Survivorship bias** | Chỉ test trên cổ phiếu còn tồn tại, bỏ qua delisted.               | Danh sách cổ phiếu test có khác không?            | Dùng VNIndex tổng thể.                            |
| **Label leakage**   | Khi label ground truth cycle, vô tình dùng thông tin tương lai.     | Ground truth label có dùng VNIndex peak sau đó không? | Label chỉ dùng data trong và trước period.        |
| **Overfitting**     | Model work tốt trên train nhưng tệ trên test.                      | Gap lớn giữa train Sharpe và test Sharpe.         | Giữ model đơn giản, không thêm rule.             |

#### 6.2. Checklist trước khi chạy backtest

Đảm bảo dữ liệu đã được shift, tách train/test set, ngưỡng đã khóa, dữ liệu chỉ dùng HOSE, frequency là weekly, `detect_phase()` có ground truth labels, FII Quality Filter đã test, Sizing định nghĩa bằng target AUM %, và có benchmark.

#### 6.3. Checklist trước khi vận hành live

Đảm bảo toàn bộ 5 layer backtest đã pass ngưỡng tối thiểu, out-of-sample test cho Sharpe > 0.80, episode test pass, nguồn dữ liệu weekly stable, Confidence score đã calibrate, FII Quality Filter đã test trên FTSE rebalancing episodes, có quy trình xử lý khi data feed bị gián đoạn, và có log file để track signal và outcome.

## III. Lộ trình thực hiện

Lộ trình thực hiện mô hình và backtest ước tính 10-13 tuần, bao gồm các giai đoạn:

1.  **Chuẩn bị data (2-3 tuần):** Thu thập, chuẩn hóa HOSE data 2015-2024, tạo ground truth cycle labels.
2.  **Build pipeline (2-3 tuần):** Code toàn bộ 8-step pipeline, implement `detect_phase()`, confidence score.
3.  **Layer backtests (3-4 tuần):** Chạy 5 layer backtest theo thứ tự: Threshold → Vol → Persistence → Cycle → Return.
4.  **Episode tests (1-2 tuần):** Test trên 5 episode lịch sử quan trọng.
5.  **Out-of-sample test (1 tuần):** Chạy test set 2024.
6.  **Deploy + monitor (Ongoing):** Vận hành live, cập nhật data hàng tuần, recalibrate 6 tháng/lần.

**Bottleneck lớn nhất:** Nguồn DI%/FII% weekly cần được xác nhận trước khi bắt đầu.
