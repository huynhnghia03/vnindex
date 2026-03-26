-- ============================================================================
-- Database Schema for Turnover Model v2.1
-- Database: PostgreSQL 15+ with TimescaleDB extension
-- ============================================================================

-- Enable TimescaleDB extension
CREATE EXTENSION IF NOT EXISTS timescaledb;

-- ============================================================================
-- 1. RAW MARKET DATA (TimescaleDB Hypertable)
-- ============================================================================

CREATE TABLE raw_market_data (
    id BIGSERIAL,
    timestamp TIMESTAMPTZ NOT NULL,
    symbol VARCHAR(20) NOT NULL DEFAULT 'VNINDEX',
    exchange VARCHAR(10) NOT NULL DEFAULT 'HOSE',
    
    -- OHLCV Data
    open DECIMAL(10, 2),
    high DECIMAL(10, 2),
    low DECIMAL(10, 2),
    close DECIMAL(10, 2) NOT NULL,
    volume BIGINT,
    
    -- Market Statistics
    listed_shares BIGINT,
    market_cap DECIMAL(20, 2),
    
    -- Investor Breakdown (%)
    di_pct DECIMAL(5, 2),  -- Domestic Individual %
    fii_pct DECIMAL(5, 2), -- Foreign Institutional %
    proprietary_pct DECIMAL(5, 2), -- Proprietary %
    
    -- Foreign Trading
    foreign_buy_value DECIMAL(20, 2),
    foreign_sell_value DECIMAL(20, 2),
    foreign_net_value DECIMAL(20, 2),
    
    -- Metadata
    data_source VARCHAR(50), -- 'vnstock', 'ssi', 'tcbs', 'wifeed', 'fiinpro'
    created_at TIMESTAMPTZ DEFAULT NOW(),
    
    PRIMARY KEY (timestamp, symbol)
);

-- Convert to TimescaleDB hypertable
SELECT create_hypertable('raw_market_data', 'timestamp', if_not_exists => TRUE);

-- Create indexes
CREATE INDEX idx_raw_market_symbol ON raw_market_data(symbol, timestamp DESC);
CREATE INDEX idx_raw_market_source ON raw_market_data(data_source);

-- ============================================================================
-- 2. CLEANED MARKET DATA (TimescaleDB Hypertable)
-- ============================================================================

CREATE TABLE cleaned_market_data (
    id BIGSERIAL,
    timestamp TIMESTAMPTZ NOT NULL,
    symbol VARCHAR(20) NOT NULL DEFAULT 'VNINDEX',
    
    -- OHLCV Data (cleaned)
    open DECIMAL(10, 2) NOT NULL,
    high DECIMAL(10, 2) NOT NULL,
    low DECIMAL(10, 2) NOT NULL,
    close DECIMAL(10, 2) NOT NULL,
    volume BIGINT NOT NULL,
    
    -- Market Statistics
    listed_shares BIGINT NOT NULL,
    
    -- Investor Breakdown (validated)
    di_pct DECIMAL(5, 2) NOT NULL,
    fii_pct DECIMAL(5, 2) NOT NULL,
    proprietary_pct DECIMAL(5, 2) NOT NULL,
    
    -- Foreign Net Flow
    foreign_net_value DECIMAL(20, 2),
    
    -- Data Quality Flags
    is_interpolated BOOLEAN DEFAULT FALSE,
    quality_score DECIMAL(3, 2) DEFAULT 1.0, -- 0.0 to 1.0
    
    -- Metadata
    processed_at TIMESTAMPTZ DEFAULT NOW(),
    
    PRIMARY KEY (timestamp, symbol)
);

SELECT create_hypertable('cleaned_market_data', 'timestamp', if_not_exists => TRUE);
CREATE INDEX idx_cleaned_market_symbol ON cleaned_market_data(symbol, timestamp DESC);

-- ============================================================================
-- 3. INDICATORS (TimescaleDB Hypertable)
-- ============================================================================

