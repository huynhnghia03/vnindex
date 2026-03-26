# Kiến Trúc Hệ Thống Turnover Model v2.1

## 📋 Tổng Quan

Hệ thống Turnover Model v2.1 là một nền tảng phân tích định lượng thị trường chứng khoán VNIndex, sử dụng kiến trúc Multi-Agent để tự động hóa toàn bộ quy trình từ thu thập dữ liệu đến ra quyết định giao dịch.

## 🏗️ Kiến Trúc Tổng Thể

```
┌─────────────────────────────────────────────────────────────────┐
│                        PRESENTATION LAYER                        │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐          │
│  │ Web Dashboard│  │  REST API    │  │  WebSocket   │          │
│  │   (React)    │  │  (FastAPI)   │  │  (Real-time) │          │
│  └──────────────┘  └──────────────┘  └──────────────┘          │
└─────────────────────────────────────────────────────────────────┘
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                      ORCHESTRATION LAYER                         │
│  ┌──────────────────────────────────────────────────────────┐   │
│  │         Agent Orchestrator (LangGraph/CrewAI)            │   │
│  │  - Task Scheduling  - Agent Coordination  - Monitoring   │   │
│  └──────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────┘
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                        AGENT LAYER                               │
│  ┌──────────┐ ┌──────────┐ ┌──────────┐ ┌──────────┐           │
│  │  Data    │ │  Data    │ │Indicator │ │ Backtest │           │
│  │Collector │ │Processor │ │Calculator│ │  Agent   │           │
│  │  Agent   │ │  Agent   │ │  Agent   │ │          │           │
│  └──────────┘ └──────────┘ └──────────┘ └──────────┘           │
│  ┌──────────┐ ┌──────────┐ ┌──────────┐ ┌──────────┐           │
│  │ Decision │ │ Quality  │ │  Alert   │ │   UI     │           │
│  │  Engine  │ │Assurance │ │  Agent   │ │  Agent   │           │
│  │  Agent   │ │  Agent   │ │          │ │          │           │
│  └──────────┘ └──────────┘ └──────────┘ └──────────┘           │
└─────────────────────────────────────────────────────────────────┘
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                      BUSINESS LOGIC LAYER                        │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐          │
│  │   Turnover   │  │    Cycle     │  │   Regime     │          │
│  │   Calculator │  │   Detector   │  │  Classifier  │          │
│  └──────────────┘  └──────────────┘  └──────────────┘          │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐          │
│  │  Confidence  │  │   Position   │  │   Signal     │          │
│  │    Scorer    │  │    Sizer     │  │  Validator   │          │
│  └──────────────┘  └──────────────┘  └──────────────┘          │
└─────────────────────────────────────────────────────────────────┘
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                        DATA LAYER                                │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐          │
│  │  PostgreSQL  │  │    Redis     │  │   TimescaleDB│          │
│  │  (Metadata)  │  │   (Cache)    │  │ (Time Series)│          │
│  └──────────────┘  └──────────────┘  └──────────────┘          │
└─────────────────────────────────────────────────────────────────┘
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                      EXTERNAL DATA SOURCES                       │
│  ┌──────────┐ ┌──────────┐ ┌──────────┐ ┌──────────┐           │
│  │  vnstock │ │   SSI    │ │   TCBS   │ │ VNDirect │           │
│  │   API    │ │   API    │ │   API    │ │   API    │           │
│  └──────────┘ └──────────┘ └──────────┘ └──────────┘           │
│  ┌──────────┐ ┌──────────┐ ┌──────────┐                        │
│  │  WiFeed  │ │ FiinPro  │ │ Vietstock│                        │
│  │   API    │ │   API    │ │   API    │                        │
│  └──────────┘ └──────────┘ └──────────┘                        │
└─────────────────────────────────────────────────────────────────┘
```

## 🔧 Technology Stack

### Backend
- **Language**: Python 3.11+
- **Framework**: FastAPI (REST API), WebSocket
- **Agent Framework**: LangGraph / CrewAI
- **Data Processing**: Pandas, NumPy, TA-Lib
- **Async**: asyncio, aiohttp
- **Task Queue**: Celery + Redis
- **Testing**: pytest, pytest-asyncio

### Frontend
- **Framework**: React 18+ / Next.js 14
- **State Management**: Zustand / Redux Toolkit
- **Charts**: Recharts / TradingView Lightweight Charts
- **UI Components**: shadcn/ui, Tailwind CSS
- **Real-time**: Socket.io-client

### Database
- **Primary DB**: PostgreSQL 15+ (metadata, config)
- **Time Series**: TimescaleDB (market data, indicators)
- **Cache**: Redis 7+ (real-time data, session)
- **Message Queue**: RabbitMQ / Redis Streams

### DevOps
- **Containerization**: Docker, Docker Compose
- **Orchestration**: Kubernetes (optional for production)
- **CI/CD**: GitHub Actions
- **Monitoring**: Prometheus + Grafana
- **Logging**: ELK Stack (Elasticsearch, Logstash, Kibana)

## 📊 Data Flow

```
External APIs → Data Collector Agent → Raw Data Storage (TimescaleDB)
                                              ↓
                                    Data Processor Agent
                                              ↓
                                    Cleaned Data Storage
                                              ↓
                                  Indicator Calculator Agent
                                              ↓
                                    Indicators Storage
                                              ↓
                                    Decision Engine Agent
                                              ↓
                                  Signals & Actions Storage
                                              ↓
                                        UI Agent
                                              ↓
                                    Web Dashboard Display
```

## 🔐 Security & Compliance

- **API Authentication**: JWT tokens, API keys rotation
- **Data Encryption**: TLS 1.3 for transit, AES-256 for at rest
- **Rate Limiting**: Per-user, per-endpoint limits
- **Audit Logging**: All trading decisions logged
- **Backup**: Daily automated backups with 30-day retention

## 📈 Scalability Considerations

- **Horizontal Scaling**: Stateless agents can scale independently
- **Caching Strategy**: Multi-level caching (Redis, CDN)
- **Database Partitioning**: Time-based partitioning for historical data
- **Load Balancing**: NGINX for API endpoints
- **Async Processing**: Non-blocking I/O for data collection

