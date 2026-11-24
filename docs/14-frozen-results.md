# Frozen results: the contract

Every number the manuscript may assert, with its provenance and the sentence it
licenses. Nothing goes into the abstract, a table, a figure caption or the
conclusions unless it appears below. Each entry carries a **forbidden** line,
because most of these numbers arrived by killing an earlier claim and the
earlier claim must not return during writing.

Read the fields as: **script** → **object** → **population and filters** →
**sampling unit** → **n** → **statistic** → **interval** → **CoGTF**.

---

## First round of review at Hydrology, November 2026 (major revision)

Editor and two reviewers on hydrology-4696923. Every new number is computed by
`analysis/23_revision_round1.R` into `data/revision_round1.rds`; this section
supersedes anything below it that it contradicts.

**Design and length.** Title: "Evaluation of four soil hydraulic products and
two comparisons against water-release depth in Florida sands". Three authors in
the source (K. Mohammadi, PLANET Engineering, affiliation 2). **No
supplement**: what the argument needs is in the text, and the rest was removed. Removed: Figure 9, Table 8(b, c), Table 10(b to e), Table 12(b,
c, d, f), Table 15, Table 17(a, c), Table 18. Old Table 16 is Table 15; old
Table 17(b) is Table 16; Table 12 is now (a) saturation references and (b)
discreteness. 16 tables, 8 figures.

**What the text may now assert.**
- Bh above the reference *D*~1~ in 27 of 578 profiles (254 with a Bh, median
  depth 66 cm; above 60/90/120 cm in 106/176/206). Shortfall vs *D*~1~ error,
  products under test: rho −0.15 to −0.02; with the Bh above *D*~1~, p ≥ 0.34;
  with V(60 to 120) errors |rho| ≤ 0.21. The E-to-Bh result is horizon-scale.
- Map benchmark: 0.43 at 1 km, 0.36 / 0.29 / 0.21 / 0.12 / 0.09 at 5 / 10 / 17 /
  25 / 50 km; 0.18 with 0.5° block folds, 0.11 with 1.0°. "Mostly from
  neighbors within 17 km". **Forbidden** presenting 0.43 as attainable at any
  distance.
- SOLUS100 fine + very fine sand share (upper 60 cm, predicted): rho 0.46 (0.39
  to 0.54) with the reference, partial on texture 0.47; texture benchmark out of
  fold 0.07 → 0.47, dbNSE +0.01 → +0.27 (0.5° blocks: −0.01 → 0.46, +0.26).
  **Forbidden** calling it a measured or independent test: it is a predicted
  proxy and a candidate control.
- Monotonicity: 157 of 3,456 layers rise with suction (22 > 0.01); PAVA moves
  *D*~1~ by ≤ 1.1 cm. Without the 45 extrapolated profiles, upper 30/60 cm
  sandy (563/554), without the 11 O-horizon profiles: no rho or trimmed gamma of
  a product under test moves by more than 0.02; rho stays −0.03 to 0.07.
- Schaap screen: 324 of 552 profiles removed, all by sentinels; kept vs removed
  *D*~1~ 30.8 vs 32.1 cm (p = 0.42), sand 94.7 vs 95.9% (p < 1e-6), panhandle
  31 vs 10%.
- Sill ratios on each product's own profiles: 0.5, 0.9, 1.6, 25.4% (Schaap),
  gSSURGO 12.6%; Table 14 carries both columns.
- Block bootstrap (0.25° and 0.5°): every rho interval of a product under test
  spans zero, gSSURGO's excludes it; dbNSE upper limits ≤ +0.015.
- Common 78: panhandle 41 vs 18%, sand 94.2 vs 95.5% (p = 0.003), *D*~1~ 29.1
  vs 31.7 cm (p = 0.14).
- Texture control on ranks and splines: unchanged; at *D*~5~ ROSETTA 3 keeps
  0.12 (0.04 to 0.21) with splines.
- Intact or repacked samples: not recorded in the harmonized records; say so,
  never assert either.

---

## Terminology and notation, fixed at revision 1

The first criterion is **regional agreement**: the difference between the median
predicted and the median reference value. It is a location bias over a region and
says nothing about the error at one site.

| symbol | means | never means |
|---|---|---|
| α, n, θr, θs | van Genuchten parameters | anything statistical |
| γ | SD(pred)/SD(ref), the dispersion ratio | a van Genuchten parameter |
| r | Pearson correlation | Spearman |
| ρ | Spearman rank correlation | Pearson; never substituted into the identity |
| *D*q | water-table depth releasing q cm; *D*₁ is q = 1 | a measured depth |
| V(d) | drained volume at water-table depth d | a level set |

The measured side is **derived, not observed**: measured water contents at ten
heads → interpolation in log h → column assembly → hydrostatic integration →
level set. It is the **reference** *D*₁, or measurement-derived *D*₁.

> **Allowed** "regional agreement", "median agreement", "location bias".
> "reference *D*₁", "measurement-derived *D*₁".
>
> **Forbidden** calling the median difference **accuracy**: a product can match
> the median and be arbitrarily wrong at every site, which is the paper's own
> thesis. "observed *D*₁" or "measured *D*₁" for the propagated quantity; only
> the water contents were measured. α for the dispersion ratio.

**The title, and why it no longer names the target.** It read "against measured
water-release depth" until revision 3, which contradicted the body on the one
line a reader sees first, and became "measurement-derived" there. At revision 5 it settled at

> Evaluation of six soil hydraulic products against water-release depth in Florida sands

which is the descriptive form, twelve words, naming what was evaluated, against
what, and where. It claims nothing, so nothing in it can be over-scoped, and it
uses no term the reader has not met.

Two intermediate versions were tried and rejected. "Regional agreement without
site discrimination in six soil hydraulic property products" asserts regional
agreement of six products where Table 3 gives it for two: POLARIS is 13.8 cm out
and gSSURGO 7.2 cm. "Regional agreement need not imply site discrimination in
soil hydraulic products" fixed that but reads as a thesis statement built from
two terms this paper defines, which a reader meets for the first time in the
title. The **running title**, "Water-release depth in Florida sandy soils", is
unchanged throughout.

> **Forbidden** any title or running head that attributes a criterion to all six
> products. Two of the four under test achieve regional agreement, one of the
> six achieves discrimination, and that one is the in-domain comparison, CoGTF,
> which is in sample. Every "two products" and every "none" in the text is
> scoped to the four under test (revision of 23 October 2026, item 1).

---

## Pre-submission review of 23 October 2026

An eight-reviewer audit of the whole manuscript, each finding verified by a
second agent, confirmed 126 findings (2 high, 31 medium, 93 low), most of them
repeats of one another. What changed in the analysis and what the text may now
say; this section supersedes anything below it that it contradicts.

**Analysis changes, all small.**
- `12_where_the_error_sits.R` assembles the column with `fdm_column()`, like the
  D1 integrator; it had its own unsorted copy. Table 11: SOLUS100+R3 n 256,
  total 1.893; gSSURGO total 1.694; the rest unchanged at the third decimal.
- `11_shape_mediation.R` now stores `data/shape_adjustment.rds` (reductions 33 to
  87%, five of six intervals excluding zero), and `04_target_family.R` stores
  `data/texture_control.rds` (partials with 95% intervals: at V(120) only
  gSSURGO's, 0.126 (0.011, 0.238), excludes zero).
- `21_reference_construction.R` now also tabulates the ROSETTA 3 model codes
  over the study layers (code 2 on all 5,880 that returned parameters, −1 on 39,
  89 not submitted) and the 3 profiles with no mapped component, and counts the
  nearest-horizon fill above D1 (45
  profiles: 38 with the first horizon below the surface, by at most 30 cm, 2 with
  internal gaps, 5 with D1 below the deepest horizon) and the layers without a
  particle-size analysis (89 of 6,008, 78 of them O horizons; 28 in eligible
  profiles, 23 O). The 70% rule is taken over layers with a particle-size
  analysis; counting the others as failing would drop 12 profiles.
- The fitted reference floors theta_s at 0.15; no reported value moved.

**Wording now fixed.**
- The E-to-Bh comparison is profile median over Bh layers against profile median
  over E layers, both at 85% sand or more. **Forbidden** "the E horizon
  immediately above", "below its paired E by construction".
- 400 km is the longest lag fitted, not the extent of the study area (the
  profiles span about 870 km).
- Variogram ranges are √3 a, the lag at which a component of the exponent-1.5
  model reaches **90%** of its partial sill, following Nasta et al. (2021), whose
  "95%" holds only for exponent 2. **Forbidden** "practical range" for these
  values. POLARIS's 400 km is the bound of the fit.
- The ROSETTA standalone arm ran R3H2 on all 5,880 layers that returned
  parameters. **Forbidden** "5,883 of 5,951": 32 rows of the code file are not
  study layers.
- Depth-family increments are increments of water-table depth. **Forbidden** "no
  product under test has skill in the upper 30 cm"; allowed "at V(30)".
- The in-sample texture correlation (0.16 at D1) is not attainable out of fold
  (0.09). **Forbidden** "ROSETTA 3 captures 25% of the texture ceiling at D1" and
  "as well as measured texture allows"; allowed "orders the profiles no better
  than measured texture fitted out of fold (0.07 and 0.06)".
- At q = 5 cm, besides ROSETTA 3: SOLUS100+R3 rho 0.139 (0.048, 0.230), dbNSE
  −0.015; gSSURGO −0.064 (−0.19, 0.07), no longer detectable; Schaap trimmed
  gamma 1.18. At 2 and 5 cm no product under test is within 3.6 cm of the
  reference median (nearest ROSETTA 3, −5.0 and −7.1 cm).
- The common set discards 87% of the data, not 86%; "the conclusions hold on the
  common profiles" is **forbidden** (POLARIS turns detectably negative there).
- "The reference values span 42.0 cm" is the central 98%, and says so.
- The 2-of-68 wells sentence is withdrawn: it has no producing script.
- Nasta et al. (2021): Hydrus-1D along an experimental transect near Acerra,
  southern Italy; ROSETTA's precision "partly" because it "is somewhat unable to
  reflect large parametric variability in the European data set" (verified
  against the PDF). **Forbidden** "a European transect", the quote without
  "partly".