CREATE TABLE indicators (
    id BIGSERIAL,
    timestamp TIMESTAMPTZ NOT NULL,
    symbol VARCHAR(20) NOT NULL DEFAULT 'VNINDEX',
    
    -- Turnover Metrics
    turnover_rate DECIMAL(10, 2), -- TR = (Volume / Listed_Shares) * 52 * 100
    turnover_di DECIMAL(10, 2),   -- TR * (DI% / 100)
    turnover_fii DECIMAL(10, 2),  -- TR * (FII% / 100)
    
    -- Rate of Change
    roc_fii DECIMAL(10, 2),       -- (FII_t - FII_t-1) / FII_t-1 * 100
    
    -- Moving Averages
    ma50 DECIMAL(10, 2),          -- 50-week MA
    
    -- Volatility
    atr DECIMAL(10, 2),           -- Average True Range (14 weeks)
    atr_4w_ago DECIMAL(10, 2),    -- ATR from 4 weeks ago
    vol_ratio DECIMAL(5, 2),      -- ATR / ATR_4w_ago
    vol_spike BOOLEAN,            -- vol_ratio > 1.3
    
    -- Price Signals
    price_above_ma50 BOOLEAN,     -- close > MA50
    breakdown BOOLEAN,            -- close < MA50 and prev close > MA50
    reclaim BOOLEAN,              -- close > MA50 and prev close < MA50
    fail_rally BOOLEAN,           -- high > MA50 but close < MA50
    higher_low BOOLEAN,           -- Current low > previous low
    lower_high BOOLEAN,           -- Current high < previous high
    
    -- Persistence Counts
    persistence_fii_high INTEGER DEFAULT 0,  -- Consecutive weeks FII > threshold
    persistence_di_high INTEGER DEFAULT 0,   -- Consecutive weeks DI > threshold
    persistence_price_above INTEGER DEFAULT 0, -- Consecutive weeks above MA50
    
    -- Metadata
    calculated_at TIMESTAMPTZ DEFAULT NOW(),
    
    PRIMARY KEY (timestamp, symbol)
);

SELECT create_hypertable('indicators', 'timestamp', if_not_exists => TRUE);
CREATE INDEX idx_indicators_symbol ON indicators(symbol, timestamp DESC);

-- ============================================================================
-- 4. MARKET PHASES (Cycle Detection)
-- ============================================================================

CREATE TABLE market_phases (
    id BIGSERIAL PRIMARY KEY,
    timestamp TIMESTAMPTZ NOT NULL,
    symbol VARCHAR(20) NOT NULL DEFAULT 'VNINDEX',
    
    -- Phase Detection
    phase_id INTEGER NOT NULL, -- 0=TRANSITION, 1=ACCUMULATION, 2=EXPANSION, 3=EUPHORIA, 4=DISTRIBUTION, 5=COLLAPSE
    phase_name VARCHAR(20) NOT NULL,
    
    -- Phase Confidence
    phase_confidence DECIMAL(3, 2), -- 0.0 to 1.0
    
    -- Phase Duration
    phase_duration_weeks INTEGER DEFAULT 1,
    
    -- Metadata
    detected_at TIMESTAMPTZ DEFAULT NOW(),
    
    UNIQUE(timestamp, symbol)
);

CREATE INDEX idx_phases_symbol_time ON market_phases(symbol, timestamp DESC);
CREATE INDEX idx_phases_phase_id ON market_phases(phase_id);

-- ============================================================================
-- 5. TRADING SIGNALS (Decision Engine Output)
-- ============================================================================

CREATE TABLE trading_signals (
    id BIGSERIAL PRIMARY KEY,
    timestamp TIMESTAMPTZ NOT NULL,
    symbol VARCHAR(20) NOT NULL DEFAULT 'VNINDEX',
    
    -- Regime Classification
    regime VARCHAR(20) NOT NULL, -- NORMAL, HIGH_LIQ, DISTRIBUTION, TRANSITION
    
    -- Trading Action
    action VARCHAR(20) NOT NULL, -- ACCUMULATE, HOLD, REDUCE, EXIT, WAIT
    
    -- Position Sizing
    target_exposure_pct DECIMAL(5, 2) NOT NULL, -- 0-100%
    
    -- Confidence Score
    confidence_score INTEGER, -- 0-4
    confidence_level VARCHAR(10), -- LOW, MEDIUM, HIGH
    
    -- Decision Rationale
    rationale TEXT,
    
    -- Macro Override
    macro_status VARCHAR(20) DEFAULT 'RISK_ON', -- RISK_ON, RISK_OFF
    macro_veto BOOLEAN DEFAULT FALSE,
    
    -- Metadata
    generated_at TIMESTAMPTZ DEFAULT NOW(),
    
    UNIQUE(timestamp, symbol)
);

CREATE INDEX idx_signals_symbol_time ON trading_signals(symbol, timestamp DESC);
CREATE INDEX idx_signals_action ON trading_signals(action);
CREATE INDEX idx_signals_regime ON trading_signals(regime);

-- ============================================================================
-- 6. BACKTEST RESULTS
-- ============================================================================

