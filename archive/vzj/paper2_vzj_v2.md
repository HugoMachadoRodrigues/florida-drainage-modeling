# Soil hydraulic products reproduce median water-release depth but not its variation among Florida sandy profiles

H. R. Machado<sup>1</sup> and G. Golmohammadi<sup>1</sup>

<sup>1</sup> Range Cattle Research and Education Center, Institute of Food and
Agricultural Sciences, University of Florida, Ona, FL, USA

**Correspondence:** H. R. Machado, *[address]*. Email: *[address]*

---

## Core Ideas

- Six hydraulic products were tested against 6,008 measured Florida retention curves.
- Errors in near-saturated retention were systematic and specific to each product.
- Every product placed Bh horizons drier than the E horizon directly above them.
- ROSETTA 3 put 98% of profiles in a 3.7-cm range; the measurements span 41.6 cm.
- Matching a regional median does not imply any ability to rank individual soils.

---

## Abstract

Estimated soil hydraulic properties are evaluated almost universally by how
closely they reproduce measured water contents or a summary error statistic. We
asked a different question of six products: do they reproduce the *depth* at
which a profile releases water, and do they distinguish profiles that differ in
it? Measured van Genuchten parameters and the underlying eleven-point retention
curves were taken from the Florida block of the Global Soil Hydraulic Properties
database — 6,008 laboratory curves in 1,003 profiles — and the analysis was
restricted to 579 profiles in which at least 70% of measured layers contained
≥85% sand. POLARIS, gSSURGO, ROSETTA 3, SOLUS100 with ROSETTA 3, the maps of
Schaap et al. (2024), and CoGTF were queried at every measured horizon. Each
parameter set was propagated through the layered hydrostatic drained-volume
relation to *D*₁, the water-table depth releasing 1 cm of water. Errors in
near-saturated retention were systematic and product-specific, reversing sign
with pressure head in four of six. Every product placed the Bh horizon drier
than the paired E horizon of the same profile — in 68–89% of profiles — although
this became a larger absolute error only in the four products already biased dry
(65–80% of profiles, against 41 and 47% for the two biased wet). Adjusting for
the observed position of water release attenuated the Bh difference by 33–87%
without eliminating it in five of six. Within products, signed horizon error tracked the
sign of the *D*₁ error (Spearman ρ 0.50–0.68), but whole-profile mean absolute
error did not represent the operational consequence. Most consequentially, no
external product discriminated among profiles: four showed no detectable
association with observed *D*₁ and gSSURGO a weak inverse one, while central
distributions were strongly compressed — ROSETTA 3 placed 98% of profiles within
a 3.7 cm range of release depth against 41.6 cm in the measurements, with a
median only 2.3 cm from the observed median. Aggregate accuracy and spatial
discrimination are separable properties, and the products tested here have the
first without the second.

## Plain Language Summary

Computer models of drainage, irrigation and flooding need to know how much water
a soil holds and lets go, and at what depth. Measuring this is slow, so several
research groups have published maps and equations that estimate it from
information that is easier to get, such as texture or satellite-derived
covariates. We checked six of them against 6,008 laboratory measurements on
Florida sands. Averaged over the whole state, some of the estimates look good:
one of them predicts a release depth within 2.3 cm of the measured average. But
when we asked which *individual* soils release water shallow and which release
deep, the same estimate placed almost every profile at the same depth — 98% of
them within a range of under 4 cm, where the real soils spread over more than
40 cm. An estimate can therefore be right about the region and carry almost no
information about any particular field in it. For anyone using these maps to
decide where to install drainage or how to manage a specific site, that
distinction matters more than the average error.

## Abbreviations

CCC, concordance correlation coefficient; CoGTF, covariate-based global transfer
function; *D*₁, water-table depth releasing 1 cm of water; GSHP, Global Soil
Hydraulic Properties database; gSSURGO, Gridded Soil Survey Geographic database;
IQR, interquartile range; PTF, pedotransfer function; SOLUS, Soil Landscapes of
the United States; VG, van Genuchten.

---

## 1 Introduction

Pedotransfer functions and, increasingly, gridded hydraulic property maps supply
the retention and conductivity parameters that vadose-zone and land-surface
models require but rarely measure (Van Looy et al., 2017; Vereecken et al., 2010;
Weber et al., 2024). Their evaluation has settled into a recognisable form: query
the product where measurements exist, compare water contents at a few pressure
heads or compare fitted parameters, and report a root-mean-square error or a mean
error per parameter. Functional evaluation — propagating the estimated
parameters through the model that will actually use them, and comparing the
outputs — was proposed early (Vereecken et al., 1992) and has been applied
periodically since (Nemes et al., 2003; Romano & Nasta, 2016; Zakizadeh Abkenar &
Rasoulzadeh, 2019), but it remains the exception.

Both forms share an assumption worth making explicit. They ask whether a product
is *accurate*, and treat a small average error as sufficient. For a model run at
a single site that is the relevant question. For a map, it is not. A gridded
product exists to say that this location differs from that one; if it reproduces
the regional mean while assigning every location a similar value, it will pass an
aggregate evaluation and fail at the purpose for which it was built. Accuracy in
the central tendency, reproduction of the observed dispersion, and preservation
of the ordering among sites are three separate properties, and no single summary
statistic separates them. Lin's (1989) concordance coefficient was constructed
precisely to split agreement into precision and accuracy, and Schaap et al.
(2024) noted in the same spirit that a mean error "can be deceptive if systematic
errors are correlated with soil variables"; the point has not, however, been
carried through to a systematic test of whether hydraulic products rank soils
correctly.

Florida sands are a demanding and unusually well-instrumented setting for that
test. The peninsula's flatwoods soils are quartz sands with shallow, seasonally
high water tables (Bliss & Comerford, 2002; Hernandez et al., 2003), in which
drainage design, irrigation scheduling and runoff generation all hinge on where
in the profile water is released rather than on how much is held in total. Many
carry a spodic (Bh) horizon in which illuvial organic matter and aluminium bridge
the sand grains, altering pore-size distribution in a way that texture and bulk
density do not record (Bockheim, 2011; Lipiec et al., 2018; Rabenhorst & Hill,
1993). And the state has an unusually deep laboratory archive: the University of
Florida characterization programme (Carlisle et al., 1988, 1989; Sodek et al.,
1990), now harmonised within the Global Soil Hydraulic Properties database
(Gupta et al., 2022a).

For a shallow water table at hydrostatic equilibrium, suction above the table
equals height above it, so a retention curve translates directly into a
depth-dependent release. The layered form of that relation is standard in
drainage modelling (Skaggs, 1980) and has been treated analytically for layered
profiles (Xiao et al., 2022). Inverting it gives a single operational number: the
water-table depth at which a profile has released a specified volume. That is the
quantity a drainage designer, an irrigation scheduler and a runoff model each
need, and it is the quantity we use here to convert a retention error into a
consequence.

