# 📁 Project Structure - Turnover Model v2.1

## Directory Layout

```
turnover-model-v21/
│
├── 📄 README.md                          # Main documentation
├── 📄 PROJECT_SUMMARY.md                 # Executive summary
├── 📄 SYSTEM_ARCHITECTURE.md             # System architecture
├── 📄 MULTI_AGENT_DESIGN.md              # Agent specifications
├── 📄 API_DATA_SOURCES.md                # Data source documentation
├── 📄 IMPLEMENTATION_ROADMAP.md          # Implementation timeline
├── 📄 TESTING_STRATEGY.md                # Testing approach
├── 📄 DATABASE_SCHEMA.sql                # Database schema
├── 📄 .env.example                       # Environment variables template
├── 📄 .gitignore                         # Git ignore rules
├── 📄 requirements.txt                   # Python dependencies
├── 📄 docker-compose.yml                 # Docker services
├── 📄 pytest.ini                         # Pytest configuration
│
├── 📂 src/                               # Source code
│   ├── 📄 __init__.py
│   ├── 📄 main.py                        # Application entry point
│   ├── 📄 config.py                      # Configuration management
│   │
│   ├── 📂 agents/                        # Multi-Agent System
│   │   ├── 📄 __init__.py
│   │   ├── 📄 base_agent.py              # Base agent class
│   │   ├── 📄 data_collector.py          # Data Collector Agent
│   │   ├── 📄 data_processor.py          # Data Processor Agent
│   │   ├── 📄 indicator_calculator.py    # Indicator Calculator Agent
│   │   ├── 📄 cycle_detection.py         # Cycle Detection Agent
│   │   ├── 📄 decision_engine.py         # Decision Engine Agent
│   │   ├── 📄 backtest_agent.py          # Backtest Agent
│   │   ├── 📄 quality_assurance.py       # QA Agent
│   │   └── 📄 alert_agent.py             # Alert Agent
│   │
│   ├── 📂 data_sources/                  # External API clients
│   │   ├── 📄 __init__.py
│   │   ├── 📄 vnstock_client.py          # vnstock wrapper
│   │   ├── 📄 ssi_client.py              # SSI iBoard client
│   │   ├── 📄 tcbs_client.py             # TCBS client
│   │   ├── 📄 wifeed_client.py           # WiFeed API client
│   │   └── 📄 base_client.py             # Base API client
│   │
│   ├── 📂 models/                        # Data models (SQLAlchemy)
│   │   ├── 📄 __init__.py
│   │   ├── 📄 market_data.py             # Market data models
│   │   ├── 📄 indicators.py              # Indicator models
│   │   ├── 📄 signals.py                 # Trading signal models
│   │   ├── 📄 backtest.py                # Backtest result models
│   │   └── 📄 logs.py                    # Log models
│   │
│   ├── 📂 business_logic/                # Core business logic
│   │   ├── 📄 __init__.py
│   │   ├── 📄 turnover_calculator.py     # Turnover calculations
│   │   ├── 📄 cycle_detector.py          # Cycle detection logic
│   │   ├── 📄 regime_classifier.py       # Regime classification
│   │   ├── 📄 confidence_scorer.py       # Confidence scoring
│   │   ├── 📄 position_sizer.py          # Position sizing
│   │   └── 📄 signal_validator.py        # Signal validation
│   │
│   ├── 📂 api/                           # FastAPI application
│   │   ├── 📄 __init__.py
│   │   ├── 📄 main.py                    # FastAPI app
│   │   ├── 📄 dependencies.py            # API dependencies
│   │   ├── 📂 routes/
│   │   │   ├── 📄 __init__.py
│   │   │   ├── 📄 market_data.py         # Market data endpoints
│   │   │   ├── 📄 indicators.py          # Indicator endpoints
│   │   │   ├── 📄 signals.py             # Signal endpoints
│   │   │   ├── 📄 backtest.py            # Backtest endpoints
│   │   │   └── 📄 health.py              # Health check
│   │   └── 📂 schemas/
│   │       ├── 📄 __init__.py
│   │       ├── 📄 market_data.py         # Pydantic schemas
│   │       ├── 📄 indicators.py
│   │       └── 📄 signals.py
│   │
│   ├── 📂 database/                      # Database utilities
│   │   ├── 📄 __init__.py
│   │   ├── 📄 connection.py              # DB connection
│   │   ├── 📄 session.py                 # Session management
│   │   └── 📄 migrations/                # Alembic migrations
│   │
│   ├── 📂 orchestrator/                  # Agent orchestration
│   │   ├── 📄 __init__.py
│   │   ├── 📄 orchestrator.py            # Main orchestrator
│   │   ├── 📄 scheduler.py               # Task scheduler
│   │   └── 📄 message_queue.py           # Message queue handler
│   │
│   └── 📂 utils/                         # Utility functions
│       ├── 📄 __init__.py
│       ├── 📄 logger.py                  # Logging setup
│       ├── 📄 validators.py              # Data validators
│       ├── 📄 helpers.py                 # Helper functions
│       └── 📄 constants.py               # Constants
│
├── 📂 tests/                             # Test suite
│   ├── 📄 __init__.py
│   ├── 📄 conftest.py                    # Pytest fixtures
│   │
│   ├── 📂 agents/                        # Agent tests
│   │   ├── 📄 test_data_collector.py
│   │   ├── 📄 test_data_processor.py
│   │   ├── 📄 test_indicator_calculator.py
│   │   ├── 📄 test_cycle_detection.py
│   │   ├── 📄 test_decision_engine.py
│   │   ├── 📄 test_backtest_agent.py
│   │   ├── 📄 test_quality_assurance.py
│   │   └── 📄 test_alert_agent.py
│   │
│   ├── 📂 integration/                   # Integration tests
│   │   ├── 📄 test_full_pipeline.py
│   │   └── 📄 test_api_integration.py
│   │
│   ├── 📂 backtest/                      # Backtest validation
│   │   ├── 📄 test_backtest_framework.py
│   │   └── 📄 test_episode_tests.py
│   │
│   └── 📂 quality/                       # Data quality tests
│       ├── 📄 test_data_quality.py
│       └── 📄 test_validators.py
│
├── 📂 frontend/                          # React Dashboard
│   ├── 📄 package.json
│   ├── 📄 next.config.js
│   ├── 📂 src/
│   │   ├── 📂 components/
│   │   │   ├── 📄 Dashboard.tsx
│   │   │   ├── 📄 Charts.tsx
│   │   │   ├── 📄 DecisionMatrix.tsx
│   │   │   └── 📄 HistoryTable.tsx
│   │   ├── 📂 pages/
│   │   │   ├── 📄 index.tsx
│   │   │   └── 📄 backtest.tsx
│   │   └── 📂 utils/
│   │       ├── 📄 api.ts
│   │       └── 📄 websocket.ts
│   └── 📂 public/
│
├── 📂 scripts/                           # Utility scripts
│   ├── 📄 setup_database.sh              # Database setup
│   ├── 📄 collect_historical_data.py     # Data collection script
│   ├── 📄 run_backtest.py                # Backtest runner
│   └── 📄 deploy.sh                      # Deployment script
│
├── 📂 data/                              # Data storage (gitignored)
│   ├── 📂 raw/                           # Raw data
│   ├── 📂 processed/                     # Processed data
│   └── 📂 backtest_results/              # Backtest outputs
│
├── 📂 logs/                              # Application logs (gitignored)
│   ├── 📄 app.log
│   ├── 📄 agents.log
│   └── 📄 errors.log
│
├── 📂 docs/                              # Additional documentation
│   ├── 📄 API_REFERENCE.md               # API documentation
│   ├── 📄 DEPLOYMENT.md                  # Deployment guide
│   └── 📄 TROUBLESHOOTING.md             # Common issues
│
└── 📂 .github/                           # GitHub specific
    ├── 📂 workflows/
    │   ├── 📄 test.yml                   # CI/CD for tests
    │   └── 📄 deploy.yml                 # CI/CD for deployment
    └── 📄 ISSUE_TEMPLATE.md
```

