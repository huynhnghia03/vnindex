# Testing Strategy - Turnover Model v2.1

## 🎯 Testing Philosophy

**Goal**: Đảm bảo hệ thống hoạt động chính xác, đáng tin cậy và không có lookahead bias.

**Coverage Target**: >80% cho tất cả components

**Testing Pyramid**:
```
        /\
       /  \  E2E Tests (10%)
      /____\
     /      \  Integration Tests (30%)
    /________\
   /          \  Unit Tests (60%)
  /__________\
```

---

## 🧪 1. Unit Testing

### 1.1 Data Collection Tests

**File**: `tests/agents/test_data_collector.py`

```python
import pytest
from src.agents.data_collector import DataCollectorAgent
from datetime import datetime

class TestDataCollector:
    
    def test_vnstock_connection(self):
        """Test vnstock API connection"""
        agent = DataCollectorAgent(source='vnstock')
        assert agent.test_connection() == True
    
    def test_fetch_ohlcv_data(self):
        """Test OHLCV data fetching"""
        agent = DataCollectorAgent()
        data = agent.fetch_ohlcv(
            symbol='VNINDEX',
            start='2024-01-01',
            end='2024-01-31'
        )
        assert data is not None
        assert len(data) > 0
        assert 'close' in data.columns
        assert 'volume' in data.columns
    
    def test_fetch_foreign_trading_data(self):
        """Test foreign trading data"""
        agent = DataCollectorAgent()
        data = agent.fetch_foreign_trading(
            symbol='VNINDEX',
            date='2024-01-15'
        )
        assert 'fii_pct' in data
        assert 0 <= data['fii_pct'] <= 100
    
    def test_retry_on_failure(self):
        """Test retry logic on API failure"""
        agent = DataCollectorAgent()
        # Mock API failure
        with pytest.raises(Exception):
            agent.fetch_with_retry(max_retries=3)
```

---

### 1.2 Indicator Calculation Tests

**File**: `tests/agents/test_indicator_calculator.py`

```python
import pytest
import pandas as pd
import numpy as np
from src.agents.indicator_calculator import IndicatorCalculatorAgent

class TestIndicatorCalculator:
    
    @pytest.fixture
    def sample_data(self):
        """Create sample market data"""
        return pd.DataFrame({
            'close': [1200, 1210, 1220, 1215, 1225],
            'high': [1205, 1215, 1225, 1220, 1230],
            'low': [1195, 1205, 1215, 1210, 1220],
            'volume': [1000000, 1100000, 1200000, 1150000, 1300000],
            'listed_shares': [45000000000] * 5,
            'di_pct': [85, 86, 87, 86, 85],
            'fii_pct': [15, 14, 13, 14, 15]
        })
    
    def test_turnover_rate_calculation(self, sample_data):
        """Test Turnover Rate calculation"""
        agent = IndicatorCalculatorAgent()
        tr = agent.calculate_turnover_rate(
            volume=sample_data['volume'].iloc[0],
            listed_shares=sample_data['listed_shares'].iloc[0]
        )
        expected = (1000000 / 45000000000) * 52 * 100
        assert abs(tr - expected) < 0.01
    
    def test_roc_fii_calculation(self, sample_data):
        """Test RoC_FII calculation"""
        agent = IndicatorCalculatorAgent()
        roc = agent.calculate_roc_fii(
            fii_current=14,
            fii_previous=15
        )
        expected = ((14 - 15) / 15) * 100
        assert abs(roc - expected) < 0.01
    
    def test_ma50_calculation(self):
        """Test MA50 calculation"""
        agent = IndicatorCalculatorAgent()
        data = pd.DataFrame({
            'close': list(range(1, 51))
        })
        ma50 = agent.calculate_ma(data['close'], period=50)
        assert ma50.iloc[-1] == 25.5  # Average of 1 to 50
    
    def test_atr_calculation(self):
        """Test ATR calculation"""
        agent = IndicatorCalculatorAgent()
        data = pd.DataFrame({
            'high': [110, 115, 120, 118, 122],
            'low': [105, 108, 112, 110, 115],
            'close': [108, 112, 115, 114, 120]
        })
        atr = agent.calculate_atr(data, period=3)
        assert atr is not None
        assert len(atr) == len(data)
    
    def test_price_signals(self, sample_data):
        """Test price signal detection"""
        agent = IndicatorCalculatorAgent()
        sample_data['ma50'] = 1210
        signals = agent.detect_price_signals(sample_data)
        
        assert 'price_above' in signals.columns
        assert 'breakdown' in signals.columns
        assert 'reclaim' in signals.columns
        assert 'fail_rally' in signals.columns
```

