# Frozen results — the contract

Every number the manuscript may assert, with its provenance and the sentence it
licenses. Nothing goes into the abstract, a table, a figure caption or the
conclusions unless it appears below. Each entry carries a **forbidden** line,
because most of these numbers arrived by killing an earlier claim and the
earlier claim must not return during writing.

Read the fields as: **script** → **object** → **population and filters** →
**sampling unit** → **n** → **statistic** → **interval** → **CoGTF**.

---

## 0. Population and sample flow

    6,008 layers with a full measured retention curve
    1,003 profiles represented
      992 with at least two measured layers
      579 with >=70% of layers at sand >=85%          <- the eligible population

- **script** `final_sandy_analysis.R`, `d1_full_and_dispersion.R`
- **object** `data/final_sandy_set.rds`, `data/d1_all_eligible.rds`
- **filters** sand ≥ 85% at layer level; ≥ 70% of a profile's layers sandy
- **unit** layer for retention, profile for everything propagated
- **texture** sand median 92.2% (IQR 80.2–96.2); 4,077 layers at sand ≥ 85%;
  USDA class sand 3,797, loamy sand 551; 242 layers (4%) carry compound
  designations such as Bw/Bh

Subsets, each used only where required:

| subset | n | why |
|---|---|---|
| eligible | 579 | headline D1 analysis, all products |
| reaching 30 cm | 320 | the 0–30 cm fixed-depth band decomposition needs D1_obs ≥ 30 |
| common to all six | 84 | cross-product sensitivity only, never the headline |
| per product | 229–578 | coverage differs; comparisons paired within product |

Product coverage: POLARIS 578, ROSETTA 3 555, CoGTF 554, SOLUS100+R3 459,
gSSURGO 310, Schaap 229.

> **Allowed** "579 profiles in which at least 70% of measured layers contained
> ≥85% sand." / "Coverage differed among products, so every comparison was
> paired within product against the same measured horizons."
>
> **Forbidden** "589 spodic horizons in 294 profiles" — that was the abandoned
> population. "1,003 profiles with at least two layers" — 992. "44,231 sandy
> Florida records" — those were long-format rows, not layers.

### The 500-profile cap, retired

A simple random, unstratified draw, `set.seed(7)`, reproducible and matching the
stored result row for row; the 500 and the 79 left out were indistinguishable on
sand, depth, layer count, layer thickness, θ at 3.5 cm and Bh frequency (all
p ≥ 0.49). It bounded the runtime of the per-centimetre raw-point integration,
not a λ grid. The integrator is now vectorised — the required heads take only
150 distinct values, so a profile is one 150×150 matrix — and reproduces the
stored result at **exactly zero difference**. All 579 are used; the median moved
31.8 → 31.7 cm.

> **Allowed** in the reproducibility record only: "The final analysis used all
> 579 eligible profiles."
>
> **Forbidden** presenting 500 as the analysis population, or attributing the
> cap to the λ grid.

### The 320-profile band subset

Compositionally similar to the 259 excluded — sand 95.4 vs 95.5% (p = 0.19),
depth 203 cm (p = 0.08), six layers (p = 0.51), Bh in 42 vs 46% (p = 0.32) — and
**intentionally later-releasing**, because D1_obs ≥ 30 cm is the criterion.

> **Allowed** "compositionally similar to the remaining profiles but
> intentionally representing profiles with later observed release."
>
> **Forbidden** "representative of the set", or transferring the band
> decomposition to the excluded profiles.

---

## 1. Transferability — near-saturated retention bias

Product minus measured θ, cm³ cm⁻³, at ten standardised heads.

- **script** `screen_and_d1.R` (screened), `final_sandy_analysis.R` (population)
- **unit** layer · **n** at sand ≥ 85% after the physical screen: POLARIS 4,072,
  ROSETTA 3 4,062, CoGTF 3,943, SOLUS100+R3 3,935, Schaap 3,120, gSSURGO 2,035
- **statistic** median over layers, no fit on the measured side
- **interval** none reported; sensitivity instead — thresholds 85/90/92%, USDA
  sand and loamy sand separately, compound designations excluded (n = 3,861),
  and the pattern holds in all