CREATE TABLE backtest_results (
    id BIGSERIAL PRIMARY KEY,
    backtest_name VARCHAR(100) NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    
    -- Performance Metrics
    cagr DECIMAL(10, 4), -- Compound Annual Growth Rate
    sharpe_ratio DECIMAL(10, 4),
    max_drawdown DECIMAL(10, 4),
    calmar_ratio DECIMAL(10, 4),
    win_rate DECIMAL(5, 2),
    
    -- Trade Statistics
    total_trades INTEGER,
    winning_trades INTEGER,
    losing_trades INTEGER,
    avg_win DECIMAL(10, 2),
    avg_loss DECIMAL(10, 2),
    
    -- Comparison with Benchmark
    benchmark_return DECIMAL(10, 4),
    alpha DECIMAL(10, 4),
    
    -- Configuration
    config JSONB, -- Store backtest parameters
    
    -- Metadata
    created_at TIMESTAMPTZ DEFAULT NOW(),
    
    UNIQUE(backtest_name, start_date, end_date)
);

CREATE INDEX idx_backtest_name ON backtest_results(backtest_name);
CREATE INDEX idx_backtest_dates ON backtest_results(start_date, end_date);

-- ============================================================================
-- 7. DATA QUALITY LOGS
-- ============================================================================

