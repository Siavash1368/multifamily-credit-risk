#!/usr/bin/env bash
# ============================================================
# download_data.sh
# Data acquisition for the Multifamily Credit Risk Portfolio.
# Run from the repo root:  ./download_data.sh
#
# PART A — Core data (Fannie Mae MFLPD): requires a free Data
#          Dynamics login, so it CANNOT be scripted. This part
#          prints exact instructions and then VERIFIES that the
#          files you downloaded are in data/raw/.
# PART B — Public documentation (Fannie Mae PDFs): scripted.
# PART C — External data (FRED macro, Fed DFAST 2026 scenarios,
#          SR 11-7): fully scripted.
#
# All URLs verified 2026-07-06.
# ============================================================

set -uo pipefail   # no -e: one failed download shouldn't kill the run

# ---------- Paths (per repo layout) ----------
RAW="data/raw"
DICT="data/data_dictionary"
EXT="data/external"
FRED_DIR="$EXT/fred"
DFAST_DIR="$EXT/dfast_2026"
REG_DIR="$EXT/regulatory"

mkdir -p "$RAW" "$DICT" "$FRED_DIR" "$DFAST_DIR" "$REG_DIR"

UA="Mozilla/5.0 (multifamily-credit-risk portfolio; data acquisition script)"
FAILED=()

dl () {  # dl <url> <output-path> <label>
  local url="$1" out="$2" label="$3"
  if [ -s "$out" ]; then
    echo "  [skip] $label (already present)"
    return 0
  fi
  echo "  [get ] $label"
  if curl -fSL --retry 3 --retry-delay 2 -A "$UA" -o "$out" "$url"; then
    echo "         -> $out ($(du -h "$out" | cut -f1))"
  else
    echo "  [FAIL] $label  ($url)" >&2
    FAILED+=("$label")
    rm -f "$out"
  fi
}

echo "============================================================"
echo "PART A — CORE DATA: Fannie Mae MFLPD (manual, free login)"
echo "============================================================"
cat << 'EOF'

