# Frozen results

Everything the manuscript may assert, and nothing else. Each number below has a
script that produces it and a check that could have falsified it. Claims that
did not survive are in the withdrawal list at the end, because a reader of this
repository should be able to see what was tried and abandoned.

## Population and sample flow

    6,008 layers with a full measured retention curve
    1,003 profiles represented
      992 with at least two measured layers
      579 with >=70% of layers at sand >=85%          <- the eligible population

Subsets, each used only where it is required:

| subset | n | why |
|---|---|---|
| eligible | 579 | headline D1 analysis, all products |
| reaching 30 cm | 279 | the 0-30 cm fixed-depth band decomposition needs D1_obs >= 30 |
| common to all six products | 84 | cross-product sensitivity only |
| per product | 229-578 | coverage differs; every comparison is paired within product |

Product coverage: POLARIS 578, ROSETTA 3 555, CoGTF 554, SOLUS100+R3 459,
gSSURGO 310, Schaap 229.

The 279 are compositionally similar to the remaining sampled profiles - sand
95.3 vs 95.5%, depth 203 cm, six layers, Bh in 41 vs 46% - but intentionally
represent later-releasing profiles, because D1_obs >= 30 cm is the selection
criterion. They are not representative of the hydraulic behaviour of the whole
set, and the band decomposition is stated for the 279 only.

An earlier run capped the D1 computation at 500 of the 579 profiles: a simple
random, unstratified draw with `set.seed(7)`, reproducible and matching the
stored result row for row, with the 500 and the 79 left out indistinguishable on
sand, depth, layer count, layer thickness, theta at 3.5 cm and Bh frequency
(all p >= 0.49). The cap was a runtime bound on the per-centimetre raw-point
integration. It has been lifted: the integrator is vectorised - the required
heads take only 150 distinct values, so a profile is one 150x150 matrix - and
reproduces the stored result at exactly zero difference. The final analysis uses
all 579. The median moved from 31.8 to 31.7 cm. The cap belongs in the
reproducibility record, not in the manuscript.

## D1: the water-table depth releasing 1 cm of water

Median, cm, paired within product. `raw_log` reference: measured points,
interpolated linearly in log h.

| | median | SD | IQR | p1 | p99 | p99-p1 |
|---|---|---|---|---|---|---|
| MEASURED | 31.7 | 9.39 | 13.0 | 13.7 | 55.3 | **41.6** |
| POLARIS | 15.2 | 2.00 | 1.5 | 13.3 | 25.3 | 12.0 |
| gSSURGO | 22.8 | 10.44 | 4.1 | 7.3 | 90.6 | 83.3 |
| ROSETTA 3 | 29.4 | 0.81 | 0.8 | 28.7 | 32.5 | **3.7** |
| SOLUS100+R3 | 28.2 | 1.20 | 1.3 | 27.3 | 32.8 | 5.5 |
| Schaap | 34.6 | 4.49 | 5.9 | 30.5 | 50.9 | 20.4 |
| CoGTF * | 32.4 | 7.19 | 8.7 | 17.4 | 51.8 | 34.4 |

\* training-domain benchmark, not an external product.

## The four contributions

**1. Transferability.** Systematic, product-specific errors in near-saturated
retention, robust to the textural threshold and to the interpolation method.

**2. Pedological specificity.** Error larger in Bh than in the paired E of the
same profile in 67-89% of profiles. The observed position of water release
accounts statistically for a substantial but incomplete part of that difference;
the residual excludes zero in five of six products. Not a formal mediation
analysis, and not asserted as one.

**3. Cross-scale propagation.** Within products, signed net horizon error is
associated with the sign of the D1 error (rho 0.50-0.68), but whole-profile mean
absolute error misrepresents the size of the operational consequence, because it
includes intervals that had not yet contributed before the observed release
threshold.

**4. Spatial discrimination.** External products preserved essentially no useful
between-profile discrimination in D1.

