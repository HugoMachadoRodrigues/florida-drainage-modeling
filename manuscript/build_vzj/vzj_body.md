Running title: Water-release depth in Florida sandy soils

## Core Ideas

- Six soil hydraulic products tested against 6,008 measured Florida retention curves.
- Two products reproduced the regional median release depth to within 3.4 cm.
- One placed 98% of profiles within 4.2 cm, against 42.0 cm measured on the same sites.
- At this target none beat a constant: Nash-Sutcliffe from -1.22 to -0.00.
- Three arms share one network; their dispersion ratios differ sevenfold.

# Evaluation of six soil hydraulic property products against measured water-release depth in Florida sandy soils

H. R. Machado, G. Golmohammadi\*

Range Cattle Research and Education Center, Institute of Food and Agricultural
Sciences, University of Florida, 3401 Experiment Station, Ona, FL 33865, USA

\* Corresponding author. E-mail address: g.golmohammadi@ufl.edu (G. Golmohammadi)

## Abbreviations

CoGTF, covariate-based geotransfer function; *D*~1~, water-table depth releasing
1 cm of water; dbNSE, debiased Nash-Sutcliffe efficiency; GSHP, Global Soil
Hydraulic Properties database; gSSURGO, Gridded Soil Survey Geographic database;
IQR, interquartile range; MAD, median absolute deviation; PTF, pedotransfer
function; SOLUS, Soil Landscapes of the United States; VG, van Genuchten.

## Abstract

Soil hydraulic property products, most of them now produced by machine learning,
supply the retention parameters used for drainage design and irrigation
scheduling where measurements are unavailable. They are accepted chiefly on
aggregate error, a criterion a model minimises by predicting the
conditional mean, so a product that has collapsed toward that mean is rewarded
rather than penalised. Our objective was to test whether products passing that
criterion retain the between-site information a map exists to supply. Six
products were evaluated against 6,008 measured Florida water-retention
curves and propagated under hydrostatic equilibrium to *D*~1~, the water-table
depth releasing 1 cm of water, on 579 profiles in which at least 70% of layers
contained at least 85% sand. Regional agreement, dispersion and discrimination
were reported separately. Two products reproduced the reference median *D*~1~ to
within 3.4 cm, and one placed 98% of profiles inside a 4.2 cm window where the
same profiles spanned 42.0 cm measured. No product preserved the reference
dispersion, with trimmed standard-deviation ratios of 0.08 to 0.55, none
preserved the ordering among profiles, with rank correlations of -0.29 to 0.06,
and at this target none beat a constant prediction of the mean. Out-of-fold
recalibration lifted none above zero. The results indicate that the
available covariates, rather than the class of learner, were the primary
limitation: three arms share one network and differ only in what is fed to it. A
robust dispersion ratio, a rank correlation and an efficiency against a constant
should accompany any reported error statistic.

## 1. Introduction

Machine learning is now the default method for producing continuous soil property
surfaces at national and global scale. Artificial neural networks map particle
size fractions to water-retention parameters (Schaap et al., 2001; Zhang and
Schaap, 2017), random forests disaggregate legacy soil surveys onto 30 m grids
(Chaney et al., 2019), and tree ensembles predict soil properties from
environmental covariates across continents (Gupta et al., 2022b; Nauman et al.,
2024). The outputs feed irrigation scheduling, drainage design, trafficability
assessment and catchment water balance, often as the only available description
of the subsurface (Van Looy et al., 2017; Vereecken et al., 2010; Weber et al.,
2024).

Such products are validated in a consistent way. Measurements are assembled, the
product is queried at those locations, and an aggregate error statistic is
reported: root-mean-square error, mean error, or coefficient of determination.
Functional evaluation, in which parameters are propagated through the model that
will consume them, was proposed three decades ago (Vereecken et al., 1992) and
applied periodically since (Nemes et al., 2003; Romano and Nasta, 2016), but it
remains uncommon.

Aggregate error has a property that matters here. A learner fitted under squared
error estimates the conditional mean of the target given its covariates. Where
the covariates carry little information, that conditional mean approaches the
unconditional mean and the fitted surface approaches a constant. A prediction
that has collapsed toward the mean is not penalised by mean or root-mean-square
error. It is rewarded by them, because the constant minimising squared error is
the mean itself.

Smoothing is therefore not evidence of a defective learner. It is what a
correctly fitted conditional-mean predictor does, and pedometrics has met it
before: kriging smooths for the same reason, and where the spatial variability is
itself the quantity of interest the accepted remedy is conditional simulation
rather than the estimate (Goovaerts, 2001). What has not carried across into
machine-learning soil mapping is the diagnostic. The degree of smoothing is an
empirical property of a particular covariate set applied to a particular target
in a particular region, and no statistic in the standard set reports it.

Three properties of a spatial product are therefore separable, and only the first
is routinely reported.

1. **Regional agreement**, whether the central tendency of the prediction matches
   that of the reference. This is a statement about location bias over a region
   and not about the error at any one site.
2. **Dispersion**, whether the spread of the predictions matches the reference
   spread.
3. **Discrimination**, whether the ordering of the predictions matches the
   reference ordering.

A principal function of a spatial product is to represent differences among
locations. A product occupying a narrow band can reproduce a regional average
while carrying no information about which field drains early and which drains
late.

Florida sandy soils provide a demanding test. Water tables in the flatwoods are
shallow and seasonally dynamic (Bliss and Comerford, 2002; Hernandez et al.,
2003), so the operationally relevant quantity is not how much water a profile
holds but the water-table depth at which it releases water. That quantity is
governed by the wet end of the retention curve, between saturation and roughly
100 cm of suction, which is the interval least constrained by the standard
laboratory determinations on which these products are trained. Many of these
soils also carry a Bh horizon in which illuvial organic matter and aluminium
bridge the sand grains, altering the pore-size distribution in a way that
particle size and bulk density do not record (Bockheim, 2011; Lipiec et al.,
2018; Rabenhorst and Hill, 1993). Those are the principal covariates of every
product tested. The state holds an unusually deep laboratory archive (Carlisle et
al., 1988, 1989; Sodek et al., 1990), harmonised in the Global Soil Hydraulic
Properties database (Gupta et al., 2022a).

This study evaluates six published products against that archive, propagates each
to a shallow-drainage diagnostic expressed directly in water-table depth, and
reports regional agreement, dispersion and discrimination separately. Our
hypothesis was that agreement in regional central tendency would not imply
preservation of between-site information. The aim is not to rank the products. It
is to determine whether the criterion under which such products are normally
accepted is sufficient to establish that they are useful.

## 2. Materials and methods

### 2.1. Reference measurements and evaluated population

Measured water-retention data were taken from the Florida block of the Global
Soil Hydraulic Properties database (GSHP; Gupta et al., 2022a), which harmonises
laboratory determinations at standardised pressure heads. The Florida records
originate in the University of Florida soil characterization programme (Carlisle
et al., 1988, 1989; Sodek et al., 1990) and substantially predate that
compilation. All are laboratory determinations, and the procedure behind each
individual curve is not recoverable because the method field is unpopulated.

All analyses use the measured water contents at ten standardised heads from 3.5
to 345 cm, interpolated linearly in log *h*. Fitted van Genuchten parameters are
used only where a continuous curve is required.

The Florida block contains 6,008 layers with a complete measured curve in 1,003
profiles, of which 992 have at least two measured layers. Sand content has a
median of 92.2% (interquartile range 80.2 to 96.2). Layer-scale results are
reported for the 4,077 layers containing at least 85% sand. Profile-scale results
are reported for the 579 profiles in which at least 70% of measured layers meet
that threshold, referred to below as the eligible population. A profile criterion
is required because the propagated quantity integrates over the whole profile, so
a single loamy layer within the drained column would govern the result.