- **CoGTF** separated, marked, never averaged with the five

| head, cm | 4 | 20 | 30 | 45 | 60 | 80 | 100 | 150 | 200 | 345 |
|---|---|---|---|---|---|---|---|---|---|---|
| measured θ | 0.387 | 0.361 | 0.339 | 0.261 | 0.187 | 0.137 | 0.113 | 0.090 | 0.080 | 0.068 |
| POLARIS | +0.021 | −0.073 | −0.088 | −0.046 | 0.000 | +0.027 | +0.033 | +0.032 | +0.027 | +0.018 |
| gSSURGO | −0.023 | −0.065 | −0.080 | −0.033 | +0.015 | +0.037 | +0.044 | +0.038 | +0.031 | +0.018 |
| ROSETTA 3 | −0.023 | −0.041 | −0.083 | −0.081 | −0.055 | −0.037 | −0.027 | −0.020 | −0.017 | −0.011 |
| SOLUS100+R3 | −0.017 | −0.041 | −0.106 | −0.113 | −0.082 | −0.055 | −0.042 | −0.029 | −0.023 | −0.014 |
| Schaap | +0.021 | +0.022 | +0.023 | +0.067 | +0.103 | +0.120 | +0.118 | +0.098 | +0.084 | +0.061 |
| CoGTF \* | +0.012 | +0.010 | +0.005 | +0.021 | +0.034 | +0.036 | +0.031 | +0.017 | +0.011 | +0.007 |

> **Allowed** "Errors were systematic and product-specific, and their sign
> reversed with pressure head for four of the six."
>
> **Forbidden** "four independent products agree, so the reference is wrong" —
> three of six are ROSETTA 3 underneath. Any claim framed on α as a ratio;
> the analysis is on water contents. The pre-screen Schaap row
> (+0.013, +0.016, +0.018, ...) — 899 of 4,077 sandy layers entered it through
> vg() at n = 1, where the exponent is 0 and vg returns theta_s, which is 0 for
> the full sentinels.

---

## 2. Pedological specificity — Bh against its own E

- **script** `verify_bh_vs_e.R` (the counts), `shape_mediation.R` (the
  adjustment), `verify_horizon_effect.R`, `spodic_controls.R`
- **unit** profile (paired Bh–E within the same profile), aggregated as the
  median bias per horizon type per profile
- **outcome** signed bias at 30–60 cm for direction; absolute bias for magnitude
- **interval** 1,000–2,000 bootstrap resamples of **profiles**, never layers

**Two distinct quantities, and they are not interchangeable.** An earlier version
counted `bias_Bh − bias_E < 0`, which measures *direction*, and reported it as
though it measured *magnitude*. For a wet-biased product a more negative bias is
a bias closer to zero, so that count reports "Bh worse" for horizons whose error
is in fact smaller.

| product | bias at E | **Bh drier than its E** | **Bh error larger than its E** | *n* |
|---|---|---|---|---|
| POLARIS | −0.027 dry | 87% (83–91) | 76% (71–81) | 279 |
| gSSURGO | −0.015 dry | 83% (77–88) | 73% (65–80) | 150 |
| ROSETTA 3 | −0.072 dry | 68% (62–73) | 65% (59–71) | 279 |
| SOLUS100+R3 | −0.096 dry | 81% (76–85) | 80% (75–85) | 278 |
| Schaap | **+0.073 wet** | 69% (64–75) | **41% (35–46)** | 275 |
| CoGTF \* | **+0.039 wet** | 89% (85–93) | **47% (41–53)** | 269 |

In Table 3 the same distinction appears at stratum level: the **signed** bias is
most negative in the Bh stratum for all six products, but the **absolute** bias
is largest in Bh for only four — for Schaap it is the smallest in its row
(+0.013 against +0.065 at E) and for CoGTF the third largest.

**Shape adjustment** (on the 260–270 profiles per product where P60 is defined;
P60 = (θ20 − θ60)/(θ20 − θ100), the fraction of 20–100 cm drainage completed by
60 cm): the Bh coefficient falls by 33% (CoGTF), 47% (SOLUS100+R3), 58% (Schaap),
61% (POLARIS), 63% (gSSURGO), 87% (ROSETTA 3). The residual excludes zero in five
of six; only ROSETTA 3 reaches −0.004 (−0.009, +0.001).