- References carry DOIs, checked against Crossref; Weber et al. (2024) lists all
  28 authors. The two Carlisle et al. reports, 88-1 (1988) and 89-1 (1989), are
  separate entries since 24 October 2026 (43 references); authors and numbers
  confirmed against Proc. Fla. State Hort. Soc. 110 (1997). The builder now
  numbers every year of a multi-year citation, which it used to drop.

---

## Revision of 23 October 2026: the co-author's review

Golmar Golmohammadi read the 15 October build and left seven comments
(`archive/revisions/oct-23-golmohammadi/GG_comments_2026-10-23.docx`). Every
one was acted on. **This section supersedes any entry below that it
contradicts**; the entries below were corrected where they would otherwise
license a sentence this section forbids.

**1. The count.** Six products are evaluated. **Four are under test**: POLARIS,
ROSETTA 3, SOLUS100 + ROSETTA 3, Schaap et al. gSSURGO is the **survey-derived
comparison**, reported beside them and never counted among them, because its
curve was reconstructed here. CoGTF is the **in-domain comparison** (no longer
"benchmark", a word now reserved for the out-of-sample benchmarks below).

> **Allowed** "two of the four products under test", "none of the four",
> "the four products under test and gSSURGO".
>
> **Forbidden** "five under test", "five external products", any range that
> pools gSSURGO with the four without saying so.

Ranges over the four, clamped reference: median error −13.8 (POLARIS) to +4.4
(Schaap); trimmed γ 0.08 to 0.55; ρ −0.03 to +0.07, no interval excluding zero;
dbNSE −0.31 to −0.00; ceiling 0.0017 or less, zero for SOLUS. gSSURGO apart:
−7.2 cm, 0.27, −0.28 (−0.39, −0.16), −1.20. Scale coupling (Section 3.3):
signed ρ 0.49 to 0.56 for the four, 0.62 for gSSURGO; absolute 0.10 to 0.35 for
the four, 0.22 for gSSURGO. Disattenuation moves the four by at most 0.004.
Unrestricted run: three of the four gain no skill; POLARIS crosses to +0.01;
gSSURGO falls to −2.50.

**2. CoGTF is never evidence.** It was trained on these records. Its values
stay, for completeness, in every table and figure that carries a CoGTF row, and
wherever it is drawn it is labelled as in sample (Figures 4 and 7 since the audit
of 23 October 2026).

> **Forbidden** using CoGTF for any of what it used to carry: that the target
> admits an ordered prediction, that noise is excluded, that the population
> restriction does not compress mechanically, that the texture control leaves a
> site-informed prediction intact, that squared-error ensembles need not
> collapse (the "refutes sufficiency" argument of the old Section 4.2 is
> withdrawn), or as the comparator for recalibration.

**3. The out-of-sample benchmarks**, `analysis/22_out_of_sample_benchmarks.R` →
`data/out_of_sample_benchmarks.rds`. Folds are the recalibration's, built by
`fdm_folds()` in `_shared.R` and asserted identical to 06's.

| benchmark | n | median error | trimmed γ | r | ρ (95% CI) | dbNSE |
|---|---|---|---|---|---|---|
| map, kriged, no exclusion | 578 | −0.3 | 0.545 | 0.483 | 0.479 (0.41, 0.55) | +0.227 |
| **map, kriged, none within 1 km (reported)** | 578 | −0.2 | 0.526 | 0.437 | **0.432 (0.35, 0.50)** | **+0.180** |
| map, none within 5 km | 578 | +0.4 | 0.454 | 0.345 | 0.363 (0.29, 0.44) | +0.109 |
| map, none within 10 km | 578 | +0.5 | 0.365 | 0.278 | 0.286 (0.21, 0.36) | +0.069 |
| series mean, other profiles in the component | 578 | −0.3 | 0.477 | 0.263 | 0.249 (0.17, 0.32) | −0.027 |
| texture, out of fold | 578 | −0.5 | 0.147 | 0.093 | 0.063 (−0.02, 0.14) | +0.002 |

On each product's own profiles the map benchmark reaches 0.440, 0.442, 0.424
and 0.289 for POLARIS, ROSETTA 3, SOLUS and Schaap, 0.453 for gSSURGO. On the 78
common profiles: map 0.306 (0.08, 0.52), dbNSE −0.024; texture −0.063. Across
the 19 sweep definitions: trimmed γ 0.48 to 0.59, ρ 0.41 to 0.50; the reference
trimmed SD moves only 8.50 → 7.35 cm while ROSETTA 3 falls 0.40 → 0.06.

> **Allowed** "a map kriged from other profiles, tested at profiles it never
> saw, orders them with ρ = 0.43"; "the mapped products under test carry no
> detectable part of it at *D*₁"; "measured texture, out of fold, reaches 0.06,
> where ROSETTA 3 also sits".
>
> **Forbidden** presenting the benchmark as what a product *should* reach: it
> uses reference values from neighbouring profiles, which no product has. Say
> "how much between-site information is attainable at this sampling density".
> Claiming the map benchmark beats a constant on the 78 common profiles: it
> does not (−0.02).

**4. Maps against single profiles.** ICC by mapped series 0.16; nugget 38% of
the reference sill. Part of the shortfall in discrimination is expected and the
text says so in the Introduction, Section 2.2 and Section 4.1. ROSETTA 3 runs
on each profile's measured texture and is **not a map**.

> **Forbidden** "fails as a map", "fail as a map", calling ROSETTA 3 a map.

**5. The kriged maps are withdrawn**, with Figure 7 and Table 14(c): no
uncertainty on the map correlations, two near-uniform maps, and colour where
south Florida has few profiles.

> **Forbidden** every map correlation (−0.16 to −0.30, +0.82), every map SD
> share, "confident misdirection", "more dangerous", "two failures", "varies in
> the wrong places" said of a map.

**6. How the reference is drawn**, `analysis/21_reference_construction.R` →
`data/reference_construction.rds`. *D*_q is located by linear interpolation of
V(d) between whole-centimetre depths, so it is not a whole number (0 of 578
are). van Genuchten fitted here to every layer, bounded as the products are
screened: 5,953 of 6,008 layers; the 55 unfitted are all wetter than 0.80.

| reference | n | median | trimmed SD | ρ with default | paired shift |
|---|---|---|---|---|---|
| interpolated, linear in log h | 578 | 31.7 | 7.52 | 1 | 0 |
| vG fitted here | 571 | 33.7 | 6.96 | 0.961 | +2.51 (+0.77 to +3.76) |
| vG supplied with GSHP | 565 | 32.1 | 6.82 | 0.907 | +1.09 |

Against the fitted reference the four have trimmed γ 0.09 to 0.61, ρ −0.02 to
+0.07 with every interval spanning zero, dbNSE −0.31 to −0.00; gSSURGO −0.30
(−0.41, −0.18). Against the GSHP fit: γ 0.09 to 0.60, ρ −0.08 to +0.05, no
positive dbNSE. Regional agreement moves: ROSETTA 3 −4.3, SOLUS −5.6.

> **Allowed** "the construction shifts the location of the reference by about
> 2 cm and leaves dispersion, discrimination and efficiency unchanged".
>
> **Forbidden** "two of the four within 3.6 cm" without the interpolated
> reference being the one meant; on the fitted reference it is 4.3 and 5.6.

**7. Measured heads at *D*₁.** Those at or below *D*₁ plus the next: 2 heads
in 66 profiles, 3 in 192, 4 in 279, 5 in 39, 6 in 2; median 4, which for the
median profile are 3.5, 20, 30 and 45 cm.

**8. The reliability is a partial estimate.** 0.89 stands, but an error that
displaces a whole curve leaves no residual. The best product would reach
ρ = 0.2 under the attenuation multiplier only at a reliability of 0.11 or lower
((0.066/0.2)² = 0.109).

> **Forbidden** "an upper bound on the noise", "cannot be attributed to noise".
> **Allowed** "a partial estimate"; "the true reliability could be lower".

**9. Section 4.3 is not a protocol.** The three statistics are the components
of the Gupta et al. (2009) decomposition and the Kling-Gupta efficiency
(modified by Kling et al., 2012); compression by a pedotransfer function was
reported by Nasta et al. (2021). The Introduction and Conclusions are built
around *D*₁ for Florida sands and the E-to-Bh result.

> **Forbidden** "a minimal addition to the evaluation protocol", presenting the
> three statistics as new.

**10. Figures.** Figure 7 (kriged maps) removed; the target family is now
**Figure 7**, the population sweep **Figure 8**, the cell sweep **Figure 9**.
Figure 4 and Figure 8 carry the benchmarks in black.

---

## 0. Population and sample flow

    6,008 layers with a full measured retention curve
    1,003 profiles represented
      992 with at least two measured layers
      579 with >=70% of layers at sand >=85%; 578 build a column  <- the eligible population

- **script** `01_final_sandy_analysis.R`, `02_screen_and_d1.R`
- **object** `data/final_sandy_set.rds`, `data/d1_corrected.rds`
- **filters** sand ≥ 85% at layer level; ≥ 70% of a profile's layers sandy
- **unit** layer for retention, profile for everything propagated
- **texture** sand median 92.2% (IQR 80.2–96.2); 4,077 layers at sand ≥ 85%;
  USDA class sand 3,797, loamy sand 551; 242 layers (4%) carry compound
  designations such as Bw/Bh