| product | r (95% CI) | Spearman | slope | SD ratio | SD ratio, 5% trimmed | IQR ratio |
|---|---|---|---|---|---|---|
| POLARIS | 0.00 (-0.07, +0.07) | 0.02 | 0.00 | 0.21 | 0.13 | 0.12 |
| gSSURGO | **-0.11 (-0.21, -0.03)** | **-0.24 (-0.35, -0.13)** | -0.12 | 1.07 | 0.48 | 0.30 |
| ROSETTA 3 | 0.04 (-0.04, +0.12) | 0.06 | 0.00 | 0.09 | 0.07 | 0.06 |
| SOLUS100+R3 | -0.01 (-0.09, +0.08) | 0.00 | -0.00 | 0.13 | 0.10 | 0.10 |
| Schaap | 0.02 (-0.11, +0.15) | -0.02 | 0.01 | 0.53 | 0.51 | 0.53 |
| CoGTF * | **0.72 (+0.67, +0.77)** | 0.72 | 0.55 | 0.78 | 0.72 | 0.68 |

Four are indistinguishable from zero; gSSURGO is weakly but detectably inverted.
It is not correct to describe all five as indistinguishable from zero.

All five collapse toward product-specific constants. ROSETTA 3 emits 43 distinct
values over 555 profiles with 41% of profiles in five of them, against 283
distinct values over 579 measurements with 5% in the top five. gSSURGO's
apparently matching SD is a tail: **six of 310 profiles carry 75% of its
variance**, one of them predicting release below 100 cm in a 150 cm domain.
Remove them and its SD is 5.17 against 9.77 measured on the same profiles. Its
IQR ratio is 0.30 throughout. "gSSURGO reproduces the observed dispersion" is
false and must not be written.

The pattern holds on the 84 profiles common to all six products (CoGTF r = 0.70,
all others <= 0.09), so it is not an artefact of differing coverage.

**The attenuation objection, and its limit.** A near-zero r would follow
trivially if D1_obs were mostly noise. CoGTF reaches r = 0.72 on the same
observations, so the outcome contains recoverable between-profile structure and
measurement noise alone is unlikely to explain the external products' results.
This does not prove attenuation is absent: CoGTF's Florida layers are inside its
training block, so its performance may reflect direct learning of these
observations, overfitting, or covariates correlated with the training data. The
defensible claim is "unlikely to explain", not "cannot account for".

**Why contribution 4 matters.** ROSETTA 3's median D1 is 29.4 cm against 31.7
observed - 2.3 cm, which reads as accurate in any aggregate evaluation - while
its SD ratio is 0.09 and its correlation with the observation is 0.04.
Calibration, dispersion and discrimination are independent properties, and a
product can pass the first while failing the other two completely. For digital
soil mapping, where the purpose is to say which site differs from which, that is
the property that matters.

## Withdrawn

Claims tested and abandoned, with what killed them:

- "cemented spodic horizons" - zero of 589 horizons carry an `m` suffix
- "four independent products agree" - three of six are ROSETTA 3 underneath
- "the error is a shape error" - alpha is a head-axis scale parameter; refitting
  with a horizontal factor leaves only 14-17% irreducible shape
- "the U-shape is the training centroid" - did not survive a non-parametric
  shape metric
- "Bh is worse because its curves are flat" - shape accounts for 33-87%, and the
  residual excludes zero in five of six
- "CoGTF gets D1 right by vertical compensation" - compensation index median
  0.21; its D1 is good because its horizon errors are smallest
- "horizon error does not predict profile error" - signed net error rho 0.50-0.68
- "POLARIS concentrates its error in the top 20 cm" - its 0-10 cm share is 38%,
  lower than ROSETTA's 55%
- "ROSETTA errs uniformly over 0-150 cm" - nothing was measured below 30 cm
- "the products compress observed variability" - true of four; gSSURGO's SD
  matches and is tail-driven, so the finding is loss of discrimination, of which
  compression is one of two mechanisms
- "attenuation cannot account for the external results" - CoGTF is in-sample and
  cannot license an absolute claim

## Scripts

| script | produces |
|---|---|
| `final_sandy_analysis.R` | population, bias at each measured head |
| `d1_full_and_dispersion.R` | sample audit, D1 on all 579, contribution 4 |
| `d1_distribution_shape.R` | tail and discreteness diagnosis of the SD ratios |
| `where_the_error_sits.R` | the 0-30 cm band decomposition, 279 profiles |
| `shape_mediation.R`, `vertical_compensation.R`, `scale_coupling.R` | contributions 2 and 3 |
| `spodic_controls.R`, `verify_horizon_effect.R` | comparability controls |
| `d1_sensitivity.R` | threshold and interpolation sensitivity |
