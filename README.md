# 📊 Turnover Model v2.1 - VNIndex Trading System

> **Hệ thống phân tích định lượng thị trường chứng khoán VNIndex sử dụng Multi-Agent Architecture**

[![Python](https://img.shields.io/badge/Python-3.11+-blue.svg)](https://www.python.org/)
[![FastAPI](https://img.shields.io/badge/FastAPI-0.104+-green.svg)](https://fastapi.tiangolo.com/)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-15+-blue.svg)](https://www.postgresql.org/)
[![License](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

## 🎯 Tổng Quan

Turnover Model v2.1 là một hệ thống tự động phân tích thị trường VNIndex dựa trên **hành vi dòng tiền** (money flow) để đưa ra các quyết định giao dịch:

- **ACCUMULATE** (Tích lũy: 70-90% AUM)
- **HOLD** (Giữ vị thế: 50-70% AUM)
- **REDUCE** (Giảm: 30-50% AUM)
- **EXIT** (Thoát: 0-20% AUM)

### ✨ Điểm Nổi Bật

- 🤖 **8 Agents chuyên biệt** làm việc tự động
- 📊 **Multi-factor analysis**: DI%, FII%, Price, Volatility, Persistence
- 🔄 **5 Market Cycles**: Accumulation → Expansion → Euphoria → Distribution → Collapse
- 🧪 **Comprehensive Backtesting**: 5-layer validation framework
- 📈 **Real-time Dashboard**: Interactive visualization
- 🔔 **Smart Alerts**: Email, Telegram, Push notifications
- ✅ **Quality Assurance**: Automated data validation

---

## 🏗️ Kiến Trúc Hệ Thống

```
External APIs → Data Collector → Data Processor → Indicator Calculator
                                                          ↓
User Dashboard ← Alert Agent ← Decision Engine ← Cycle Detection
                      ↓
                 Database (PostgreSQL + TimescaleDB + Redis)
```

**Chi tiết**: Xem [SYSTEM_ARCHITECTURE.md](SYSTEM_ARCHITECTURE.md)

---

## 🚀 Quick Start

### Prerequisites

- Python 3.11+
- Docker & Docker Compose
- PostgreSQL 15+ (hoặc dùng Docker)
- Redis 7+ (hoặc dùng Docker)

### Installation

```bash
# 1. Clone repository
git clone https://github.com/yourusername/turnover-model-v21.git
cd turnover-model-v21

# 2. Create virtual environment
python -m venv venv
source venv/bin/activate  # Windows: venv\Scripts\activate

# 3. Install dependencies
pip install -r requirements.txt

# 4. Start database services
docker-compose up -d

# 5. Initialize database
psql -U postgres -d turnover_db -f DATABASE_SCHEMA.sql

# 6. Configure environment
cp .env.example .env
# Edit .env with your API keys

# 7. Run tests
pytest

# 8. Start the application
python -m src.main
```

### First Run

```bash
# Collect historical data (2020-2024)
python -m src.agents.data_collector --start 2020-01-01 --end 2024-12-31

# Run backtest
python -m src.agents.backtest_agent --start 2020-01-01 --end 2024-12-31

# Start API server
uvicorn src.api.main:app --reload

# Start dashboard (in another terminal)
cd frontend
npm install
npm run dev
```

---

## 📚 Documentation

| Document | Description |
|----------|-------------|
| [PROJECT_SUMMARY.md](PROJECT_SUMMARY.md) | Tổng quan dự án |
| [SYSTEM_ARCHITECTURE.md](SYSTEM_ARCHITECTURE.md) | Kiến trúc hệ thống |
| [MULTI_AGENT_DESIGN.md](MULTI_AGENT_DESIGN.md) | Thiết kế 8 agents |
| [API_DATA_SOURCES.md](API_DATA_SOURCES.md) | Nguồn dữ liệu & APIs |
| [DATABASE_SCHEMA.sql](DATABASE_SCHEMA.sql) | Database schema |
| [IMPLEMENTATION_ROADMAP.md](IMPLEMENTATION_ROADMAP.md) | Lộ trình triển khai |
| [TESTING_STRATEGY.md](TESTING_STRATEGY.md) | Chiến lược testing |

---

## 🤖 Multi-Agent System

### 8 Agents Chuyên Biệt

1. **Data Collector Agent** - Thu thập dữ liệu từ vnstock, SSI, TCBS
2. **Data Processor Agent** - Làm sạch và validate dữ liệu
3. **Indicator Calculator Agent** - Tính toán Turnover, RoC_FII, MA50, ATR
4. **Cycle Detection Agent** - Xác định giai đoạn thị trường
5. **Decision Engine Agent** - Ra quyết định giao dịch
6. **Backtest Agent** - Kiểm chứng hiệu quả mô hình
7. **Quality Assurance Agent** - Giám sát chất lượng dữ liệu
8. **Alert Agent** - Gửi thông báo cho users

**Chi tiết**: Xem [MULTI_AGENT_DESIGN.md](MULTI_AGENT_DESIGN.md)

---

## 📊 Data Sources

### Recommended Setup

**Development (FREE)**:
- Primary: vnstock (FREE)
- Backup: SSI iBoard (FREE)

**Production ($70/month)**:
- Primary: WiFeed API ($50/month)
- Hosting: DigitalOcean ($20/month)

**Enterprise ($300/month)**:
- Primary: FiinPro ($200/month)
- Hosting: AWS ($100/month)

**Chi tiết**: Xem [API_DATA_SOURCES.md](API_DATA_SOURCES.md)

---

## 🧪 Testing

```bash
# Run all tests
pytest

# Run with coverage
pytest --cov=src --cov-report=html

# Run specific test suite
pytest tests/agents/test_indicator_calculator.py

# Run integration tests
pytest -m integration

# Run backtest validation
pytest -m backtest
```

**Target**: >80% code coverage

**Chi tiết**: Xem [TESTING_STRATEGY.md](TESTING_STRATEGY.md)

---

## 📅 Roadmap

| Phase | Timeline | Status |
|-------|----------|--------|
| Phase 1: Foundation | Week 1-2 | 🔄 In Progress |
| Phase 2: Core Logic | Week 3-5 | ⏳ Planned |
| Phase 3: Backtesting | Week 6-9 | ⏳ Planned |
| Phase 4: UI & API | Week 10-12 | ⏳ Planned |
| Phase 5: Production | Week 13-14 | ⏳ Planned |
| Phase 6: Optimization | Week 15-16 | ⏳ Planned |

**Total**: 12-16 weeks (3-4 months)

**Chi tiết**: Xem [IMPLEMENTATION_ROADMAP.md](IMPLEMENTATION_ROADMAP.md)

---

## 💰 Cost

- **Development**: $0/month (FREE tier)
- **Production**: ~$70/month
- **Enterprise**: ~$300/month

---

## 🤝 Contributing

Contributions are welcome! Please read [CONTRIBUTING.md](CONTRIBUTING.md) first.

---

## 📄 License

This project is licensed under the MIT License - see [LICENSE](LICENSE) file.

---

## 📞 Support

- **Documentation**: See files in this repository
- **Issues**: [GitHub Issues](https://github.com/yourusername/turnover-model-v21/issues)
- **Discussions**: [GitHub Discussions](https://github.com/yourusername/turnover-model-v21/discussions)

---

## 🙏 Acknowledgments

- vnstock library for Vietnam stock market data
- FastAPI for the excellent web framework
- TimescaleDB for time-series optimization

---

**Made with ❤️ for Vietnam Stock Market Investors**

