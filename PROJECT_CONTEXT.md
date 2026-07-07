# Multifamily Credit Risk Portfolio — Project Context & Tracker

Living document. At any point in the build this file answers: *where are we, what's decided, what's next.* Companion to `Multifamily_Kickoff_Brief` (architecture & data map), `reports/reading_list.md` (theory plan), and the Epistemological Ladder (the global concept map). Lives at the repo root and in the Claude project files — update the Status board, checklists, Decision log, and Parking lot as the build moves; everything else is stable reference.

**Identity.** A complete Multifamily mortgage credit-risk portfolio on Fannie Mae DUS loan-performance data (MFLPD) — origination PD, dynamic DSCR-based surveillance, loss/severity with the DUS loss-sharing structure, CECL, stress testing, and economic capital — organized into four model treadmills, with methods that apply unchanged across GSE Multifamily books. Target role: Multifamily Modeling — Data Scientist, Freddie Mac (McLean, VA).

---

## Status board

**Current stage → Step 1: register MFLPD on Data Dynamics, pull the Glossary + both QRGs, confirm the Brief §3 field lists against the live files.** (Step 2 — repo scaffold — is scripted and ready to push.)

| Stage | State |
|---|---|
| Step 1 — register & confirm MFLPD data | ☐ in progress |
| Step 2 — lock directory, init repo, push to GitHub | ◪ scripted (`init_repo.sh`), awaiting push |
| T0 — ingest / clean / join | ☐ |
| T1 — Origination PD | ☐ |
| T2 — Surveillance PD | ☐ |
| T3 — Loss, Severity & Provisioning | ☐ |
| T4 — Collateral Cash-Flow | ☐ |
| README headline results + SR 11-7 governance report | ☐ |

---

## Build checklist

**Definition of done, per notebook:** cell 1 (introduction + theory + skeleton) and setup cell complete · every section has intro + theory before code · champion and challenger(s) fitted where applicable · validation run · figures/tables written to `outputs/` · one documentation paragraph banked for the SR 11-7 report.

### T0 — data foundation (`notebooks/t0_data/`)
- [ ] `t0_p1_ingest` — MFLPD files → typed tables; schema reconciled against the Glossary
- [ ] `t0_p2_clean_join` — DSCR-type reconciliation, macro joins (FRED/Census/BLS)
  *(exact t0 split finalized when the notebook opens and the live files are in hand)*

### T1 — Origination PD (`notebooks/t1_origination_pd/`) · champion: penalized logistic · challengers: XGBoost (+ optional survival lifetime PD)
- [ ] `t1_p1_eda`
- [ ] `t1_p2_pd_champion`
- [ ] `t1_p3_challenger`

### T2 — Surveillance PD (`notebooks/t2_surveillance_pd/`) · champion: annual TVC cloglog hazard · challengers: Cox, parametric AFT, RSF / GB survival
- [ ] `t2_p1_panel`
- [ ] `t2_p2_hazard`
- [ ] `t2_p3_survival_challengers`
- [ ] `t2_p4_backtest`

### T3 — Loss, Severity & Provisioning (`notebooks/t3_loss_severity/`) · champion: empirical severity + loss-sharing waterfall + lifetime EL · challengers: structural value-based severity, scenario-weight variants
- [ ] `t3_p1_lgd`
- [ ] `t3_p2_cecl`
- [ ] `t3_p3_dfast`
- [ ] `t3_p4_montecarlo`

### T4 — Collateral Cash-Flow (`notebooks/t4_collateral/`) · champion: panel DSCR/occupancy forecast + cap-rate valuation · challengers: alternative time-series specs, segmented vs pooled
- [ ] `t4_p1_dscr_paths`
- [ ] `t4_p2_caprate_value`
- [ ] `t4_p3_integration`

---

## Standing design constraints (Brief §3 — the honest data facts)