## Key Files Description

### Configuration Files

- **`.env.example`**: Template for environment variables (API keys, DB credentials)
- **`requirements.txt`**: Python package dependencies
- **`docker-compose.yml`**: Docker services (PostgreSQL, Redis, TimescaleDB)
- **`pytest.ini`**: Pytest configuration and markers

### Source Code (`src/`)

- **`main.py`**: Application entry point, starts orchestrator
- **`config.py`**: Centralized configuration management
- **`agents/`**: 8 specialized agents
- **`data_sources/`**: API clients for external data sources
- **`models/`**: SQLAlchemy ORM models
- **`business_logic/`**: Core calculation and decision logic
- **`api/`**: FastAPI REST API and WebSocket
- **`orchestrator/`**: Agent coordination and scheduling

### Tests (`tests/`)

- **`conftest.py`**: Shared pytest fixtures
- **`agents/`**: Unit tests for each agent
- **`integration/`**: End-to-end pipeline tests
- **`backtest/`**: Backtest validation tests
- **`quality/`**: Data quality tests

### Frontend (`frontend/`)

- React/Next.js dashboard
- Real-time charts and visualizations
- WebSocket integration for live updates

### Scripts (`scripts/`)

- Database setup and migration scripts
- Data collection utilities
- Backtest runners
- Deployment automation

## File Naming Conventions

- **Python files**: `snake_case.py`
- **Classes**: `PascalCase`
- **Functions**: `snake_case()`
- **Constants**: `UPPER_SNAKE_CASE`
- **Test files**: `test_*.py`

## Import Structure

```python
# Standard library
import os
from datetime import datetime

# Third-party
import pandas as pd
from fastapi import FastAPI

# Local application
from src.agents.base_agent import BaseAgent
from src.models.market_data import MarketData
from src.utils.logger import get_logger
```