### 2.2. Products evaluated and their learners

Six products were queried at the coordinate and depth interval of every measured
horizon and converted to canonical units (Table 1). Five supply van Genuchten
parameters or a retention curve directly. The sixth, gSSURGO, does not, and its
curve had to be reconstructed here; it is therefore reported throughout as a
survey-derived comparison rather than on the same footing as the others.

**Table 1.** The six evaluated products, the learner producing each, its inputs,
native resolution, and the number of eligible profiles for which it supplies a
complete parameter set for every layer before screening.

| Product | Learner | Inputs | Resolution | Profiles |
|---|---|---|---|---|
| POLARIS | Random forest (DSMART-HPC) | environmental covariates, SSURGO | 30 m | 578 |
| ROSETTA 3 | Neural network, 1,000 bootstrap replicas | measured sand, silt, clay (R3H2) | point | 555 |
| CoGTF  | Random forest | environmental covariates, global | 1 km | 554 |
| SOLUS100 + ROSETTA 3 | Tree ensemble feeding a neural network | covariates to particle size and bulk density, then R3H3 | 100 m | 459 |
| gSSURGO  | Not learned; curve reconstructed here | expert-delineated map unit components | polygon | 310 |
| Schaap et al. (2024) | Neural network on machine-learned maps | SoilGrids+ property maps (R3H3) | 100 m, 7 depths | 229 |

 In-domain benchmark, not a product under test: the Florida
observations lie inside its training data.  Survey-derived comparison: gSSURGO
supplies no retention parameters, and its curve was solved here from three
anchors. Counts after screening are in Supplementary Table S1 and in Table 3.

**Artificial neural network ensembles.** ROSETTA 3 (Zhang and Schaap, 2017) is a
neural network calibrated on 1,000 bootstrap replicas, applied here to measured
sand, silt and clay. Schaap et al. (2024) apply the same network to the
machine-learned property maps of Ramcharan et al. (2018).

**Tree ensembles.** POLARIS (Chaney et al., 2019) applies random forests within
the DSMART-HPC algorithm to disaggregate the soil survey onto a 30 m grid.
SOLUS100 (Nauman et al., 2024) predicts particle size fractions and bulk density
from environmental covariates with tree-based learners, which are then passed to
ROSETTA 3. CoGTF (Gupta et al., 2022b) predicts retention parameters directly
from environmental covariates with random forests.

**Survey-derived, curve reconstructed.** gSSURGO (Soil Survey Staff, n.d.)
supplies expert-delineated map unit components with no hydraulic parameters. Its
curve was solved here from satiated water content together with water contents at
33 and 1500 kPa. No anchor lies between saturation and 336 cm, which is the
interval that determines the release depth, so part of its performance is
attributable to that reconstruction rather than to the survey. It is reported
separately for that reason.

Three points constrain the interpretation. ROSETTA 3 appears in three of the six
arms, so agreement among them is not corroboration by independent evidence.
Re-querying the interface and recording the returned model code shows that the
standalone arm ran as R3H2, the particle-size-only member, on 5,883 of 5,951
layers, because measured bulk density is finite in 0 of 6,008 records. And the
Florida observations lie inside the CoGTF training block, so CoGTF is not treated
as a product under test; it is reported separately as an in-domain benchmark and
used for the single purpose given in Section 2.5.

Coverage differs among products, from 578 of 579 eligible profiles for POLARIS to
229 for Schaap et al. (Table 1). Every comparison is therefore paired within
product against the measurements at the same horizons, and every cross-product
comparison is repeated on the profiles common to all six (Section 3.5).

### 2.3. The reference release depth and how it is constructed

For a profile of layers with van Genuchten parameters (α~j~, *n*~j~,
θ~r,j~, θ~s,j~) and a water table at depth *d*, the water content at height *y*
above the datum under hydrostatic equilibrium is θ evaluated at suction *h* = *d*
− *y*, using the parameters of the layer containing *y*. The drained volume is

$$V(d)=\int_{0}^{d}\left[\theta_{s}(y)-\theta\!\left(y,\;h=d-y\right)\right]\mathrm{d}y$$

