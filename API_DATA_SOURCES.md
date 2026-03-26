# API & Data Sources - Turnover Model v2.1

## 📊 Đánh Giá Các Nguồn Dữ Liệu

### Tóm Tắt So Sánh

| Nguồn | DI% | FII% | OHLCV | Cost | Ease of Use | Recommendation |
|-------|-----|------|-------|------|-------------|----------------|
| **vnstock** | ⚠️ Indirect | ⚠️ Indirect | ✅ Excellent | 🟢 FREE | 🟢 Very Easy | **Best for MVP** |
| **SSI iBoard** | ✅ Good | ✅ Good | ✅ Good | 🟢 FREE | 🟡 Medium | Good backup |
| **TCBS** | ⚠️ Limited | ⚠️ Limited | ✅ Good | 🟢 FREE | 🟢 Easy | Good for OHLCV |
| **VNDirect** | ✅ Good | ✅ Good | ✅ Good | 🟡 Paid | 🟡 Medium | Enterprise option |
| **WiFeed** | ✅ Excellent | ✅ Excellent | ✅ Excellent | 🟡 ~$50/mo | 🟢 Easy | **Best for Production** |
| **FiinPro** | ✅ Best | ✅ Best | ✅ Best | 🔴 ~$200/mo | 🟡 Medium | Best accuracy |

## 🎯 Recommended Strategy

### Phase 1: MVP Development (FREE)
**Primary**: vnstock + SSI iBoard
- vnstock for OHLCV, volume, market cap
- SSI iBoard for foreign trading data
- Manual calculation for DI% (100% - FII% - Proprietary%)

### Phase 2: Production (PAID)
**Primary**: WiFeed API
- Complete DI%/FII% data
- Clean, normalized data
- Reliable API with good documentation
- Cost-effective (~$50/month)

### Phase 3: Enterprise (PREMIUM)
**Primary**: FiinPro
- Highest accuracy
- Most detailed breakdown
- Professional support
- Cost: ~$200/month

---

## 📚 Detailed API Documentation

### 1. vnstock (FREE) ⭐ Recommended for MVP

**Installation**:
```bash
pip install vnstock3
```

**Key Features**:
- Open-source Python library
- Data from SSI, VND, TCBS
- OHLCV historical data
- Market statistics
- No API key required (for basic features)

**Usage Example**:
```python
from vnstock3 import Vnstock

# Initialize
stock = Vnstock().stock(symbol='VNINDEX', source='VCI')

# Get historical data (weekly)
df = stock.quote.history(
    start='2020-01-01',
    end='2024-12-31',
    interval='1W'  # Weekly data
)

# Get market statistics
market_stats = stock.trading.price_depth(symbol='VNINDEX')
```

**Data Available**:
- ✅ OHLCV (Open, High, Low, Close, Volume)
- ✅ Market capitalization
- ✅ Listed shares
- ⚠️ FII data (indirect, need to calculate)
- ❌ Direct DI% breakdown

**Limitations**:
- Rate limits on free tier
- DI%/FII% need manual calculation
- May have occasional data gaps

**Documentation**: https://docs.vnstock.site/

---

### 2. SSI iBoard API (FREE)

**Access**: https://iboard.ssi.com.vn/

**Key Features**:
- Real-time market data
- Foreign trading statistics
- Proprietary trading data
- Free access via web scraping or unofficial API

**Usage Example** (Web Scraping):
```python
import requests
import pandas as pd

def get_ssi_foreign_data(symbol='VNINDEX'):
    url = 'https://iboard.ssi.com.vn/dchart/api/1.1/defaultAllIndex'
    headers = {'User-Agent': 'Mozilla/5.0'}
    
    response = requests.get(url, headers=headers)
    data = response.json()
    
    # Parse foreign trading data
    foreign_buy = data['foreignBuy']
    foreign_sell = data['foreignSell']
    
    return {
        'foreign_buy': foreign_buy,
        'foreign_sell': foreign_sell,
        'foreign_net': foreign_buy - foreign_sell
    }
```

**Data Available**:
- ✅ Foreign buy/sell volume & value
- ✅ Proprietary trading
- ✅ Real-time market data
- ⚠️ Requires web scraping (no official API)