---

### 1.3 Cycle Detection Tests

**File**: `tests/agents/test_cycle_detection.py`

```python
import pytest
from src.agents.cycle_detection import CycleDetectionAgent

class TestCycleDetection:
    
    def test_accumulation_phase(self):
        """Test ACCUMULATION phase detection"""
        agent = CycleDetectionAgent()
        phase = agent.detect_phase(
            di=12,
            fii=7,
            roc=-5,
            price_above=True,
            vol_spike=False
        )
        assert phase == 1  # ACCUMULATION
    
    def test_distribution_phase(self):
        """Test DISTRIBUTION phase detection"""
        agent = CycleDetectionAgent()
        phase = agent.detect_phase(
            di=32,
            fii=22,
            roc=5,
            price_above=False,
            vol_spike=True
        )
        assert phase == 4  # DISTRIBUTION
    
    def test_collapse_phase(self):
        """Test COLLAPSE phase detection"""
        agent = CycleDetectionAgent()
        phase = agent.detect_phase(
            di=8,
            fii=5,
            roc=-10,
            price_above=False,
            vol_spike=True
        )
        assert phase == 5  # COLLAPSE
    
    def test_expansion_phase(self):
        """Test EXPANSION phase detection"""
        agent = CycleDetectionAgent()
        phase = agent.detect_phase(
            di=20,
            fii=15,
            roc=2,
            price_above=True,
            vol_spike=False
        )
        assert phase == 2  # EXPANSION
```

---

### 1.4 Decision Engine Tests

**File**: `tests/agents/test_decision_engine.py`

```python
import pytest
from src.agents.decision_engine import DecisionEngineAgent

class TestDecisionEngine:
    
    def test_accumulate_signal(self):
        """Test ACCUMULATE signal generation"""
        agent = DecisionEngineAgent()
        decision = agent.make_decision(
            regime='NORMAL',
            fii_turnover=7,
            di_turnover=9,
            roc_fii=-3,
            persistence_fii=1,
            price_above_ma50=True,
            higher_low=True,
            lower_high=False,
            macro_status='RISK_ON'
        )
        assert decision['action'] == 'ACCUMULATE'
        assert decision['exposure'] >= 70
    
    def test_reduce_signal(self):
        """Test REDUCE signal generation"""
        agent = DecisionEngineAgent()
        decision = agent.make_decision(
            regime='DISTRIBUTION',
            fii_turnover=22,
            di_turnover=30,
            roc_fii=5,
            persistence_fii=3,
            price_above_ma50=False,
            higher_low=False,
            lower_high=True,
            macro_status='RISK_ON'
        )
        assert decision['action'] == 'REDUCE'
        assert decision['exposure'] <= 50
    
    def test_macro_veto(self):
        """Test macro RISK_OFF veto"""
        agent = DecisionEngineAgent()
        decision = agent.make_decision(
            regime='DISTRIBUTION',
            fii_turnover=22,
            di_turnover=30,
            roc_fii=5,
            persistence_fii=3,
            price_above_ma50=False,
            higher_low=False,
            lower_high=True,
            macro_status='RISK_OFF'  # Macro veto
        )
        assert decision['exposure'] <= 20  # Defensive
```

---

## 🔗 2. Integration Testing

### 2.1 Full Pipeline Test

**File**: `tests/integration/test_full_pipeline.py`

```python
import pytest
from src.orchestrator import AgentOrchestrator

class TestFullPipeline:
    
    @pytest.mark.integration
    def test_end_to_end_pipeline(self):
        """Test complete pipeline from data collection to signal"""
        orchestrator = AgentOrchestrator()
        
        # Run full pipeline
        result = orchestrator.run_pipeline(
            start_date='2024-01-01',
            end_date='2024-01-31'
        )
        
        assert result['status'] == 'SUCCESS'
        assert 'signals' in result
        assert len(result['signals']) > 0
        assert 'action' in result['signals'][0]
        assert 'exposure' in result['signals'][0]

    @pytest.mark.integration
    def test_no_lookahead_bias(self):
        """Critical test: Ensure no future data leakage"""
        orchestrator = AgentOrchestrator()

        # Test that decision at time t only uses data up to t-1
        result = orchestrator.run_pipeline(
            start_date='2024-01-01',
            end_date='2024-01-31',
            check_lookahead=True
        )

        assert result['lookahead_bias_detected'] == False
```

