# 🚀 Getting Started - Turnover Model v2.1

## Hướng Dẫn Bắt Đầu Nhanh

Tài liệu này sẽ hướng dẫn bạn từng bước để triển khai dự án Turnover Model v2.1 từ đầu.

---

## 📋 Bước 1: Chuẩn Bị Môi Trường

### 1.1 Yêu Cầu Hệ Thống

- **OS**: Windows 10+, macOS 10.15+, hoặc Linux (Ubuntu 20.04+)
- **RAM**: Tối thiểu 8GB (khuyến nghị 16GB)
- **Disk**: 20GB trống
- **Internet**: Kết nối ổn định để tải dữ liệu

### 1.2 Cài Đặt Phần Mềm

#### Python 3.11+
```bash
# Windows: Download từ python.org
# macOS:
brew install python@3.11

# Linux:
sudo apt update
sudo apt install python3.11 python3.11-venv python3-pip
```

#### Docker & Docker Compose
```bash
# Windows/macOS: Download Docker Desktop từ docker.com

# Linux:
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh
sudo apt install docker-compose
```

#### Git
```bash
# Windows: Download từ git-scm.com
# macOS:
brew install git

# Linux:
sudo apt install git
```

---

## 📦 Bước 2: Clone & Setup Project

### 2.1 Clone Repository

```bash
# Clone project
git clone https://github.com/yourusername/turnover-model-v21.git
cd turnover-model-v21

# Hoặc nếu bạn đang bắt đầu từ đầu:
mkdir turnover-model-v21
cd turnover-model-v21
git init
```

### 2.2 Tạo Virtual Environment

```bash
# Tạo virtual environment
python -m venv venv

# Activate
# Windows:
venv\Scripts\activate

# macOS/Linux:
source venv/bin/activate
```

### 2.3 Cài Đặt Dependencies

```bash
# Upgrade pip
pip install --upgrade pip

# Install dependencies
pip install -r requirements.txt

# Nếu chưa có requirements.txt, tạo file với nội dung:
# fastapi==0.104.1
# uvicorn[standard]==0.24.0
# sqlalchemy==2.0.23
# psycopg2-binary==2.9.9
# pandas==2.1.3
# numpy==1.26.2
# ta-lib==0.4.28
# redis==5.0.1
# celery==5.3.4
# pytest==7.4.3
# pytest-asyncio==0.21.1
# pytest-cov==4.1.0
# vnstock3==0.1.1
# requests==2.31.0
# python-dotenv==1.0.0
# pydantic==2.5.0
# alembic==1.12.1
```

---

## 🗄️ Bước 3: Setup Database

### 3.1 Start Docker Services

Tạo file `docker-compose.yml`:

```yaml
version: '3.8'

services:
  postgres:
    image: timescale/timescaledb:latest-pg15
    container_name: turnover_db
    environment:
      POSTGRES_USER: postgres
      POSTGRES_PASSWORD: postgres
      POSTGRES_DB: turnover_db
    ports:
      - "5432:5432"
    volumes:
      - postgres_data:/var/lib/postgresql/data
    restart: unless-stopped

  redis:
    image: redis:7-alpine
    container_name: turnover_redis
    ports:
      - "6379:6379"
    volumes:
      - redis_data:/data
    restart: unless-stopped

volumes:
  postgres_data:
  redis_data:
```

Khởi động services:

```bash
docker-compose up -d

# Kiểm tra services đang chạy
docker-compose ps
```

### 3.2 Initialize Database Schema

```bash
# Copy DATABASE_SCHEMA.sql vào container
docker cp DATABASE_SCHEMA.sql turnover_db:/tmp/

# Execute schema
docker exec -it turnover_db psql -U postgres -d turnover_db -f /tmp/DATABASE_SCHEMA.sql

# Hoặc từ host (nếu có psql):
psql -h localhost -U postgres -d turnover_db -f DATABASE_SCHEMA.sql
```

---

## ⚙️ Bước 4: Configuration

### 4.1 Tạo File .env

```bash
# Copy template
cp .env.example .env
```

Nội dung file `.env`:

```env
# Database
DATABASE_URL=postgresql://postgres:postgres@localhost:5432/turnover_db
REDIS_URL=redis://localhost:6379/0

# API Keys (để trống nếu dùng FREE tier)
VNSTOCK_API_KEY=
SSI_API_KEY=
TCBS_API_KEY=
WIFEED_API_KEY=
FIINPRO_API_KEY=

# Data Source Mode
DATA_SOURCE_MODE=free  # free, production, enterprise

# Application
APP_ENV=development
LOG_LEVEL=INFO
SECRET_KEY=your-secret-key-here

# Alert Settings
ENABLE_EMAIL_ALERTS=false
ENABLE_TELEGRAM_ALERTS=false
TELEGRAM_BOT_TOKEN=
TELEGRAM_CHAT_ID=

# Backtest Settings
BACKTEST_START_DATE=2020-01-01
BACKTEST_END_DATE=2024-12-31
```