> **Allowed** "Every product placed the Bh horizon drier than the paired E
> horizon of the same profile, in 68–89% of profiles." / "This became a larger
> absolute error only in the four products already biased dry." / "Adjustment for
> the observed position of water release substantially attenuated, but generally
> did not eliminate, the Bh-associated difference."
>
> **Forbidden** "the error was larger in Bh in 67–89% of profiles" — that mixes
> the directional count with a magnitude claim, and is false for Schaap (41%) and
> CoGTF (47%). "Bh has the largest absolute bias in every product" — four of six.
> The word *mediation* in its formal sense. "Bh is worse because its curves are
> flat" — the residual excludes zero in five of six. Any use of log₁₀α as the
> outcome.

---

## 3. Cross-scale propagation

- **script** `scale_coupling.R`, `where_the_error_sits.R`
- **unit** profile · **statistic** Spearman ρ within product; band means

Signed net horizon error against signed D1 error: ρ = 0.50–0.68 for the five
external products (all p < 10⁻⁴), 0.18 for CoGTF. Mean absolute horizon error
against |ΔD1|: ρ = 0.07–0.33, much weaker.

Excess volume already released at each profile's **observed** D1, by the band it
came from — means, so the bands add to the total exactly; **320 profiles**
(per product 158–320 by coverage); all bands lie inside 0–D1_obs:

| product | 0–10 cm | 10–20 | 20–30 | total | share 0–10 | n |
|---|---|---|---|---|---|---|
| POLARIS | 1.487 | 1.479 | 0.983 | 3.949 | 38% | 320 |
| gSSURGO | 0.867 | 0.920 | 0.625 | 2.413 | 36% | 175 |
| ROSETTA 3 | 0.761 | 0.476 | 0.130 | 1.367 | 56% | 314 |
| SOLUS100+R3 | 1.100 | 0.633 | 0.160 | 1.892 | 58% | 255 |
| Schaap | 0.057 | 0.136 | 0.041 | 0.234 | 25% | 158 |
| CoGTF \* | 0.197 | 0.108 | −0.009 | 0.295 | 67% | 312 |

Identity check: V_obs = 0.999 cm at the observed D1 by construction; POLARIS
V_prod = 5.354; median excess 4.09 cm (IQR 3.24–5.03).

> **Allowed** "the contribution of the 0–30 cm interval"; "intervals that had
> not yet contributed before the observed release threshold".
>
> **Forbidden** calling this a decomposition of the whole profile — it covers
> 0–30 cm only. "POLARIS concentrates its error in the top 20 cm" — its 0–10 cm
> share is 38%, lower than ROSETTA's 56%. "ROSETTA errs uniformly over
> 0–150 cm" — nothing was measured below 30 cm. Any table where band medians are
> compared with a median of sums.

---

## 4. Spatial discrimination

- **script** `screen_and_d1.R` (guards, both saturation references, dbNSE),
  `population_sensitivity.R` (filter sweep, unrestricted run, demeaning)
- **object** `data/d1_corrected.rds`, `data/corrected_metrics.rds`,
  `data/d1_all992.rds`, `data/filter_sweep.rds`
- **unit** profile · **interval** 2,000 bootstrap resamples of profiles
- **CoGTF** separated, and used as the control that the population restriction
  does not compress mechanically

**Parameters are screened before integration.** α in [1e-4, 0.5] cm⁻¹, n > 1,
θs > θr, θs in a possible porosity. The old guard tested only α > 0 and n > 1.
The screen removes 33 divergent gSSURGO fits (α up to 4.09e10 cm⁻¹) and 1,154
Schaap nodata sentinels, which carry n exactly 1 and `schaap_status == "ok"`.

**Accuracy is reported on the clamped, like-for-like saturation reference.** The
measurement begins at 3.5 cm suction; each product was integrating its own θs from
h = 0. Clamping products to their own θ(3.5) moves median D1 by +2.77 cm (POLARIS),
+2.20 (gSSURGO), +0.64 (Schaap), +0.16 (CoGTF), +0.04 (ROSETTA 3), +0.01 (SOLUS).
Free-reference values in parentheses.

