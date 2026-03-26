# Multi-Agent System Design - Turnover Model v2.1

## 🤖 Tổng Quan Multi-Agent Architecture

Hệ thống sử dụng **8 Agents chuyên biệt** làm việc phối hợp để thực hiện toàn bộ pipeline từ data collection đến decision making.

## 📦 Agent Specifications

### 1️⃣ Data Collector Agent

**Nhiệm vụ**: Thu thập dữ liệu thô từ các nguồn external APIs

**Responsibilities**:
- Kết nối và authenticate với multiple data sources (vnstock, SSI, TCBS, VNDirect)
- Thu thập dữ liệu OHLCV weekly cho VNIndex
- Thu thập dữ liệu DI%, FII% trading
- Thu thập volume, listed shares, foreign net flow
- Xử lý API rate limits và retry logic
- Validate data completeness trước khi lưu

**Input**: 
- API credentials (từ config)
- Date range parameters
- Stock symbols (HOSE only)

**Output**:
- Raw market data → TimescaleDB (raw_market_data table)
- Collection logs → PostgreSQL (data_collection_logs)

**Technology**:
- Python asyncio + aiohttp
- vnstock library
- Custom API wrappers for SSI/TCBS
- Retry mechanism with exponential backoff

**Schedule**: 
- Weekly: Chủ nhật 18:00 (sau khi thị trường đóng cửa tuần)
- On-demand: Khi user request manual refresh

---

### 2️⃣ Data Processor Agent

**Nhiệm vụ**: Làm sạch, chuẩn hóa và validate dữ liệu thô

**Responsibilities**:
- Kiểm tra missing values, outliers
- Chuẩn hóa format (date, numeric types)
- Validate HOSE-only scope (loại bỏ HNX/UPCOM)
- Resample data về weekly frequency
- Detect và xử lý data quality issues
- Forward-fill missing FII/DI data (nếu cần)

**Input**:
- Raw data từ TimescaleDB

**Output**:
- Cleaned data → TimescaleDB (cleaned_market_data)
- Data quality report → PostgreSQL (data_quality_logs)

**Quality Checks**:
```python
- Volume > 0
- Close price > 0
- DI% + FII% + Proprietary% ≈ 100%
- No future data leakage
- Weekly frequency consistency
```

**Technology**:
- Pandas for data manipulation
- Great Expectations for data validation
- Custom validation rules

**Schedule**: 
- Triggered automatically after Data Collector Agent completes

---

### 3️⃣ Indicator Calculator Agent

**Nhiệm vụ**: Tính toán tất cả indicators theo mô hình Turnover v2.1

**Responsibilities**:
- Tính Turnover Rate (TR), Turnover_DI, Turnover_FII
- Tính RoC_FII (Rate of Change)
- Tính MA50 weekly
- Tính ATR (Average True Range)
- Detect price signals: price_above, breakdown, reclaim, fail_rally
- Detect higher_low, lower_high patterns
- Calculate vol_spike (ATR ratio)
- Count persistence for các điều kiện

**Input**:
- Cleaned market data

**Output**:
- Indicators → TimescaleDB (indicators table)

**Core Calculations**:
```python
# Turnover Rate
TR = (Volume_weekly / Listed_Shares) * 52 * 100

# Turnover by investor type
Turnover_DI = TR * (DI% / 100)
Turnover_FII = TR * (FII% / 100)

# Rate of Change FII
RoC_FII = ((FII_t - FII_t-1) / FII_t-1) * 100

# MA50 weekly
MA50 = SMA(Close, 50)

# ATR
TR_t = max(High - Low, |High - Close_t-1|, |Low - Close_t-1|)
ATR = SMA(TR, 14)
vol_spike = ATR / ATR_4weeks_ago > 1.3
```

**Technology**:
- NumPy for vectorized calculations
- TA-Lib for technical indicators
- Custom functions for Turnover metrics

**Schedule**: 
- Triggered after Data Processor Agent completes

---

### 4️⃣ Cycle Detection Agent