---

## 🎯 3. Backtest Validation Tests

### 3.1 Backtest Framework Tests

**File**: `tests/backtest/test_backtest_agent.py`

```python
import pytest
from src.agents.backtest_agent import BacktestAgent

class TestBacktestAgent:

    def test_walk_forward_validation(self):
        """Test walk-forward split (70% train, 30% test)"""
        agent = BacktestAgent()
        train, test = agent.walk_forward_split(
            start_date='2020-01-01',
            end_date='2024-12-31'
        )

        # Check split ratio
        total_days = (test['end'] - train['start']).days
        test_days = (test['end'] - test['start']).days
        test_ratio = test_days / total_days

        assert 0.25 <= test_ratio <= 0.35  # ~30%

    def test_performance_metrics_calculation(self):
        """Test CAGR, Sharpe, Max DD calculation"""
        agent = BacktestAgent()

        # Sample returns
        returns = [0.02, -0.01, 0.03, -0.02, 0.04]

        metrics = agent.calculate_metrics(returns)

        assert 'cagr' in metrics
        assert 'sharpe_ratio' in metrics
        assert 'max_drawdown' in metrics
        assert 'calmar_ratio' in metrics
        assert metrics['max_drawdown'] < 0  # Should be negative

    def test_episode_backtest_covid_crash(self):
        """Test backtest on COVID crash episode"""
        agent = BacktestAgent()

        result = agent.run_episode_test(
            episode='covid_crash',
            start='2020-02-01',
            end='2020-03-31'
        )

        # Should generate EXIT signal before crash
        assert any(s['action'] == 'EXIT' for s in result['signals'])

    def test_episode_backtest_2024_paradox(self):
        """Test backtest on 2024 paradox (FII sell but VNI up)"""
        agent = BacktestAgent()

        result = agent.run_episode_test(
            episode='2024_paradox',
            start='2024-01-01',
            end='2024-12-31'
        )

        # Model should handle this edge case
        assert result['status'] == 'COMPLETED'
```

---

## 🔍 4. Data Quality Tests

### 4.1 Data Validation Tests

**File**: `tests/quality/test_data_quality.py`

```python
import pytest
from src.agents.quality_assurance import QualityAssuranceAgent

class TestDataQuality:

    def test_missing_values_detection(self):
        """Test detection of missing values"""
        agent = QualityAssuranceAgent()

        data = {
            'close': [100, None, 102],
            'volume': [1000, 1100, None]
        }

        issues = agent.check_missing_values(data)
        assert len(issues) == 2

    def test_outlier_detection(self):
        """Test outlier detection"""
        agent = QualityAssuranceAgent()

        data = {
            'close': [100, 101, 102, 500, 103]  # 500 is outlier
        }

        outliers = agent.detect_outliers(data['close'])
        assert 500 in outliers

    def test_investor_pct_sum_validation(self):
        """Test DI% + FII% + Proprietary% = 100%"""
        agent = QualityAssuranceAgent()

        data = {
            'di_pct': 85,
            'fii_pct': 14,
            'proprietary_pct': 1
        }

        is_valid = agent.validate_investor_breakdown(data)
        assert is_valid == True

        # Test invalid case
        data_invalid = {
            'di_pct': 85,
            'fii_pct': 20,  # Sum > 100
            'proprietary_pct': 1
        }

        is_valid = agent.validate_investor_breakdown(data_invalid)
        assert is_valid == False

    def test_hose_only_filter(self):
        """Test HOSE-only scope enforcement"""
        agent = QualityAssuranceAgent()

        data = [
            {'symbol': 'VNM', 'exchange': 'HOSE'},
            {'symbol': 'ACB', 'exchange': 'HOSE'},
            {'symbol': 'PVS', 'exchange': 'HNX'},  # Should be filtered
        ]

        filtered = agent.filter_hose_only(data)
        assert len(filtered) == 2
        assert all(d['exchange'] == 'HOSE' for d in filtered)
```

