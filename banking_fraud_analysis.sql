-- ============================================================================
-- PROJECT #08: BANKING TRANSACTION & FRAUD DETECTION (MYSQL)
-- Relational Schema + Real-Time Anomaly & Velocity Queries (FY 2025)
-- ============================================================================

CREATE DATABASE IF NOT EXISTS banking_fraud_db;
USE banking_fraud_db;

-- 1. RELATIONAL DATABASE SCHEMA (5 Normalized Tables)
CREATE TABLE branch_master (
    branch_id INT PRIMARY KEY,
    branch_name VARCHAR(80) NOT NULL,
    city VARCHAR(40),
    region VARCHAR(30)
);

CREATE TABLE customers_kyc (
    customer_id INT PRIMARY KEY,
    full_name VARCHAR(80) NOT NULL,
    kyc_status ENUM('Verified', 'Pending', 'Expired') NOT NULL,
    home_city VARCHAR(40),
    risk_profile ENUM('Low', 'Medium', 'High')
);

CREATE TABLE accounts (
    account_id VARCHAR(15) PRIMARY KEY,
    customer_id INT NOT NULL,
    branch_id INT NOT NULL,
    holder_name VARCHAR(80) NOT NULL,
    account_type ENUM('Savings', 'Current', 'Salary', 'NRI'),
    account_status ENUM('Active', 'Frozen', 'Closed'),
    FOREIGN KEY (customer_id) REFERENCES customers_kyc(customer_id),
    FOREIGN KEY (branch_id) REFERENCES branch_master(branch_id)
);

CREATE TABLE transactions (
    txn_id BIGINT PRIMARY KEY,
    account_id VARCHAR(15) NOT NULL,
    txn_timestamp DATETIME NOT NULL,
    txn_amount DECIMAL(12,2) NOT NULL,
    channel ENUM('Card-Not-Present', 'UPI / IMPS Velocity', 'Foreign IP Wire', 'Net Banking', 'ATM Anomaly'),
    location VARCHAR(50),
    is_foreign_ip TINYINT(1) DEFAULT 0,
    risk_score INT,
    FOREIGN KEY (account_id) REFERENCES accounts(account_id)
);

CREATE TABLE fraud_alerts (
    alert_id INT PRIMARY KEY,
    txn_id BIGINT NOT NULL,
    account_id VARCHAR(15) NOT NULL,
    alert_date DATE NOT NULL,
    risk_score INT NOT NULL,
    severity_tier ENUM('HIGH', 'MEDIUM', 'WATCHLIST') NOT NULL,
    action_taken ENUM('Blocked', 'Under Review', 'Cleared') NOT NULL,
    FOREIGN KEY (txn_id) REFERENCES transactions(txn_id),
    FOREIGN KEY (account_id) REFERENCES accounts(account_id)
);

-- ============================================================================
-- 2. FRAUD DETECTION & ANALYTICAL SQL QUERIES
-- ============================================================================

-- Q1: Top 5 High-Risk Foreign IP Transactions (> ₹75,000) with Velocity Count
SELECT 
    t.account_id,
    a.holder_name,
    t.txn_amount,
    t.location,
    t.risk_score,
    COUNT(*) OVER (PARTITION BY t.account_id) AS txns_1hr_window
FROM transactions t
JOIN accounts a ON t.account_id = a.account_id
WHERE t.txn_amount > 75000
  AND t.is_foreign_ip = 1
  AND t.risk_score >= 85
ORDER BY t.risk_score DESC, t.txn_amount DESC
LIMIT 5;

-- Q2: Fraud Alerts & Blocked Exposure by Transaction Channel
SELECT 
    t.channel,
    COUNT(f.alert_id) AS total_alerts,
    ROUND(COUNT(f.alert_id) * 100.0 / SUM(COUNT(f.alert_id)) OVER (), 1) AS alert_share_pct,
    ROUND(SUM(t.txn_amount) / 10000000, 2) AS exposure_blocked_cr
FROM fraud_alerts f
JOIN transactions t ON f.txn_id = t.txn_id
WHERE YEAR(f.alert_date) = 2025
GROUP BY t.channel
ORDER BY total_alerts DESC;

-- Q3: Monthly Fraud Alert Trend & Month-over-Month (MoM) Change
WITH monthly_alerts AS (
    SELECT 
        MONTH(alert_date) AS month_num,
        DATE_FORMAT(alert_date, '%b') AS month_name,
        COUNT(alert_id) AS alerts_count
    FROM fraud_alerts
    WHERE YEAR(alert_date) = 2025
    GROUP BY MONTH(alert_date), DATE_FORMAT(alert_date, '%b')
)
SELECT 
    month_name,
    alerts_count,
    alerts_count - LAG(alerts_count) OVER (ORDER BY month_num) AS mom_alert_change
FROM monthly_alerts
ORDER BY month_num;

-- Q4: Risk Severity Tier Distribution
SELECT 
    CASE 
        WHEN risk_score >= 90 THEN 'High Risk (90+)'
        WHEN risk_score >= 80 THEN 'Medium Risk (80-89)'
        ELSE 'Watchlist (<80)'
    END AS risk_band,
    COUNT(alert_id) AS total_alerts,
    ROUND(COUNT(alert_id) * 100.0 / SUM(COUNT(alert_id)) OVER (), 1) AS band_share_pct
FROM fraud_alerts
WHERE YEAR(alert_date) = 2025
GROUP BY risk_band
ORDER BY total_alerts DESC;

-- Q5: Rapid Velocity Detection (3+ High-Value Transactions Within 1 Hour)
WITH velocity_check AS (
    SELECT 
        t1.account_id,
        t1.txn_id,
        t1.txn_timestamp,
        t1.txn_amount,
        COUNT(t2.txn_id) AS txns_in_60min
    FROM transactions t1
    JOIN transactions t2
      ON t1.account_id = t2.account_id
     AND t2.txn_timestamp BETWEEN t1.txn_timestamp - INTERVAL 1 HOUR AND t1.txn_timestamp
    WHERE t1.txn_amount >= 25000
    GROUP BY t1.account_id, t1.txn_id, t1.txn_timestamp, t1.txn_amount
)
SELECT 
    v.account_id,
    a.holder_name,
    v.txn_timestamp,
    v.txn_amount,
    v.txns_in_60min
FROM velocity_check v
JOIN accounts a ON v.account_id = a.account_id
WHERE v.txns_in_60min >= 3
ORDER BY v.txns_in_60min DESC, v.txn_amount DESC
LIMIT 10;