**Nhiệm vụ**: Xác định giai đoạn thị trường (Market Cycle Phase)

**Responsibilities**:
- Implement hàm `detect_phase()` từ mô hình
- Phân loại thị trường: Accumulation, Expansion, Euphoria, Distribution, Collapse
- Track phase transitions
- Validate phase consistency với historical patterns

**Input**:
- Indicators (DI, FII, RoC_FII, price_above, vol_spike)

**Output**:
- Market phase → PostgreSQL (market_phases table)

**Logic**:
```python
def detect_phase(di, fii, roc, price_above, vol_spike):
    if di > 30 and fii > 20 and roc > 0 and not price_above and vol_spike:
        return 4  # DISTRIBUTION
    if di < 15 and roc < 0 and not price_above:
        return 5  # COLLAPSE
    if di < 15 and roc <= 0 and price_above:
        return 1  # ACCUMULATION
    if 15 <= di <= 25 and price_above:
        return 2  # EXPANSION
    if di > 25 and price_above:
        return 3  # EUPHORIA
    return 0  # TRANSITION
```

**Technology**:
- Pure Python logic
- State machine pattern

**Schedule**: 
- Triggered after Indicator Calculator Agent

---

### 5️⃣ Decision Engine Agent

**Nhiệm vụ**: Ra quyết định giao dịch cuối cùng (ACCUMULATE/HOLD/REDUCE/EXIT)

**Responsibilities**:
- Classify regime (NORMAL, HIGH_LIQ, DISTRIBUTION, TRANSITION)
- Calculate confidence score (0-4)
- Determine action based on regime + flow + price
- Calculate target exposure (AUM %)
- Generate decision rationale
- Apply macro veto if RISK_OFF

**Input**:
- Indicators + Market Phase

**Output**:
- Trading signals → PostgreSQL (trading_signals table)
- Decision logs with rationale

**Decision Matrix**:
```
REGIME         | FLOW CONDITION           | PRICE CONDITION      | ACTION      | EXPOSURE
---------------|--------------------------|----------------------|-------------|----------
NORMAL         | FII <8, DI <10          | Above MA50 + higher  | ACCUMULATE  | 80%
HIGH_LIQ       | DI high, FII not warning| Above MA50, no lower | HOLD        | 70%
DISTRIBUTION   | FII >20 or RoC>0, ≥2w   | Below MA50 or lower  | REDUCE      | 40%
TRANSITION     | Mixed signals           | Mixed                | WAIT/HOLD   | 55%
```

**Technology**:
- Rule-based engine
- Confidence scoring algorithm

**Schedule**:
- Triggered after Cycle Detection Agent

---

### 6️⃣ Backtest Agent

**Nhiệm vụ**: Thực hiện backtesting và validation mô hình

**Responsibilities**:
- Implement 5-layer backtest framework
- Walk-forward validation (train 70%, test 30%)
- Calculate performance metrics (CAGR, Sharpe, Max DD, Calmar)
- Test trên 5 historical episodes (COVID crash, 2022 crash, 2024 paradox...)
- Detect lookahead bias
- Generate backtest reports

**Input**:
- Historical cleaned data + indicators
- Backtest parameters (date ranges, thresholds)

**Output**:
- Backtest results → PostgreSQL (backtest_results)
- Performance metrics → PostgreSQL (performance_metrics)
- Episode analysis → PostgreSQL (episode_analysis)

**5-Layer Backtest**:
```
Layer 1: Threshold Validation (DI, FII, Vol thresholds)
Layer 2: Volatility Filter (ATR ratio effectiveness)
Layer 3: Persistence Filter (2-3 weeks optimal?)
Layer 4: Cycle Detection Accuracy (vs ground truth labels)
Layer 5: Return & Risk-Adjusted Performance (vs Buy & Hold)
```

**Metrics**:
- CAGR (Compound Annual Growth Rate)
- Sharpe Ratio (risk-adjusted return)
- Max Drawdown
- Calmar Ratio
- Win Rate (monthly)
- Hit Rate (ACCUMULATE vs EXIT signals)