**All values below are on the CLAMPED reference**, which is what Table 3 of the
manuscript reports. Free-reference values live in the comparison block above and
in Supplementary Table S4, nowhere else.

| product | n | accuracy (cm) | SD ratio | trimmed | IQR | Spearman (95% CI) | slope | **dbNSE** | **ceiling** | p99−p1 |
|---|---|---|---|---|---|---|---|---|---|---|
| MEASURED | 579 | ref | ref | ref | ref | ref | ref | ref | ref | 41.6 |
| POLARIS | 574 | −13.8 | 0.192 | 0.122 | 0.111 | +0.029 (−0.05, +0.11) | 0.00 | −0.029 | 0.0004 | 9.7 |
| gSSURGO | 290 | −7.1 | 0.998 | 0.269 | 0.186 | **−0.288 (−0.40, −0.18)** | −0.14 | **−1.215** | **0** | 77.5 |
| ROSETTA 3 | 555 | **−2.5** | 0.096 | **0.080** | 0.067 | +0.061 (−0.02, +0.14) | 0.00 | **−0.002** | **0.0015** | **4.2** |
| SOLUS100+R3 | 459 | −3.4 | 0.136 | 0.101 | 0.101 | +0.004 (−0.09, +0.10) | −0.00 | −0.021 | **0** | 6.0 |
| Schaap | 229 | +4.4 | 0.567 | 0.547 | 0.586 | −0.023 (−0.16, +0.11) | 0.01 | −0.307 | 0.0002 | 21.5 |
| CoGTF \* | 554 | +0.7 | 0.759 | 0.703 | 0.665 | **+0.722 (+0.67, +0.77)** | 0.54 | **+0.510** | 0.5123 | 33.0 |

**Screen counts.** The physical screen removes **70** gSSURGO layers (α above
0.5 cm⁻¹, maximum 4.09e10) and 1,154 Schaap nodata sentinels. An earlier audit
quoted 33 for gSSURGO; that counted α above 1 cm⁻¹, not the screen's 0.5 bound.
Profiles common to all six products **after** the screen: 78; before it, 84.
Table 1 reports pre-screen coverage, Table 5 post-screen, and the text says so.

**ROSETTA member.** `model_code` is 2, the texture-only member, in 5,883 of 5,951
layers; 3 in 29 and −1 in 39. Measured bulk density is finite in **0 of 6,008**
records, which is why. SOLUS supplies its own on 5,952 layers, so that arm ran R3H3.

**Discreteness**, on `data/d1_corrected.rds`. Distinct values of D1 rounded to
0.1 cm, and the share of profiles in the five commonest: measured 283 of 579 (5%);
ROSETTA 3 **43 of 555 (41%)**; SOLUS100+R3 54 of 459 (33%); POLARIS 76 of 574
(24%); gSSURGO 99 of 290 (18%); Schaap 108 of 229 (10%); CoGTF 237 of 554 (6%).
Report as observed; the cause was not tested.

### The saturation reference: CLAMPED is the reporting default

Every quantity in Table 3 and every figure is on the **clamped** reference, with
the measurement and each product both referenced to 3.5 cm suction. An earlier
version reported accuracy clamped and every other column free, within the same
row, which the contract already forbade. Free-reference values go to
Supplementary Table S4 only.

| product | trimSD free | trimSD clamped | span free | span clamped | dbNSE free | dbNSE clamped |
|---|---|---|---|---|---|---|
| POLARIS | 0.126 | **0.122** | 9.7 | **9.7** | −0.031 | **−0.029** |
| gSSURGO | 0.366 | **0.269** | 82.9 | **77.5** | −1.379 | **−1.215** |
| ROSETTA 3 | 0.073 | **0.080** | 3.7 | **4.2** | −0.001 | **−0.002** |
| SOLUS100+R3 | 0.098 | **0.101** | 5.5 | **6.0** | −0.018 | **−0.021** |
| Schaap | 0.507 | **0.547** | 20.4 | **21.5** | −0.267 | **−0.307** |
| CoGTF \* | 0.720 | **0.703** | 34.4 | **33.0** | +0.509 | **+0.510** |

