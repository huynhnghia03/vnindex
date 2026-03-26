# Implementation Roadmap - Turnover Model v2.1

## 🎯 Project Overview

**Timeline**: 12-16 tuần (3-4 tháng)
**Team Size**: 1-2 developers
**Budget**: $0-200/tháng (tùy data source)

---

## 📅 Phase 1: Foundation & Setup (Tuần 1-2)

### Week 1: Project Setup & Infrastructure

**Tasks**:
- [ ] Setup Git repository với proper structure
- [ ] Initialize Python project với Poetry/pip
- [ ] Setup Docker & Docker Compose
- [ ] Configure PostgreSQL + TimescaleDB
- [ ] Setup Redis for caching
- [ ] Create database schema (run DATABASE_SCHEMA.sql)
- [ ] Setup development environment (VSCode, linters, formatters)
- [ ] Initialize testing framework (pytest)

**Deliverables**:
- ✅ Working local development environment
- ✅ Database initialized with schema
- ✅ Docker containers running
- ✅ Git repository with README

**Tech Stack**:
```bash
# Install dependencies
pip install fastapi uvicorn sqlalchemy psycopg2-binary
pip install pandas numpy ta-lib
pip install redis celery
pip install pytest pytest-asyncio
pip install vnstock3
```

---

### Week 2: Data Collection Agent (MVP)

**Tasks**:
- [ ] Implement Data Collector Agent using vnstock
- [ ] Create API wrapper for SSI iBoard (web scraping)
- [ ] Implement data fetching for OHLCV
- [ ] Implement foreign trading data collection
- [ ] Add retry logic & error handling
- [ ] Write unit tests for data collection
- [ ] Test data collection for 2020-2024 period

**Deliverables**:
- ✅ Working Data Collector Agent
- ✅ Historical data collected (2020-2024)
- ✅ Unit tests passing (>80% coverage)

**Code Structure**:
```
src/
├── agents/
│   ├── __init__.py
│   ├── data_collector.py
│   └── base_agent.py
├── data_sources/
│   ├── __init__.py
│   ├── vnstock_client.py
│   └── ssi_client.py
└── models/
    ├── __init__.py
    └── market_data.py
```

---

## 📊 Phase 2: Data Processing & Indicators (Tuần 3-5)

### Week 3: Data Processor Agent

**Tasks**:
- [ ] Implement Data Processor Agent
- [ ] Add data cleaning logic (missing values, outliers)
- [ ] Implement HOSE-only filter
- [ ] Add weekly resampling
- [ ] Implement data quality checks
- [ ] Write integration tests
- [ ] Create data quality dashboard

**Deliverables**:
- ✅ Data Processor Agent working
- ✅ Clean data in database
- ✅ Data quality reports

---

### Week 4: Indicator Calculator Agent

**Tasks**:
- [ ] Implement Turnover Rate calculation
- [ ] Implement Turnover_DI, Turnover_FII
- [ ] Implement RoC_FII
- [ ] Implement MA50 calculation
- [ ] Implement ATR & vol_spike
- [ ] Implement price signals (price_above, breakdown, reclaim, fail_rally)
- [ ] Implement higher_low, lower_high detection
- [ ] Implement persistence counting
- [ ] Write comprehensive unit tests

**Deliverables**:
- ✅ All indicators calculated correctly
- ✅ Indicators stored in database
- ✅ Unit tests for all calculations

**Key Functions**:
```python
def calculate_turnover_rate(volume, listed_shares):
    return (volume / listed_shares) * 52 * 100

def calculate_roc_fii(fii_current, fii_previous):
    return ((fii_current - fii_previous) / fii_previous) * 100

def detect_price_signals(df):
    # Implement price_above, breakdown, reclaim, fail_rally
    pass
```

---

### Week 5: Cycle Detection & Decision Engine

**Tasks**:
- [ ] Implement Cycle Detection Agent (detect_phase function)
- [ ] Implement regime classification
- [ ] Implement Decision Engine Agent
- [ ] Implement confidence scoring
- [ ] Implement position sizing logic
- [ ] Add macro veto logic
- [ ] Write integration tests for full pipeline

**Deliverables**:
- ✅ Cycle Detection working
- ✅ Decision Engine generating signals
- ✅ Full pipeline tested end-to-end

---

## 🧪 Phase 3: Backtesting & Validation (Tuần 6-9)

### Week 6-7: Backtest Agent Implementation

**Tasks**:
- [ ] Implement Backtest Agent framework
- [ ] Implement walk-forward validation
- [ ] Implement 5-layer backtest:
  - Layer 1: Threshold validation
  - Layer 2: Volatility filter
  - Layer 3: Persistence filter
  - Layer 4: Cycle detection accuracy
  - Layer 5: Return & risk-adjusted performance
- [ ] Calculate performance metrics (CAGR, Sharpe, Max DD, Calmar)
- [ ] Create backtest visualization

**Deliverables**:
- ✅ Backtest Agent working
- ✅ Performance metrics calculated
- ✅ Backtest reports generated

---

### Week 8: Historical Episode Testing

**Tasks**:
- [ ] Test on COVID Crash (Feb-Mar 2020)
- [ ] Test on 2020 Recovery (Apr-Jun 2020)
- [ ] Test on F0 Euphoria (2020 Q3 - 2021 Q4)
- [ ] Test on 2022 Crash (-43%)
- [ ] Test on 2024 Paradox (FII sell but VNI +40%)
- [ ] Document results for each episode
- [ ] Adjust thresholds if needed