The loan-level files are behind Fannie Mae's free Data Dynamics
login and terms acceptance (non-redistributable), so they cannot
be fetched by curl. Do this once, by hand:

  1. Register (free):   https://www.fanniemae.com/data-dynamics
  2. Log in and open:   Multifamily Loan Performance Data (MFLPD)
     (info page: https://capitalmarkets.fanniemae.com/credit-risk-transfer/multifamily-credit-risk-transfer/multifamily-loan-performance-data)
  3. Download ALL of the following into  data/raw/  :
       - MFLPD Main File            (CSV; ~3.4M rows, 62 attributes, one
                                     record per loan per month; large —
                                     do NOT try to open in Excel)
       - Historical Annual DSCR File (CSV; one record per loan per year)
  4. While logged in, also grab from the same page into data/data_dictionary/:
       - Underwritten DSCR Type QRG          (PDF)
       - Credit Events & Loss Sharing QRG    (PDF)
       - Control totals / FAQ documents if offered
  5. Optional (for the T2 prepay leg): Multifamily DUS Prepayment
     History — in Data Dynamics under MBS > Multifamily tab.

data/raw/ is gitignored — the terms prohibit redistribution.
EOF

echo ""
echo "Checking data/raw/ for MFLPD files..."
shopt -s nullglob nocaseglob
MAIN_FOUND=("$RAW"/*loan*performance*.csv "$RAW"/*mflpd*.csv "$RAW"/*main*.csv)
DSCR_FOUND=("$RAW"/*dscr*.csv)
shopt -u nullglob nocaseglob
if [ ${#MAIN_FOUND[@]} -gt 0 ]; then
  echo "  [ok ] Possible Main File found: ${MAIN_FOUND[*]}"
else
  echo "  [ ! ] Main File not found in $RAW/ — complete the manual step above."
fi
if [ ${#DSCR_FOUND[@]} -gt 0 ]; then
  echo "  [ok ] Possible Annual DSCR file found: ${DSCR_FOUND[*]}"
else
  echo "  [ ! ] Historical Annual DSCR file not found in $RAW/."
fi

echo ""
echo "============================================================"
echo "PART B — Fannie Mae PUBLIC documentation (scripted)"
echo "============================================================"
# Glossary & file layout — public, no login (verified link)
dl "https://capitalmarkets.fanniemae.com/media/5986/display" \
   "$DICT/mflpd_glossary_file_layout.pdf" \
   "MFLPD Attribute Glossary & File Layout"
# Multifamily Data Dynamics / MFLPD FAQ — public (verified link)
dl "https://capitalmarkets.fanniemae.com/media/7756/display" \
   "$DICT/mflpd_data_dynamics_faq.pdf" \
   "Multifamily Data Dynamics & MFLPD FAQ"

echo ""
echo "============================================================"
echo "PART C1 — Fed DFAST 2026 supervisory scenarios (T3.P3)"
echo "============================================================"
FED="https://www.federalreserve.gov"
dl "$FED/supervisionreg/files/2026_Final_Supervisory_Baseline_Domestic.csv" \
   "$DFAST_DIR/2026_final_supervisory_baseline_domestic.csv" \
   "DFAST 2026 Baseline (domestic, CSV)"
dl "$FED/supervisionreg/files/2026_Final_Supervisory_Severely_Adverse_Domestic.csv" \
   "$DFAST_DIR/2026_final_supervisory_severely_adverse_domestic.csv" \
   "DFAST 2026 Severely Adverse (domestic, CSV)"
dl "$FED/supervisionreg/files/2026_Final_Historic_Domestic.csv" \
   "$DFAST_DIR/2026_final_historic_domestic.csv" \
   "DFAST 2026 Historic series (domestic, CSV)"
dl "$FED/supervisionreg/files/domestic-data-definitions-2025.pdf" \
   "$DFAST_DIR/domestic_data_definitions.pdf" \
   "DFAST domestic variable definitions (PDF)"
dl "$FED/publications/files/2026-final-supervisory-stress-test-scenarios-20260204.pdf" \
   "$DFAST_DIR/2026_final_scenarios_narrative.pdf" \
   "DFAST 2026 scenario narrative (PDF)"
dl "$FED/publications/files/2026-february-supervisory-stress-test-methodology.pdf" \
   "$DFAST_DIR/2026_stress_test_methodology.pdf" \
   "DFAST 2026 methodology (PDF)"

echo ""
echo "============================================================"
echo "PART C2 — SR 11-7 model risk guidance (read before code)"
echo "============================================================"
dl "$FED/supervisionreg/srletters/sr1107a1.pdf" \
   "$REG_DIR/sr11_7_model_risk_management.pdf" \
   "SR 11-7 Supervisory Guidance on Model Risk Management"
# Note: ASC 326-20 (CECL) text is on FASB's Codification 'basic view'
# behind a free account — not curl-able. https://asc.fasb.org

echo ""
echo "============================================================"
echo "PART C3 — FRED macro & market covariates (T2/T3/T4)"
echo "============================================================"
# fredgraph.csv endpoint needs no API key. Full history per series.
fred () {  # fred <SERIES_ID> <label>
  dl "https://fred.stlouisfed.org/graph/fredgraph.csv?id=$1" \
     "$FRED_DIR/$1.csv" "FRED $1 — $2"
}

# --- Rates (discounting, floating-rate exposure, refi environment)
fred SOFR        "Secured Overnight Financing Rate (daily)"
fred DGS10       "10-Year Treasury constant maturity (daily)"
fred DGS5        "5-Year Treasury constant maturity (daily)"
fred T10Y2Y      "10Y-2Y Treasury spread (daily)"

# --- Macro cycle (hazard covariates, scenario conditioning)
fred UNRATE      "Unemployment rate (monthly)"
fred CPIAUCSL    "CPI, all urban consumers (monthly)"
fred GDPC1       "Real GDP (quarterly)"
fred RSAHORUSQ156S "Homeownership rate (quarterly, context)"

# --- Rental / multifamily market (T4 NOI & occupancy drivers)
fred RRVRUSQ156N "Rental vacancy rate, US (quarterly)"
fred CUSR0000SEHA "CPI: rent of primary residence (monthly rent proxy)"
fred HOUST5F     "Housing starts: 5+ units (multifamily supply)"
fred PERMIT5     "Building permits: 5+ units (supply pipeline)"

echo ""
echo "------------------------------------------------------------"
echo "MSA-level series (employment, unemployment, rents):"
echo "  These are per-market; pull them programmatically in the"
echo "  t0_data notebook via fredapi once you've chosen the top"
echo "  MSAs in the MFLPD book (free key: https://fred.stlouisfed.org/docs/api/api_key.html)."
echo "  Example pattern: MSA unemployment = <code>URN series by CBSA."
echo "------------------------------------------------------------"

echo ""
echo "============================================================"
echo "NOT scriptable — flagged honestly"
echo "============================================================"
cat << 'EOF'
  - Cap-rate series (T4.P2): no free official download. Options:
      * FRED proxies above + DFAST CRE Price Index (in the
        scenario CSVs already downloaded);
      * Freddie Mac AIMI (free, browser): https://mf.freddiemac.com/aimi
      * NCREIF / RCA / CBRE cap rates are proprietary — cite, don't scrape.
  - ASC 326-20 (CECL): free FASB 'basic view' account at https://asc.fasb.org
  - Freddie Mac K-deal disclosures (optional framing): https://mf.freddiemac.com
EOF

echo ""
echo "============================================================"
echo "Summary"
echo "============================================================"
if [ ${#FAILED[@]} -eq 0 ]; then
  echo "All scripted downloads succeeded (or were already present)."
else
  echo "The following downloads FAILED — retry or fetch manually:"
  printf '  - %s\n' "${FAILED[@]}"
fi
echo ""
echo "Layout now:"
find data -maxdepth 3 -type f | sort