CREATE TABLE data_quality_logs (
    id BIGSERIAL PRIMARY KEY,
    timestamp TIMESTAMPTZ NOT NULL,
    check_type VARCHAR(50) NOT NULL, -- 'missing_values', 'outliers', 'consistency', etc.
    severity VARCHAR(20) NOT NULL, -- 'INFO', 'WARNING', 'ERROR', 'CRITICAL'

    -- Issue Details
    table_name VARCHAR(50),
    column_name VARCHAR(50),
    issue_description TEXT,
    affected_rows INTEGER,

    -- Resolution
    auto_fixed BOOLEAN DEFAULT FALSE,
    fix_description TEXT,

    -- Metadata
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_quality_logs_timestamp ON data_quality_logs(timestamp DESC);
CREATE INDEX idx_quality_logs_severity ON data_quality_logs(severity);

-- ============================================================================
-- 8. DATA COLLECTION LOGS
-- ============================================================================

CREATE TABLE data_collection_logs (
    id BIGSERIAL PRIMARY KEY,
    collection_timestamp TIMESTAMPTZ NOT NULL,
    data_source VARCHAR(50) NOT NULL,

    -- Collection Status
    status VARCHAR(20) NOT NULL, -- 'SUCCESS', 'PARTIAL', 'FAILED'
    records_collected INTEGER DEFAULT 0,

    -- Error Tracking
    error_message TEXT,
    retry_count INTEGER DEFAULT 0,

    -- Performance
    duration_seconds DECIMAL(10, 2),

    -- Metadata
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_collection_logs_timestamp ON data_collection_logs(collection_timestamp DESC);
CREATE INDEX idx_collection_logs_source ON data_collection_logs(data_source);
CREATE INDEX idx_collection_logs_status ON data_collection_logs(status);

-- ============================================================================
-- 9. AGENT EXECUTION LOGS
-- ============================================================================

CREATE TABLE agent_execution_logs (
    id BIGSERIAL PRIMARY KEY,
    agent_name VARCHAR(50) NOT NULL,
    execution_timestamp TIMESTAMPTZ NOT NULL,

    -- Execution Status
    status VARCHAR(20) NOT NULL, -- 'STARTED', 'RUNNING', 'COMPLETED', 'FAILED'

    -- Performance Metrics
    start_time TIMESTAMPTZ,
    end_time TIMESTAMPTZ,
    duration_seconds DECIMAL(10, 2),

    -- Resource Usage
    memory_usage_mb DECIMAL(10, 2),
    cpu_usage_pct DECIMAL(5, 2),

    -- Error Tracking
    error_message TEXT,
    stack_trace TEXT,

    -- Metadata
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_agent_logs_name ON agent_execution_logs(agent_name);
CREATE INDEX idx_agent_logs_timestamp ON agent_execution_logs(execution_timestamp DESC);
CREATE INDEX idx_agent_logs_status ON agent_execution_logs(status);

-- ============================================================================
-- 10. USER ALERTS
-- ============================================================================

CREATE TABLE user_alerts (
    id BIGSERIAL PRIMARY KEY,
    alert_timestamp TIMESTAMPTZ NOT NULL,
    alert_type VARCHAR(50) NOT NULL, -- 'SIGNAL', 'REGIME_CHANGE', 'DATA_QUALITY', etc.
    severity VARCHAR(20) NOT NULL, -- 'LOW', 'MEDIUM', 'HIGH', 'CRITICAL'

    -- Alert Content
    title VARCHAR(200) NOT NULL,
    message TEXT NOT NULL,

    -- Related Data
    symbol VARCHAR(20),
    action VARCHAR(20),
    regime VARCHAR(20),

    -- Delivery Status
    sent BOOLEAN DEFAULT FALSE,
    sent_at TIMESTAMPTZ,
    delivery_channels JSONB, -- ['email', 'telegram', 'push']

    -- User Interaction
    read BOOLEAN DEFAULT FALSE,
    read_at TIMESTAMPTZ,

    -- Metadata
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_alerts_timestamp ON user_alerts(alert_timestamp DESC);
CREATE INDEX idx_alerts_type ON user_alerts(alert_type);
CREATE INDEX idx_alerts_severity ON user_alerts(severity);
CREATE INDEX idx_alerts_sent ON user_alerts(sent);

-- ============================================================================
-- 11. SYSTEM CONFIGURATION
-- ============================================================================

CREATE TABLE system_config (
    id SERIAL PRIMARY KEY,
    config_key VARCHAR(100) UNIQUE NOT NULL,
    config_value JSONB NOT NULL,
    description TEXT,

    -- Version Control
    version INTEGER DEFAULT 1,
    is_active BOOLEAN DEFAULT TRUE,

    -- Metadata
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Insert default configurations
INSERT INTO system_config (config_key, config_value, description) VALUES
('thresholds', '{
    "di_high": 25,
    "di_low": 10,
    "fii_high": 20,
    "fii_low": 8,
    "vol_stress": 1.3,
    "persistence_min": 2
}'::jsonb, 'Model thresholds for decision making'),

('aum_targets', '{
    "ACCUMULATE": {"min": 70, "max": 90},
    "HOLD": {"min": 50, "max": 70},
    "REDUCE": {"min": 30, "max": 50},
    "EXIT": {"min": 0, "max": 20}
}'::jsonb, 'Target AUM percentages for each action'),

('data_sources', '{
    "primary": "vnstock",
    "fallback": ["ssi", "tcbs"],
    "mode": "free"
}'::jsonb, 'Data source configuration'),

('schedule', '{
    "data_collection": "0 18 * * 0",
    "backtest": "0 2 1 * *",
    "quality_check": "0 0 * * *"
}'::jsonb, 'Cron schedules for automated tasks');

-- ============================================================================
-- 12. VIEWS FOR COMMON QUERIES
-- ============================================================================

-- Latest Market Data with Indicators
CREATE OR REPLACE VIEW v_latest_market_analysis AS
SELECT
    c.timestamp,
    c.symbol,
    c.close,
    c.volume,
    c.di_pct,
    c.fii_pct,
    i.turnover_di,
    i.turnover_fii,
    i.roc_fii,
    i.ma50,
    i.price_above_ma50,
    i.vol_spike,
    p.phase_name,
    s.regime,
    s.action,
    s.target_exposure_pct,
    s.confidence_level
FROM cleaned_market_data c
LEFT JOIN indicators i ON c.timestamp = i.timestamp AND c.symbol = i.symbol
LEFT JOIN market_phases p ON c.timestamp = p.timestamp AND c.symbol = p.symbol
LEFT JOIN trading_signals s ON c.timestamp = s.timestamp AND c.symbol = s.symbol
ORDER BY c.timestamp DESC;

-- Performance Summary
CREATE OR REPLACE VIEW v_backtest_summary AS
SELECT
    backtest_name,
    start_date,
    end_date,
    cagr,
    sharpe_ratio,
    max_drawdown,
    calmar_ratio,
    win_rate,
    total_trades,
    alpha,
    created_at
FROM backtest_results
ORDER BY created_at DESC;

-- Data Quality Dashboard
CREATE OR REPLACE VIEW v_data_quality_dashboard AS
SELECT
    DATE(timestamp) as date,
    COUNT(*) as total_checks,
    SUM(CASE WHEN severity = 'CRITICAL' THEN 1 ELSE 0 END) as critical_issues,
    SUM(CASE WHEN severity = 'ERROR' THEN 1 ELSE 0 END) as errors,
    SUM(CASE WHEN severity = 'WARNING' THEN 1 ELSE 0 END) as warnings,
    SUM(CASE WHEN auto_fixed THEN 1 ELSE 0 END) as auto_fixed
FROM data_quality_logs
GROUP BY DATE(timestamp)
ORDER BY date DESC;

-- ============================================================================
-- 13. FUNCTIONS & TRIGGERS
-- ============================================================================

-- Function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger for system_config
CREATE TRIGGER update_system_config_updated_at
    BEFORE UPDATE ON system_config
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- ============================================================================
-- 14. DATA RETENTION POLICIES (TimescaleDB)
-- ============================================================================

-- Keep raw data for 2 years, then compress
SELECT add_retention_policy('raw_market_data', INTERVAL '2 years');

-- Compress old data after 3 months
SELECT add_compression_policy('raw_market_data', INTERVAL '3 months');
SELECT add_compression_policy('cleaned_market_data', INTERVAL '3 months');
SELECT add_compression_policy('indicators', INTERVAL '3 months');

-- ============================================================================
-- END OF SCHEMA
-- ============================================================================