> **Forbidden** the 3.7 cm span, which is the free-reference value; the paired
> clamped span is **4.2 cm**. Mixing references within a row.

### The identity linking the criteria, and the ceiling

- **script** `efficiency_ceiling.R` · **object** `data/identity_ceiling.rds`

The debiased Nash-Sutcliffe efficiency is exactly **NSE_db = 2αr − α²**, with
α = SD(pred)/SD(obs) and r the **Pearson** correlation. Verified against the
computed efficiencies on all six products: largest |difference| **1.6e-15**. It
is an algebraic identity, not an approximation.

Maximising over admissible α gives the **ceiling**: r² if r ≥ 0, attained at
α = r; and **0 if r < 0**, attained at α = 0, that is by predicting the
population mean everywhere. The r² form alone would be wrong for a negative
correlation, because α cannot be negative.

| product | α | r (Pearson) | achieved | **ceiling** | 95% CI | α − r |
|---|---|---|---|---|---|---|
| POLARIS | 0.194 | +0.017 | −0.0314 | 0.0003 | 0–0.0078 | 0.178 |
| gSSURGO | 1.047 | −0.135 | −1.3795 | **0** | 0–0 | 1.047 |
| ROSETTA 3 | 0.086 | +0.037 | −0.0011 | **0.0013** | 0–0.0132 | 0.050 |
| SOLUS100+R3 | 0.127 | −0.007 | −0.0179 | **0** | 0–0.0058 | 0.127 |
| Schaap | 0.533 | +0.016 | −0.2668 | 0.0003 | 0–0.0213 | 0.517 |
| CoGTF \* | 0.775 | +0.716 | +0.5090 | 0.5125 | 0.443–0.585 | 0.059 |

**Calibration.** For the population conditional-mean optimum, Cov(f\*,Y) = Var(f\*)
gives α = r. ROSETTA 3 (α − r = 0.050) and CoGTF (0.059) satisfy it; the other
four emit dispersion their correlation does not justify. **At their ceiling:**
ROSETTA 3, shortfall 0.0025; CoGTF, 0.0035.

> **Allowed** "ROSETTA 3 sits at its ceiling, and its ceiling is 0.0013." /
> "No rescaling of dispersion raises the efficiency above r²." / "α = r is the
> calibration condition a conditional-mean predictor satisfies."
>
> **Forbidden** quoting the ceiling as r² for gSSURGO or SOLUS100+R3, whose
> Pearson r is negative: their ceiling is 0. Substituting the Spearman
> coefficient for r in the identity; the identity is Pearson-scale and the
> Spearman column is the ordering statistic. Calling ROSETTA 3 miscalibrated: it
> is calibrated, and the ceiling is what is low. Presenting α = r as a guarantee
> for a fitted model out of sample rather than as a diagnostic.

### Clustered simultaneous band, and cross-validated recalibration

- **script** `band_and_recalibration.R` · **objects** `data/target_family_band.rds`,
  `data/cv_recalibration.rds`

**Clustering unit is the mapped soil component**, not the profile: 579 profiles in
153 components, median 2 each, largest holding 3.3%. For the target family the
band is **simultaneous** (sup-t): one draw reused at every target, deviation
standardised by its own bootstrap SE, 95th percentile of the maximum as the
common multiplier. Multipliers 2.32 to 2.44 against 1.96 pointwise.

**Under that band the rise with target separates for ROSETTA 3, SOLUS100+R3 and
gSSURGO only.** POLARIS, Schaap and CoGTF overlap; no change with target is
established for them.

**Cross-validated free-slope affine recalibration**, 10 folds by component:

| product | D1 as issued | D1 in-sample | **D1 out-of-fold** | V(120) out-of-fold |
|---|---|---|---|---|
| POLARIS | −0.029 | 0.000 | **−0.008** | +0.035 |
| gSSURGO | −1.215 | +0.012 | **−0.420** | +0.017 |
| ROSETTA 3 | −0.002 | +0.001 | **−0.006** | **+0.233** |
| SOLUS100+R3 | −0.021 | 0.000 | **−0.011** | +0.071 |
| Schaap | −0.307 | 0.000 | **−0.025** | +0.002 |
| CoGTF \* | +0.510 | +0.512 | **+0.502** | +0.535 |