Subsets, each used only where required:

| subset | n | why |
|---|---|---|
| eligible | 578 | headline D1 analysis, all products |
| reaching 30 cm | 320 | the 0–30 cm fixed-depth band decomposition needs D1_obs ≥ 30 |
| common to all six | 78 after the screen, 213 before | main-text Table 4, a confirmation and never the headline |
| per product | 228–577 | coverage differs; comparisons paired within product |

Product coverage, **before** the screen, as Table 1 reports it: POLARIS 577,
ROSETTA 3 554, CoGTF 553, SOLUS100+R3 459, gSSURGO 309, Schaap 552. After the
screen: 573, 554, 553, 459, 289, 228. The pre-screen list carried Schaap's
post-screen 228 until 14 October 2026.

> **Allowed** "578 profiles in which at least 70% of measured layers contained
> ≥85% sand." / "Coverage differed among products, so every comparison was
> paired within product against the same measured horizons."
>
> **Forbidden** "589 spodic horizons in 294 profiles": that was the abandoned
> population. "1,003 profiles with at least two layers": 992. "44,231 sandy
> Florida records": those were long-format rows, not layers.

### The 500-profile cap, retired

A simple random, unstratified draw, `set.seed(7)`, reproducible and matching the
stored result row for row; the 500 and the 78 left out were indistinguishable on
sand, depth, layer count, layer thickness, θ at 3.5 cm and Bh frequency (all
p ≥ 0.49). It bounded the runtime of the per-centimetre raw-point integration,
not a λ grid. The integrator is now vectorised, the required heads take only
150 distinct values, so a profile is one 150×150 matrix, and reproduces the
stored result at **exactly zero difference**. All 578 are used; the median moved
31.8 → 31.7 cm.

> **Allowed** in the reproducibility record only: "The final analysis used all
> 578 eligible profiles."
>
> **Forbidden** presenting 500 as the analysis population, or attributing the
> cap to the λ grid.

### The 320-profile band subset

Compositionally similar to the 258 excluded, sand 95.4 vs 95.5% (p = 0.19),
depth 203 cm (p = 0.08), six layers (p = 0.51), Bh in 42 vs 46% (p = 0.32), and
**intentionally later-releasing**, because D1_obs ≥ 30 cm is the criterion.

> **Allowed** "compositionally similar to the remaining profiles but
> intentionally representing profiles with later observed release."
>
> **Forbidden** "representative of the set", or transferring the band
> decomposition to the excluded profiles.

---

## 1. Transferability: near-saturated retention bias

Product minus measured θ, cm³ cm⁻³, at ten standardised heads.

- **script** `02_screen_and_d1.R` (screened), `01_final_sandy_analysis.R` (population)
- **unit** layer · **n** at sand ≥ 85% after the physical screen: POLARIS 4,072,
  ROSETTA 3 4,062, CoGTF 3,943, SOLUS100+R3 3,935, Schaap 3,120, gSSURGO 2,035
- **statistic** median over layers, no fit on the measured side
- **interval** none reported; sensitivity instead: thresholds 85/90/92%, USDA
  sand, compound designations excluded (n = 3,861): the pattern holds in all
  three. It does **not** hold in the USDA loamy sand class, a flatter-curved
  texture class in which neither POLARIS nor gSSURGO turns wet beyond 60 cm, CoGTF turns dry beyond
  60 cm, and the peak moves for four of six: POLARIS from 30 to 45 cm, the two
  ROSETTA 3 arms and CoGTF to the dry end, 200 to 345 cm
- **CoGTF** separated, marked, never averaged with the five

| head, cm | 3.5 | 20 | 30 | 45 | 60 | 80 | 100 | 150 | 200 | 345 |
|---|---|---|---|---|---|---|---|---|---|---|
| measured θ | 0.387 | 0.361 | 0.339 | 0.261 | 0.187 | 0.137 | 0.113 | 0.090 | 0.080 | 0.068 |
| POLARIS | +0.021 | −0.073 | −0.088 | −0.046 | 0.000 | +0.027 | +0.033 | +0.032 | +0.027 | +0.018 |
| gSSURGO | −0.023 | −0.065 | −0.080 | −0.033 | +0.015 | +0.037 | +0.044 | +0.038 | +0.031 | +0.018 |
| ROSETTA 3 | −0.023 | −0.041 | −0.083 | −0.081 | −0.055 | −0.037 | −0.027 | −0.020 | −0.017 | −0.011 |
| SOLUS100+R3 | −0.017 | −0.041 | −0.106 | −0.113 | −0.082 | −0.055 | −0.042 | −0.029 | −0.023 | −0.014 |
| Schaap | +0.021 | +0.022 | +0.023 | +0.067 | +0.103 | +0.120 | +0.118 | +0.098 | +0.084 | +0.061 |
| CoGTF \* | +0.012 | +0.010 | +0.005 | +0.021 | +0.034 | +0.036 | +0.031 | +0.017 | +0.011 | +0.007 |

> **Allowed** "Errors were systematic and product-specific, and their sign
> reversed with pressure head for two of the six." / "the patterns are properties
> of the sandy population and not of every texture class in the archive."
>
> **Forbidden** "no product is uniformly biased": four of six carry one sign at
> every head. "restricting to loamy sand leaves the sign, the ordering and the
> peak location unchanged": all three move.
>
> **Forbidden** "four independent products agree, so the reference is wrong":
> three of six are ROSETTA 3 underneath. Any claim framed on α as a ratio;
> the analysis is on water contents. The pre-screen Schaap row
> (+0.013, +0.016, +0.018, ...): 899 of 4,077 sandy layers entered it through
> vg() at n = 1, where the exponent is 0 and vg returns theta_s, which is 0 for
> the full sentinels.

---

## 2. Pedological specificity: Bh against its own E