---

## 🧪 Bước 5: Test Installation

### 5.1 Test Database Connection

```bash
python -c "
from sqlalchemy import create_engine
engine = create_engine('postgresql://postgres:postgres@localhost:5432/turnover_db')
conn = engine.connect()
print('✅ Database connection successful!')
conn.close()
"
```

### 5.2 Test vnstock

```bash
python -c "
from vnstock3 import Vnstock
stock = Vnstock().stock(symbol='VNM', source='VCI')
print('✅ vnstock working!')
"
```

### 5.3 Run Tests

```bash
# Run all tests
pytest

# Run with coverage
pytest --cov=src --cov-report=html

# Open coverage report
# Windows: start htmlcov/index.html
# macOS: open htmlcov/index.html
# Linux: xdg-open htmlcov/index.html
```

---

## 📊 Bước 6: Collect Initial Data

### 6.1 Run Data Collector

```bash
# Collect historical data (2020-2024)
python -m src.agents.data_collector \
    --start 2020-01-01 \
    --end 2024-12-31 \
    --symbol VNINDEX

# Hoặc tạo script đơn giản:
# scripts/collect_historical_data.py
```

### 6.2 Verify Data

```bash
# Check data in database
docker exec -it turnover_db psql -U postgres -d turnover_db -c "
SELECT COUNT(*) as total_records, 
       MIN(timestamp) as earliest, 
       MAX(timestamp) as latest 
FROM raw_market_data;
"
```

---

## 🚀 Bước 7: Start Application

### 7.1 Start API Server

```bash
# Development mode
uvicorn src.api.main:app --reload --host 0.0.0.0 --port 8000

# Production mode
uvicorn src.api.main:app --host 0.0.0.0 --port 8000 --workers 4
```

### 7.2 Test API

```bash
# Health check
curl http://localhost:8000/health

# Get latest market data
curl http://localhost:8000/api/market-data/latest

# Get latest signal
curl http://localhost:8000/api/signals/latest
```

### 7.3 Start Dashboard

```bash
cd frontend
npm install
npm run dev

# Dashboard sẽ chạy tại http://localhost:3000
```

---

## 🎯 Bước 8: Run First Backtest

```bash
# Run backtest
python -m src.agents.backtest_agent \
    --start 2020-01-01 \
    --end 2024-12-31 \
    --output backtest_results.json

# View results
cat backtest_results.json | jq .
```

---

## ✅ Checklist Hoàn Thành

- [ ] Python 3.11+ installed
- [ ] Docker & Docker Compose installed
- [ ] Project cloned
- [ ] Virtual environment created
- [ ] Dependencies installed
- [ ] Docker services running
- [ ] Database schema initialized
- [ ] .env file configured
- [ ] Database connection tested
- [ ] vnstock tested
- [ ] Historical data collected
- [ ] API server running
- [ ] Dashboard running
- [ ] First backtest completed

---

## 🆘 Troubleshooting

### Database Connection Error

```bash
# Check if PostgreSQL is running
docker-compose ps

# Restart services
docker-compose restart

# Check logs
docker-compose logs postgres
```

### vnstock Import Error

```bash
# Reinstall vnstock
pip uninstall vnstock vnstock3
pip install vnstock3
```

### Port Already in Use

```bash
# Find process using port 8000
# Windows:
netstat -ano | findstr :8000

# macOS/Linux:
lsof -i :8000

# Kill process
# Windows:
taskkill /PID <PID> /F

# macOS/Linux:
kill -9 <PID>
```

---

## 📚 Next Steps

1. **Đọc Documentation**: Xem [PROJECT_SUMMARY.md](PROJECT_SUMMARY.md)
2. **Hiểu Architecture**: Xem [SYSTEM_ARCHITECTURE.md](SYSTEM_ARCHITECTURE.md)
3. **Implement Agents**: Theo [IMPLEMENTATION_ROADMAP.md](IMPLEMENTATION_ROADMAP.md)
4. **Write Tests**: Theo [TESTING_STRATEGY.md](TESTING_STRATEGY.md)

---

**Chúc bạn thành công! 🎉**