**Technology**:
- Backtrader / Vectorbt for backtesting
- Custom walk-forward validation
- Matplotlib/Plotly for visualization

**Schedule**:
- On-demand (manual trigger)
- Monthly: Recalibration check

---

### 7️⃣ Quality Assurance Agent

**Nhiệm vụ**: Giám sát chất lượng dữ liệu và tín hiệu

**Responsibilities**:
- Monitor data freshness (last update time)
- Validate signal consistency
- Detect anomalies in indicators
- Check for data gaps
- Verify no lookahead bias in production
- Alert on quality issues

**Input**:
- All data tables + indicators + signals

**Output**:
- Quality reports → PostgreSQL (qa_reports)
- Alerts → Alert Agent

**Quality Checks**:
```python
- Data freshness: Last update < 7 days
- Signal consistency: No contradictory signals
- Indicator bounds: DI/FII within [0, 100]
- Persistence count: Matches manual calculation
- Phase transition: Valid state machine transitions
```

**Technology**:
- Great Expectations
- Custom validation rules
- Anomaly detection algorithms

**Schedule**:
- After each agent execution
- Daily: Comprehensive quality check

---

### 8️⃣ Alert & Notification Agent

**Nhiệm vụ**: Gửi thông báo và cảnh báo cho users

**Responsibilities**:
- Send trading signal alerts (ACCUMULATE, REDUCE, EXIT)
- Alert on regime changes
- Notify data quality issues
- Send weekly summary reports
- Push notifications to mobile/web

**Input**:
- Trading signals
- Quality reports
- User preferences

**Output**:
- Email notifications
- Telegram/Discord messages
- In-app notifications
- SMS (optional)

**Alert Types**:
```
CRITICAL: EXIT signal, Data quality failure
HIGH: REDUCE signal, Regime change to DISTRIBUTION
MEDIUM: ACCUMULATE signal, Phase transition
LOW: Weekly summary, Data update complete
```

**Technology**:
- SendGrid / AWS SES for email
- Telegram Bot API
- Firebase Cloud Messaging (mobile push)
- WebSocket for real-time web notifications

**Schedule**:
- Real-time: On signal generation
- Weekly: Sunday 20:00 (summary report)

---

## 🔄 Agent Orchestration Flow

```mermaid
graph TD
    A[Scheduler/Trigger] --> B[Data Collector Agent]
    B --> C[Data Processor Agent]
    C --> D[Indicator Calculator Agent]
    D --> E[Cycle Detection Agent]
    E --> F[Decision Engine Agent]
    F --> G[Alert Agent]

    C --> H[QA Agent]
    D --> H
    E --> H
    F --> H
    H --> G

    I[Manual Trigger] --> J[Backtest Agent]
    J --> K[Performance Report]
```

## 🛠️ Agent Communication

**Message Queue Pattern**:
- Agents communicate via **Redis Streams** or **RabbitMQ**
- Each agent subscribes to specific topics
- Asynchronous, non-blocking communication

**Event Types**:
```python
- DATA_COLLECTED: Data Collector → Data Processor
- DATA_CLEANED: Data Processor → Indicator Calculator
- INDICATORS_READY: Indicator Calculator → Cycle Detection
- PHASE_DETECTED: Cycle Detection → Decision Engine
- SIGNAL_GENERATED: Decision Engine → Alert Agent
- QUALITY_ISSUE: QA Agent → Alert Agent
```

## 📊 Agent Monitoring

**Metrics to Track**:
- Execution time per agent
- Success/failure rate
- Data throughput
- API call counts
- Error rates
- Queue depth

**Tools**:
- Prometheus for metrics collection
- Grafana for visualization
- Custom dashboards per agent

## 🧪 Testing Strategy per Agent

Each agent requires:
1. **Unit Tests**: Test individual functions
2. **Integration Tests**: Test agent with dependencies
3. **End-to-End Tests**: Test full pipeline
4. **Performance Tests**: Load testing, stress testing

**Test Coverage Target**: >80% for all agents


