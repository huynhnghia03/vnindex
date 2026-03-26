# Phân tích Yêu cầu Mô hình Turnover v2.1

## 1. Tổng quan Mô hình

Mô hình Turnover v2.1 là một hệ thống phân tích thị trường VNIndex dựa trên hành vi dòng tiền. Mục tiêu chính của mô hình là chuyển đổi dữ liệu thị trường thành các hành động giao dịch cụ thể (ACCUMULATE / HOLD / REDUCE / EXIT).

Mô hình tập trung vào ba nhóm yếu tố chính:

*   **Turnover (DI, FII):** Xác định đối tượng đang giao dịch trên thị trường (nhà đầu tư cá nhân - DI, tổ chức nước ngoài - FII).
*   **Price (MA50):** Đánh giá phản ứng của thị trường đối với dòng tiền thông qua đường trung bình động 50 tuần.
*   **Volatility + Persistence:** Đánh giá độ tin cậy của tín hiệu thị trường thông qua biến động và sự bền vững của xu hướng.

## 2. Công thức cốt lõi

### 2.1. Tỷ lệ Turnover (TR)

TR được tính toán để đo lường mức độ luân chuyển cổ phiếu trên thị trường:

`TR = (Volume tháng / Tổng số lượng cổ phiếu niêm yết) * 12`

Từ TR, mô hình tính toán Turnover cho từng nhóm nhà đầu tư:

*   `Turnover_DI = TR * DI%`
*   `Turnover_FII = TR * FII%`

### 2.2. Tốc độ thay đổi của FII (RoC_FII)

RoC_FII được sử dụng như một chỉ báo gia tốc, cung cấp cảnh báo sớm về sự thay đổi trong hành vi của nhà đầu tư tổ chức:

`RoC_FII = (FII_t - FII_t-1) / FII_t-1`

**Ý nghĩa:**

*   **DI (Retail):** Thường đóng vai trò xác nhận xu hướng.
*   **FII (Tổ chức):** Có vai trò dẫn dắt thị trường.
*   **RoC (Gia tốc):** Cung cấp cảnh báo sớm về sự thay đổi.

## 3. Giá so với MA50

Đường trung bình động 50 tuần (MA50) được sử dụng để xác nhận hiệu quả của dòng tiền. Các tín hiệu chính bao gồm:

*   `price_above = close > MA50`
*   `breakdown = close < MA50` và tuần trước `close > MA50`
*   `reclaim = close > MA50` và tuần trước `close < MA50`
*   `fail_rally = high > MA50` nhưng `close < MA50`

**Ý nghĩa:** Xác nhận dòng tiền có hiệu quả hay không.

## 4. Biến động (Volatility) & Bền vững (Persistence)

### 4.1. Biến động (ATR)

ATR (Average True Range) được sử dụng để đo lường độ biến động của giá, phản ánh mức độ 
stress của thị trường.

`TR_t = max( high_t - low_t, |high_t - close_{t-1}|, |low_t - close_{t-1}|)`
`ATR = SMA(True Range, 14 tuần)`
`vol_spike = ATR / ATR_4 tuần trước > 1.3`

### 4.2. Bền vững (Persistence)

Persistence là số tuần liên tiếp một điều kiện nhất định đúng. Nó giúp phân biệt giữa nhiễu (noise) và tín hiệu thực sự (signal).

**Ý nghĩa:**

*   **Volatility:** Đo lường mức độ stress của thị trường.
*   **Persistence:** Phân biệt nhiễu với tín hiệu đáng tin cậy.

## 5. Mô hình Chu kỳ (Cycle Model)

Mô hình chu kỳ giúp hiểu bối cảnh thị trường thay vì chỉ là một cái nhìn tức thời (snapshot). Mô hình này chia thị trường thành 5 giai đoạn:

1.  **Accumulation:** Giai đoạn tích lũy.
2.  **Expansion:** Giai đoạn mở rộng.
3.  **Euphoria:** Giai đoạn hưng phấn.
4.  **Distribution:** Giai đoạn phân phối.
5.  **Collapse:** Giai đoạn sụp đổ.

## 6. Hàm `detect_phase`

Hàm `detect_phase` sử dụng các chỉ số DI, FII, RoC, `price_above` và `vol_spike` để xác định giai đoạn thị trường hiện tại. Các điều kiện để xác định từng giai đoạn như sau:

```python
def detect_phase(di, fii, roc, price_above, vol_spike):
    if di > 30 and fii > 20 and roc > 0 and not price_above and vol_spike:
        return 4 # DISTRIBUTION
    if di < 15 and roc < 0 and not price_above:
        return 5 # COLLAPSE
    if di < 15 and roc <= 0 and price_above:
        return 1 # ACCUMULATION
    if 15 <= di <= 25 and price_above:
        return 2 # EXPANSION
    if di > 25 and price_above:
        return 3 # EUPHORIA
    return 0 # TRANSITION
```

## 7. Điểm Tự tin (Confidence Score)

Điểm tự tin được tính toán dựa trên 4 yếu tố:

*   Persistence
*   Volatility
*   Price (MA50)
*   Cycle alignment

Điểm số từ 0-4 được phân loại như sau:

*   **4:** HIGH (Độ tin cậy cao)
*   **2–3:** MEDIUM (Độ tin cậy trung bình)
*   **0–1:** LOW (Độ tin cậy thấp)

## 8. Quản lý Vị thế (Sizing)

Mô hình không sử dụng phần trăm giảm trên vị thế mà thay vào đó sử dụng target AUM (Asset Under Management) để quản lý vị thế:

*   **ACCUMULATE:** 70–90% AUM
*   **HOLD:** Giữ nguyên vị thế
*   **REDUCE:** 30–50% AUM
*   **EXIT:** 0–20% AUM

**Ý nghĩa:** Chuẩn hóa quá trình backtest và thực thi giao dịch.

## 9. Quy trình cuối cùng (Final Pipeline)

Quy trình vận hành hoàn chỉnh của mô hình được tóm tắt như sau:

`Data → Indicator → Validation → Price → Regime → Cycle → Decision`

Đây là hệ thống hoàn chỉnh để vận hành mô hình phân tích thị trường.
