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

- **script** `final_sandy_analysis.R` · **unit** layer · **n** 4,077 at sand ≥ 85%
- **statistic** median over layers, no fit on the measured side
- **interval** none reported; sensitivity instead — thresholds 85/90/92%, USDA
  sand and loamy sand separately, compound designations excluded (n = 3,861),
  and the pattern holds in all
- **CoGTF** separated, marked, never averaged with the five

| head, cm | 4 | 20 | 30 | 45 | 60 | 80 | 100 | 150 | 200 | 345 |
|---|---|---|---|---|---|---|---|---|---|---|
| measured θ | 0.387 | 0.361 | 0.339 | 0.261 | 0.187 | 0.137 | 0.113 | 0.090 | 0.080 | 0.068 |
| POLARIS | +0.021 | −0.073 | −0.088 | −0.046 | 0.000 | +0.027 | +0.033 | +0.032 | +0.027 | +0.018 |
| gSSURGO | −0.025 | −0.067 | −0.082 | −0.036 | +0.012 | +0.035 | +0.042 | +0.037 | +0.030 | +0.016 |
| ROSETTA 3 | −0.023 | −0.041 | −0.083 | −0.081 | −0.055 | −0.037 | −0.027 | −0.020 | −0.017 | −0.011 |
| SOLUS100+R3 | −0.017 | −0.041 | −0.106 | −0.113 | −0.082 | −0.055 | −0.042 | −0.029 | −0.023 | −0.014 |
| Schaap | +0.013 | +0.016 | +0.018 | +0.060 | +0.096 | +0.113 | +0.114 | +0.095 | +0.082 | +0.059 |
| CoGTF \* | +0.012 | +0.010 | +0.005 | +0.021 | +0.034 | +0.036 | +0.031 | +0.017 | +0.011 | +0.007 |

> **Allowed** "Errors were systematic and product-specific, and their sign
> reversed with pressure head for four of the six."
>
> **Forbidden** "four independent products agree, so the reference is wrong" —
> three of six are ROSETTA 3 underneath. Any claim framed on α as a ratio;
> the analysis is on water contents.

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

- **script** `d1_full_and_dispersion.R`, `d1_distribution_shape.R`
- **unit** profile · **n** 229–578 by product · **interval** 2,000 bootstrap
  resamples of profiles
- **CoGTF** separated as a **positive control on the outcome variable**

D1 = the water-table depth at which the layered hydrostatic relation V(d) first
releases 1 cm of water.

| | median | SD | IQR | p1 | p99 | **p99−p1** |
|---|---|---|---|---|---|---|
| MEASURED | 31.7 | 9.39 | 13.0 | 13.7 | 55.3 | **41.6** |
| POLARIS | 15.2 | 2.00 | 1.5 | 13.3 | 25.3 | 12.0 |
| gSSURGO | 22.8 | 10.44 | 4.1 | 7.3 | 90.6 | 83.3 |
| ROSETTA 3 | 29.4 | 0.81 | 0.8 | 28.7 | 32.5 | **3.7** |
| SOLUS100+R3 | 28.2 | 1.20 | 1.3 | 27.3 | 32.8 | 5.5 |
| Schaap | 34.6 | 4.49 | 5.9 | 30.5 | 50.9 | 20.4 |
| CoGTF \* | 32.4 | 7.19 | 8.7 | 17.4 | 51.8 | 34.4 |

| product | r (95% CI) | Spearman (95% CI) | slope | SD ratio | **SD ratio, 5% trimmed** | IQR ratio | ρ_c |
|---|---|---|---|---|---|---|---|
| POLARIS | 0.00 (−0.07, +0.07) | 0.02 (−0.06, +0.10) | 0.00 | 0.21 | 0.13 | 0.12 | 0.000 |
| gSSURGO | **−0.11 (−0.21, −0.03)** | **−0.24 (−0.35, −0.13)** | −0.12 | 1.07 | 0.48 | 0.30 | −0.080 |
| ROSETTA 3 | 0.04 (−0.04, +0.12) | 0.06 (−0.02, +0.14) | 0.00 | 0.09 | 0.07 | 0.06 | 0.006 |
| SOLUS100+R3 | −0.01 (−0.09, +0.08) | 0.00 (−0.09, +0.10) | −0.00 | 0.13 | 0.10 | 0.10 | −0.002 |
| Schaap | 0.02 (−0.11, +0.15) | −0.02 (−0.16, +0.11) | 0.01 | 0.53 | 0.51 | 0.53 | 0.011 |
| CoGTF \* | **0.72 (+0.67, +0.77)** | 0.72 (+0.67, +0.77) | 0.55 | 0.78 | 0.72 | 0.68 | 0.692 |