- **script** `10_verify_bh_vs_e.R` (the counts), `11_shape_mediation.R` (the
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

**THREE quantities, corrected at revision 4.** The measurements place Bh
**wetter** than its paired E in **91%** of profiles, by a median of **+0.072**
cm³ cm⁻³ at 30–60 cm. So `bias_Bh < bias_E` means the product **under-predicts
that rise**, not that it places Bh drier. Computed directly, inversion is rare.
The **physical screen is now applied**, which it never was before: Schaap loses
99 of 275 pairs and gSSURGO 5.

| product | bias at E | **inverts** (pred_Bh < pred_E) | **under-predicts the rise** | **larger absolute error** | *n* |
|---|---|---|---|---|---|
| POLARIS | −0.028 dry | 19% (14–24) | 86% (82–90) | 75% (70–80) | 279 |
| ROSETTA 3 | −0.072 dry | **7% (4–10)** | 67% (61–72) | 65% (59–70) | 279 |
| SOLUS100+R3 | −0.095 dry | 31% (26–36) | 81% (76–86) | 80% (76–85) | 278 |
| Schaap | **+0.085 wet** | 25% (19–31) | 86% (81–91) | **36% (29–43)** | **176** |
| gSSURGO | −0.015 dry | 13% (8–19) | 83% (77–88) | 72% (65–79) | **145** |
| CoGTF \* | **+0.039 wet** | 23% (18–28) | 89% (86–93) | **45% (39–51)** | 269 |

**Share of the measured rise reproduced**: ROSETTA 3 64%, POLARIS 15%, CoGTF 15%,
SOLUS100+R3 13%, gSSURGO 11%, Schaap 9%. Measured gap +0.072; predicted +0.047
for ROSETTA 3 and +0.005 to +0.011 for the rest.

In Table 3 the same distinction appears at stratum level: the **signed** bias is
most negative in the Bh stratum for all six products, but the **absolute** bias
is largest in Bh for only four; for Schaap it is the smallest in its row
(+0.013 against +0.065 at E) and for CoGTF the third largest.

**Shape adjustment.** The outcome is the **signed** bias, which is what
`lm(b ~ Bh)` fits; `abs()` appears nowhere in `11_shape_mediation.R`, and its own
banner read "absolute bias" until revision 5. Signed is the consistent choice
because the Bh result above is a signed shortfall.

Adjusting for P60 (on the 108–270 profiles per product where P60 is defined and
the parameters are admissible; P60 = (θ20 − θ60)/(θ20 − θ100), the fraction of
20–100 cm drainage completed by 60 cm): the Bh coefficient falls by 33% (CoGTF),
47% (SOLUS100+R3), 60% (Schaap), 61% (POLARIS), 61% (gSSURGO), 87% (ROSETTA 3).
The residual excludes zero in five of six; only ROSETTA 3 reaches −0.004
(−0.009, +0.001). The physical screen was added to `11_shape_mediation.R` at
revision 9; it was the one script in the chain without it, and 26% of the Schaap
rows carrying a Bh designation were n = 1 sentinels. The printed range, 33 to
87%, and the five-of-six count are unchanged by it.

> **Allowed** "Every product under-predicted the rise in retention from E to Bh,
> in 67–89% of profiles." / "The products reproduce 9 to 64% of the measured
> rise." / "They invert the ordering in only 7 to 31% of profiles." / "This became
> a larger absolute error only in the four products already biased dry." /
> "Adjustment for the observed position of water release substantially attenuated,
> but generally did not eliminate, the Bh-associated difference."
>
> **Forbidden** "every product places the Bh horizon drier than its own E in
> 68–89% of profiles": that count is `bias_Bh < bias_E`, a shortfall against a
> **rising** measured contrast; inversion is 7–31%. The claim stood in the
> heading, the text and the Fig. 2 caption for four revisions. The unscreened
> pair counts 275 (Schaap) and 150 (gSSURGO); screened they are 176 and 145.
> "the error was larger in Bh in 67–89% of profiles": that mixes
> the directional count with a magnitude claim, and is false for Schaap (36%) and
> CoGTF (45%). "Bh has the largest absolute bias in every product": four of six.
> The word *mediation* in its formal sense. "Bh is worse because its curves are
> flat": the residual excludes zero in five of six. Any use of log₁₀α as the
> outcome.

---

## 3. Cross-scale propagation

- **script** `12_where_the_error_sits.R`
- **unit** profile · **statistic** Spearman ρ within product; band means

Signed net horizon error against signed D1 error: ρ = 0.49–0.62 for the five
external products (all p < 10⁻⁴), 0.18 for CoGTF. Mean absolute horizon error
against |ΔD1|: ρ = 0.10–0.35, much weaker. Recomputed 2 September 2026 on
`data/d1_corrected.rds` (578 profiles, clamped reference) and stored in
`data/scale_coupling.rds`; the earlier 0.50–0.68 and 0.07–0.33 came from
`checks/scale_coupling.R` on the retired 500-profile object with the native
reference, and must not be presented.

Excess volume already released at each profile's **observed** D1, by the band it
came from. The statistic is the band mean, so the bands add to the total exactly;
**320 profiles** (per product 158–319 by coverage); all bands lie inside
0–D1_obs:

**CLAMPED, and screened, from revision 4.** The product side had been integrating
its own θs from h = 0 while the measured side began at 3.5 cm, mixing references
inside every cell; and only α > 0, n > 1 were tested rather than the full screen.

| product | 0–10 cm | 10–20 | 20–30 | **total** | share 0–10 | n | total, native |
|---|---|---|---|---|---|---|---|
| POLARIS | 1.246 | 1.238 | 0.749 | **3.233** | 39% | 319 | 3.956 |
| ROSETTA 3 | 0.757 | 0.473 | 0.128 | **1.358** | 56% | 314 | 1.366 |
| SOLUS100+R3 | 1.101 | 0.633 | 0.159 | **1.893** | 58% | 256 | 1.897 |
| Schaap | 0.045 | 0.124 | 0.029 | **0.197** | 23% | 158 | 0.233 |
| gSSURGO | 0.611 | 0.686 | 0.397 | **1.694** | 36% | 167 | 2.182 |
| CoGTF \* | 0.190 | 0.103 | −0.013 | **0.280** | 68% | 312 | 0.295 |

> **Forbidden** the native-reference totals 3.949, 2.413, 1.892, 1.367, 0.234,
> 0.295 and the unscreened n of 320 and 175.

Identity check: V_obs = 0.999 cm at the observed D1 by construction; POLARIS
V_prod = 5.354; median excess 4.09 cm (IQR 3.24–5.03).

> **Allowed** "the contribution of the 0–30 cm interval"; "intervals that had
> not yet contributed before the observed release threshold".
>
> **Forbidden** calling this a decomposition of the whole profile: it covers
> 0–30 cm only. "POLARIS concentrates its error in the top 20 cm": its 0–10 cm
> share is 39%, lower than ROSETTA's 56%. "ROSETTA errs uniformly over
> 0–150 cm": nothing was measured below 30 cm. Any table where band medians are
> compared with a median of sums.

---

## 4. Spatial discrimination

- **script** `02_screen_and_d1.R` (guards, both saturation references, dbNSE),
  `03_population_sensitivity.R` (filter sweep, unrestricted run, demeaning)
- **object** `data/d1_corrected.rds`, `data/corrected_metrics.rds`,
  `data/d1_all992.rds`, `data/filter_sweep.rds`
- **unit** profile · **interval** 2,000 bootstrap resamples of profiles
- **CoGTF** separated. It was the control for the population restriction until
  23 October 2026; the out-of-sample map benchmark is the control now

**Parameters are screened before integration.** α in [1e-4, 0.5] cm⁻¹, n > 1,
θs > θr, θs in a possible porosity. The old guard tested only α > 0 and n > 1.
The screen removes **70** divergent gSSURGO fits (α up to 4.09e10 cm⁻¹) and 1,154
Schaap nodata sentinels, which carry n exactly 1 and `schaap_status == "ok"`. See
the screen-count note below: 33 counts only α above 1 cm⁻¹ and is not the screen.

**Regional agreement is reported on the clamped, like-for-like reference.** The
measurement begins at 3.5 cm suction; each product was integrating its own θs from
h = 0. Clamping products to their own θ(3.5) moves D1 by a **paired median** of +2.77 cm
(POLARIS), +2.14 (gSSURGO), +0.64 (Schaap), +0.16 (CoGTF), +0.04 (ROSETTA 3),
+0.01 (SOLUS). Paired median of the per-profile difference, not the difference of
two medians, which for gSSURGO is +1.89; an earlier entry recorded +2.20 for
gSSURGO and did not say which.
Free-reference values in parentheses.

**All values below are on the CLAMPED reference**, which is what Table 3 of the
manuscript reports. Free-reference values live in the comparison block above and
in Table 12(a), nowhere else.

| product | n | agreement (cm) | SD ratio | trimmed | IQR | Spearman (95% CI) | slope | **dbNSE** | **ceiling** | p99−p1 |
|---|---|---|---|---|---|---|---|---|---|---|
| MEASURED | 578 | ref | ref | ref | ref | ref | ref | ref | ref | 41.6 |
| POLARIS | 573 | −13.8 | 0.192 | 0.122 | 0.111 | +0.032 (−0.05, +0.12) | 0.00 | −0.029 | 0.0005 | 9.7 |
| gSSURGO | 289 | −7.2 | 0.998 | 0.269 | 0.185 | **−0.280 (−0.39, −0.16)** | −0.10 | **−1.202** | **0** | 77.5 |
| ROSETTA 3 | 554 | **−2.5** | 0.096 | **0.081** | 0.067 | +0.066 (−0.02, +0.15) | 0.00 | **−0.001** | **0.0017** | **4.2** |
| SOLUS100+R3 | 459 | −3.6 | 0.136 | 0.102 | 0.102 | +0.001 (−0.10, +0.10) | −0.00 | −0.021 | **0** | 6.0 |
| Schaap | 228 | +4.4 | 0.570 | 0.552 | 0.602 | −0.026 (−0.16, +0.10) | 0.01 | −0.315 | 0.0001 | 21.7 |
| CoGTF \* | 553 | +0.7 | 0.760 | 0.704 | 0.676 | **+0.720 (+0.67, +0.77)** | 0.54 | **+0.509** | 0.5110 | 33.0 |

**Screen counts.** The physical screen removes **70** gSSURGO layers (α above
0.5 cm⁻¹, maximum 4.09e10) and 1,154 Schaap nodata sentinels. An earlier audit
quoted 33 for gSSURGO; that counted α above 1 cm⁻¹, not the screen's 0.5 bound.
Profiles common to all six products **after** the screen: 78; before it, 213.
This said 84 until 14 October 2026, which was consistent only with the old
pre-screen list that carried Schaap's post-screen 228. Both are now computed
from `data/study_area.rds`: `sum(rowSums(pre) == 6)` is 213 and
`sum(rowSums(coverage) == 6)` is 78.
Table 1 reports pre-screen coverage, Tables 3 and 7 the
post-screen counts, and the text says so. There is no Table 5.

**ROSETTA member.** `model_code` is 2, the texture-only member, on all 5,880
study layers that returned parameters, and −1 on 39 that returned none; 89
without a complete texture were not submitted, and the remaining 32 rows of
`data/rosetta3_model_codes.csv` (including all 29 code-3 rows) are not study
layers. Measured bulk density is finite in **0 of 6,008**
records, which is why. SOLUS supplies its own on 5,952 layers, so that arm ran R3H3.

**Discreteness**, on the **CLAMPED** columns of `data/d1_corrected.rds`, produced
by `08_dispersion_and_reference.R`. Distinct values of D1 rounded to 0.1 cm, and the
share of profiles in the five commonest: reference 282 of 578 (5%); ROSETTA 3
**44 of 554 (41%)**; SOLUS100+R3 52 of 459 (33%); POLARIS 74 of 573 (25%);
gSSURGO 88 of 289 (17%); Schaap 121 of 228 (11%); CoGTF 229 of 553 (6%). Report as
observed; the cause was not tested.

> **Forbidden** the native-reference counts 43 / 54 / 76 / 99 / 108 / 237, which
> an earlier version reported inside a section declared clamped.

### The saturation reference: CLAMPED is the reporting default

Every quantity in Table 3 and every figure is on the **clamped** reference, with
the measurement and each product both referenced to 3.5 cm suction. An earlier
version reported accuracy clamped and every other column free, within the same
row, which the contract already forbade. Free-reference values go to
Table 12(a) only.

| product | trimSD free | trimSD clamped | span free | span clamped | dbNSE free | dbNSE clamped |
|---|---|---|---|---|---|---|
| POLARIS | 0.126 | **0.122** | 9.7 | **9.7** | −0.031 | **−0.029** |
| gSSURGO | 0.367 | **0.269** | 82.9 | **77.5** | −1.366 | **−1.202** |
| ROSETTA 3 | 0.074 | **0.081** | 3.7 | **4.2** | −0.001 | **−0.001** |
| SOLUS100+R3 | 0.098 | **0.102** | 5.5 | **6.0** | −0.018 | **−0.021** |
| Schaap | 0.512 | **0.552** | 20.5 | **21.7** | −0.274 | **−0.315** |
| CoGTF \* | 0.721 | **0.704** | 34.4 | **33.0** | +0.507 | **+0.509** |

> **Forbidden** the 3.7 cm span, which is the free-reference value; the paired
> clamped span is **4.2 cm**. Mixing references within a row.

### Robust scale, and the trimming fraction

- **script** `08_dispersion_and_reference.R` · **object** `data/dispersion_and_reference.rds`

Four scale ratios on the clamped reference, and the trimmed ratio at six trimming
fractions. The three robust scales rank the six products **identically**, Spearman
1.000 in all three pairings; the untrimmed SD ranks them differently at 0.829, and
the single product responsible is gSSURGO.

| product | SD | trimmed 5% | IQR | MAD | 0% | 1% | 2.5% | 5% | 10% | 20% |
|---|---|---|---|---|---|---|---|---|---|---|
| POLARIS | 0.192 | 0.122 | 0.111 | 0.105 | 0.192 | 0.145 | 0.131 | 0.122 | 0.119 | 0.112 |
| gSSURGO | 0.998 | 0.269 | 0.185 | 0.184 | 0.998 | 0.671 | 0.304 | 0.269 | 0.214 | 0.177 |
| ROSETTA 3 | 0.096 | 0.081 | 0.067 | 0.061 | 0.096 | 0.087 | 0.084 | 0.081 | 0.075 | 0.067 |
| SOLUS100+R3 | 0.136 | 0.102 | 0.102 | 0.089 | 0.136 | 0.115 | 0.109 | 0.102 | 0.098 | 0.101 |
| Schaap | 0.570 | 0.552 | 0.602 | 0.555 | 0.570 | 0.557 | 0.551 | 0.552 | 0.565 | 0.600 |
| CoGTF \* | 0.760 | 0.704 | 0.676 | 0.676 | 0.760 | 0.720 | 0.713 | 0.704 | 0.694 | 0.657 |

The product ordering is identical at every fraction from **2.5%** upward. Only
gSSURGO changes rank, and only when the trimming is switched off or nearly so.

> **Allowed** "the interquartile and median absolute deviation ratios rank the six
> products identically to the trimmed ratio". / "the ranking is unchanged for any
> trimming fraction from 2.5 to 20%".
>
> **Forbidden** "the ordering is identical at every fraction": at 0% and 1%
> gSSURGO sits elsewhere, which is the whole point of trimming. Presenting the
> trimmed ratio as a preference; on this population it is a requirement.

### Profiles common to all six products, CLAMPED

- **script** `08_dispersion_and_reference.R` · **n = 78** after the screen, 213 before

Reference on the common set: median 29.1 cm, SD 8.48, p1–p99 span 34.7 cm.

| product | agreement (cm) | trimmed γ | MAD γ | Spearman (95% CI) | dbNSE |
|---|---|---|---|---|---|
| POLARIS | −10.8 | 0.138 | 0.135 | **−0.307 (−0.49, −0.11)** | −0.129 |
| gSSURGO | −3.9 | 0.485 | 0.411 | **−0.371 (−0.53, −0.17)** | −0.680 |
| ROSETTA 3 | +0.6 | 0.089 | 0.072 | +0.027 (−0.21, +0.25) | −0.003 |
| SOLUS100+R3 | −0.6 | 0.127 | 0.133 | −0.062 (−0.29, +0.17) | −0.028 |
| Schaap | +6.6 | 0.536 | 0.433 | −0.023 (−0.26, +0.21) | −0.268 |
| CoGTF \* | +1.9 | 0.740 | 0.698 | **+0.723 (+0.57, +0.83)** | +0.476 |

**POLARIS changes sign and becomes detectable on the common set.** On its own 573
profiles it is +0.032 and not distinguishable from zero; here it is −0.307 with an
interval excluding zero. Two products, not one, carry a detectable inverse
association on this subset.

> **Allowed** "no product under test exceeds a trimmed dispersion ratio of 0.54,
> none reaches a positive efficiency". (The clause "and the benchmark keeps
> ρ = 0.72" was withdrawn on 23 October 2026: CoGTF is not evidence.) /
> "regional agreement improves for ROSETTA 3 and SOLUS on this subset, to 0.6 and
> 0.6 cm, and they still order the profiles no better than chance."
>
> **Forbidden** presenting n = 78 as the headline population; it discards 87% of
> the data. The free-reference common-set values (POLARIS 0.142, gSSURGO 0.583)
> alongside clamped ones. "Every conclusion of Section 3.4 holds on this subset":
> POLARIS's rank correlation does not; it moves from +0.03 to −0.31.

### The release-threshold family

- **script** `05_release_threshold.R` · **object** `data/release_threshold.rds`

D_q at q = 0.5, 1, 2, 5 cm. **Two censoring rules** make the four columns
comparable: D_q inside the 1–200 cm grid, and inside the profile's own maximum
measured depth. A profile enters a threshold only if both hold on both sides.
Reference median D_q: 23.2, 31.6, 41.3, 58.0 cm.

Spearman ρ / dbNSE:

| product | q = 0.5 | q = 1 | q = 2 | q = 5 |
|---|---|---|---|---|
| POLARIS | +0.03 / −0.02 | +0.03 / −0.03 | +0.01 / −0.04 | −0.01 / −0.06 |
| gSSURGO | −0.23 / −0.94 | −0.28 / −0.94 | −0.23 / −0.86 | −0.06 / −0.59 |
| ROSETTA 3 | −0.03 / −0.00 | +0.07 / −0.00 | **+0.19 / +0.02** | **+0.32 / +0.08** |
| SOLUS100+R3 | +0.00 / −0.01 | +0.00 / −0.02 | +0.05 / −0.03 | +0.14 / −0.02 |
| Schaap | −0.04 / −0.16 | −0.03 / −0.32 | −0.03 / −0.58 | +0.03 / −1.11 |
| CoGTF \* | +0.66 / +0.40 | +0.73 / +0.52 | +0.79 / +0.61 | +0.80 / +0.60 |

Trimmed γ: POLARIS 0.096/0.120/0.152/0.198; gSSURGO 0.223/0.268/0.336/0.424;
ROSETTA 3 0.030/0.079/0.155/0.246; SOLUS 0.045/0.101/0.162/0.202; Schaap
0.374/0.553/0.804/1.179; CoGTF 0.658/0.698/0.766/0.794.

**The same texture control applies.** ROSETTA 3's Pearson r goes 0.292 → 0.094 at
q = 5 on partialling out depth-weighted sand, clay and column depth; SOLUS 0.124 →
0.002; CoGTF 0.782 → 0.784. The measured-texture ceiling on the reference D_q
rises 0.091 → 0.160 → 0.235 → 0.327.

> **Allowed** "every conclusion stated for D1 holds at 0.5 cm; at 2 cm all but
> one, ROSETTA 3 reaching dbNSE +0.03 with ρ 0.19". / "at 5 cm
> ROSETTA 3 reaches ρ = 0.32 and dbNSE +0.08, which is the depth rise arriving by
> another route: a 5 cm release needs a median water table at 58 cm."
>
> **Forbidden** quoting the q = 1 column as identical to Table 3: the depth
> censoring removes 4 gSSURGO profiles and moves its efficiency from −1.20 to
> −0.94. "The result holds at every threshold" without naming 5 cm. Reading the
> q = 5 rise as the products improving; the control refutes it exactly as it does
> for V(120).

### The identity linking the criteria, and the ceiling

- **script** `07_efficiency_ceiling.R` · **object** `data/identity_ceiling.rds`

The debiased Nash-Sutcliffe efficiency is exactly **NSE_db = 2αr − α²**, with
α = SD(pred)/SD(obs) and r the **Pearson** correlation. Verified against the
computed efficiencies on all six products: largest |difference| **1.8e-15**. It
is an algebraic identity, not an approximation.

Maximising over admissible α gives the **ceiling**: r² if r ≥ 0, attained at
α = r; and **0 if r < 0**, attained at α = 0, that is by predicting the
population mean everywhere. The r² form alone would be wrong for a negative
correlation, because α cannot be negative.

**Notation.** The dispersion ratio SD(pred)/SD(obs) is written **γ** in the
manuscript and the supplement, never α, because α is the van Genuchten parameter.
The stored object `data/identity_ceiling.rds` still names that column `alpha`, and
its `unearned` column is γ − max(r, 0), not γ − r; for a negative r the calibrated
value is γ = 0, so gSSURGO's excess is 0.998, not 1.101.

**These values are on the CLAMPED reference**, matching the table above. An
earlier version of this block carried free-reference values (achieved −1.3795 for
gSSURGO, ceiling 0.0013 for ROSETTA 3) inside a section already declared clamped.

| product | γ | r (Pearson) | achieved | **ceiling** | 95% CI | γ − max(r,0) |
|---|---|---|---|---|---|---|
| POLARIS | 0.192 | +0.022 | −0.0286 | 0.0005 | 0–0.0093 | 0.170 |
| gSSURGO | 0.998 | −0.103 | −1.2016 | **0** | 0–0 | 0.998 |
| ROSETTA 3 | 0.096 | +0.041 | −0.0014 | **0.0017** | 0–0.0145 | 0.055 |
| SOLUS100+R3 | 0.136 | −0.010 | −0.0212 | **0** | 0–0.0051 | 0.136 |
| Schaap | 0.570 | +0.009 | −0.3148 | 0.0001 | 0–0.0188 | 0.561 |
| CoGTF \* | 0.760 | +0.715 | +0.5089 | 0.5110 | 0.440–0.588 | 0.046 |

**Calibration.** For the population conditional-mean optimum, Cov(f\*,Y) = Var(f\*)
gives γ = r. ROSETTA 3 (γ − r = 0.055) and CoGTF (0.046) satisfy it; the other
four emit dispersion their correlation does not justify. **At their ceiling:**
ROSETTA 3, shortfall 0.0031; CoGTF, 0.0021.

> **Allowed** "ROSETTA 3 sits at its ceiling, and its ceiling is 0.0017." /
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

- **script** `06_band_and_recalibration.R` · **objects** `data/target_family_band.rds`,
  `data/cv_recalibration.rds`

**Clustering unit is the mapped soil component**, not the profile: 578 profiles in
153 components, median 2 each, largest holding 3.3%. For the target family the
band is **simultaneous** (sup-t): one draw reused at every target, deviation
standardised by its own bootstrap SE, 95th percentile of the maximum as the
common multiplier. Multipliers 2.32 to 2.43 against 1.96 pointwise.

**Under that band the rise with target separates for ROSETTA 3, SOLUS100+R3 and
gSSURGO only.** POLARIS, Schaap and CoGTF overlap; no change with target is
established for them.

**Cross-validated free-slope affine recalibration**, 10 folds by component:

| product | D1 as issued | D1 in-sample | **D1 out-of-fold** | V(120) out-of-fold |
|---|---|---|---|---|
| POLARIS | −0.029 | 0.000 | **−0.008** | +0.035 |
| gSSURGO | −1.202 | +0.011 | **−0.408** | +0.020 |
| ROSETTA 3 | −0.001 | +0.002 | **−0.005** | **+0.234** |
| SOLUS100+R3 | −0.021 | 0.000 | **−0.011** | +0.071 |
| Schaap | −0.315 | 0.000 | **−0.025** | +0.002 |
| CoGTF \* | +0.509 | +0.511 | **+0.501** | +0.535 |

> **Allowed** "at D1 no external product reaches zero even under a free-slope
> recalibration fitted out of fold, so the conclusion does not depend on the
> non-negative-slope restriction". / "the rise with target is established for
> three products, not six".
>
> **Forbidden** "none beats a constant" without naming the target: at V(120) a
> recalibrated ROSETTA 3 reaches +0.234. Quoting gSSURGO's in-sample +0.011 as
> attainable; out of fold it is −0.408. Reading the family as six rising curves;
> only three separate under the simultaneous band.

### The target family

- **script** `04_target_family.R` · **object** `data/target_family.rds`

D1 is one level set of V(d). Evaluated on the drained volume itself, Spearman
rises with depth: ROSETTA 3 from +0.066 at D1 to +0.508 at V(120), SOLUS from
+0.001 to +0.311, gSSURGO from −0.280 to +0.216. CoGTF is flat, 0.70 to 0.80.

**The control settles the reading.** Partialling out depth-weighted measured sand
and clay over 0 to 120 cm plus maximum measured depth collapses ROSETTA 3's
Pearson r at V(120) from **0.498 to 0.008** and SOLUS from 0.303 to −0.009, while
CoGTF moves only 0.739 to 0.709. The measured-texture ceiling on the target rises
from r = 0.162 at D1 to r = 0.514 at V(120). ROSETTA 3 reaches 97% of that
in-sample correlation at V(120) (0.498 against 0.514); at D1 the in-sample 0.162
is not attainable out of fold (0.093), and the 25% that stood here for D1 is
withdrawn.

Non-overlapping increments, ROSETTA 3: +0.034 (0 to 30 cm), +0.372 (30 to 60),
+0.370 (60 to 90), +0.548 (90 to 120): increments of water-table depth, not
soil bands. No product under test has skill at V(30).

> **Allowed** "the apparent improvement as the target deepens largely reflects
> the increasing predictability of the target from measured texture rather than
> an increase in product-specific information". /
> "the products do not improve with depth; the target becomes
> texture-resolvable with depth". / "each texture-driven product carries the
> textural component and nothing else at every target".
>
> **Forbidden** "the products recover roughly half the attainable correlation at
> drain depth" or any wording implying the products gain skill with depth: the
> control refutes it. Stating any rank correlation without naming the target.

**Paired spans**, reference and predicted on the same profiles, **CLAMPED**:
ROSETTA 3 42.0 against 4.2 cm, ratio 0.100. SOLUS 42.0 against 6.0. POLARIS 41.7
against 9.7. Schaap 37.3 against 21.7. CoGTF 41.9 against 33.0. gSSURGO 41.1
against 77.5. The native-reference predicted spans (3.7, 5.5, 9.7, 20.5, 34.4,
82.9) are superseded and forbidden.

**The restriction objection is answered, not assumed away.** `03_population_sensitivity.R`
now runs on the **CLAMPED** reference throughout; every number below moved when it
did, and the native-reference values are superseded.

Filter sweep over 19 settings, trimmed dispersion ratio: CoGTF stays **0.696 to
0.728** including no filter at all, while ROSETTA 3 falls **0.396 → 0.056** as the
sand threshold rises. **The rank correlation was never computed before revision 2**
and is now in the same object: CoGTF **+0.718 to +0.746** across all 19 settings,
ROSETTA 3 **+0.211 with no filter down to +0.043**. n runs 989 → 312 across the
sweep, so these are **not the same profiles at every row**.

De-restriction buys spread, and for four of five it buys no skill: ROSETTA trimmed
0.081 → 0.396, RMSE 9.61 → 12.85 cm, dbNSE −0.00 → −0.09, on **915** profiles, not
989. **POLARIS is the exception**: dbNSE −0.03 → **+0.01** and Spearman +0.032 →
+0.108, so it crosses zero on the wider population.

The pooled rank correlation is a between-stratum artefact: ROSETTA pooled +0.211,
stratum-demeaned +0.083, sand-decile-demeaned +0.009, partialled on sand −0.083;
CoGTF +0.729, +0.712, +0.725, +0.716. The demeaning block had been mixing
references, taking the pooled and demeaned columns on the native reference and
the partial on the clamped one; all four are clamped now. Reference median D1 is 31.7 cm inside the
stratum and 37.5 outside (Wilcoxon p = 2.0e-15).

> **Forbidden** the native-reference sweep values (CoGTF 0.710–0.742, ROSETTA
> 0.353 → 0.053, RMSE 9.63 → 12.82, dbNSE −0.08, partial −0.073). "Relaxing the
> filter buys spread but not skill" without naming the POLARIS exception. "the
> identical profiles at every one of the 19 settings": n runs 989 to 312.
> Asserting a rank correlation across the sweep from the dispersion table.

**Context for the reference.**

- **script** `09_reference_reliability.R` · **object** `data/reference_reliability.rds`

Until revision 2 these five numbers had **no producing script**, which the
reproducibility statement forbids. They now do, and two of them moved.

| quantity | value | note |
|---|---|---|
| reliability of the reference D1 | **0.89** | 500 replicates, whole residual curves resampled through the same integrator. Was 0.92 at revision 8, when residuals were drawn head by head: that destroyed the correlation across heads, which reaches \|r\| = 0.62, and understated Var(error) at 7.30 cm² against 9.88 here. It was called an upper bound on the noise until 23 October 2026; it is a **partial estimate**, because an error that displaces a whole curve leaves no residual |
| ICC of D1 by mapped soil series | 0.155 | 525 profiles, 100 series; reproduces |
| ICC of profile sand by the same labels | 0.589 | reproduces |
| within-series variance that is reference error | **14%** | 9.88 of 73.16 cm²; was 10% under the head-by-head resampling |
| between-series dispersion ratio, ROSETTA 3 | **0.110** | was 0.13 |

Leon spans 46.2 cm on 19 profiles. Disattenuation moves the four correlations not
distinguishable from zero by at most **0.004** and gSSURGO's by **0.017**.

> **Allowed** "its reliability is 0.89, a partial estimate". The two forms
> allowed here until 23 October 2026, "noise ... does not account for" and "an
> upper bound on the noise", are withdrawn (revision item 8).
>
> **Forbidden** "disattenuation moves the external correlations by less than
> 0.01": true of the four, not of gSSURGO at 0.017. Calling the quantity a
> measurement-error variance: it is measurement plus lack of fit. Drawing the
> residuals head by head, which is what produced the superseded 0.92. Using CoGTF
> to argue that measurement noise is excluded; the reliability is the argument
> that works.

> **Allowed** "no detectable association" for the four; "weak inverse association"
> for gSSURGO at −0.28; "of the four under test, none beat a constant prediction
> of the population mean at this target"; "42.0 cm for the reference against
> 4.2 cm predicted **on the same 554 profiles**";
> "the compression tracks the covariate set, not the sampling".
>
> **Forbidden** "41.6 cm against 3.7 cm" without naming the population and without
> pairing, since the paired reference span is 42.0. Quoting regional agreement on
> the native reference without saying so. Any use of the pre-screen gSSURGO Spearman of
> −0.24 or the pre-screen Schaap bias row. Attributing the compression to
> squared-error training or to ensembling: CoGTF is a squared-error tree ensemble
> and holds 0.72 to 0.75 at every filter setting. Using CoGTF to argue that
> measurement noise is excluded: the reliability of the reference D1 is **0.89**,
> estimated by resampling whole residual curves, and that is the argument that
> works.

## Scoping rules added at revision 2

Six sentences were found asserting over the six products what is true only of the
products under test, or over all targets what is true only at *D*₁. Since 23
October 2026 the products under test are four, and the licensed forms below read
"four" where they said "five".

| the trap | why it is false | the licensed form |
|---|---|---|
| "no product preserved the dispersion / ordering / beat a constant" | CoGTF is one of the six and does all three: γ 0.704, ρ +0.720, dbNSE +0.509 | "of the four under test, none ..." |
| "the rank correlation does not move from zero for any of the five" | gSSURGO is −0.280 (−0.39, −0.16), which excludes zero | "none of the four under test is distinguishable from zero; gSSURGO's is negative" |
| "no efficiency reaches zero on either reference" | CoGTF is +0.507 and +0.509 | "no product under test reaches zero on either" |
| "no skill in the upper 30 cm at any target" | CoGTF is +0.704 at V(30), and the increments are of water-table depth, not soil depth | "no product under test has skill at V(30)" |
| "no external product carries usable information" | gSSURGO carries a detectable inverse association, which is worse than none | "no product under test orders the profiles usefully at this target" |
| "each texture-driven product delivers the textural component and nothing else" | a partial correlation collapsing to ~0 bounds the linear residue; POLARIS, Schaap and gSSURGO retain 0.07–0.13 at V(120) | "most of the recoverable between-site information is associated with the textural component" |

**And one statistic substitution.** The target family reports **Spearman** raw
against **Pearson** partial, because the control is a linear partialling. Never
write "rank correlations rise to 0.51, and partialling collapses that correlation
to 0.01": 0.51 is Spearman and 0.01 is Pearson. The matched Pearson pair is
0.498 → 0.008. Label both columns wherever they appear.

## Withdrawn

Claims tested and abandoned, with what killed each:

- "cemented spodic horizons": zero of 589 carry an `m` suffix
- "a factor of four in α": inflated; the non-parametric test gave less
- "four independent products agree": three of six are ROSETTA 3 underneath
- "the error is a shape error": α is a head-axis scale parameter; refitting with
  a horizontal factor leaves 14–17% irreducible shape
- "the U-shape is the training centroid": died against a non-parametric metric
- "Bh is worse because its curves are flat": residual excludes zero in five of six
- "the error was larger in Bh in 67-89% of profiles": that was the DIRECTIONAL
  count (Bh drier than E) presented as a magnitude claim; on absolute error it is
  65-80% for the four dry-biased products but 36% (Schaap) and 45% (CoGTF)
- "Bh has the largest absolute bias in every stratum table row": four of six
- "CoGTF gets D1 right by vertical compensation": compensation index median 0.21
- "horizon error does not predict profile error": signed net error ρ 0.49–0.62
- "POLARIS concentrates its error in the top 20 cm": 39%, below ROSETTA's 56%
- "ROSETTA errs uniformly over 0–150 cm": nothing measured below 30 cm
- "the products compress observed variability": as first written it was false for
  gSSURGO; compression is recovered only with robust statistics
- "attenuation cannot account for the external results": CoGTF is in-sample
- "the products compress because squared-error training and ensembling shrink
  variance": CoGTF is a squared-error tree ensemble and does not compress
- "gSSURGO reproduces the observed dispersion" (untrimmed SD 1.05): its trimmed
  ratio is 0.37 and its IQR ratio 0.23 once divergent fits are screened
- "POLARIS median error −16.6 cm" as a like-for-like figure: that is the free
  saturation reference; clamped it is −13.8
- the Schaap retention bias row as published: 899 of 4,077 sandy layers entered
  it through vg() at n = 1, where the exponent is 0 and vg returns theta_s = 0
- "the analysis is broken": an independently written integrator reproduced
  data/d1_all_eligible.rds at exactly 0.000e+00 on all 579 profiles, is exact
  against analytic solutions, and is grid-converged
- "measuring α in the field would test this": inverse-estimated α is a different
  quantity, and there is no field campaign
- the 68-well design: 2 of 68 wells qualify, none on a Spodosol

## The two stages, and the metrics imported at revision 8

`analysis/13_functional_evaluation_metrics.R`. Two published studies do most of what
this paper does, elsewhere and under other names. Their diagnostics are computed
on our data so the comparison is direct rather than asserted.

**Nasta, Szabó & Romano (2021)**, *J. Hydrol. Regional Studies* 37:100903. The
two-stage design, parametric then functional, is theirs and Vereecken et al.
(1992)'s. Imported: IMD (their Eq. 10), MRE (Eq. 9), the semi-variogram with the
Gaussian model (Eq. 14), and the stage-to-stage error coupling of their Fig. 8.

**Dhungel et al. (2025)**, *Agric. Water Manage.* 319:109806. Imported: the
descriptive block and the percentage-bin analysis.

| Quantity | Result |
|---|---|
| IMD, wet end 3.5 to 100 cm | SOLUS+R3 +0.057, ROSETTA 3 +0.048, gSSURGO +0.035, POLARIS +0.031, Schaap −0.044, CoGTF −0.018 cm³ cm⁻³ |
| IMD, full span 3.5 to 345 cm | +0.050, +0.042, +0.017, +0.016, −0.057, −0.018. Halves for POLARIS and gSSURGO because their bias reverses beyond 60 cm |
| Class shares, reference | 11.4 / 33.2 / 37.5 / 14.7 / 3.1% across <20, 20–30, 30–40, 40–50, ≥50 cm |
| Class shares, worst collapse | POLARIS 90.9% under 20 cm; SOLUS+R3 91.7% and gSSURGO 86.9% in 20–30; ROSETTA 3 76.4% in 20–30 with **zero** profiles below 20 or above 40 against 29.2% of reference profiles outside that band |
| Distribution of *D*₁ | Reference skew +0.28, excess kurtosis −0.02, already symmetric; log makes it **worse** (−0.52). Products skew +0.79 to +6.27. **No transform**; heavy tails take a robust estimator |
| Variogram, nested where AICc prefers it | Reference c₀ 35.65, sill 94.44, nugget 38%, ranges **17 km and 363 km**, R² 0.95. CoGTF nested too: c₀ 3.51, sill 51.82, nugget **7%**, ranges 16 km and 366 km, R² 0.99. SOLUS+R3 is nested as well; the other four under test are single-structure |
| Sill ratio | ROSETTA 3 0.005, SOLUS+R3 0.010, POLARIS 0.016, gSSURGO 0.121, Schaap 0.208, CoGTF 0.549 |
| Kriged maps | **Withdrawn 23 October 2026** with Figure 7; no map statistic may be quoted (revision item 5) |
| Stage coupling, Pearson | −0.31 to −0.55, against +0.63 to +0.74 in Nasta et al. |

> **Allowed** "ROSETTA 3 returns no profile below 20 cm or above 40 cm".
> "three products carry under 4% of the reference spatial variance".
>
> **Forbidden** reporting the whole-span IMD as the error that governs the
> release depth: the wet end is the interval a shallow water table traverses, and
> the whole-span value understates it because the bias reverses beyond 60 cm.
> Calling the stage coupling a disagreement with Nasta et al.: the sign is
> opposite because a drier product stores less water, lowering their target, and
> releases sooner, lowering ours. Quoting an AIC for POLARIS, gSSURGO or CoGTF:
> their predictor counts are not published, which is why the parsimony criterion
> does not transfer to covariate-stack products.
>
> **Forbidden** reporting a variogram fitted without a nugget. Forced through the
> origin the reference reads as a 14 km range; with a nugget and a nested model
> it is 38% nugget over components at 17 km and 363 km, and a seventh of what
> the single structure called nugget is the short component. Both earlier
> numbers were artefacts of the model form. Corrected 14 October 2026: this
> clause said "half", and the single-structure fit said "74% nugget", against a
> stored fit of 48.3% single and 37.8% nested, so the short component is
> 15.0% of the single nugget. The manuscript always said a seventh.
>
> **Forbidden** reading the spread of a kriged map as a merit on its own. Kriging
> shrinks toward the local mean in proportion to the nugget, so spread rewards a
> small nugget. gSSURGO carries 103% of the reference map's variation at a
> correlation of −0.22: it varies in the wrong places.
>
> **Forbidden** reporting gSSURGO's Matheron sill ratio of 1.548 as a result of
> any kind. It is produced entirely by a few pairs involving profiles whose
> reconstructed curves place *D*₁ beyond 100 cm, past the deepest reference value
> of 67 cm; robustly estimated the ratio is 0.121 and the fit improves from
> R² 0.20 to 0.86. The claim "gSSURGO is the one product carrying more spatial
> variance than the landscape" was in the manuscript at revision 8 and is **wrong**.
>
> **Forbidden** log-transforming *D*₁ before the variogram. It is the obvious
> move and it is the wrong one here: the reference is the only near-symmetric
> series and the log damages it, the six products stay heavy-tailed after it, and
> the sills stop being variances of the quantity the paper is about. The heavy
> tails are an estimator problem and take an estimator solution.

Section 3.5 of the manuscript is new at this revision and the old 3.5 to 3.7
became 3.6 to 3.8.

## Wording bounds fixed at revision 10

Revision 5 of the review accepted the analysis and attacked the claims made from
it. Every quotation in it was checked against the manuscript and all fifteen were
accurate, which had not been true of earlier rounds.

| Claim | Bound now in force |
|---|---|
| Covariates | **Forbidden** "the available covariates were the primary limitation". The design confounds covariate set with training domain, spatial support and hierarchical member. **Allowed** "the results do not support the class of learner alone as an explanation" |
| Kriged maps | Withdrawn on 23 October 2026 with Figure 7; nothing about them may be asserted |
| Aggregate error | **Forbidden** "a mean or root-mean-square criterion rewards a collapsed prediction" as a general claim. The property is of squared-error loss and the conditional mean. **Allowed** "an acceptable aggregate error does not on its own establish that between-site information has been preserved" |
| Ranking | **Forbidden** "none ranked fields better than chance": four products are indistinguishable from zero but gSSURGO is detectably worse, at ρ = −0.28 (−0.39 to −0.16). **Allowed** "no useful positive ranking" |
| Bh mechanism | **Forbidden** "which is what illuviation of organic matter and aluminium does to retention". No organic carbon or extractable aluminium is available on these profiles. **Allowed** "consistent with the greater retention expected from" |
| Literature | **Forbidden** "machine learning is now the default method", "products are validated in a consistent way", "accepted chiefly on aggregate error", each of which asserts a survey nobody ran |

> **Refuted by checking.** The reviewer reported equations appearing broken or
> omitted in the .docx. All seven are native Word equation objects with intact
> content and no literal `$` survives into the file; the breakage was in their
> extraction. Verify with `m:oMath` counts before answering this in the letter.

## Chosen constants, and what each one rests on

Five constants decide what the study-area figures show. They do not all have the
same standing, and the difference matters when the choices are questioned.

| constant | value | basis |
|---|---|---|
| `SAND_LAYER` | 85 % sand | external. The USDA sand class boundary, `sand >= 85 & silt + 1.5 clay < 15`, coded in `analysis/15_tables.R`. Our filter uses only the first half of the rule, so it admits some loamy sands, and Table 10 therefore also reports the strict USDA class |
| `SAND_FRAC` | 0.70 of layers | convention, but swept. `analysis/03_population_sensitivity.R` crosses six sand thresholds with three fractions and adds the unfiltered population, 19 definitions in all. The out-of-sample map benchmark holds trimmed gamma 0.48 to 0.59 and rho 0.41 to 0.50 at every one; ROSETTA 3 falls 0.396 to 0.056 and 0.211 to 0.043 |
| `MIN_LAYERS` | 2 | structural. A one-layer profile has no vertical structure for a layered hydrostatic integral. Costs 11 of 1,003 profiles |
| `CELL` | 0.50 degrees | display only, swept below |
| `MIN_IN_CELL` | 5 profiles | display only, swept below |

### CELL and MIN_IN_CELL do not decide what the occurrence panel says

`analysis/18_study_area_sensitivity.R`. The panel is **Fig. 1b of the manuscript**
from revision 6 onward, so the grid is now something a reader sees and a reviewer
may question. It claims that spodic horizons are concentrated in the peninsular
flatwoods and are uncommon in the panhandle. Four checks, from no grid at all to
nine of them.

| check | result |
|---|---|
| no grid, no floor, raw profile counts | panhandle 0.150 (n = 247), north peninsula 0.348 (n = 365), central and south peninsula 0.332 (n = 391). Peninsula minus panhandle 0.190, 95 % CI 0.134 to 0.246, p = 1.2e-08 |
| nine grids, cell 0.25 / 0.50 / 1.00 crossed with floor 3 / 5 / 10 | difference 0.191 to 0.240, positive in 9 of 9. Published setting gives 0.197 |
| panhandle boundary moved from 85.0 W to 82.5 W in 0.25 steps | difference 0.183 to 0.197, positive in 11 of 11, p never above 7.6e-06 |
| agreement between resolutions, floor removed | Spearman 0.791 for 0.25 against 0.50, 0.691 for 0.50 against 1.00, 0.546 for 0.25 against 1.00 |

What the two constants actually control is coverage, not conclusion: the share of
profiles falling inside a shaded cell runs from 85 % at 0.25 degrees with a floor
of 3 down to 37 % at 0.25 degrees with a floor of 10. The published setting shades
42 cells holding 80 % of profiles.

The fourth check is the weakest of the four and is reported as it stands. A
sixteenfold change in cell area does blur the local ranking, which is what
coarsening a grid does. It does not move the pattern, and that is what the second
and third checks establish. No number in the manuscript depends on either
constant; they are legibility choices for one panel and are defended as such.

> **Allowed** "the share with a described Bh is 0.15 in the panhandle against
> 0.34 in the peninsula". "the contrast is present before any cell is drawn".
>
> **Forbidden** reporting the shaded-cell shares of Fig. 1b as if they were the
> profile shares: the cell means are 0.12 and 0.32 at the published setting,
> because a cell mean weights every cell equally and a profile share does not.
> Calling the fourth check strong: 0.546 across a sixteenfold change in cell area
> is moderate, and it is reported as moderate.

### Figure format, changed at revision 7

Every figure is **PNG at 600 dpi** and is written in no other format. EPS and
TIFF are gone, and each figure script deletes any stale copy of its own outputs
in those formats on every run. The sensitivity sweep became **Supplementary
Figure S1**, placed by marker substitution in `20_build_hydrology_docx.py`
rather than by the first-mention search the manuscript builder uses.

`figures/README.md` maps every file to the script that draws it.

> **Forbidden** embedding the 600 dpi files directly in the `.docx`: the nine
> manuscript figures alone carry the document past the journal's 10 MB limit.
> The builder downsamples a copy into `manuscript/build_hydrology/` at 2,600 px and
> embed that. The files in `figures/` are the archival copies and the ones the
> journal is given, and nothing may overwrite them at a lower resolution.

### Figure numbering, changed again on 23 October 2026

The kriged maps (Figure 7) were removed at the co-author's review. The target
family became **Figure 7**, the population sweep **Figure 8**, and the cell
sweep, which had become Figure 10 when the supplement was folded in, **Figure
9**. `14_spatial_structure.R` now draws only Figure 6.

### Figure numbering, changed again at revision 9

The variograms and the kriged maps were promoted from the supplement into the
main text as **Fig. 6** and **Fig. 7**, by order of first mention in Section 3.5.
The previous 6 and 7, the target family and the filter sweep, became **8** and
**9**. The supplement keeps one figure, S1. Nine main-text figures now, from
three scripts: `16_figures.R` draws 2 to 5, 8 and 9; `17_study_area_figures.R` draws 1;
`14_spatial_structure.R` draws 6 and 7.

> **Forbidden** citing a figure by its file stem. `fig5_target_family.png` is
> Figure 7 and `fig6_filter_sweep.png` is Figure 8 since 23 October 2026; the
> stems are the names those figures had before three renumberings and are
> deliberately unchanged, because the builder keys on them.

### Figure numbering, changed at revision 6

The study-area map became **Fig. 1** and the six previous figures became **Fig. 2
to Fig. 7**. The mapping is retention bias 1 → 2, Bh against E 2 → 3, agreement
against discrimination 3 → 4, predicted against reference 4 → 5, target family
5 → 6, filter sweep 6 → 7. `analysis/16_figures.R` still writes them under their
original stems, `fig1_` to `fig6_`; the renumbering lives in the `FIG_FILES` map
of `20_build_hydrology_docx.py`, which the package reuses.

> **Forbidden** citing a figure by its file stem, and changing the stems: the
> stems are what the builder keys on, and renaming them silently breaks the
> placement without failing the build.

## Scripts

All paths are relative to the repository root and every script is run from there.

| script | produces |
|---|---|
| `analysis/01_final_sandy_analysis.R` | population, retention bias at each measured head |
| `analysis/02_screen_and_d1.R` | parameter screen, D1 on both saturation references, dbNSE |
| `analysis/03_population_sensitivity.R` | filter sweep, unrestricted population, demeaning |
| `analysis/10_verify_bh_vs_e.R` | the Bh against E contrast, direction and magnitude |
| `analysis/11_shape_mediation.R` | the P60 shape adjustment |
| `analysis/12_where_the_error_sits.R` | the 0 to 30 cm band attribution; the horizon-to-profile coupling of Section 3.3 |
| `analysis/d1_distribution_shape.R` | tail and discreteness diagnosis |
| `analysis/d1_sensitivity.R` | threshold and interpolation sensitivity |
| `analysis/d1_full_and_dispersion.R` | the sample audit and the pre-correction baseline |
| `analysis/05_release_threshold.R` | D_q at q = 0.5, 1, 2, 5 cm, with its texture control |
| `analysis/09_reference_reliability.R` | reliability of the reference, ICC by soil series, between-series dispersion |
| `analysis/08_dispersion_and_reference.R` | robust scales, trimming sweep, both saturation references, common support |
| `analysis/07_efficiency_ceiling.R` | the identity, the per-product ceiling and the calibration diagnostic |
| `analysis/04_target_family.R` | V(30/60/90/120) with the texture control |
| `analysis/06_band_and_recalibration.R` | component-clustered sup-t band, cross-validated recalibration |
| `analysis/15_tables.R` | the fourteen computed tables, numbered with the four written by hand |
| `analysis/21_reference_construction.R` | the reference from fitted van Genuchten curves; the heads that set *D*₁ |
| `analysis/22_out_of_sample_benchmarks.R` | the map, series and texture benchmarks, and the map benchmark across the sweep |
| `analysis/16_figures.R` | the six figures |
| `analysis/17_study_area_figures.R` | the study area map, the sample inventory and the cascade |
| `analysis/18_study_area_sensitivity.R` | whether the occurrence panel depends on CELL and MIN_IN_CELL |
| `analysis/checks/*` | comparability controls, horizon effect, cross-scale coupling, vertical compensation |
| `analysis/20_build_hydrology_docx.py` | the manuscript and the cover letter on the Hydrology template, and the package |
| `analysis/19_record_environment.R` | `docs/environment.md`, the R version and platform of record |

**How the .docx is built, and the one thing that had been silently broken.**
Pandoc's `--reference-doc` supplies a template's fonts, but pandoc names its
paragraph styles `Heading1`, `BodyText`, `Compact`, while the ACSESS template
names the same things `H1`, `ParaText`, `TableBody`. Nothing matched, so from the
first build until revision 5 **not one journal style was applied**: headings
rendered as body text, and `Compact`, used once per table cell, fell back to the
document default of 1.15 spacing with 10 pt after. Two thousand of those turned
the supplement into **148 pages**; remapping the identifiers brought it to **16**.
The builder remaps, and asserts that no style is left undefined.

> **Forbidden** shipping a `.docx` in which `used - defined` styles is non-empty,
> or in which `w:tblLayout` is `fixed`: fixed layout takes column widths from the
> markdown source and breaks words one per line.

Superseded scripts are in the history, not in the working tree: an earlier
`archive/` holding them was deleted on 6 August 2026, and `git show
a748d76^:archive/` lists it. The `archive/` that exists today holds data and
design notes only, and nothing under it produces a number in the current
manuscript.