> **Allowed** "at D1 no external product reaches zero even under a free-slope
> recalibration fitted out of fold, so the conclusion does not depend on the
> non-negative-slope restriction". / "the rise with target is established for
> three products, not six".
>
> **Forbidden** "none beats a constant" without naming the target: at V(120) a
> recalibrated ROSETTA 3 reaches +0.233. Quoting gSSURGO's in-sample +0.012 as
> attainable; out of fold it is −0.420. Reading the family as six rising curves;
> only three separate under the simultaneous band.

### The target family

- **script** `target_family.R` · **object** `data/target_family.rds`

D1 is one level set of V(d). Evaluated on the drained volume itself, Spearman
rises with depth: ROSETTA 3 from +0.061 at D1 to +0.508 at V(120), SOLUS from
+0.004 to +0.310, gSSURGO from −0.288 to +0.214. CoGTF is flat, 0.70 to 0.80.

**The control settles the reading.** Partialling out depth-weighted measured sand
and clay over 0 to 120 cm plus maximum measured depth collapses ROSETTA 3's
Pearson r at V(120) from **0.498 to 0.008** and SOLUS from 0.302 to −0.010, while
CoGTF moves only 0.739 to 0.709. The measured-texture ceiling on the target rises
from r = 0.160 at D1 to r = 0.514 at V(120). ROSETTA 3 captures 24% of that
ceiling at D1 and 97% at V(120).

Non-overlapping increments, ROSETTA 3: +0.029 (0 to 30 cm), +0.371 (30 to 60),
+0.372 (60 to 90), +0.547 (90 to 120). No product has skill in the upper 30 cm.

> **Allowed** "the products do not improve with depth; the target becomes
> texture-resolvable with depth". / "each texture-driven product carries the
> textural component and nothing else at every target".
>
> **Forbidden** "the products recover roughly half the attainable correlation at
> drain depth" or any wording implying the products gain skill with depth: the
> control refutes it. Stating any rank correlation without naming the target.

**Paired spans** (measured and predicted on the same profiles): ROSETTA 3 42.0
against 3.7 cm, ratio 0.089. SOLUS 42.0 against 5.5. POLARIS 41.6 against 9.7.
Schaap 37.3 against 20.4. CoGTF 41.8 against 34.4. gSSURGO 41.0 against 82.9.

**The restriction objection is answered, not assumed away.** Filter sweep over 19
settings: CoGTF's trimmed ratio stays 0.710 to 0.742, including no filter at all,
while ROSETTA 3 falls monotonically 0.353 → 0.053 as the sand threshold rises. A
mechanical consequence of restriction would move both. De-restriction buys spread
but not skill: ROSETTA RMSE 9.63 → 12.82 cm, dbNSE −0.00 → −0.08. The pooled rank
correlation is a between-stratum artefact: ROSETTA pooled +0.204, stratum-demeaned
+0.082, sand-decile-demeaned +0.011, partialled on sand −0.073; CoGTF +0.723,
+0.710, +0.726, +0.716. Observed median D1 is 31.7 cm inside the stratum and 37.5
outside (Wilcoxon p = 1.1e-15).

**Context for the reference.** ICC of observed D1 by mapped soil series is 0.156
(526 profiles, 100 series), against 0.586 for profile sand. Leon spans 46.2 cm on
19 profiles. Only 13% of within-series variance is measurement error. Stripping
within-series variation from both sides still leaves a between-series dispersion
ratio of 0.13 for ROSETTA 3, so the compression survives the objection.