**Discreteness.** Distinct D1 values emitted, rounded to 0.1 cm, and the share of
profiles in the five commonest values: measured 283 of 579 (5%); ROSETTA 3
**43 of 555 (41%)**; SOLUS100+R3 54 of 459 (33%); POLARIS 78 of 578 (24%);
gSSURGO 108 of 310 (17%); Schaap 108 of 229 (10%); CoGTF 237 of 554 (6%).

**The gSSURGO tail.** Six of 310 profiles carry **75%** of its variance, one
predicting release below 100 cm in a 150 cm domain. Remove them: SD 5.17 against
9.77 measured on the same profiles. IQR ratio 0.30 throughout.

**Consistency.** The pattern holds on the 84 profiles common to all six products
(CoGTF r = 0.70; all others ≤ 0.09).

**Illustration, not test.** Splitting at D1_obs ≥ 30 cm, observed D1 differs by
13.2 cm between groups (37.3 vs 24.1); POLARIS predicts 15.2 in both, ROSETTA 3
29.4 and 29.3, SOLUS100+R3 28.2 and 28.2; only CoGTF follows (35.2 vs 27.6). The
split uses the outcome, so this illustrates; the continuous analysis tests.

### The paragraph, as it goes into the manuscript

> External products preserved little useful between-profile discrimination in
> water-release depth. Four showed no detectable association with observed *D*₁,
> whereas gSSURGO showed a weak inverse association. The central distributions of
> all five products were substantially compressed relative to the measurements.
> ROSETTA 3 placed 98% of profiles within a 3.7 cm release-depth range, compared
> with 41.6 cm in the observations. Although the untrimmed standard deviation of
> gSSURGO appeared comparable to that observed, six of 310 profiles accounted for
> 75% of its variance; after their removal its standard-deviation ratio declined
> to 0.53, consistent with its interquartile ratio of 0.30. The training-domain
> CoGTF benchmark recovered substantial between-profile structure on the same
> observations, indicating that the outcome contained recoverable signal and that
> measurement noise alone was unlikely to explain the lack of discrimination in
> the external products.

Carried with it, as a methodological point inside contribution 4, not a fifth:
**a standard deviation alone can create a false impression of preserved spatial
variability when the distribution is dominated by a few extreme predictions.**

> **Allowed** "no detectable association" for the four; "weak inverse
> association" for gSSURGO; "substantially compressed the typical between-profile
> distribution toward product-specific ranges"; "recoverable signal"; "measurement
> noise alone was unlikely to explain".
>
> **Forbidden** "indistinguishable from zero for all five" — gSSURGO is not.
> "gSSURGO reproduces the observed dispersion" — six profiles do. "All five
> collapsed toward product-specific constants" — true of three, and gSSURGO keeps
> an extreme tail. "Attenuation cannot account for the external results" — CoGTF
> is in-sample; its skill may reflect direct learning of these observations,
> overfitting, or covariates correlated with its training data. "CoGTF proves the
> measurements are right." Any explanation of *why* ROSETTA 3 repeats values —
> input classes, covariate discretisation, rounding, PTF architecture — none was
> tested; the phenomenon is measured, the cause is not.

---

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
- "measuring α in the field would test this" — inverse-estimated α is a different
  quantity, and there is no field campaign
- the 68-well design — 2 of 68 wells qualify, none on a Spodosol

## Scripts

| script | produces |
|---|---|
| `final_sandy_analysis.R` | population, bias at each measured head (contribution 1) |
| `shape_mediation.R`, `verify_horizon_effect.R`, `spodic_controls.R` | contribution 2 |
| `scale_coupling.R`, `vertical_compensation.R`, `where_the_error_sits.R` | contribution 3 |
| `d1_full_and_dispersion.R` | sample audit, D1 on all 579, contribution 4 |
| `d1_distribution_shape.R` | tail and discreteness diagnosis of the SD ratios |
| `d1_sensitivity.R` | threshold and interpolation sensitivity |