**Limitations**:
- No official API documentation
- May break if website structure changes
- Rate limiting

---

### 3. TCBS API (FREE)

**Key Features**:
- Used by vnstock library
- Good OHLCV data
- Market overview

**Usage** (via vnstock):
```python
from vnstock3 import Vnstock

stock = Vnstock().stock(symbol='VNM', source='TCBS')
df = stock.quote.history(start='2020-01-01', end='2024-12-31')
```

**Data Available**:
- ✅ OHLCV
- ✅ Volume
- ⚠️ Limited foreign trading data

---

### 4. WiFeed API (PAID - ~$50/month) ⭐ Recommended for Production

**Website**: https://wifeed.vn/

**Key Features**:
- Professional-grade API
- Clean, normalized data
- DI%, FII%, Proprietary% breakdown
- Historical data back to 2015
- JSON REST API
- Good documentation

**Pricing**:
- Basic Plan: ~500,000 VND/month (~$20)
- Pro Plan: ~1,200,000 VND/month (~$50)
- Enterprise: Custom pricing

**API Endpoints** (Example):
```python
import requests

API_KEY = 'your_api_key'
BASE_URL = 'https://api.wifeed.vn/api/v1'

# Get market data
def get_market_data(symbol='VNINDEX', from_date='2024-01-01'):
    url = f'{BASE_URL}/market/historical'
    headers = {'Authorization': f'Bearer {API_KEY}'}
    params = {
        'symbol': symbol,
        'from': from_date,
        'resolution': 'W'  # Weekly
    }
    
    response = requests.get(url, headers=headers, params=params)
    return response.json()

# Get investor breakdown
def get_investor_breakdown(symbol='VNINDEX', date='2024-12-31'):
    url = f'{BASE_URL}/market/investor-breakdown'
    headers = {'Authorization': f'Bearer {API_KEY}'}
    params = {'symbol': symbol, 'date': date}
    
    response = requests.get(url, headers=headers, params=params)
    data = response.json()
    
    return {
        'di_pct': data['domestic_individual_pct'],
        'fii_pct': data['foreign_institutional_pct'],
        'proprietary_pct': data['proprietary_pct']
    }
```

**Data Available**:
- ✅ Complete DI%, FII%, Proprietary%
- ✅ OHLCV
- ✅ Volume breakdown by investor type
- ✅ Historical data
- ✅ Real-time updates

---

### 5. FiinPro (PAID - ~$200/month)

**Website**: https://fiinpro.com/

**Key Features**:
- Most accurate and detailed data
- Institutional-grade
- Country-level FII breakdown
- Professional support

**Pricing**:
- Professional: ~5,000,000 VND/month (~$200)
- Enterprise: Custom

**Data Available**:
- ✅ Most detailed DI/FII breakdown
- ✅ Country-level foreign investor data
- ✅ Fund-level tracking
- ✅ Complete historical data
- ✅ API + Desktop application

---

## 🔧 Implementation Plan

### Data Collection Strategy

```python
# Primary: vnstock + SSI (FREE for MVP)
# Fallback: TCBS
# Production: WiFeed

class DataCollector:
    def __init__(self, mode='free'):
        self.mode = mode
        
    def get_weekly_data(self, start_date, end_date):
        if self.mode == 'free':
            return self._get_vnstock_data(start_date, end_date)
        elif self.mode == 'production':
            return self._get_wifeed_data(start_date, end_date)
        elif self.mode == 'enterprise':
            return self._get_fiinpro_data(start_date, end_date)
    
    def _get_vnstock_data(self, start, end):
        # Implementation using vnstock
        pass
    
    def _get_wifeed_data(self, start, end):
        # Implementation using WiFeed API
        pass
```

### Data Fields Required

```python
required_fields = {
    'date': 'datetime',
    'open': 'float',
    'high': 'float',
    'low': 'float',
    'close': 'float',
    'volume': 'int64',
    'listed_shares': 'int64',
    'di_pct': 'float',  # Domestic Individual %
    'fii_pct': 'float',  # Foreign Institutional %
    'proprietary_pct': 'float',  # Proprietary %
    'foreign_net_value': 'float',  # Net buy/sell value
}
```