> **Allowed** "no detectable association" for the four; "weak inverse association"
> for gSSURGO at −0.29; "none beat a constant prediction of the population mean";
> "42.0 cm measured against 3.7 cm predicted **on the same 555 profiles**";
> "the compression tracks the covariate set, not the sampling".
>
> **Forbidden** "41.6 cm against 3.7 cm" without naming the population and without
> pairing, since the paired measured span is 42.0. Quoting accuracy on the free
> reference without saying so. Any use of the pre-screen gSSURGO Spearman of
> −0.24 or the pre-screen Schaap bias row. Attributing the compression to
> squared-error training or to ensembling: CoGTF is a squared-error tree ensemble
> and holds 0.72 at every filter setting. Using CoGTF to argue that measurement
> noise is excluded: reliability of D1_obs is 0.89 estimated directly from
> residual resampling, which is the argument that works.

## Withdrawn

Claims tested and abandoned, with what killed each:

- "cemented spodic horizons" — zero of 589 carry an `m` suffix
- "a factor of four in α" — inflated; the non-parametric test gave less
- "four independent products agree" — three of six are ROSETTA 3 underneath
- "the error is a shape error" — α is a head-axis scale parameter; refitting with
  a horizontal factor leaves 14–17% irreducible shape
- "the U-shape is the training centroid" — died against a non-parametric metric
- "Bh is worse because its curves are flat" — residual excludes zero in five of six
- "the error was larger in Bh in 67-89% of profiles" — that was the DIRECTIONAL
  count (Bh drier than E) presented as a magnitude claim; on absolute error it is
  65-80% for the four dry-biased products but 41% (Schaap) and 47% (CoGTF)
- "Bh has the largest absolute bias in every stratum table row" — four of six
- "CoGTF gets D1 right by vertical compensation" — compensation index median 0.21
- "horizon error does not predict profile error" — signed net error ρ 0.50–0.68
- "POLARIS concentrates its error in the top 20 cm" — 38%, below ROSETTA's 56%
- "ROSETTA errs uniformly over 0–150 cm" — nothing measured below 30 cm
- "the products compress observed variability" — as first written it was false for
  gSSURGO; compression is recovered only with robust statistics
- "attenuation cannot account for the external results" — CoGTF is in-sample
- "the products compress because squared-error training and ensembling shrink
  variance" — CoGTF is a squared-error tree ensemble and does not compress
- "gSSURGO reproduces the observed dispersion" (untrimmed SD 1.07) — its trimmed
  ratio is 0.37 and its IQR ratio 0.24 once divergent fits are screened
- "POLARIS median error −16.6 cm" as a like-for-like figure — that is the free
  saturation reference; clamped it is −13.8
- the Schaap retention bias row as published — 899 of 4,077 sandy layers entered
  it through vg() at n = 1, where the exponent is 0 and vg returns theta_s = 0
- "the analysis is broken" — an independently written integrator reproduced
  data/d1_all_eligible.rds at exactly 0.000e+00 on all 579 profiles, is exact
  against analytic solutions, and is grid-converged
- "measuring α in the field would test this" — inverse-estimated α is a different
  quantity, and there is no field campaign
- the 68-well design — 2 of 68 wells qualify, none on a Spodosol

## Scripts

All paths are relative to the repository root and every script is run from there.

| script | produces |
|---|---|
| `analysis/final_sandy_analysis.R` | population, retention bias at each measured head |
| `analysis/screen_and_d1.R` | parameter screen, D1 on both saturation references, dbNSE |
| `analysis/population_sensitivity.R` | filter sweep, unrestricted population, demeaning |
| `analysis/verify_bh_vs_e.R` | the Bh against E contrast, direction and magnitude |
| `analysis/shape_mediation.R` | the P60 shape adjustment |
| `analysis/where_the_error_sits.R` | the 0 to 30 cm band attribution |
| `analysis/d1_distribution_shape.R` | tail and discreteness diagnosis |
| `analysis/d1_sensitivity.R` | threshold and interpolation sensitivity |
| `analysis/d1_full_and_dispersion.R` | the sample audit and the pre-correction baseline |
| `analysis/vzj_supplement.R` | supplementary tables S1 to S6 |
| `analysis/figures.R` | the six figures |
| `analysis/build_vzj_docx.py` | the submission .docx |
| `analysis/checks/*` | comparability controls, horizon effect, cross-scale coupling, vertical compensation |

Superseded scripts are in `archive/vzj/` and `archive/field-design/`. Nothing
there produces a number in the current manuscript.