This paper reports four results. First, errors in near-saturated retention are
systematic and specific to each product, robust to the textural threshold, to the
USDA class boundary and to the interpolation method. Second, every product places
the Bh horizon drier than the E horizon immediately above it within the same
profile, though only in the products already biased dry does this become a larger
absolute error; adjusting for the observed position of water release attenuates
but does not eliminate the difference. Third, horizon-scale error propagates to profile-scale
release depth with its sign but not with its magnitude, so a whole-profile mean
absolute error misrepresents the operational consequence. Fourth, and most
consequentially, none of the external products preserves the between-profile
ordering of release depth, and their central distributions are compressed toward
product-specific ranges.

## 2 Materials and Methods

### 2.1 Measured soil hydraulic data and the evaluated population

Measured retention data were taken from the Florida block of the Global Soil
Hydraulic Properties database (GSHP; Gupta et al., 2022a), which compiles
laboratory water-retention measurements at standardised pressure heads together
with van Genuchten (VG) parameters fitted per sample. The Florida records
originate in the University of Florida soil characterization programme (Carlisle
et al., 1988, 1989; Sodek et al., 1990); GSHP assembled and harmonised them, and
the measurements substantially predate that compilation. All are laboratory
determinations: GSHP carries separate laboratory and field fields, and the
Florida values are in the former. The laboratory procedure behind each individual
curve is not recoverable, as the method field is unpopulated for all Florida
records.

**Analyses use the measured water contents, not only the fitted parameters.**
Each layer carries measured θ at ten heads from 4 to 345 cm together with θ near
saturation, and every result below is computed from those points, interpolated
linearly in log *h*, with the VG fit used only where a continuous curve is
required and reported alongside as a sensitivity.

The Florida block contains **6,008 layers with a complete measured curve in 1,003
profiles**, of which 992 have at least two measured layers. Texture is
predominantly sandy: sand content has a median of 92.2% (IQR 80.2–96.2), 4,077
layers (69%) contain ≥85% sand, and by USDA class 3,797 layers are *sand* and 551
*loamy sand*. Layer-scale results are reported for the **4,077 layers at
≥85% sand**; profile-scale results for the **579 profiles in which at least 70%
of measured layers meet that threshold**, which is the population referred to
below as *eligible*. Sensitivity to both choices is reported in Section 3.1. Of
the measured layers, 242 (4%) carry compound horizon designations such as Bw/Bh,
meaning the sample spans a horizon boundary; excluding them changes no result.

**A circularity applies and is stated in advance.** Following the precedent of
Schaap et al. (2024), who note that their own verification "is potentially biased
because Ramcharan et al. (2017) assimilated NCSS data into their SG+ maps", the
Florida layers used here belong to the GSHP training block. Any product trained
on GSHP is therefore evaluated partly against its own training data. This applies
in full to CoGTF (Gupta et al., 2022b), which is consequently **not treated as a
product under test**. It is reported separately throughout, marked with an
asterisk, and used for one specific purpose defined in Section 2.6.

### 2.2 Estimated soil hydraulic products

Six products were evaluated (Table 1), each queried at the coordinate and depth
interval of every measured horizon and converted to canonical units (α in cm⁻¹,
*n* dimensionless, water contents in cm³ cm⁻³).

**POLARIS** (Chaney et al., 2019), 30 m, which stores log₁₀-transformed VG
parameters. **gSSURGO** (Soil Survey Staff, n.d.) via Soil Data Access, which
supplies no VG parameters and was fitted to its water contents at 33 and
1500 kPa together with satiated water content. **ROSETTA 3** (Zhang & Schaap,
2017) applied to measured sand, silt and clay. **SOLUS100 + ROSETTA 3**, the same
PTF applied to SOLUS100 texture and bulk density (Nauman et al., 2024). **CoGTF**
(Gupta et al., 2022b), 1 km. **Schaap et al. (2024)**, 100 m and seven depths,
the R3H3 member of ROSETTA3 applied to the SoilGrids+ property maps of Ramcharan
et al. (2018).

**Three of the six share a common core, and the paper does not treat them as
independent.** ROSETTA 3, SOLUS100 + ROSETTA 3 and Schaap et al. (2024) all apply
the ROSETTA3 pedotransfer function, differing in the inputs supplied to it.
Agreement among them is therefore not corroboration.

**The ROSETTA 3 hierarchical member differs between the arms that use it.**
ROSETTA selects a model from the inputs supplied: H2 from sand, silt and clay; H3
adds bulk density. Re-querying the interface and recording the returned model
code (archived as `rosetta3_model_codes.csv`) shows that the standalone ROSETTA 3
arm ran as **R3H2**, because bulk density is absent from the measured records,
while the SOLUS100 arm ran as **R3H3**. Schaap et al. (2024) state R3H3 for
theirs. The standalone arm is therefore the weakest member of the hierarchy, and
not by choice: it is what a legacy characterization archive without bulk density
affords. That is the common case for such archives and should be read as part of
the result rather than as a defect of the comparison.

**Coverage differs among products** — from 578 of 579 eligible profiles for
POLARIS down to 229 for Schaap et al. (Table 1), because each product supplies a
complete parameter set for every layer of a profile at different rates. Every
comparison is therefore **paired within product** against the measurements at the
same horizons, and no statistic is computed across products at different
horizons. Because that leaves open whether differences among products reflect
their populations, all cross-product comparisons are repeated on the 84 profiles
for which all six supply complete parameters, as a sensitivity analysis; the
84-profile set is never the primary analysis, as it would discard most of the
data.

### 2.3 Drained volume and release depth

For a profile of layers with parameters (α<sub>j</sub>, *n*<sub>j</sub>,
θ<sub>r,j</sub>, θ<sub>s,j</sub>) and a water table at depth *d*, the water
content at height *y* above the datum under hydrostatic equilibrium is θ
evaluated at suction *h* = *d* − *y*, using the parameters of the layer
containing *y*. The drained volume is

$$V(d)=\int_{0}^{d}\left[\theta_{s}(y)-\theta\!\left(y,\;h=d-y\right)\right]\mathrm{d}y .$$

