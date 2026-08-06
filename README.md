# Multifamily Credit Risk Portfolio

An end-to-end GSE-style credit risk system built on Fannie Mae Multifamily Loan
Performance Data (72,379 loans, 498,170 loan-years, 2000–2025): origination PD,
competing-risks surveillance hazards, loss severity, and collateral dynamics —
assembled into a CECL expected-loss engine that prices a **$538bn active book at
$627M baseline and $1,408M under the severely adverse supervisory scenario**,
with PD–LGD dependence **measured at +$155M** rather than assumed via copula.

Every model is validated out-of-time. Negative results are kept.

---

## Headline results

| Object | Result |
|---|---|
| Origination scorecard | CV AUC **0.866** — equal to a LightGBM challenger (0.863): explainability costs nothing here |
| Origination, out-of-vintage | AUC **0.645** — the vintage-confound share of the pooled figure, measured |
| Surveillance hazard, out-of-time | AUC **0.959** across COVID, the 2021 refi boom, and the 2023 rate freeze |
| Competing-risks correction | lifetime default **3.21% → 1.64%** — a 2× overstatement from treating prepayment as censoring |
| Loss given default | two-part model (atom gates + Beta regression), downturn shift γ = +0.470 |
| Expected loss (CECL) | **$627M baseline → $1,408M adverse (2.25×)** |
| PD–LGD dependence | **+$155M** — joint stress exceeds the sum of separate stresses |
| Collateral at default | contemporaneous coverage ratio triples severity R² (0.165 → 0.582) |

---

## The expected-loss equation

$$\mathrm{EL}_i = \sum_{t} v_i(t)\, S_i(t-1)\, h_{D,i}(t)\, \mathrm{EAD}_i(t)\, \mathrm{LGD}_i(t)$$

| Factor | Meaning | Built in |
|---|---|---|
| $v_i(t)$ | discount at the loan's own note rate (CECL basis) | T3.P4 |
| $S_i(t-1)$ | probability still alive entering year $t$ | T2.P2 (competing risks) |
| $h_{D,i}(t)$ | annual default hazard, scenario-conditioned | T2.P3 (macro dial) |
| $\mathrm{EAD}_i(t)$ | scheduled balance × accrual wedge | T3.P3 |
| $\mathrm{LGD}_i(t)$ | severity, era-shifted under stress | T3.P1–P2 |

---

## The four treadmills

### T1 — Origination PD · `notebooks/t1_origination_pd/`
Scoring a loan on day zero, using only what is knowable at acquisition.

| Notebook | Delivers |
|---|---|
| `t1_p1_origination_scorecard` | WOE binning (optbinning, monotonic constraints), points table, GBM challenger |
| `t1_p2_lifetime_pd` | origination-conditional cumulative incidence; prices the 16,473 loans a fixed horizon must exclude |
| `t1_p3_grading` | 6-grade master scale, monotone and calibrated (a 7-grade draft was merged after a two-loan inversion) |
| `t1_p4_vintage_validation` | out-of-vintage test; origination-time macro rejected with mechanism |

### T2 — Surveillance PD · `notebooks/t2_surveillance_pd/`
Annual default hazard on a person-period panel, refreshed as behaviour updates.

| Notebook | Delivers |
|---|---|
| `t2_p1_default_hazard` | discrete-time logit hazard; four-estimator agreement (logit / cloglog / Poisson / Cox) |
| `t2_p2_competing_risks` | three cause-specific hazards {default, prepay, maturity}; the CIF replacing 1−KM |
| `t2_p3_macro_hazards` | the scenario dial — macro explains default, **fails** for prepayment (burnout, yield maintenance), both documented |
| `t2_p4_assembly_validation` | out-of-time backtest; the rate freeze explained as one mechanism producing two opposite misses |

### T3 — Loss severity · `notebooks/t3_loss_severity/`
How much is lost, given default — and the engine that multiplies everything.