1. **DSCR history is ANNUAL** → T2 is an annual-step hazard; the monthly Main File supplies delinquency status and event timing. A stated modeling choice, not a limitation.
2. **Rare events** → penalized / Bayesian methods, careful cross-validation, pooled-cohort framing; severity is a small-sample problem and the write-ups say so.
3. **DUS loss-sharing waterfall** (lender first ~5% of UPB, tiered 25% / 10%, capped at 20% of original UPB) → implement verbatim from the QRG; gross vs. net loss are distinct objects.
4. **Four DSCR definitions by period** (Lender UW / UW Actual / UW NCF / Deal UW NCF) → reconcile in T0 before any model touches DSCR — this is the silent-error risk.

---

## Working protocol (encoded once — chats need not restate it)

- One notebook per project, named for its directory slot (e.g. `t2_p2_hazard.ipynb` in `notebooks/t2_surveillance_pd/`).
- Cell 1: introduction + theory + notebook skeleton. Cell 2: paths, imports, setup.
- Every section thereafter: introduction + theory first; **Python code only on explicit request.**
- Theory questions are answered with a three-way address: position on the Epistemological Ladder (object · Fork 1/2/3 coordinate · Layer-0 defects in play) · the project it serves · the reading-list row that covers it.
- Notebook request → notebook. Theory request → global map + textbook references. No protocol recaps.
- Raw data is never committed; small figures and metric tables always are.

---

## Decision log

| Date | Decision | Rationale |
|---|---|---|
| 2026-07 | Fannie Mae MFLPD over Freddie public data | Richest public MF credit dataset; methods identical across GSEs; framed as "GSE (DUS) data," with the K-deal note in the README |
| 2026-07 | T2 specified as annual-step discrete hazard | DSCR updates annually — grain follows the data |
| 2026-07 | ISLP replaces ESL as the ML refresher | Python labs, free, survival bridge (Ch 11); ESL Ch 10 kept shelf-only; Chen–Guestrin cited for XGBoost |
| 2026-07 | `cloud/` folder deferred | No job at scale yet; add only when one appears |
| 2026-07 | Repo scaffolded by script, `.gitignore` written before first commit | Single-Family lesson: hygiene from commit one |
|  |  |  |

---

## Parking lot — open questions

- [ ] Confirm exact MFLPD field names vs. Brief §3 once registered (Step 1 gate for T0).
- [ ] Choose the Tier-1 cap-rate paper: Chervachidze–Wheaton (2013) vs. Sivitanides et al. (2001) — decide at T4.P2.
- [ ] Hierarchical pooling across property types/markets in T1.P2: implement (BDA3 Ch 5 gate) or document as an honest paragraph.
- [ ] Pull DUS Prepayment History from Data Dynamics for the T2 competing-risks prepay leg — confirm coverage and grain.
- [ ] Decide small-artifact policy: which fitted models (if any) get force-added to `models/` after training-data stripping.

---

## Data landscape — quick reference (full map: Brief §3)

| Source | Grain | Feeds |
|---|---|---|
| MFLPD Main File (62 attrs, 72k+ loans) | loan-month (~3.4M rows) | T1, T2, T3 |
| MFLPD Historical Annual DSCR | loan-year | T2 (the time-varying driver) |
| Credit Events & Loss Sharing QRG | event / reference | T3 severity + waterfall spec |
| Underwritten DSCR Type QRG | reference | every DSCR use, reconciled in T0 |
| FRED / Census / BLS macro | series | T2 covariates, T3 scenarios, T4 |
| DUS Prepayment History | loan-level | T2 competing-risks prepay leg |
| Freddie AIMI / K-deal disclosures (optional) | reference | cross-check + README framing |

---

## Companion documents

- `Multifamily_Kickoff_Brief` — objective, verified data map, treadmill architecture, locked directory (§6), champion/challenger completeness standard (§5)
- `reports/reading_list.md` — Tier 1 (necessary, ~750 pp) / Tier 2 (à la carte) with progress checkboxes
- Epistemological Ladder — the global map; the portfolio's fork-coordinate table and layer anchors are seeded in the project chat
- `JOB DESCRIPTION` — scope anchor: collateral-centered, interpretable models, testing/backtesting/stress, documentation for model oversight