This is the hydrostatic, drained-to-equilibrium definition used by field-scale
drainage models (Skaggs, 1980) and treated analytically for layered profiles by
Xiao et al. (2022). It was evaluated on a 1-cm grid to 150 cm; depths outside the
measured layers extend the nearest layer, a stated convention rather than an
interpolation. Water contents use the Mualem constraint *m* = 1 − 1/*n* (Mualem,
1976; van Genuchten, 1980). The relation is an equilibrium construct and
therefore an upper bound on what a falling water table releases in finite time
(Duke, 1972; Nachabe, 2002); because the same construct is applied to
measurements and products alike, the comparison is unaffected.

The operational quantity is

$$D_{1}=\min\{d:\;V(d)\ge 1\ \mathrm{cm}\},$$

the water-table depth at which the profile has released 1 cm of water, obtained
by inverting *V*(*d*). For the measurements, θ(*h*) is the measured curve
interpolated linearly in log *h*; the same quantity computed from the VG fit, and
from linear interpolation in *h*, is reported as a sensitivity.

### 2.4 Where the error accumulates

To locate the error along the profile without imposing a model, we evaluate each
product's **excess released volume at each profile's own observed *D*₁** — the
depth at which the measurements release exactly 1 cm — and attribute it to the
0–10, 10–20 and 20–30 cm depth bands from which the water came. The comparison is
therefore made at a fixed, observation-defined depth rather than at each
product's own release depth.

Three constraints follow and are enforced. Means are used, not medians, so the
bands add to the total exactly. A **single common subset** of profiles is used in
every cell, namely those whose observed *D*₁ reaches 30 cm so that all three
bands lie inside 0–*D*₁; this is **320 of the 579** eligible profiles, fewer per
product by coverage. And the resulting quantity is the contribution of the
0–30 cm interval, not a decomposition of the whole profile: a residual remains
wherever *D*₁ exceeds 30 cm, and it is reported.

The 320 profiles are compositionally similar to the 259 excluded — sand 95.4
against 95.5% (*p* = 0.19), profile depth 203 cm (*p* = 0.08), six layers
(*p* = 0.51), a Bh horizon present in 42 against 46% (*p* = 0.32) — but they are
by construction profiles with later observed release, since *D*₁ ≥ 30 cm is the
selection criterion. They are not representative of the hydraulic behaviour of
the eligible set, and results from this analysis are stated for the 320 only.

### 2.5 Horizon-scale error and its pedological stratification

Horizon-scale error is the absolute bias in measured water content averaged over
the 30, 45 and 60 cm heads, the interval in which a shallow water table operates.
Horizons are stratified by USDA designation into A, E, Bh, other B, Bt and C.

The Bh comparison is made **within profiles**, against the E horizon immediately
above, which controls for site, parent material, climate and laboratory batch
without a model. Because a Bh horizon differs from an E horizon in curve shape as
well as in horizon identity, the comparison is repeated with adjustment for a
non-parametric shape descriptor,

$$P_{60}=\frac{\theta_{20}-\theta_{60}}{\theta_{20}-\theta_{100}},$$

the fraction of the 20–100 cm drainage completed by 60 cm, computed entirely from
measured points. **This is an adjustment, not a mediation analysis**: no causal
ordering between horizon identity and curve shape is assumed or tested, and the
attenuated coefficient is reported as what survives conditioning, nothing more.

Because 6,008 layers come from 1,003 profiles, layer-level intervals would
overstate precision. **All intervals in this paper come from bootstrap resampling
of profiles, never of layers** (1,000 or 2,000 replicates as stated), with the
resampling implemented positionally.

### 2.6 Discrimination and dispersion statistics

For each product we regress predicted on observed *D*₁ across profiles and report
the Pearson and Spearman correlations, the ordinary-least-squares and Theil–Sen
slopes, the ratio of standard deviations, the ratio of interquartile ranges, and
Lin's concordance coefficient decomposed as ρ<sub>c</sub> = *r* · *C*<sub>b</sub>
with scale shift *v* and location shift *u* (Lin, 1989). The correlation
addresses whether a product *orders* profiles correctly; the dispersion ratios
address whether it *spreads* them correctly. These are independent failures and
are reported separately.

Because a standard deviation is a second moment and can be carried by a few
extreme values, every dispersion ratio is reported both untrimmed and after
discarding the extreme 5% at each end, and the number of distinct values each
product emits is counted.

**CoGTF serves one defined purpose here.** A near-zero correlation would follow
trivially if observed *D*₁ were dominated by measurement noise, since that would
attenuate every association. CoGTF is evaluated on the same observations, so its
correlation bounds how much recoverable between-profile structure they contain.
Because its Florida layers lie inside its training block, this establishes that
the outcome carries learnable signal; it does **not** establish that attenuation
is absent, since in-sample skill may reflect direct learning of these
observations, overfitting, or covariates correlated with the training data. The
inference drawn is correspondingly limited: measurement noise alone is unlikely
to explain the external products' results.

### 2.7 Software and reproducibility

All computation is in R (R Core Team, 2025). Every derived quantity, the scripts
that produce it, and a record of the population, filters, sampling unit and
interval attaching to each reported number are deposited with the article. An
earlier version of the *D*₁ analysis was computed on a random subsample of 500 of
the 579 eligible profiles as a runtime bound; the integration has since been
reformulated so that the required suctions take only 150 distinct values, making
a profile a single matrix operation, and the final analysis uses all 579. The
reformulated routine reproduces the earlier subsample result to zero difference,
and the median *D*₁ moved from 31.8 to 31.7 cm.

## 3 Results and Discussion

### 3.1 Errors in near-saturated retention are systematic and product-specific

Figure 1 and Table 2 give the median difference between each product and the
measurements at ten standardised pressure heads over the 4,077 layers at
≥85% sand. The
measurements fall steeply between 30 and 60 cm — median θ from 0.339 to
0.187 cm³ cm⁻³ — which is the interval a shallow water table traverses.

No product is uniformly biased, and the pattern differs by product. POLARIS and
gSSURGO are too dry through the steep interval (−0.088 and −0.082 cm³ cm⁻³ at
30 cm) and too wet beyond it (+0.033 and +0.042 at 100 cm), so their sign
reverses near 60 cm. ROSETTA 3 and SOLUS100 + ROSETTA 3 are too dry throughout,
most severely at 30–45 cm (−0.083 and −0.113). Schaap et al. are too wet
throughout, most at 80–100 cm (+0.113, +0.114). The two ROSETTA-based arms differ
from each other by up to 0.032 cm³ cm⁻³ despite sharing the pedotransfer
function, which is the effect of substituting mapped texture and bulk density for
measured texture.

These patterns are not artefacts of the population definition. Raising the
threshold to sand ≥ 92% with clay ≤ 6% (3,108 layers), restricting to the USDA
*sand* class, restricting to *loamy sand*, and excluding the 242 compound horizon
designations (3,861 layers) each leave the sign, the ordering of products and the
location of the peak bias unchanged (Supplemental Table S2).

### 3.2 Every product places the Bh horizon drier than the E horizon above it

Stratified by horizon designation (Table 3), the **signed** bias at 30–60 cm is
most negative — driest — in the Bh stratum for all six products. Absolute bias is
largest in Bh for only four of the six: for Schaap et al. the Bh stratum has the
smallest absolute bias in its row (+0.013 against +0.065 in E), and for CoGTF the
third largest. These are not the same statement, and the difference is
informative rather than a nuisance, as shown below.

Because horizon strata differ in texture, depth and laboratory batch, the
informative comparison is within profiles: for each profile containing both, the
median Bh bias against the median E bias.

Every product places Bh drier than its own E in a large majority of profiles —
**87% of 279 profiles for POLARIS, 83% of 150 for gSSURGO, 68% of 279 for
ROSETTA 3, 81% of 278 for SOLUS100 + ROSETTA 3, 69% of 275 for Schaap et al. and
89% of 269 for CoGTF** (95% bootstrap intervals over profiles in Figure 2). The
displacement is common to all six, including the training-domain benchmark, and
is in the same direction in every case.

Whether that displacement becomes a *larger error* depends on the sign of the
product's own bias. For the four products already too dry at the E horizon
(−0.015 to −0.096 cm³ cm⁻³), the extra dryness at Bh compounds, and the Bh error
is larger in 65–80% of profiles. For Schaap et al. and CoGTF, which are too wet
at the E horizon (+0.073 and +0.039), the same dryness moves the estimate
*toward* the measurement, and the Bh error is larger in only 41% (95% CI 35–46)
and 47% (41–53) of profiles. The pedological signal is therefore a consistent
relative displacement in water content, not a uniform penalty in accuracy, and
reporting it as the latter would be wrong for a third of the products tested.

Adjusting for the non-parametric shape descriptor *P*₆₀ attenuates the Bh
coefficient by 33% (CoGTF), 47% (SOLUS100 + ROSETTA 3), 58% (Schaap et al.), 61%
(POLARIS), 63% (gSSURGO) and 87% (ROSETTA 3), computed on the profiles for which
*P*₆₀ is defined (260–270 per product). The adjusted coefficient still
excludes zero in five of the six; only for ROSETTA 3 does it become
indistinguishable from zero (−0.004; 95% CI −0.009 to +0.001). Two readings are
therefore excluded by the data. The Bh difference is not fully accounted for by
curve shape, since it survives adjustment in five products. And it is not
independent of shape either, since adjustment removes a third to seven-eighths of
it. The defensible statement is that adjustment for the observed position of
water release substantially attenuates, but generally does not eliminate, the
Bh-associated difference.

### 3.3 Horizon error propagates with its sign, but not its magnitude

Within each product, the **signed** net horizon error predicts the sign of the
*D*₁ error across profiles: Spearman ρ = 0.57 (POLARIS), 0.68 (gSSURGO), 0.57
(ROSETTA 3), 0.53 (SOLUS100 + ROSETTA 3) and 0.50 (Schaap et al.), all
*p* < 10⁻⁴; for CoGTF ρ = 0.18. The mean **absolute** horizon error is a much
weaker predictor of |Δ*D*₁| (ρ = 0.07–0.33). Horizon-scale and profile-scale
error are thus coupled, but through the sign and the location of the error rather
than through its magnitude.

The reason is visible when the excess release is attributed to depth bands at
each profile's observed *D*₁ (Figure 3 and Table 4, 320 profiles). At the depth where the
measurements have released 1.0 cm, POLARIS has already released 3.9 cm more,
gSSURGO 2.4, SOLUS100 + ROSETTA 3 1.9 and ROSETTA 3 1.4; Schaap et al. and CoGTF
are close to the measurements (0.23 and 0.30 cm). For POLARIS the excess
accumulates almost evenly across 0–10, 10–20 and 20–30 cm (1.49, 1.48, 0.98 cm;
38% from the top band), whereas ROSETTA 3 and SOLUS100 + ROSETTA 3 concentrate it
in the top band (56% and 58%).

A complementary decomposition of the same error, partitioning it into an
amplitude factor, a relocation along the depth axis and an irreducible shape
mismatch, is given in Supplemental Table S4. It attributes 42–53% of the
drainable-porosity error to depth relocation for POLARIS, ROSETTA 3 and
SOLUS100 + ROSETTA 3, against 15% for Schaap et al., whose error is
predominantly one of amplitude (80%); irreducible shape is 5–21% throughout.

Two constraints on reading Table 4 must be kept. The values are the contribution
of the 0–30 cm interval, and a residual remains wherever *D*₁ exceeds 30 cm; for
POLARIS the median total excess over all depths is 4.09 cm (IQR 3.24–5.03),
against 3.95 cm from 0–30 cm. And the 320 profiles are by construction those with
later observed release, so the table describes them and is not transferred to the
259 excluded.

The operational consequence is that a whole-profile mean absolute error over a
fixed depth misrepresents the size of the problem, because it averages over
intervals that had not yet contributed anything before the observed release
threshold was reached. An error metric that stops at the operational threshold
gives a different — and larger — answer than one that integrates to a fixed
depth.

### 3.4 The products do not discriminate among profiles

ROSETTA 3 predicts a median *D*₁ of 29.4 cm against 31.7 cm observed. On any
aggregate criterion that is an accurate product: the median is off by 2.3 cm, or
7%. Its standard deviation is 0.81 cm against 9.39 cm in the measurements, its
correlation with the observations is 0.04 (95% CI −0.04 to +0.12), and its
regression slope on the observations is 0.00. It places 98% of Florida sandy
profiles within a **3.7 cm** window of release depth, where the measurements span
**41.6 cm** (Table 5, Figure 4). It emits 43 distinct values of *D*₁ across 555
profiles, with 41% of profiles receiving one of just five values; the
measurements take 283 distinct values across 579 profiles, with 5% in the five
commonest. We report this discretisation as observed and do not attribute it to a
mechanism — input classes, covariate discretisation, rounding and the structure
of the pedotransfer function are all candidates, and none was tested here.

The pattern is general. Correlations with observed *D*₁ are 0.00 (POLARIS,
95% CI −0.07 to +0.07), 0.04 (ROSETTA 3, −0.04 to +0.12), −0.01 (SOLUS100 +
ROSETTA 3, −0.09 to +0.08) and 0.02 (Schaap et al., −0.11 to +0.15) — four
products with no detectable association. gSSURGO differs: its correlation is
−0.11 (−0.21 to −0.03) with Spearman −0.24 (−0.35 to −0.13), a weak but
statistically detectable **inverse** association. Regression slopes are 0.00 to
0.01 for the four and −0.12 for gSSURGO, and Theil–Sen slopes agree.

Dispersion ratios (Figure 5) are 0.09 (ROSETTA 3), 0.13 (SOLUS100 + ROSETTA 3),
0.21 (POLARIS), 0.53 (Schaap et al.) and 1.07 (gSSURGO). The last would suggest that
gSSURGO alone reproduces the observed between-profile variability, and it does
not. Its interquartile ratio is 0.30, and **six of its 310 profiles account for
75% of its variance**, one of them predicting release below 100 cm within a
150 cm domain. With the extreme 5% discarded at each end, the dispersion ratios
become 0.07, 0.10, 0.13, 0.51 and 0.48 respectively: every external product
compresses the typical between-profile distribution to roughly a tenth to a half
of the observed. A standard deviation alone can therefore create a false
impression of preserved spatial variability when the distribution is dominated by
a few extreme predictions.

Lin's decomposition locates the failure in precision rather than accuracy for the
four uncorrelated products: ρ<sub>c</sub> is 0.000, 0.006, −0.002 and 0.011,
with the correlation term at fault rather than the bias-correction term.

Could observed *D*₁ simply be too noisy to correlate with anything? CoGTF,
evaluated on the same observations, reaches *r* = 0.72 (95% CI 0.67 to 0.77),
Spearman 0.72, slope 0.55 and ρ<sub>c</sub> = 0.69. The observed release depth
therefore contains substantial recoverable between-profile structure, and
measurement noise alone is unlikely to explain the external products' results.
This is a bound on the outcome variable, not a validation of it and not a
competitive ranking: CoGTF's Florida layers are inside its training block, so its
skill may reflect direct learning of these observations, overfitting, or
covariates correlated with its training data.

The result is not an artefact of differing coverage. On the 84 profiles for which
all six products supply complete parameters (Supplemental Table S3), CoGTF
retains *r* = 0.70 and a dispersion ratio of 0.77, while no external product
exceeds *r* = 0.09; on this subset POLARIS and gSSURGO are both weakly inverse
(−0.28 and −0.40). Restricting to a common population therefore does not rescue
any product, and if anything sharpens the result.

A concrete illustration, offered as such and not as the test: dividing profiles
at observed *D*₁ = 30 cm gives groups whose observed medians differ by 13.2 cm
(37.3 against 24.1 cm). POLARIS predicts 15.2 cm in both. ROSETTA 3 predicts 29.4
and 29.3, SOLUS100 + ROSETTA 3 28.2 and 28.2. Only CoGTF follows the observations
(35.2 against 27.6). Because the split uses the outcome itself, this illustrates
what the continuous analysis measures rather than adding to it.

### 3.5 What this does and does not license

**The evaluation is against laboratory retention curves, not field behaviour.**
Laboratory determinations on repacked or small intact cores are known to misstate
the near-saturated behaviour of structured field soils (Fatichi et al., 2020;
Lehmann et al., 2020). The comparison here is internally consistent, since the
same construct is applied to products and measurements alike, but the reference
itself carries this limitation, and *D*₁ as computed is an equilibrium quantity
rather than a prediction of any particular drainage event.

**The measured reference is plausible but not independently confirmed.**
Restricting to layers with a measured point at or below 10 cm suction, Florida
sands give a median release depth of 41.6 cm against 31.6 cm for sands elsewhere
in GSHP, a ratio of 1.32. The world median is driven downward by WOSIS records,
which contain no wet-end points at all. The Florida values are therefore not
anomalous relative to comparable measurements, but no independent Florida
measurement programme was available to confirm them.

**No field validation was performed, and none is claimed.** We screened the
USGS well network in Florida for sites with documented parallel drainage geometry
and land cover consistent with agricultural drainage, and 2 of 68 candidate wells
qualified, none of them on a Spodosol. Whether the displacement reported here
moves a simulated water table in a real drained field is a separate question
requiring sites with known drain spacing and depth; it is not answered here, and
the honest possibility is that under some geometries it does not.

**Cementation is not documented in this material.** Not one measured horizon
carries an *m* suffix. Eight of the soil series present carry the *ortstein*
family modifier, applied when a spodic horizon is at least 25 mm thick and at
least 50% cemented (Soil Survey Staff, 2022). Within the evaluated population
that accounts for **43 of the 559 spodic layers, 7.7%** (Supplemental Table S1),
and a contrast between those and the remaining spodic layers on so few
observations is underpowered against any effect of a plausible size. The series
is in any case the soil map's component at the coordinate, not the sampled
pedon's own classification, and the two can disagree. The material is described as spodic horizons, not as
cemented spodic horizons, and no mechanism involving cementation is asserted.

**Three of six products share a pedotransfer core**, so the number of independent
lines of evidence is smaller than the number of products, and agreement among
ROSETTA 3, SOLUS100 + ROSETTA 3 and Schaap et al. is not corroboration.

**The discrimination result is specific to *D*₁ in sandy Florida profiles.**
Whether these products discriminate better for other soil textures, other
outcomes, or at coarser aggregation is not tested here. What is established is
that aggregate accuracy did not imply discrimination in this setting, which is
sufficient to show that the two must be evaluated separately.

## 4 Conclusions

Six published soil hydraulic products were evaluated against 6,008 measured
Florida retention curves and propagated to the water-table depth at which a
profile releases 1 cm of water.

Errors in near-saturated retention were systematic and specific to each product,
reversing sign with pressure head in four of six, and robust to the textural
threshold, the USDA class boundary, the treatment of compound horizons and the
interpolation method. Within profiles, every product placed the Bh horizon
drier than the E horizon immediately above it, in 68 to 89% of profiles; this
became a larger absolute error only in the four products already biased dry, and
not in the two biased wet, where the same displacement moved the estimate toward
the measurement. Adjustment for the observed position of water release attenuated
the Bh difference by 33 to 87% without eliminating it in five of six products. Signed horizon error tracked
the sign of the profile-scale error, but a whole-profile mean absolute error
misrepresented the operational consequence because it averaged over intervals
that had not yet contributed before the observed release threshold.

The most consequential result concerns discrimination rather than accuracy. None
of the five external products preserved the between-profile ordering of release
depth: four showed no detectable association with the observations, and gSSURGO a
weak inverse one. All five substantially compressed the typical between-profile
distribution toward product-specific ranges. ROSETTA 3 illustrates the point
most sharply: a median within 2.3 cm of the observed median, and 98% of profiles
placed within a 3.7 cm range where the measurements span 41.6 cm. A
training-domain benchmark reached a correlation of 0.72 on the same observations,
so the outcome contains recoverable structure and measurement noise alone is
unlikely to explain the external results.

Calibration of the central tendency, reproduction of the observed dispersion, and
preservation of the ordering among sites are separable properties of a hydraulic
product. The products tested here possess the first and largely lack the other
two. For a map whose purpose is to distinguish one location from another, the
properties that were absent are the ones that matter, and an evaluation reporting
only an aggregate error statistic would not have detected their absence. We
recommend that evaluations of gridded hydraulic products report a dispersion
ratio computed with robust statistics and a rank correlation against the
observations alongside whatever error statistic is used.

---

## Supplemental Material Statement

Supplemental material accompanies this manuscript. **Supplemental Table S1**
gives the USDA soil series at each sampled coordinate with its taxonomic class
read verbatim from the Official Series Description. **Supplemental Table S2**
gives the retention bias at each measured head under each alternative population
definition. **Supplemental Table S3** repeats the discrimination statistics on
the 84 profiles common to all six products. **Supplemental Table S4** reports the
three-way orthogonal partition of the drainable-porosity error into amplitude,
depth displacement and irreducible shape over the same eligible profiles. A code-and-data archive containing the R
sources, the derived per-profile results, and the figures in vector form is
deposited separately and cited under Data Availability.

## Declaration of Generative AI and AI-Assisted Technologies

*[The heading above is the one ACSESS prescribes verbatim, and the section
belongs before the reference list. Edit the text to what was actually used; the
authors are accountable for it.]*

During the preparation of this work the authors used a generative
artificial-intelligence assistant to draft portions of the R analysis code
archived with this article and to draft sections of the manuscript text. After
using this tool the authors reviewed and edited the content as needed and take
full responsibility for the content of the published article. All code was
reviewed, executed and validated by the authors, who confirm the accuracy and
reproducibility of every reported result. No generative AI was used to create,
alter or manipulate original research data or results, and no AI tool is listed
or cited as an author.

*[Wiley requires a second, separate disclosure in Materials and Methods when AI
assisted with programming, giving the tool name and version, the date of use, its
role, and the authors' role in directing and reviewing it. Add one sentence in
Section 2.7 naming the tool and version once that is settled.]*

## Data Availability Statement

The measured soil hydraulic data are the Florida block of GSHP (Gupta et al.,
2022a), publicly archived by those authors and not redistributed here. All
analysis code and every derived quantity — the layered drained volume on a 1 cm
grid for each profile and product, the release depths, the fixed-depth band
contributions, the horizon-scale bias tables with their profile-level bootstrap
intervals, the discrimination and dispersion statistics, the ROSETTA 3 model
member per layer, and the series taxonomy table — are deposited as a
code-and-data archive with a top-level `README.md` and a SHA-256 manifest, at
*[repository and version DOI, to be inserted on deposit]*. Product extractions
rely on POLARIS, gSSURGO via Soil Data Access, the ROSETTA 3 interface, SOLUS100,
CoGTF and the maps of Schaap et al. (2024); the access route for each is
documented in the code.

## Author Contributions

**H. R. Machado:** Conceptualization; data curation; formal analysis;
investigation; methodology; software; visualization; writing—original draft;
writing—review and editing. **G. Golmohammadi:** Conceptualization; funding
acquisition; project administration; resources; supervision; writing—review and
editing.

## Acknowledgments

*[To be completed. ACSESS has no separate Funding section: grant support belongs
here, and the section is formally optional. Funder names should follow the
Crossref Open Funder Registry rather than a local abbreviation, because that is
what is deposited with the article; include award numbers in the prose as well as
in the submission form.]*

## Conflict of Interest Statement

The authors declare no conflict of interest.

---

---

## References

Bliss, C. M., & Comerford, N. B. (2002). Forest harvesting influence on water
table dynamics in a Florida flatwoods landscape. *Soil Science Society of America
Journal*, 66(4), 1344–1349. https://doi.org/10.2136/sssaj2002.1344

Bockheim, J. G. (2011). Distribution and genesis of ortstein and placic horizons
in soils of the USA: A review. *Soil Science Society of America Journal*, 75(3),
994–1005. https://doi.org/10.2136/sssaj2010.0214

Carlisle, V. W., Sodek, F., Collins, M. E., Hammond, L. C., & Harris, W. G.
(1988, 1989). *Characterization data for selected Florida soils* (Soil Science
Research Report Nos. 88-1 and 89-1). University of Florida.

Chaney, N. W., Minasny, B., Herman, J. D., Nauman, T. W., Brungard, C. W.,
Morgan, C. L. S., McBratney, A. B., Wood, E. F., & Yimam, Y. (2019). POLARIS soil
properties: 30-m probabilistic maps of soil properties over the contiguous United
States. *Water Resources Research*, 55(4), 2916–2938.
https://doi.org/10.1029/2018WR022797

Duke, H. R. (1972). Capillary properties of soils — Influence upon specific
yield. *Transactions of the ASAE*, 15(4), 688–691.
https://doi.org/10.13031/2013.37986

Fatichi, S., Or, D., Walko, R., Vereecken, H., Young, M. H., Ghezzehei, T. A.,
Hengl, T., Kollet, S., Agam, N., & Avissar, R. (2020). Soil structure is an
important omission in Earth System Models. *Nature Communications*, 11, 522.
https://doi.org/10.1038/s41467-020-14411-z

Gupta, S., Papritz, A., Lehmann, P., Hengl, T., Bonetti, S., & Or, D. (2022a).
Global soil hydraulic properties dataset based on legacy site observations and
robust parameterization. *Scientific Data*, 9, 444.
https://doi.org/10.1038/s41597-022-01481-5

Gupta, S., Papritz, A., Lehmann, P., Hengl, T., Bonetti, S., & Or, D. (2022b).
Global mapping of soil water characteristics parameters — Fusing curated data
with machine learning and environmental covariates. *Remote Sensing*, 14(8),
1947. https://doi.org/10.3390/rs14081947

Hernandez, T., Nachabe, M., Ross, M., & Obeysekera, J. (2003). Modeling runoff
from variable source areas in humid, shallow water table environments. *Journal
of the American Water Resources Association*, 39(1), 75–85.
https://doi.org/10.1111/j.1752-1688.2003.tb01562.x

Lehmann, P., Bickel, S., Wei, Z., & Or, D. (2020). Physical constraints for
improved soil hydraulic parameter estimation by pedotransfer functions. *Water
Resources Research*, 56(4), e2019WR025963.
https://doi.org/10.1029/2019WR025963

Lin, L. I.-K. (1989). A concordance correlation coefficient to evaluate
reproducibility. *Biometrics*, 45(1), 255–268.

Lipiec, J., Świeboda, R., Chodorowski, J., Turski, M., & Hajnos, M. (2018). Pore
size distribution and stability of ortstein and overlying horizons in podzolic
soils under forest. *Geoderma*, 310, 138–142.
https://doi.org/10.1016/j.geoderma.2017.09.021

Mualem, Y. (1976). A new model for predicting the hydraulic conductivity of
unsaturated porous media. *Water Resources Research*, 12(3), 513–522.
https://doi.org/10.1029/WR012i003p00513

Nachabe, M. H. (2002). Analytical expressions for transient specific yield and
shallow water table drainage. *Water Resources Research*, 38(10), 1193.
https://doi.org/10.1029/2001WR001071

Nauman, T. W., Kienast-Brown, S., Roecker, S. M., Brungard, C., White, D.,
Philippe, J., & Thompson, J. A. (2024). Soil landscapes of the United States
(SOLUS): Developing predictive soil property maps of the conterminous United
States using hybrid training sets. *Soil Science Society of America Journal*,
88(6), 2046–2065.

Nemes, A., Schaap, M. G., & Wösten, J. H. M. (2003). Functional evaluation of
pedotransfer functions derived from different scales of data collection. *Soil
Science Society of America Journal*, 67(4), 1093–1102.
https://doi.org/10.2136/sssaj2003.1093

R Core Team. (2025). *R: A language and environment for statistical computing*
(Version 4.5.3) [Computer software]. R Foundation for Statistical Computing.
https://www.R-project.org/

Rabenhorst, M. C., & Hill, R. L. (1993). Strength characteristics of spodic
horizons in soils of the Atlantic Coastal Plain, U.S.A. In A. J. Ringrose-Voase
& G. S. Humphreys (Eds.), *Soil micromorphology: Studies in management and
genesis* (Developments in Soil Science 22, pp. 855–863). Elsevier.
https://doi.org/10.1016/S0166-2481(08)70469-0

Ramcharan, A., Hengl, T., Nauman, T., Brungard, C., Waltman, S., Wills, S., &
Thompson, J. (2018). Soil property and class maps of the conterminous United
States at 100-meter spatial resolution. *Soil Science Society of America
Journal*, 82(1), 186–201.

Romano, N., & Nasta, P. (2016). How effective is bimodal soil hydraulic
characterization? Functional evaluations for predictions of soil water balance.
*European Journal of Soil Science*, 67(4), 523–535.
https://doi.org/10.1111/ejss.12354

Schaap, M. G., Leij, F. J., & van Genuchten, M. T. (2001). ROSETTA: A computer
program for estimating soil hydraulic parameters with hierarchical pedotransfer
functions. *Journal of Hydrology*, 251(3–4), 163–176.
https://doi.org/10.1016/S0022-1694(01)00466-8

Schaap, M. G., Zhang, Y., & Rasmussen, C. (2024). Soil hydraulic property maps
for the contiguous United States at 100-m resolution and seven depths: Code
design and preliminary results. *Vadose Zone Journal*, 23(6), e20377.
https://doi.org/10.1002/vzj2.20377

Skaggs, R. W. (1980). *A water management model for artificially drained soils*
(Technical Bulletin No. 267). North Carolina Agricultural Research Service.

Sodek, F., Carlisle, V. W., Collins, M. E., Hammond, L. C., & Harris, W. G.
(1990). *Characterization data for selected Florida soils* (Soil Science
Research Report No. 90-1). University of Florida.

Soil Survey Staff. (2022). *Keys to soil taxonomy* (13th ed.). USDA Natural
Resources Conservation Service.

Soil Survey Staff. (n.d.). *Gridded Soil Survey Geographic (gSSURGO) database
for the conterminous United States* [Data set]. USDA Natural Resources
Conservation Service.

van Genuchten, M. T. (1980). A closed-form equation for predicting the hydraulic
conductivity of unsaturated soils. *Soil Science Society of America Journal*,
44(5), 892–898. https://doi.org/10.2136/sssaj1980.03615995004400050002x

Van Looy, K., Bouma, J., Herbst, M., Koestel, J., Minasny, B., Mishra, U.,
Montzka, C., Nemes, A., Pachepsky, Y. A., Padarian, J., Schaap, M. G., Tóth, B.,
Verhoef, A., Vanderborght, J., van der Ploeg, M. J., Weihermüller, L.,
Zacharias, S., Zhang, Y., & Vereecken, H. (2017). Pedotransfer functions in Earth
system science: Challenges and perspectives. *Reviews of Geophysics*, 55(4),
1199–1256.

Vereecken, H., Diels, J., van Orshoven, J., Feyen, J., & Bouma, J. (1992).
Functional evaluation of pedotransfer functions for the estimation of soil
hydraulic properties. *Soil Science Society of America Journal*, 56(5),
1371–1378. https://doi.org/10.2136/sssaj1992.03615995005600050007x

Vereecken, H., Weynants, M., Javaux, M., Pachepsky, Y., Schaap, M. G., & van
Genuchten, M. T. (2010). Using pedotransfer functions to estimate the van
Genuchten–Mualem soil hydraulic properties: A review. *Vadose Zone Journal*,
9(4), 795–820. https://doi.org/10.2136/vzj2010.0045

Weber, T. K. D., Weihermüller, L., Nemes, A., Bechtold, M., Degré, A.,
Diamantopoulos, E., Fatichi, S., Filipović, V., Gupta, S., Hohenbrink, T. L.,
Hirmas, D. R., Jackisch, C., de Jong van Lier, Q., Koestel, J., Lehmann, P.,
Marthews, T. R., Minasny, B., Pagel, H., van der Ploeg, M., … Vereecken, H.
(2024). Hydro-pedotransfer functions: A roadmap for future development.
*Hydrology and Earth System Sciences*, 28(14), 3391–3433.
https://doi.org/10.5194/hess-28-3391-2024

Xiao, X., Xu, X., & Huang, G. (2022). Analytical expressions of drainable and
fillable porosity for layered soils under shallow groundwater environments.
*Water Resources Research*, 58, e2021WR030682.
https://doi.org/10.1029/2021WR030682

Zakizadeh Abkenar, F., & Rasoulzadeh, A. (2019). Functional evaluation of
pedotransfer functions for simulation of soil profile drainage. *Irrigation and
Drainage*, 68(3), 573–587. https://doi.org/10.1002/ird.2328

Zhang, Y., & Schaap, M. G. (2017). Weighted recalibration of the Rosetta
pedotransfer model with improved estimates of hydraulic parameter distributions
and summary statistics (Rosetta3). *Journal of Hydrology*, 547, 39–53.
https://doi.org/10.1016/j.jhydrol.2017.01.004

---

## Figure captions

Abbreviations are spelled out in each caption as the ACSESS Style Manual
requires, even where already defined in the text.

**Figure 1.** Measured water retention and product bias over the 4,077 measured
layers containing at least 85% sand. (a) Median measured water content against
suction on a logarithmic abscissa (heavy black), with the median of each
estimated product. (b) Median difference, product minus measured, at each of the
ten standardised pressure heads; the horizontal line is zero bias. The shaded
band marks 30 to 60 cm, the interval traversed by a shallow water table. CoGTF
(covariate-based global transfer function) is drawn dashed throughout because its
Florida records lie inside its own training data and it is not treated as a
product under test.

**Figure 2.** Absolute bias in water content at 30 to 60 cm suction, by USDA
horizon designation, over layers containing at least 85% sand. Points are
medians; bars are 95% intervals from 1,000 bootstrap resamples of profiles, not
of layers. The inset gives, for each product, the percentage of profiles in which
the spodic (Bh) horizon shows larger bias than the eluvial (E) horizon
immediately above it in the same profile: the percentage placed drier, and the
percentage whose absolute error is larger. These diverge for the two wet-biased
products, where extra dryness at the spodic horizon moves the estimate toward the
measurement.

**Figure 3.** Excess water released by each product at each profile's own
observed *D*₁, the water-table depth at which the measurements release 1 cm,
attributed to the depth band from which the water came. Bars are means over the
320 eligible profiles whose observed *D*₁ reaches 30 cm, so the three bands sum
to the total exactly. The quantity is the contribution of the 0 to 30 cm
interval; a residual remains wherever *D*₁ exceeds 30 cm and is given in the
text. Fewer profiles contribute for products with lower coverage, as annotated.

**Figure 4.** Predicted against observed *D*₁, the water-table depth releasing
1 cm of water, one panel per product, over all eligible profiles for which that
product supplies complete parameters. Axes are equal and the diagonal is the 1:1
line; the dashed line is the ordinary-least-squares fit. Annotations give the
Pearson correlation with its 95% bootstrap interval over profiles, the ratio of
standard deviations, and the number of profiles. CoGTF (covariate-based global
transfer function) is shown in a separate panel with a distinct frame because it
is a training-domain benchmark on the outcome variable rather than a product
under test.

**Figure 5.** Distribution of *D*₁, the water-table depth releasing 1 cm of
water, for the measurements and each product. Boxes give the interquartile range
with the median; whiskers extend to the 1st and 99th percentiles; the numeral
beside each row is that interval's width in centimetres. Open circles mark the
six gSSURGO (Gridded Soil Survey Geographic database) profiles that together
account for 75% of that product's variance. The measured spread of 41.6 cm is
carried across the panel as a grey band for reference.

---

## Tables

**Table 1.** The six estimated soil hydraulic products, their inputs, native
resolution, and the number of eligible profiles for which each supplies a
complete parameter set for every layer.

| Product | What it estimates from | Curve supplied or fitted | Resolution | Profiles |
|---|---|---|---|---|
| POLARIS | machine-learned remap of SSURGO | supplied (log₁₀ VG) | 30 m | 578 |
| ROSETTA 3 | PTF on measured sand, silt, clay (R3H2) | supplied | point | 555 |
| CoGTF \* | environmental covariates, global | supplied | 1 km | 554 |
| SOLUS100 + ROSETTA 3 | same PTF on mapped texture and bulk density (R3H3) | supplied | 100 m | 459 |
| gSSURGO | survey map units | fitted from θ(33 kPa), θ(1500 kPa), satiated θ | polygon | 310 |
| Schaap et al. (2024) | R3H3 on SoilGrids+ | supplied | 100 m, 7 depths | 229 |

\* Training-domain benchmark, not a product under test: its Florida records lie
inside its own training data. PTF, pedotransfer function; VG, van Genuchten.

**Table 2.** Median difference in volumetric water content, product minus
measured (cm³ cm⁻³), at ten standardised pressure heads, over the 4,077 measured
layers containing at least 85% sand. Positive values indicate the product is too
wet.

| Head (cm) | 4 | 20 | 30 | 45 | 60 | 80 | 100 | 150 | 200 | 345 |
|---|---|---|---|---|---|---|---|---|---|---|
| Measured θ | 0.387 | 0.361 | 0.339 | 0.261 | 0.187 | 0.137 | 0.113 | 0.090 | 0.080 | 0.068 |
| POLARIS | +0.021 | −0.073 | −0.088 | −0.046 | 0.000 | +0.027 | +0.033 | +0.032 | +0.027 | +0.018 |
| gSSURGO | −0.025 | −0.067 | −0.082 | −0.036 | +0.012 | +0.035 | +0.042 | +0.037 | +0.030 | +0.016 |
| ROSETTA 3 | −0.023 | −0.041 | −0.083 | −0.081 | −0.055 | −0.037 | −0.027 | −0.020 | −0.017 | −0.011 |
| SOLUS100 + ROSETTA 3 | −0.017 | −0.041 | −0.106 | −0.113 | −0.082 | −0.055 | −0.042 | −0.029 | −0.023 | −0.014 |
| Schaap et al. | +0.013 | +0.016 | +0.018 | +0.060 | +0.096 | +0.113 | +0.114 | +0.095 | +0.082 | +0.059 |
| CoGTF \* | +0.012 | +0.010 | +0.005 | +0.021 | +0.034 | +0.036 | +0.031 | +0.017 | +0.011 | +0.007 |

**Table 3.** Mean of the median biases at 30, 45 and 60 cm suction
(cm³ cm⁻³), by USDA horizon designation, over layers containing at least 85%
sand. Negative values indicate the product is too dry.

| Product | A (898) | E (1,089) | Bh (559) | other B (1,282) | Bt (87) | C (145) |
|---|---|---|---|---|---|---|
| POLARIS | −0.068 | −0.030 | **−0.093** | −0.024 | −0.050 | −0.038 |
| gSSURGO | −0.055 | −0.018 | **−0.088** | −0.010 | −0.028 | −0.064 |
| ROSETTA 3 | −0.098 | −0.070 | **−0.104** | −0.049 | −0.030 | −0.084 |
| SOLUS100 + ROSETTA 3 | −0.127 | −0.091 | **−0.158** | −0.076 | −0.046 | −0.078 |
| Schaap et al. | +0.037 | +0.065 | **+0.013** | +0.085 | +0.051 | +0.031 |
| CoGTF \* | +0.011 | +0.032 | **−0.017** | +0.029 | +0.002 | +0.027 |

Number of layers in each stratum in parentheses. Bold marks the driest — most
negative — bias in each row, which falls in the Bh stratum for all six products.
This is not the same as the largest absolute bias, which falls in Bh for only
four: for Schaap et al. the Bh stratum has the smallest absolute bias in its row,
and for CoGTF the third largest.

**Table 4.** Excess water released (cm) by each product at each profile's own
observed *D*₁, attributed to the depth band from which it came. Means over
eligible profiles whose observed *D*₁ reaches 30 cm, so the bands sum to the
total exactly. This is the contribution of the 0 to 30 cm interval, not a
decomposition of the whole profile.

| Product | 0–10 cm | 10–20 cm | 20–30 cm | Total | Share from 0–10 cm | Profiles |
|---|---|---|---|---|---|---|
| POLARIS | 1.487 | 1.479 | 0.983 | 3.949 | 38% | 320 |
| gSSURGO | 0.867 | 0.920 | 0.625 | 2.413 | 36% | 175 |
| ROSETTA 3 | 0.761 | 0.476 | 0.130 | 1.367 | 56% | 314 |
| SOLUS100 + ROSETTA 3 | 1.100 | 0.633 | 0.160 | 1.892 | 58% | 255 |
| Schaap et al. | 0.057 | 0.136 | 0.041 | 0.234 | 25% | 158 |
| CoGTF \* | 0.197 | 0.108 | −0.009 | 0.295 | 67% | 312 |

**Table 5.** Agreement, dispersion and discrimination for *D*₁, the water-table
depth releasing 1 cm of water, across eligible profiles. Intervals are 95%
bootstrap over profiles, 2,000 replicates. SD, standard deviation; IQR,
interquartile range.

| Product | *n* | Median (cm) | *r* (95% CI) | Spearman ρ | Slope | SD ratio | SD ratio, 5% trimmed | IQR ratio | ρ<sub>c</sub> |
|---|---|---|---|---|---|---|---|---|---|
| Measured | 579 | 31.7 | — | — | — | — | — | — | — |
| POLARIS | 578 | 15.2 | 0.00 (−0.07, +0.07) | 0.02 | 0.00 | 0.21 | 0.13 | 0.12 | 0.000 |
| gSSURGO | 310 | 22.8 | **−0.11 (−0.21, −0.03)** | **−0.24** | −0.12 | 1.07 | 0.48 | 0.30 | −0.080 |
| ROSETTA 3 | 555 | 29.4 | 0.04 (−0.04, +0.12) | 0.06 | 0.00 | 0.09 | 0.07 | 0.06 | 0.006 |
| SOLUS100 + ROSETTA 3 | 459 | 28.2 | −0.01 (−0.09, +0.08) | 0.00 | −0.00 | 0.13 | 0.10 | 0.10 | −0.002 |
| Schaap et al. | 229 | 34.6 | 0.02 (−0.11, +0.15) | −0.02 | 0.01 | 0.53 | 0.51 | 0.53 | 0.011 |
| CoGTF \* | 554 | 32.4 | **0.72 (+0.67, +0.77)** | **0.72** | 0.55 | 0.78 | 0.72 | 0.68 | 0.692 |

Bold marks the two associations distinguishable from zero. The measured
distribution has SD 9.39 cm, IQR 13.0 cm, and a 1st-to-99th-percentile span of
41.6 cm; the corresponding spans are 12.0 (POLARIS), 83.3 (gSSURGO), **3.7**
(ROSETTA 3), 5.5 (SOLUS100 + ROSETTA 3), 20.4 (Schaap et al.) and 34.4 cm
(CoGTF). Six of the 310 gSSURGO profiles account for 75% of its variance, which
is why its untrimmed SD ratio exceeds its trimmed ratio and its IQR ratio so
greatly.