| Notebook | Delivers |
|---|---|
| `t3_p1_marginal_lgd` | five-model audit; champion = atom gates + Beta regression with a DSCR spline |
| `t3_p2_downturn_lgd` | era factor; DFAST commercial-property bridge; downturn severity table |
| `t3_p3_ead` | EAD = scheduled amortization × 1.0058; CCF ≡ 1; structure tested and declined |
| `t3_p4_expected_loss_engine` | **the CECL engine**; four-way stress decomposition isolating PD–LGD dependence |

### T4 — Collateral · `notebooks/t4_collateral/`
The property beneath the loan: cash-flow coverage and collateral value.

| Notebook | Delivers |
|---|---|
| `t4_p1_dscr_dynamics` | statement census; the recurring missingness explained (uncovered loans are 41.5% subordinate liens) |
| `t4_p2_dscr_transitions` | multinomial state model (proportional odds rejected, LR 10,820); out-of-time breach AUC 0.842 |
| `t4_p2b_absorbing_chain` | $N=(I-Q)^{-1}$, $B=NR$: lifetime PD by coverage state, agreeing with T2's CIF within a factor of two |
| `t4_p3_occupancy_signal` | **a negative result, kept**: 0.0000 change across 5.1M consecutive month pairs — the field is static |
| `t4_p4_foreclosure_value` | collateral coverage triples severity R²; the LTV puzzle resolved |

---

## Three cross-treadmill findings

**What behavioural information is worth.** Origination AUC 0.645 versus
surveillance AUC 0.959 — the same book, the same event, two information sets.

**The LTV puzzle, resolved.** Origination LTV predicts *frequency* but is dead
in *severity*; collateral coverage measured at the loss moment dominates
severity (coefficient −1.505, z = −10.6). Leverage always mattered — it was
being measured 62 months too early.

**The freeze, measured three ways.** The 2023–25 prepayment collapse appears as
an exit-door migration in T2.P4, as a survival channel inside the 2.25× reserve
multiplier in T3.P4, and as time-to-absorption rising from 8.9 to 13.6 years in
T4.P2b — three frameworks, one mechanism.

---

## Reproducing

```bash
python -m venv .venv && .venv/Scripts/activate     # Windows
pip install -r requirements.txt
```

The MFLPD source data is **not redistributed** (Fannie Mae terms). Download from
the [Fannie Mae Data Dynamics portal](https://datadynamics.fanniemae.com/) and
build the DuckDB database with the scripts in `src/data/`. DFAST scenario files
(public domain, Federal Reserve) are included under `data/scenarios/`.

Notebooks are top-to-bottom replayable; each opens with assertion gates on row
counts and event totals, so a broken upstream step fails loudly rather than
silently.

---

## Honest limitations

- **Prepayment is under-modelled.** Lockout and yield-maintenance provisions are
  not parsed, so the prepayment hazard rides on the balloon clock and an era
  overlay rather than the contractual machinery that actually governs it.
- **The DSCR transition chain is time-homogeneous.** It has no age dimension and
  therefore cannot represent the balloon wall, where 70% of survivors exit in a
  single year.
- **Collateral coverage is partly endogenous to the loss target.** Tested and
  quantified in T4.P4 (0.6% exact matches, but Spearman 0.415 between the
  regressor and the residual gap) — the R² gain is real but inflated, and the
  variable is valid for ex-post explanation, not forward-looking severity.
- **Scenario mapping involves proxies.** Rent inflation from CPI, commercial
  vacancy held flat — no DFAST line exists for either.

---

## Standing protocols

Nine rules earned through failures documented in the notebooks — among them:
an SVD identifiability gate before every fit (a natural-spline basis silently
spanned the constant); Newton rather than IRLS at rare-event rates (IRLS
reported `converged=True` while running to 10¹⁵); **freshness testing** before
using any time-varying field (which killed the occupancy signal); and
**circularity testing** before claiming a new variable improves a model. Full
list in [`PROJECT_CONTEXT.md`](PROJECT_CONTEXT.md).

---

*Built as independent research. Not affiliated with Fannie Mae.*