---

## 🚀 5. Performance Tests

### 5.1 Load Testing

**File**: `tests/performance/test_load.py`

```python
import pytest
import time
from src.agents.data_collector import DataCollectorAgent

class TestPerformance:

    def test_data_collection_speed(self):
        """Test data collection completes within time limit"""
        agent = DataCollectorAgent()

        start_time = time.time()
        data = agent.fetch_ohlcv(
            symbol='VNINDEX',
            start='2020-01-01',
            end='2024-12-31'
        )
        duration = time.time() - start_time

        # Should complete within 30 seconds
        assert duration < 30

    def test_indicator_calculation_speed(self):
        """Test indicator calculation speed"""
        from src.agents.indicator_calculator import IndicatorCalculatorAgent

        agent = IndicatorCalculatorAgent()

        # Generate large dataset
        import pandas as pd
        data = pd.DataFrame({
            'close': list(range(1000)),
            'high': list(range(1, 1001)),
            'low': list(range(0, 1000)),
            'volume': [1000000] * 1000
        })

        start_time = time.time()
        indicators = agent.calculate_all_indicators(data)
        duration = time.time() - start_time

        # Should complete within 5 seconds for 1000 rows
        assert duration < 5
```

---

## 📊 6. Test Coverage Requirements

### Coverage by Component

| Component | Target Coverage | Critical Functions |
|-----------|----------------|-------------------|
| Data Collector | >85% | fetch_ohlcv, fetch_foreign_trading |
| Data Processor | >90% | clean_data, validate_data |
| Indicator Calculator | >95% | calculate_turnover, calculate_roc_fii |
| Cycle Detection | >95% | detect_phase |
| Decision Engine | >95% | make_decision, calculate_confidence |
| Backtest Agent | >80% | run_backtest, calculate_metrics |
| QA Agent | >85% | check_quality, detect_anomalies |

---

## 🛠️ 7. Testing Tools & Setup

### Required Packages

```bash
pip install pytest pytest-cov pytest-asyncio
pip install pytest-mock pytest-benchmark
pip install hypothesis  # Property-based testing
pip install great-expectations  # Data validation
```

### pytest Configuration

**File**: `pytest.ini`

```ini
[pytest]
testpaths = tests
python_files = test_*.py
python_classes = Test*
python_functions = test_*
addopts =
    --verbose
    --cov=src
    --cov-report=html
    --cov-report=term-missing
    --cov-fail-under=80
markers =
    unit: Unit tests
    integration: Integration tests
    backtest: Backtest validation tests
    slow: Slow running tests
```

### Running Tests

```bash
# Run all tests
pytest

# Run unit tests only
pytest -m unit

# Run with coverage
pytest --cov=src --cov-report=html

# Run specific test file
pytest tests/agents/test_indicator_calculator.py

# Run with verbose output
pytest -v

# Run integration tests
pytest -m integration

# Run backtest tests
pytest -m backtest
```

---

## ✅ 8. Continuous Integration

### GitHub Actions Workflow

**File**: `.github/workflows/test.yml`

```yaml
name: Tests

on: [push, pull_request]

jobs:
  test:
    runs-on: ubuntu-latest

    steps:
    - uses: actions/checkout@v2

    - name: Set up Python
      uses: actions/setup-python@v2
      with:
        python-version: '3.11'

    - name: Install dependencies
      run: |
        pip install -r requirements.txt
        pip install pytest pytest-cov

    - name: Run tests
      run: |
        pytest --cov=src --cov-report=xml

    - name: Upload coverage
      uses: codecov/codecov-action@v2
      with:
        file: ./coverage.xml
```

---

## 🎯 9. Test Checklist Before Production

- [ ] All unit tests passing (>80% coverage)
- [ ] All integration tests passing
- [ ] Backtest validation complete (Sharpe > 0.8)
- [ ] No lookahead bias detected
- [ ] Episode tests passed (5/5 episodes)
- [ ] Data quality checks implemented
- [ ] Performance tests passed (<1s API response)
- [ ] Load tests passed (100 concurrent users)
- [ ] Security tests passed
- [ ] Documentation complete