**Deliverables**:
- ✅ Episode test results documented
- ✅ Model validated on historical events

---

### Week 9: Quality Assurance Agent

**Tasks**:
- [ ] Implement QA Agent
- [ ] Add data freshness checks
- [ ] Add signal consistency validation
- [ ] Add anomaly detection
- [ ] Implement automated quality reports
- [ ] Setup monitoring dashboards

**Deliverables**:
- ✅ QA Agent running
- ✅ Quality monitoring in place

---

## 🎨 Phase 4: Frontend & API (Tuần 10-12)

### Week 10: REST API Development

**Tasks**:
- [ ] Setup FastAPI application
- [ ] Create API endpoints:
  - GET /api/market-data (latest data)
  - GET /api/indicators (latest indicators)
  - GET /api/signals (latest signals)
  - GET /api/backtest (backtest results)
  - POST /api/backtest/run (trigger backtest)
- [ ] Add authentication (JWT)
- [ ] Add rate limiting
- [ ] Write API documentation (OpenAPI/Swagger)
- [ ] Add API tests

**Deliverables**:
- ✅ REST API working
- ✅ API documentation complete
- ✅ Authentication implemented

---

### Week 11: Dashboard Development

**Tasks**:
- [ ] Setup React/Next.js project
- [ ] Migrate existing HTML dashboard to React
- [ ] Implement real-time data updates (WebSocket)
- [ ] Create charts (Recharts/TradingView)
- [ ] Implement decision matrix view
- [ ] Add historical data table
- [ ] Add backtest results visualization
- [ ] Responsive design (mobile-friendly)

**Deliverables**:
- ✅ Interactive dashboard working
- ✅ Real-time updates functional
- ✅ Charts displaying correctly

---

### Week 12: Alert & Notification Agent

**Tasks**:
- [ ] Implement Alert Agent
- [ ] Setup email notifications (SendGrid/AWS SES)
- [ ] Setup Telegram bot integration
- [ ] Implement alert rules:
  - Signal changes (ACCUMULATE, REDUCE, EXIT)
  - Regime changes
  - Data quality issues
- [ ] Add user preferences for alerts
- [ ] Test notification delivery

**Deliverables**:
- ✅ Alert system working
- ✅ Notifications being sent
- ✅ User can configure preferences

---

## 🚀 Phase 5: Production Deployment (Tuần 13-14)

### Week 13: Production Setup

**Tasks**:
- [ ] Setup production server (AWS/DigitalOcean/Heroku)
- [ ] Configure production database
- [ ] Setup CI/CD pipeline (GitHub Actions)
- [ ] Configure environment variables
- [ ] Setup SSL certificates
- [ ] Configure backup strategy
- [ ] Setup monitoring (Prometheus + Grafana)
- [ ] Setup logging (ELK stack or CloudWatch)

**Deliverables**:
- ✅ Production environment ready
- ✅ CI/CD pipeline working
- ✅ Monitoring & logging in place

---

### Week 14: Production Testing & Launch

**Tasks**:
- [ ] Run full system test in production
- [ ] Load testing
- [ ] Security audit
- [ ] Performance optimization
- [ ] Create user documentation
- [ ] Create admin documentation
- [ ] Soft launch (limited users)
- [ ] Monitor for issues

**Deliverables**:
- ✅ System live in production
- ✅ Documentation complete
- ✅ Initial users onboarded

---

## 🔧 Phase 6: Optimization & Maintenance (Tuần 15-16)

### Week 15-16: Optimization

**Tasks**:
- [ ] Optimize database queries
- [ ] Add caching where needed
- [ ] Optimize agent execution time
- [ ] Add more comprehensive tests
- [ ] Fix bugs from production
- [ ] Gather user feedback
- [ ] Plan next iteration features

**Deliverables**:
- ✅ System optimized
- ✅ Bugs fixed
- ✅ Roadmap for v2.2

---

## 📋 Project Milestones

| Milestone | Week | Description | Success Criteria |
|-----------|------|-------------|------------------|
| **M1: Foundation** | 2 | Dev environment + Data collection | Historical data collected |
| **M2: Core Logic** | 5 | All indicators + Decision engine | Signals generated correctly |
| **M3: Validation** | 9 | Backtesting complete | Sharpe > 0.8 on test set |
| **M4: User Interface** | 12 | Dashboard + API + Alerts | Users can view signals |
| **M5: Production** | 14 | Live deployment | System running 24/7 |
| **M6: Optimization** | 16 | Performance tuning | <1s response time |

---

## 💰 Budget Breakdown

### Development Phase (FREE)
- vnstock: FREE
- SSI iBoard: FREE (web scraping)
- PostgreSQL: FREE (self-hosted)
- Redis: FREE (self-hosted)

### Production Phase (PAID)
- **Data Source**: WiFeed API (~$50/month)
- **Hosting**: DigitalOcean Droplet (~$20/month)
- **Email**: SendGrid Free tier (100 emails/day)
- **Total**: ~$70/month

### Enterprise Phase (PREMIUM)
- **Data Source**: FiinPro (~$200/month)
- **Hosting**: AWS (~$100/month)
- **Total**: ~$300/month


