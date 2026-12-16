# Banking Transaction & Fraud Detection (MySQL)

An end-to-end **MySQL** relational database and fraud analytics project analyzing **1.40 million banking transactions** across **82,100 KYC-verified accounts** in FY 2025—detecting high-value foreign-IP anomalies, 1-hour transaction velocity spikes, channel-level fraud patterns, and risk score distributions.

## Analytics Preview
![Banking Transaction & Fraud Detection Dashboard](banking_fraud_mysql_dashboard.png)

## Database Schema Overview
| Table Name | Record Count | Primary Role |
| :--- | :--- | :--- |
| **`accounts`** | 82,100 | Account IDs, holder names, account types, and status |
| **`transactions`** | 1,400,000 | Transaction amounts, timestamps, channels, foreign-IP flags, and risk scores |
| **`fraud_alerts`** | 1,284 | Triggered alerts, severity tiers, and investigation outcomes |
| **`customers_kyc`** | 82,100 | Customer KYC verification status, identity tiers, and home cities |
| **`branch_master`** | 120 | Branch codes, metro regions, and compliance officers |

## Key Performance Indicators (FY 2025)
| Metric | Value |
| :--- | :--- |
| **Monitored Accounts** | 82,100 (KYC Verified) |
| **Total Transactions** | 1.40 Million |
| **Fraud Alerts Flagged** | 1,284 (0.092% Alert Rate) |
| **Financial Exposure Blocked** | ₹11.42 Cr |
| **High-Risk Critical Alerts (Score ≥ 90)** | 418 (32.6% of Alerts) |

## Top 5 High-Risk Flagged Accounts (SQL Query Output)
*Rule Applied: `txn_amount > ₹75,000`, `is_foreign_ip = 1`, and `risk_score >= 85`*

| Account ID | Holder Name | Transaction Amount | Risk Score | Severity Tier |
| :--- | :--- | :--- | :--- | :--- |
| **AC-90482** | R. Sharma | ₹2,45,000 | 96 | HIGH |
| **AC-77319** | A. Verma | ₹1,88,500 | 93 | HIGH |
| **AC-61204** | S. Nair | ₹1,42,000 | 91 | HIGH |
| **AC-55890** | M. Khan | ₹95,400 | 88 | MEDIUM |
| **AC-41922** | P. Joshi | ₹84,000 | 86 | MEDIUM |

## Key Fraud & Risk Insights
- **Primary Fraud Channels:** **Card-Not-Present (412 alerts | 32.1%)** and **UPI / IMPS Velocity (348 alerts | 27.1%)** accounted for **59.2%** of all flagged activity, while **Foreign IP Wire (256 alerts)** represented **₹3.12 Cr** in blocked exposure.
- **Risk Severity Split:** **418 alerts (32.6%)** required immediate card/account freeze as **High Risk (90+)**, **534 alerts (41.6%)** fell into **Medium Risk (80–89)**, and **332 (25.9%)** were placed on **Watchlist (<80)**.
- **Seasonal Alert Surge:** Monthly flagged incidents rose during Q4 festive shopping peaks in **November (139 alerts)** and **October (134 alerts)** compared to **February (82 alerts)**.

## Repository Files
- `README.md` – Project overview, relational schema, KPIs, and fraud insights
- `banking_fraud_mysql_dashboard.png` – High-resolution MySQL fraud analytics visual
- `banking_fraud_analysis.sql` – Complete MySQL DDL schema and fraud detection queries (Window Functions, CTEs, Multi-Table Joins)
- `fraud_analysis_summary.csv` – Aggregated SQL outputs by top accounts, channels, months, and risk tiers

## Tools & Skills Used
- **MySQL** (Relational Schema Design, Window Functions `OVER (PARTITION BY)`, CTEs, Velocity Detection, Anomaly Scoring)
