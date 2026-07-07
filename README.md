# Multifamily Credit Risk Portfolio

A complete Multifamily mortgage credit-risk modeling portfolio on Fannie Mae
DUS loan-performance data (MFLPD) — origination PD, dynamic DSCR-based
surveillance, loss/severity with the DUS loss-sharing structure, CECL, stress
testing, and economic capital — organized into four model treadmills. The same
methods apply across GSE Multifamily books (including Freddie Mac's K-deal book).

## Treadmills

| # | Treadmill | Objective | Clock |
|---|-----------|-----------|-------|
| T1 | Origination / Underwriting PD | Lifetime default risk at acquisition | Slow (multi-year) |
| T2 | Performance Surveillance PD | Risk evolution vs. current DSCR / occupancy | Annual re-score |
| T3 | Loss, Severity & Provisioning | LGD (loss-sharing), CECL, DFAST, economic capital | Quarterly / annual |
| T4 | Collateral Cash-Flow (NOI / value) | Property economics: NOI, occupancy, cap rate, value | Continuous |

## Headline results

_(populated as treadmills complete)_

## Data access

Loan-level data is Fannie Mae's **Multifamily Loan Performance Data (MFLPD)**,
available free via [Data Dynamics](https://capitalmarkets.fanniemae.com/tools-applications/data-dynamics)
after registration. The raw data is **non-redistributable and excluded from this
repo** (`data/raw/` is gitignored). Public macro/market covariates (FRED, Census,
BLS) live in `data/external/`.

## Repository layout

Notebooks are prefixed `t{treadmill}_p{project}` so the workflow order is
self-evident. See `reports/treadmill_framework/` for the maintenance-clock
documentation and `reports/sr11_7/` for model governance.