This is the hydrostatic, drained-to-equilibrium relation used by field-scale
drainage models (Skaggs, 1980) and treated analytically for layered profiles by
Xiao et al. (2022). Because suction above a hydrostatic water table equals height
above it, an error in the retention curve appears directly as an error in depth.
It was evaluated on a 1 cm grid with water contents following the Mualem
constraint *m* = 1 − 1/*n* (Mualem, 1976; van Genuchten, 1980).

The evaluated target is

$$D_{q}=\min\{d:\;V(d)\ge q\},\qquad D_{1}\equiv D_{q=1\,\mathrm{cm}}$$

the water-table depth at which the profile has released *q* cm of water. We use
*D*~1~ as a shallow-drainage diagnostic expressed directly in water-table depth,
because it converts a retention error into a consequence in centimetres of
water-table position. The 1 cm threshold is the order of a single drainage event
in these soils. It is not a universal agronomic criterion, and its influence is
evaluated explicitly in Section 3.6, both by moving the threshold and by
evaluating *V*(*d*) itself at fixed depths.

The quantity on the measured side is derived and not observed. The chain is:
measured water contents at ten heads, linear interpolation in log *h*, assembly
of the layers into a column, hydrostatic integration, and the level set above. We
therefore refer throughout to the **reference** *D*~1~, or to
measurement-derived *D*~1~, and never to an observed *D*~1~. The relation is an
equilibrium construct and therefore an upper bound on what a falling water table
releases in finite time (Duke, 1972; Nachabe, 2002). Because the identical
construct is applied to measurements and to predictions, the comparison is
unaffected.

Two further properties must be carried through the interpretation. *D*~1~ is a
near-surface statistic: with a reference median of 31.7 cm, the integral is
governed by the wettest part of the curve in the upper profile, and the layered
propagation is faithful but does not make the result a statement about the whole
retention curve. And the measurements begin at 3.5 cm suction while each product
defines its own θ~s~ at zero suction, so a decision is required about the
saturation reference. Both are computed and both are reported (Table 2). The
like-for-like clamp is the reporting default because it compares products only
over the interval the measurements constrain; the alternative is in Supplementary
Table S4, and no conclusion differs between them.

**Table 2.** The two saturation references, and why the like-for-like clamp is
the reporting default. The measurements begin at 3.5 cm suction; each product
defines its own θ~s~ at zero suction. Both references are computed for every
product and every criterion, and both are given in full in Supplementary Table
S4.

| Reference | What it compares | Advantage | Limitation |
|---|---|---|---|
| Native saturation | the complete product, integrating from its own θ~s~ at *h* = 0 | preserves the product's own saturated water content | mixes an error in saturation with an error in curve shape near saturation, in an interval no measurement constrains |
| Clamped at 3.5 cm | the interval common to the measurements and to every product | like-for-like: every side referenced to the same head | does not evaluate error between 0 and 3.5 cm suction |

Moving from the native to the clamped reference shifts *D*~1~ by a paired median
of 2.8 cm for POLARIS, 2.1 cm for gSSURGO, 0.6 cm for Schaap et al., 0.2 cm for
CoGTF and less than 0.1 cm for the two remaining ROSETTA-based arms, because the
size of the shift is set by how much a product drains between 0 and 3.5 cm
suction. The sign of every median
error, the ordering of every dispersion ratio and the ordering of every rank
correlation are identical on the two references, and no efficiency reaches zero
on either.

### 2.4. Horizon-scale error and its pedological stratification

Horizon-scale error is the bias in measured water content averaged over the 30,
45 and 60 cm heads, the interval a shallow water table traverses. Horizons are
stratified by USDA designation.

The spodic comparison is made within profiles, against the eluvial E horizon
immediately above, which controls for site, parent material, climate and
laboratory batch without a statistical model. Two distinct quantities are
reported and are not interchangeable: whether the product places Bh **drier**
than its own E, which is directional, and whether the Bh **absolute error is
larger**, which is a magnitude and depends on the sign of the product's own bias.
Because 6,008 layers come from 1,003 profiles, all intervals derive from
bootstrap resampling of profiles, never of layers.

### 2.5. Evaluation criteria

**Parameter screening.** Before any integration, each product's parameters were
screened against physical bounds: α between 10^-4^ and 0.5 cm^-1^, *n* > 1,
θ~s~ > θ~r~, and θ~s~ within a possible porosity. The bounds were set on physical
grounds rather than tuned to the outcome. The screen removes 70 divergent gSSURGO
fits, reaching α = 4.09 × 10^10^ cm^-1^, and 1,154 Schaap et al. nodata
sentinels, which carry *n* exactly 1 and which the accompanying status field
reports as valid. An inadmissible parameter set does not produce a large error in
*D*~1~; it produces an arbitrary one. Counts are in Supplementary Table S1.

Four quantities are then computed across profiles for each product. Notation is
fixed here and used without variation: α, *n*, θ~r~ and θ~s~ are van Genuchten
parameters only; *r* denotes a Pearson correlation and ρ a Spearman rank
correlation; γ denotes the ratio of predicted to reference scale.

**Regional agreement.** The difference between median predicted and median
reference *D*~1~ on that product's own profiles. This is a location bias over the
region and carries no information about the error at an individual site.

**Dispersion.** The ratio γ of predicted to reference scale. A standard deviation
is a second moment and can be carried by a few extreme values, so three robust
scales are reported alongside it: the standard deviation after discarding the
extreme 5% at each end, the interquartile range, and the median absolute
deviation. The three are unrelated in construction, and the trimming fraction is
varied from 0 to 20% in Supplementary Table S4.

**Discrimination.** The Spearman rank correlation ρ and the ordinary least
squares slope of predicted on reference values. The correlation addresses whether
a product orders the profiles correctly, which is independent of whether it
spreads them correctly.

**Utility against a constant.** Debiased Nash-Sutcliffe efficiency, computed
after removing each product's mean offset, so that it answers one question: does
the product carry more information than predicting the population mean at every
site? Zero means it does not.

**The three criteria are linked, and the link sets a ceiling.** For a prediction
from which the mean offset has been removed, the Nash-Sutcliffe efficiency can be
written as a function of the Pearson correlation *r* and the dispersion ratio γ
alone. This follows established decompositions of model efficiency (Gupta et al.,
2009; Kling et al., 2012; Murphy, 1988) and is used here as a diagnostic rather
than offered as a result. Maximising over the affine rescalings available to a
user, which have non-negative slope and therefore γ ≥ 0, gives the largest
efficiency any such rescaling could attain:

$$\mathrm{NSE}_{\mathrm{db}}^{\max} = r^{2}\ \text{if } r \ge 0,
\qquad 0\ \text{if } r < 0 .$$

No choice of dispersion rescues a product whose correlation with the reference is
zero or negative: where *r* < 0 the best available prediction is the population
mean itself, emitting no variation at all. This ceiling is reported per product
in Table 3. The derivation, the calibration condition γ = *r* satisfied by a
conditional-mean predictor, and the per-product diagnostic γ − *r* are given in
Supplementary Text S1.

**Table 3.** The four evaluation criteria for *D*~1~ across eligible profiles,
after parameter screening, on the like-for-like saturation reference of Table 2.
Intervals are 95% bootstrap over profiles, 2,000 replicates. dbNSE is the
debiased Nash-Sutcliffe efficiency against a constant prediction of the
population mean; zero means the product is worth exactly as much as that
constant.

| Product | Profiles | Regional agreement: median error (cm) | Dispersion: trimmed γ | Discrimination: Spearman ρ (95% CI) | dbNSE | Ceiling |
|---|---|---|---|---|---|---|
| POLARIS | 574 | −13.8 | 0.12 | 0.03 (−0.05, 0.11) | −0.03 | 0.0004 |
| ROSETTA 3 | 555 | **−2.5** | **0.08** | 0.06 (−0.02, 0.14) | **−0.00** | **0.0015** |
| SOLUS100 + ROSETTA 3 | 459 | −3.4 | 0.10 | 0.00 (−0.09, 0.10) | −0.02 | 0 |
| Schaap et al. | 229 | +4.4 | 0.55 | −0.02 (−0.16, 0.11) | −0.31 | 0.0002 |
| gSSURGO  | 290 | −7.1 | 0.27 | **−0.29 (−0.40, −0.18)** | **−1.22** | 0 |
| CoGTF  | 554 | +0.7 | 0.70 | **0.72 (0.67, 0.77)** | **+0.51** | **0.5123** |

The reference *D*~1~ has a median of 31.7 cm and a 1st to 99th percentile span of
41.6 cm over the 579 eligible profiles. Bold marks the two rank correlations
distinguishable from zero, the ROSETTA 3 combination of best-but-one agreement
with narrowest dispersion, and the efficiencies. γ is the ratio of predicted to
reference scale after discarding the extreme 5% at each end; the interquartile,
median absolute deviation and untrimmed ratios are in Supplementary Table S4. The
ceiling is the largest debiased efficiency attainable by an affine rescaling of
the product's dispersion with non-negative slope, equal to *r*² where the Pearson
correlation *r* is non-negative and to zero where it is negative, in which case it
is attained by predicting the population mean everywhere (Murphy, 1988).
 In-domain benchmark, not a product under test.  Survey-derived comparison whose
curve was reconstructed from three anchors, none in the interval that determines
*D*~1~.

Because the ceiling is derived under non-negative slope, the repair was also
tested empirically and without that restriction: ten folds formed by mapped soil
component, so that no component appears in both training and test, a free-slope
affine model of the reference on the prediction fitted on the training folds, and
the pooled out-of-fold predictions scored.

**The role of the in-domain benchmark.** A near-zero correlation would follow
trivially if the reference *D*~1~ were dominated by measurement noise, since that
would attenuate every association. Two lines of evidence exclude this. The
reliability of the reference *D*~1~, estimated by resampling measured-minus-fitted
residuals through the same integrator, is 0.89, so disattenuation moves the
external correlations by less than 0.01. And CoGTF reaches a rank correlation of
0.72 on the same values through the same integrator, which bounds what is
attainable on this population. Because its Florida layers lie inside its training
data, that bound establishes only that an ordered prediction is possible here. It
does not validate CoGTF.

**Intervals.** All intervals are 2,000 bootstrap resamples. For quantities
reported at a single target the resampling unit is the profile. For the family of
targets in Section 3.6 it is the mapped soil component, because many profiles
share one, and the band is simultaneous rather than pointwise, so that it covers
the whole curve with 95% probability. The 579 profiles fall in 153 components,
with a median of 2 profiles each and the largest holding 3.3% of the sample.
Construction and multipliers are in Supplementary Table S8.

### 2.6. Sensitivity analyses

Three sensitivities are reported in the main text because each could change the
reading of the result: the saturation reference (Table 2), the restriction to
profiles common to all products (Section 3.5), and the choice of target and
threshold (Section 3.6). Four further analyses are reported in full in the
supplement and summarised in one paragraph in Section 3.7: a sweep across 19
definitions of the evaluated population, the unrestricted 992-profile run,
demeaning within textural stratum, and the sensitivity of every dispersion ratio
to the robust scale and the trimming fraction.

### 2.7. Software and reproducibility

All computation is in R (R Core Team, 2025). Every derived quantity, the script
producing it, and a record of the population, filters, sampling unit and interval
attaching to each reported number are deposited with the article.

## 3. Results

### 3.1. Errors in near-saturated retention are systematic and product-specific

Fig. 1 shows the median difference between each product and the measurements at
the ten standardised heads over the 4,077 layers at 85% sand or more. The
measurements fall steeply between 30 and 60 cm, from a median water content of
0.339 to 0.187 cm^3^ cm^-3^, which is the interval a shallow water table
traverses.

![](/Users/rodrigues.h/Documents/florida-drainage-modeling/figures/fig1_retention_bias.png){width=100%}

**Fig. 1.** Water retention and prediction bias over the 4,077 measured layers
containing at least 85% sand. (a) Median measured water content against matric
suction on a logarithmic abscissa, heavy black with open symbols, with the median
prediction of each product. (b) Median difference, prediction minus measurement,
at each of the ten standardised heads. The shaded band marks 3.5 to 60 cm, the
interval traversed by a shallow water table. Positive values indicate the
prediction is too wet.

No product is uniformly biased and the pattern differs by product. POLARIS and
gSSURGO are too dry through the steep interval, by 0.088 and 0.080 cm^3^
cm^-3^ at 30 cm, and too wet beyond it, by 0.033 and 0.044 at 100 cm, so their
sign reverses near 60 cm. That combination is characteristic of a curve whose
air-entry region is placed at too low a suction and whose slope is too shallow:
the product drains water the soil still holds, then retains water the soil has
released. ROSETTA 3 and SOLUS100 with ROSETTA 3 are too dry throughout, most
severely at 30 to 45 cm. Schaap et al. are too wet throughout, most at 80 to 100
cm. The two arms sharing the ROSETTA 3 network differ from each other by up to
0.032 cm^3^ cm^-3^, which is the effect of substituting machine-learned particle
size fractions and bulk density for measured ones.

These patterns are not artefacts of the population definition. Raising the
threshold to 92% sand with 6% clay or less, restricting to the USDA sand class,
restricting to loamy sand, and excluding compound horizon designations each leave
the sign, the ordering of products and the location of the peak bias unchanged
(Supplementary Table S2).

### 3.2. Every product places the Bh horizon drier than the horizon above it

Within profiles containing both, every product places the Bh horizon drier than
its own E horizon in a large majority of profiles: 87% of 279 profiles for
POLARIS, 83% of 150 for gSSURGO, 68% of 279 for ROSETTA 3, 81% of 278 for
SOLUS100 with ROSETTA 3, 69% of 275 for Schaap et al., and 89% of 269 for CoGTF
(Fig. 2). The displacement is common to all six, including the in-domain
benchmark, and is in the same direction in every case. It is compatible with the
omission of spodic-horizon properties that texture and bulk density do not
represent, although the responsible mechanism cannot be isolated from the
available data: no product tested carries organic carbon, extractable aluminium
or a quantitative index of spodicity as an input, so the omission cannot be
varied experimentally here.

![](/Users/rodrigues.h/Documents/florida-drainage-modeling/figures/fig2_bh_horizon.png){width=100%}

**Fig. 2.** Within-profile comparison of the spodic Bh horizon against the
eluvial E horizon directly above it. Each arrow runs from the median bias at E to
the median bias at Bh for the same product, and the percentage is the share of
paired profiles in which the arrow points down. Every arrow points down. For the
four products biased dry the displacement compounds into a larger absolute error;
for the two biased wet it moves the estimate toward the measurement, which is why
direction and magnitude are reported separately.

Whether that displacement becomes a larger error depends on the sign of the
product's own bias, and the two must not be conflated. For the four products
already too dry at the E horizon, the extra dryness at Bh compounds and the Bh
error is larger in 65 to 80% of profiles. For Schaap et al. and CoGTF, which are
too wet at the E horizon, the same dryness moves the estimate toward the
measurement, and the Bh error is larger in only 41% (95% CI 35 to 46) and 47%
(41 to 53) of profiles.

Adjusting for a non-parametric index of where release occurs along the curve,
computed from the measured points, attenuates the Bh coefficient by 33 to 87%
across products. The adjusted coefficient still excludes zero in five of the six.

### 3.3. Horizon error reaches the profile scale through its sign

Within each product, signed net horizon error predicts the sign of the *D*~1~
error across profiles, with Spearman correlations of 0.50 to 0.68 for the five
external products, all *p* < 10^-4^. Mean absolute horizon error is a much weaker
predictor of the absolute *D*~1~ error, at 0.07 to 0.33.

Attributing each product's excess release to depth bands at each profile's own
reference *D*~1~ locates the discrepancy (Supplementary Table S3). At the depth
where the measurements have released 1.0 cm, POLARIS has already released 3.9 cm
more, gSSURGO 2.4, SOLUS100 with ROSETTA 3 1.9 and ROSETTA 3 1.4, while Schaap et
al. and CoGTF are close to the measurements. The 320 profiles used are by
construction those with later reference release, so the attribution describes them
and is not transferred to the 259 excluded. A whole-profile mean absolute error
over a fixed depth therefore misrepresents the size of the problem, because it
averages over intervals that had not yet contributed anything before the
operational threshold was reached.

### 3.4. Regional agreement is achieved; dispersion and discrimination are not

Fig. 3 places regional agreement against discrimination, and the two are
unrelated. The median error spans 18 cm across the six products while the rank
correlation does not move from zero for any of the five under test. Table 3 gives
the four criteria in full.

![](/Users/rodrigues.h/Documents/florida-drainage-modeling/figures/fig3_agreement_vs_discrimination.png){width=100%}

**Fig. 3.** Regional agreement against discrimination for *D*~1~, the water-table
depth releasing 1 cm of water, over the eligible profiles. Symbols are the median
error on the like-for-like saturation reference and the Spearman rank correlation
with the reference values; bars are 95% bootstrap intervals over profiles.
Agreement spans 18 cm across the six products while discrimination does not move
from zero for any of the five under test. In the shaded region a product returns
effectively the same depth for every field.

**On regional agreement**, ROSETTA 3 reproduces the reference median *D*~1~ to
within 2.5 cm on its 555 paired profiles, CoGTF to 0.7 cm and SOLUS100 with
ROSETTA 3 to 3.4 cm. POLARIS is 13.8 cm too shallow and gSSURGO 7.1 cm. By the
criterion under which such products are normally accepted, two of them pass.

**On dispersion**, none does. Trimmed standard-deviation ratios are 0.08 for
ROSETTA 3, 0.10 for SOLUS100 with ROSETTA 3, 0.12 for POLARIS, 0.27 for gSSURGO
and 0.55 for Schaap et al. On the 555 profiles where the measurement and ROSETTA
3 are both defined, the paired 1st to 99th percentile spans are 42.0 cm measured
against 4.2 cm predicted, so 98% of those profiles receive a predicted release
depth inside a 4.2 cm window. Every span reported here is computed on the
profiles where the measurement and that product are both defined, which is why
the measured span differs slightly among products. ROSETTA 3 returns 43 distinct
values of *D*~1~ across those profiles, with 41% receiving one of five values,
whereas the measurements take 283 distinct values with 5% in the five commonest.
We report this discretisation as observed and do not attribute it to a mechanism.

gSSURGO shows why a standard deviation alone misleads. Its untrimmed ratio of
1.00 would suggest it reproduces the reference variability exactly. Its trimmed
ratio is 0.27, its interquartile ratio 0.19 and its median absolute deviation
ratio 0.19, and its percentile span is 77.5 cm against 41.0 cm measured on the
same profiles. It has a compressed body and heavy tails, not a reproduced
distribution.

**On discrimination**, no external product carries usable information (Fig. 4).
Spearman rank correlations are 0.03 for POLARIS (95% CI −0.06 to 0.11), 0.06 for
ROSETTA 3 (−0.02 to 0.14), 0.00 for SOLUS100 with ROSETTA 3 (−0.09 to 0.10) and
−0.02 for Schaap et al. (−0.16 to 0.11). gSSURGO is −0.29 (−0.40 to −0.17), a
weak but statistically detectable inverse association. Fitted slopes are 0.01 or
smaller in absolute value for the four, and −0.14 for gSSURGO.

![](/Users/rodrigues.h/Documents/florida-drainage-modeling/figures/fig4_discrimination.png){width=100%}

**Fig. 4.** Predicted against reference *D*~1~, one panel per product, over all
eligible profiles for which that product supplies complete parameters after
screening. Axes are equal, the solid line is 1:1 and the dashed line is the
ordinary least squares fit. Marginal densities show the reference distribution
along the abscissa in grey and the predicted distribution along the ordinate in
the product colour; the asymmetry between them is the compression of predicted
variance. CoGTF is framed separately as an in-domain benchmark and gSSURGO as a
survey-derived comparison whose curve was reconstructed from three anchors.

**On whether the product beats a constant at this target**, none does. Debiased
Nash-Sutcliffe efficiency is −0.00 for ROSETTA 3, −0.02 for SOLUS100 with ROSETTA
3, −0.03 for POLARIS, −0.31 for Schaap et al. and −1.22 for gSSURGO. Zero means
the product is worth exactly as much as predicting the population mean at every
site.

The identity of Section 2.5 reproduces every efficiency in Table 3 to within
1.6 × 10^-15^, so the three criteria can be read jointly. The attainable ceiling
is 0.0015 for ROSETTA 3, 0.0004 for POLARIS, 0.0002 for Schaap et al., and zero
for SOLUS100 with ROSETTA 3 and for gSSURGO, whose Pearson correlations are
negative. Two products already sit at their ceiling: ROSETTA 3 achieves −0.002
against 0.0015, and the benchmark 0.510 against 0.512. ROSETTA 3 is therefore not
miscalibrated. Its narrow output is the correct response to covariates that carry
almost no information about this target, and the problem is the ceiling rather
than the calibration. The remaining four fall below their own ceilings because
they emit dispersion their correlations do not justify (Supplementary Text S1).

The in-domain benchmark reaches a rank correlation of 0.72 (0.67 to 0.77) with a
trimmed dispersion ratio of 0.70 and an efficiency of 0.51 on the same reference
values. The target admits an ordered, well-dispersed prediction.

### 3.5. The result holds on the profiles common to all products

Coverage differs among products by a factor of 2.5, so the comparison in Table 3
rests on six different samples. Repeating it on the 78 profiles for which every
product supplies a complete parameter set after screening removes that difference
entirely (Table 4). The ordering of the six products by dispersion is unchanged,
no external product exceeds a trimmed dispersion ratio of 0.53, none reaches a
positive efficiency, gSSURGO retains its inverse association at ρ = −0.38, and
the benchmark retains ρ = 0.72. Regional agreement improves on this subset for
ROSETTA 3, to 1.0 cm, and for SOLUS100 with ROSETTA 3, to 0.2 cm, which sharpens
rather than weakens the contrast: those two products then agree with the
reference median almost exactly and still order the profiles no better than
chance. The common set is reported as a confirmation and not as the primary
result, because restricting to it discards 86% of the data.

**Table 4.** The same criteria on the 78 profiles for which every product
supplies a complete parameter set after screening, so that all six are evaluated
on one sample. The reference *D*~1~ on this subset has a median of 28.7 cm and a
1st to 99th percentile span of 34.7 cm.

| Product | Regional agreement: median error (cm) | Dispersion: trimmed γ | MAD γ | Spearman ρ | dbNSE |
|---|---|---|---|---|---|
| POLARIS | −10.4 | 0.14 | 0.14 | −0.33 | −0.13 |
| ROSETTA 3 | +1.0 | 0.09 | 0.07 | 0.02 | −0.00 |
| SOLUS100 + ROSETTA 3 | −0.2 | 0.13 | 0.14 | −0.03 | −0.02 |
| Schaap et al. | +7.0 | 0.53 | 0.43 | 0.03 | −0.22 |
| gSSURGO  | −3.5 | 0.50 | 0.41 | −0.38 | −0.77 |
| CoGTF  | +2.1 | 0.73 | 0.73 | **0.72** | **+0.47** |

Every conclusion of Section 3.4 holds on this subset: no external product exceeds
a trimmed dispersion ratio of 0.53, none reaches a positive efficiency, and the
benchmark keeps both its rank correlation and its dispersion.
 In-domain benchmark.  Survey-derived comparison.

### 3.6. The result depends on the target, and the dependence has a cause

*D*~1~ fixes both arguments of *V*(*d*): the released volume at 1 cm and the
level set that inverts it. Both were varied.

**Holding the volume and moving the depth.** Evaluating the drained volume itself
at water-table depths of 30, 60, 90 and 120 cm, which spans the range over which
drains are set, raises the rank correlations with depth for three of the six
products (Fig. 5, Supplementary Table S5). For ROSETTA 3 the Spearman coefficient
is 0.06 at *D*~1~, 0.03 at *V*(30), 0.33 at *V*(60), 0.41 at *V*(90) and 0.51 at
*V*(120); for SOLUS100 with ROSETTA 3 it rises from 0.00 to 0.31, and for gSSURGO
from −0.29 to 0.21. Under a component-clustered simultaneous band the rise
separates *D*~1~ from *V*(120) for those three only; for POLARIS, Schaap et al.
and the benchmark the bands overlap, so no change with target is established for
them. Part of the rise is the target's own variance growing, from a standard
deviation of 0.95 cm at *V*(30) to 6.12 cm at *V*(120), which is why the standard
deviation and root-mean-square error are reported beside every correlation. The
cumulative targets also inherit their skill from the deep increments: over
non-overlapping intervals ROSETTA 3 gives 0.03 for 0 to 30 cm, 0.37 for 30 to 60,
0.37 for 60 to 90 and 0.55 for 90 to 120 cm. In the upper 30 cm, where
trafficability and seedling survival are decided, there is no skill at any target.

![](/Users/rodrigues.h/Documents/florida-drainage-modeling/figures/fig5_target_family.png){width=100%}

**Fig. 5.** Rank correlation with the reference values for the drained volume
taken at four water-table depths, (a) as computed and (b) after partialling out
depth-weighted measured sand and clay over 0 to 120 cm together with maximum
measured depth. The shaded band is where a correlation cannot order sites. The
texture-driven products rise with depth in (a) and return to the band in (b),
while the in-domain benchmark is unaffected.

**Holding the depth and moving the volume.** Repeating the evaluation at release
thresholds of 0.5, 2 and 5 cm moves the reference median from 23.2 cm to 41.3 and
58.0 cm and reproduces the same pattern (Supplementary Table S6). At 0.5 and 2 cm
every conclusion stated for *D*~1~ holds: the trimmed dispersion ratios of
POLARIS, ROSETTA 3 and SOLUS100 with ROSETTA 3 stay between 0.03 and 0.17, no
external product reaches a positive rank correlation of 0.2, and the only
external efficiency above zero is 0.02 for ROSETTA 3 at 2 cm, on a subset from
which the deepest-releasing profiles have been censored so that the four
thresholds remain comparable. At 5 cm ROSETTA 3 reaches ρ = 0.32 and an
efficiency of 0.08, which is the same rise the depth family shows, arriving
through the same route: a 5 cm release requires a median water-table depth of 58
cm, so the deeper target is the one being scored.

**A texture-adjusted control identifies what rises.** Partialling out
depth-weighted measured sand and clay over 0 to 120 cm, together with maximum
measured depth, collapses the Pearson correlation of ROSETTA 3 at *V*(120) from
0.498 to 0.008 and at *D*~5~ from 0.289 to 0.089, and of SOLUS100 with ROSETTA 3
from 0.302 to −0.010 and from 0.124 to 0.000. The in-domain benchmark is
essentially unaffected on both families, moving from 0.739 to 0.709 and from
0.783 to 0.784. Over the same range the correlation attainable from measured
texture alone rises from *r* = 0.160 to 0.514 across the depth family and from
0.158 to 0.326 across the threshold family.

The products therefore do not improve as the target moves. The target becomes
resolvable from texture as it deepens, and each texture-driven product delivers
that textural component and nothing else: ROSETTA 3 captures 24% of the texture
ceiling at *D*~1~ and 97% of it at *V*(120).

Cross-validated recalibration reaches the same conclusion without the algebra of
Section 2.5 (Supplementary Table S8). Fitting a free-slope affine recalibration
out of fold, at *D*~1~ no external product reaches zero, the best being ROSETTA 3
at −0.006, while the benchmark reaches 0.502. Results at *V*(120) differ and are
also reported: a recalibrated ROSETTA 3 reaches 0.233, so at that target a user
could extract usable skill by fitting a local correction. The texture control
identifies what that skill is. It is the measured-texture component, which is also
available from a particle-size measurement at the site. The claim of this paper is
therefore not that these products fail at one arbitrary threshold, but that their
between-site information is the textural information their covariates already
contain.

### 3.7. Remaining sensitivities

Four further analyses leave the result unchanged and are reported in full in the
supplement. A sweep across 19 definitions of the evaluated population holds the
benchmark's trimmed dispersion ratio between 0.71 and 0.74 at every setting
including no filter at all, while ROSETTA 3 falls from 0.35 with no filter to
0.05 at the strictest (Fig. 6, Supplementary Table S7). A texture-only prediction
does narrow as the textural range narrows; what the sweep establishes is that
this is a property of the covariate set, since a product not driven by texture is
unaffected by the same restriction. Relaxing the filter buys spread but not
skill: on all 992 profiles ROSETTA 3's trimmed ratio rises from 0.07 to 0.35 while
its root-mean-square error rises from 9.6 to 12.8 cm and its efficiency falls from
−0.00 to −0.08. The pooled rank correlation that de-restriction appears to recover
is a between-stratum artefact: reference median *D*~1~ is 31.7 cm inside the
eligible stratum and 37.5 cm outside it (Wilcoxon *p* = 1.1 × 10^-15^), and
ROSETTA 3's pooled Spearman of 0.20 falls to 0.08 on demeaning within stratum, to
0.01 within sand decile, and to −0.07 on partialling out profile sand, while CoGTF
holds 0.72, 0.71, 0.73 and 0.72 under the identical operations. Finally, the
dispersion result does not depend on the robust scale or on the trimming
fraction: the interquartile and median absolute deviation ratios rank the six
products identically to the trimmed ratio (Spearman 1.00 in all three pairings),
and the ranking is unchanged for any trimming fraction from 2.5 to 20%
(Supplementary Table S4).

![](/Users/rodrigues.h/Documents/florida-drainage-modeling/figures/fig6_filter_sweep.png){width=100%}

**Fig. 6.** Trimmed dispersion ratio against the sand threshold defining the
evaluated population, across the sweep of 19 settings. A texture-driven
prediction narrows as the textural range narrows; the benchmark, predicting from
environmental covariates, is unaffected by the same restriction and holds 0.71 to
0.74 at every setting including no filter at all.

## 4. Discussion

### 4.1. A product can agree in the regional mean and fail as a map

A mean or root-mean-square error criterion does not penalise a collapsed
prediction; it rewards it. ROSETTA 3 is the clean demonstration: a median error of
2.5 cm on a quantity whose measured values span 42.0 cm on the same profiles
would be reported as a good result in any conventional validation, while its rank
correlation with those values is 0.06 and its efficiency against a constant is
−0.00. The three criteria correspond to three different uses. A product agreeing
in the regional mean supports a regional statement, such as a water balance
aggregated over a county. A product that also reproduces dispersion supports a
distributional statement, such as the fraction of a region expected to drain
within a given depth. Only a product that preserves ordering supports a
site-specific decision.

That third use is what these products are usually consulted for. Drain spacing
and depth are chosen for a field, not for a region. An irrigation scheduler
decides which block to water first. A trafficability assessment ranks parcels
after rain. Each requires knowing that this site differs from that one, and for
the products evaluated here that information is absent at the shallow targets:
they return effectively the same release depth for every field in the population.
A conventional validation would not have revealed it, because the statistic
reported is the one a collapsed prediction optimises.

The recommendation is not to abandon these products. It is to use them for the
statements their evaluated properties support, and to treat a site-specific
allocation derived from them as no better informed than one derived from the
regional mean.

### 4.2. The covariate set, and the limits of what the data isolate

The compression is not a consequence of machine learning as such, and the data
exclude that explanation directly. CoGTF is also a squared-error tree ensemble,
and it holds a trimmed dispersion ratio of 0.72 and a rank correlation of 0.72 on
the identical profiles at every one of the 19 population definitions tested. If
squared-error training or ensemble averaging were sufficient to produce the
collapse, it would appear there too.

A second argument holds the learner exactly fixed. Three of the six arms are the
same ROSETTA 3 network and differ only in what is fed to it: measured particle
size fractions, SOLUS100 predictions of particle size and bulk density, or the
SoilGrids+ maps of Ramcharan et al. (2018). Their retention biases differ by up to
0.032 cm^3^ cm^-3^ and their trimmed dispersion ratios by a factor of seven, from
0.07 to 0.51. One network, three covariate sets, three outcomes. This comparison
is immune to the objection that the in-domain benchmark is evaluated in sample,
because no benchmark enters it.

The results therefore indicate that the available covariates, rather than the
general class of learner, were the primary limitation in this setting. That
statement is deliberately weaker than a demonstration. The three ROSETTA arms
share a network but not a training domain, a spatial support, an input map or a
depth-aggregation rule, and the present design cannot separate those from the
covariate set itself. The pedological reading in Section 3.2 is subject to the
same limit: the consistent Bh displacement is compatible with the omission of
spodic-horizon properties not represented by texture and bulk density, but no
product tested carries organic carbon or extractable aluminium, so the omission
could not be varied and the mechanism was not tested.

What the data do establish about repair is narrower and firmer. At *D*~1~ the
ceiling for the five products under test lies between 0 and 0.0015, and two of
them already sit at it. Because that ceiling is derived under non-negative slope,
the repair was also tested empirically with a free slope and out of fold, and no
external product reached zero. A product whose covariates carry no information
about the target cannot be rescaled into one that does.

### 4.3. A minimal addition to the evaluation protocol

Three statistics, none costly, would have exposed the failure in every case
reported here, and all can be computed from the same held-out set already used
for the error statistic.

1. **A dispersion ratio computed with a robust scale**, after trimming, or as a
   ratio of interquartile ranges or median absolute deviations. The untrimmed
   ratio alone is not sufficient, and gSSURGO is the demonstration.
2. **A rank correlation** between predicted and reference values, which answers
   directly whether the product can order sites.
3. **An efficiency against a constant prediction of the mean**, which answers
   whether the product carries any information at all.

These are diagnostics and not objectives. Optimising a model to raise a dispersion
ratio, by rescaling or by conditional simulation of a compressed surface, will
lower its efficiency, and a product tuned to any one of the three would
misrepresent the other two. The percentile span is the least stable of the
quantities reported here and should accompany rather than replace them.

### 4.4. Limitations

**The reference is laboratory retention, not field behaviour.** Determinations on
small or repacked cores are known to misstate near-saturated behaviour in
structured field soils (Fatichi et al., 2020; Lehmann et al., 2020). The
comparison is internally consistent, since the identical construct is applied to
products and measurements, but *D*~1~ as computed is an equilibrium quantity and
describes the drying branch only. No field validation was performed and none is
claimed: the state monitoring network was screened and 2 of 68 candidate wells
met the geometric and land-cover criteria, none on a Spodosol.

**The Bh contrast carries a depth confound.** The Bh horizon lies below its
paired E by construction, so horizon identity and depth are not separable in this
design, and sampling disturbance may differ systematically between a loose
eluvial horizon and a coherent illuvial one.

**The reference is largely unresolvable by soil class.** The intraclass
correlation of the reference *D*~1~ by mapped soil series is 0.16, while the same
labels resolve profile sand content at 0.59. Only 13% of the within-series
variance is measurement error, so the variation is real pedon-to-pedon behaviour,
but a series label does not capture it and map unit impurity contributes.
Stripping within-series variation from both sides still leaves a between-series
dispersion ratio of 0.13 for ROSETTA 3.

**Two products carry extraction defects that had to be screened**, described in
Section 2.5 and quantified in Supplementary Table S1. The gSSURGO result in
particular should be read as a property of a curve reconstructed from three
anchors, none of which lies in the interval that determines *D*~1~, and not as a
property of the soil survey.

**The evaluation covers six products, one physiographic setting and one class of
target.** Whether these learners discriminate better for other soil properties or
at coarser aggregation is untested, and Section 3.6 shows that conclusions stated
at a shallow target do not transfer unchanged to a deeper one. What is
established is that regional agreement did not imply discrimination here, which
is sufficient to show that the two must be evaluated separately.

## 5. Conclusions

Six published soil hydraulic products, five of them machine-learning models, were
evaluated against 6,008 measured Florida water-retention curves and propagated to
the water-table depth releasing 1 cm of water on 579 sandy profiles.

Regional agreement, dispersion and discrimination separated. Two products
reproduced the reference median release depth to within 3.4 cm, and one placed
98% of profiles inside a 4.2 cm window where the same profiles spanned 42.0 cm
measured. None preserved the reference dispersion, none preserved the ordering
among profiles, and at this target none beat a constant prediction of the mean.
No affine rescaling could have repaired this, and out-of-fold recalibration did
not.
The same conclusions hold on the 78 profiles common to all products, on both
saturation references, and at release thresholds of 0.5 and 2 cm.

The result is a property of the target as much as of the products. As the target
deepens, rank correlations rise to 0.51 for ROSETTA 3, but partialling out
measured texture collapses that correlation to 0.01 while leaving the in-domain
benchmark at 0.71. The target becomes texture-resolvable as it deepens; the
products deliver the textural component and nothing beyond it, and none has skill
in the upper 30 cm, where trafficability and seedling survival are decided.

The results indicate that the available covariates, rather than the class of
learner, were the primary limitation in this setting. Three arms share one neural
network and differ only in what is fed to it, and their dispersion ratios differ
by a factor of seven.

Regional agreement, dispersion and discrimination are separable properties of a
learned spatial product. The products evaluated here possess the first and lack
the other two at the shallow targets that matter in these soils, and the
evaluation practice that accepted them could not have detected the difference.
Where such products inform site-specific agricultural decisions, a robust
dispersion ratio, a rank correlation and an efficiency against a constant should
be reported alongside any error statistic.

## Supplemental Material

Supplemental material accompanies this manuscript. Supplementary Text S1 gives
the derivation of the efficiency identity, the calibration condition and the
per-product diagnostic. Supplementary Tables S1 to S8 give the parameter screen
counts per product; the retention bias under five population definitions; the
depth-band attribution of excess release; the two saturation references and the
robust-scale and trimming sensitivity in full; the depth family of targets with
its texture control; the release-threshold family with its texture control; the
sweep across 19 population definitions with the unrestricted run and the stratum
demeaning; and the component-clustered simultaneous band with the
cross-validated recalibration. The Materials and Methods section is
self-contained; the supplemental material extends the sensitivity analyses rather
than carrying any step required to follow the argument.

## Data Availability Statement

The measured data are the Florida block of GSHP (Gupta et al., 2022a), publicly
archived by those authors and not redistributed here. All analysis code and every
derived quantity are held in a repository that will be made publicly available at
https://github.com/HugoMachadoRodrigues/florida-drainage-modeling on acceptance,
and are available from the corresponding author before then. Product extractions
rely on POLARIS, gSSURGO via Soil Data Access, the ROSETTA 3 interface, SOLUS100,
CoGTF and the maps of Schaap et al. (2024); the access route for each is
documented in the code.

## Author Contributions

**H. R. Machado:** Conceptualization; data curation; formal analysis;
investigation; methodology; software; visualization; writing, original draft;
writing, review and editing. **G. Golmohammadi:** Conceptualization; project
administration; resources; supervision; writing, review and editing.

## Conflict of Interest Statement

The authors declare no conflict of interest.

## Declaration of Generative AI and AI-Assisted Technologies

During the preparation of this work the authors used Grammarly in order to check
grammar and improve the readability and language of the manuscript. After using
this tool the authors reviewed and edited the content as needed and take full
responsibility for the content of the published article. No generative AI or
AI-assisted tool was used to create or alter any figure, image, datum or result,
and no AI tool is listed or cited as an author.

## References

Bliss, C.M., Comerford, N.B., 2002. Forest harvesting influence on water table
dynamics in a Florida flatwoods landscape. Soil Sci. Soc. Am. J. 66, 1344–1349.

Bockheim, J.G., 2011. Distribution and genesis of ortstein and placic horizons in
soils of the USA: a review. Soil Sci. Soc. Am. J. 75, 994–1005.

Carlisle, V.W., Sodek, F., Collins, M.E., Hammond, L.C., Harris, W.G., 1988,
1989. Characterization Data for Selected Florida Soils. Soil Science Research
Report Nos. 88-1 and 89-1. University of Florida, Gainesville.

Chaney, N.W., Minasny, B., Herman, J.D., Nauman, T.W., Brungard, C.W., Morgan,
C.L.S., McBratney, A.B., Wood, E.F., Yimam, Y., 2019. POLARIS soil properties:
30-m probabilistic maps of soil properties over the contiguous United States.
Water Resour. Res. 55, 2916–2938.

Duke, H.R., 1972. Capillary properties of soils: influence upon specific yield.
Trans. ASAE 15, 688–691.

Fatichi, S., Or, D., Walko, R., Vereecken, H., Young, M.H., Ghezzehei, T.A.,
Hengl, T., Kollet, S., Agam, N., Avissar, R., 2020. Soil structure is an
important omission in Earth System Models. Nat. Commun. 11, 522.

Goovaerts, P., 2001. Geostatistical modelling of uncertainty in soil science.
Geoderma 103, 3–26.

Gupta, S., Papritz, A., Lehmann, P., Hengl, T., Bonetti, S., Or, D., 2022a.
Global soil hydraulic properties dataset based on legacy site observations and
robust parameterization. Sci. Data 9, 444.

Gupta, S., Papritz, A., Lehmann, P., Hengl, T., Bonetti, S., Or, D., 2022b.
Global mapping of soil water characteristics parameters: fusing curated data with
machine learning and environmental covariates. Remote Sens. 14, 1947.

Gupta, H.V., Kling, H., Yilmaz, K.K., Martinez, G.F., 2009. Decomposition of the
mean squared error and NSE performance criteria: implications for improving
hydrological modelling. J. Hydrol. 377, 80–91.

Hernandez, T., Nachabe, M., Ross, M., Obeysekera, J., 2003. Modeling runoff from
variable source areas in humid, shallow water table environments. J. Am. Water
Resour. Assoc. 39, 75–85.

Kling, H., Fuchs, M., Paulin, M., 2012. Runoff conditions in the upper Danube
basin under an ensemble of climate change scenarios. J. Hydrol. 424–425,
264–277.

Lehmann, P., Bickel, S., Wei, Z., Or, D., 2020. Physical constraints for improved
soil hydraulic parameter estimation by pedotransfer functions. Water Resour. Res.
56, e2019WR025963.

Lin, L.I.-K., 1989. A concordance correlation coefficient to evaluate
reproducibility. Biometrics 45, 255–268.

Lipiec, J., Świeboda, R., Chodorowski, J., Turski, M., Hajnos, M., 2018. Pore
size distribution and stability of ortstein and overlying horizons in podzolic
soils under forest. Geoderma 310, 138–142.

Mualem, Y., 1976. A new model for predicting the hydraulic conductivity of
unsaturated porous media. Water Resour. Res. 12, 513–522.

Murphy, A.H., 1988. Skill scores based on the mean square error and their
relationships to the correlation coefficient. Mon. Weather Rev. 116, 2417–2424.

Nachabe, M.H., 2002. Analytical expressions for transient specific yield and
shallow water table drainage. Water Resour. Res. 38, 1193.

Nauman, T.W., Kienast-Brown, S., Roecker, S.M., Brungard, C., White, D.,
Philippe, J., Thompson, J.A., 2024. Soil landscapes of the United States (SOLUS):
developing predictive soil property maps of the conterminous United States using
hybrid training sets. Soil Sci. Soc. Am. J. 88, 2046–2065.

Nemes, A., Schaap, M.G., Wösten, J.H.M., 2003. Functional evaluation of
pedotransfer functions derived from different scales of data collection. Soil
Sci. Soc. Am. J. 67, 1093–1102.

R Core Team, 2025. R: A Language and Environment for Statistical Computing. R
Foundation for Statistical Computing, Vienna.

Rabenhorst, M.C., Hill, R.L., 1993. Strength characteristics of spodic horizons
in soils of the Atlantic Coastal Plain, U.S.A. In: Ringrose-Voase, A.J.,
Humphreys, G.S. (Eds.), Soil Micromorphology: Studies in Management and Genesis.
Developments in Soil Science 22. Elsevier, pp. 855–863.

Ramcharan, A., Hengl, T., Nauman, T., Brungard, C., Waltman, S., Wills, S.,
Thompson, J., 2018. Soil property and class maps of the conterminous United
States at 100-meter spatial resolution. Soil Sci. Soc. Am. J. 82, 186–201.

Romano, N., Nasta, P., 2016. How effective is bimodal soil hydraulic
characterization? Functional evaluations for predictions of soil water balance.
Eur. J. Soil Sci. 67, 523–535.

Schaap, M.G., Leij, F.J., van Genuchten, M.T., 2001. ROSETTA: a computer program
for estimating soil hydraulic parameters with hierarchical pedotransfer
functions. J. Hydrol. 251, 163–176.

Schaap, M.G., Zhang, Y., Rasmussen, C., 2024. Soil hydraulic property maps for
the contiguous United States at 100-m resolution and seven depths: code design
and preliminary results. Vadose Zone J. 23, e20377.

Skaggs, R.W., 1980. A Water Management Model for Artificially Drained Soils.
Technical Bulletin No. 267. North Carolina Agricultural Research Service,
Raleigh.

Sodek, F., Carlisle, V.W., Collins, M.E., Hammond, L.C., Harris, W.G., 1990.
Characterization Data for Selected Florida Soils. Soil Science Research Report
No. 90-1. University of Florida, Gainesville.

Soil Survey Staff, 2022. Keys to Soil Taxonomy, 13th ed. USDA Natural Resources
Conservation Service, Washington, DC.

Soil Survey Staff, n.d. Gridded Soil Survey Geographic (gSSURGO) Database for the
Conterminous United States. USDA Natural Resources Conservation Service.

van Genuchten, M.T., 1980. A closed-form equation for predicting the hydraulic
conductivity of unsaturated soils. Soil Sci. Soc. Am. J. 44, 892–898.

Van Looy, K., Bouma, J., Herbst, M., Koestel, J., Minasny, B., Mishra, U.,
Montzka, C., Nemes, A., Pachepsky, Y.A., Padarian, J., Schaap, M.G., Tóth, B.,
Verhoef, A., Vanderborght, J., van der Ploeg, M.J., Weihermüller, L., Zacharias,
S., Zhang, Y., Vereecken, H., 2017. Pedotransfer functions in Earth system
science: challenges and perspectives. Rev. Geophys. 55, 1199–1256.

Vereecken, H., Diels, J., van Orshoven, J., Feyen, J., Bouma, J., 1992.
Functional evaluation of pedotransfer functions for the estimation of soil
hydraulic properties. Soil Sci. Soc. Am. J. 56, 1371–1378.

Vereecken, H., Weynants, M., Javaux, M., Pachepsky, Y., Schaap, M.G., van
Genuchten, M.T., 2010. Using pedotransfer functions to estimate the van
Genuchten-Mualem soil hydraulic properties: a review. Vadose Zone J. 9, 795–820.

Weber, T.K.D., Weihermüller, L., Nemes, A., Bechtold, M., Degré, A.,
Diamantopoulos, E., Fatichi, S., Filipović, V., Gupta, S., Hohenbrink, T.L.,
Hirmas, D.R., Jackisch, C., de Jong van Lier, Q., Koestel, J., Lehmann, P.,
Marthews, T.R., Minasny, B., Pagel, H., van der Ploeg, M., Vereecken, H., 2024.
Hydro-pedotransfer functions: a roadmap for future development. Hydrol. Earth
Syst. Sci. 28, 3391–3433.

Xiao, X., Xu, X., Huang, G., 2022. Analytical expressions of drainable and
fillable porosity for layered soils under shallow groundwater environments. Water
Resour. Res. 58, e2021WR030682.

Zakizadeh Abkenar, F., Rasoulzadeh, A., 2019. Functional evaluation of
pedotransfer functions for simulation of soil profile drainage. Irrig. Drain. 68,
573–587.

Zhang, Y., Schaap, M.G., 2017. Weighted recalibration of the Rosetta pedotransfer
model with improved estimates of hydraulic parameter distributions and summary
statistics (Rosetta3). J. Hydrol. 547, 39–53.

---


---


---

