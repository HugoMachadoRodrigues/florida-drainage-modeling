Running title: Water-release depth in Florida sandy soils

## Core Ideas

- Six soil hydraulic products tested against 6,008 measured Florida retention curves.
- Two of the five products under test reproduced the regional median release depth to within 3.6 cm.
- One placed 98% of profiles inside a 4.2 cm window, against a 42.0 cm reference span.
- None of the five beat a constant at 1 cm of release: efficiency -1.20 to -0.00.
- Kriged patterns from all five products were negatively associated with the reference pattern.

# Evaluation of six soil hydraulic products against water-release depth in Florida sands

Hugo Rodrigues, Golmar Golmohammadi\*

Range Cattle Research and Education Center, Institute of Food and Agricultural
Sciences, University of Florida, 3401 Experiment Station, Ona, FL 33865, USA

\* Corresponding author. E-mail address: g.golmohammadi@ufl.edu (G. Golmohammadi).
H. Rodrigues: rodrigues.h@ufl.edu

## Abbreviations

CoGTF, covariate-based geotransfer function; *D*~1~, water-table depth releasing
1 cm of water; dbNSE, debiased Nash-Sutcliffe efficiency; GSHP, Global Soil
Hydraulic Properties database; gSSURGO, Gridded Soil Survey Geographic database;
IQR, interquartile range; MAD, median absolute deviation; PTF, pedotransfer
function; SOLUS, Soil Landscapes of the United States; VG, van Genuchten.

## Abstract

Soil hydraulic property products supply
retention parameters for drainage design and irrigation scheduling where
measurements are unavailable. They are commonly accepted on aggregate
error, which a model can minimize by predicting the conditional mean, so where
covariates carry little information a collapsed product is not penalized. We tested whether products passing
that criterion retain between-site information.
Six products, five machine-learned, were evaluated against 6,008 measured Florida water-retention curves
and propagated under hydrostatic equilibrium to *D*~1~, the water-table depth
releasing 1 cm of water, on 578 profiles with at least 70% of layers at 85% sand
or more. The sixth, whose training data contain these records, is reported apart
as an in-domain benchmark. Regional agreement, dispersion and discrimination were
reported separately. Two of the five products under test reproduced the
reference median *D*~1~ to within 3.6 cm, and one placed 98% of profiles inside a 4.2 cm window where the
reference spanned 42.0 cm. Of the five products under test, none preserved the
reference dispersion, with trimmed standard-deviation ratios of 0.08 to 0.55,
none preserved the ordering among profiles, with rank correlations of -0.28 to
0.07, and at this target none beat a constant prediction of the mean. Out-of-fold
recalibration lifted none above zero. The results do not support the class of
learner alone as an explanation: three arms share one pedotransfer model and
differ in what is supplied to it. A robust
dispersion ratio, a rank correlation and an efficiency against a constant should
accompany any reported error statistic.

## Plain Language Summary

Farmers and drainage engineers need to know how far the water table must fall
before a field gives up its water. Where no measurements exist they use
computer-generated soil maps. Those maps are normally judged by how close their
average answer is to the average measurement, and by that test several of them
look good. We asked whether they can also tell one field from another. Using
6,008 laboratory measurements across 1,003 Florida soil profiles, 578 of them
sandy throughout, we found that
one widely used map matched the regional average to within 2.5 cm while giving
nearly the same answer everywhere: 98% of fields fell inside a 4.2 cm range,
where the measurements spanned 42 cm. Three barely varied across the state.
None of the five products gave a useful positive ranking of fields, and
correcting them afterwards did not help. The kind of model used does not by
itself explain this; what the models are given to work with appears to matter. A map
of this sort should not be trusted to say that one field drains sooner than the
next.

## 1. Introduction

Machine learning has become a dominant approach for producing continuous soil property
surfaces at national and global scale. Artificial neural networks map particle
size fractions to water-retention parameters (Schaap et al., 2001;
Zhang & Schaap, 2017), random forests disaggregate legacy soil surveys onto 30 m grids
(Chaney et al., 2019), and tree ensembles predict soil properties from
environmental covariates across continents (Gupta et al., 2022b; Nauman et al.,
2024). The outputs feed irrigation scheduling, drainage design, trafficability
assessment and catchment water balance, often as the only available description
of the subsurface (Van Looy et al., 2017; Vereecken et al., 2010; Weber et al.,
2024).

Such products are commonly validated in a consistent way. Measurements are assembled, the
product is queried at those locations, and an aggregate error statistic is
reported: root-mean-square error, mean error, or coefficient of determination.
Functional evaluation, in which parameters are propagated through the model that
will consume them, was proposed three decades ago (Vereecken et al., 1992) and
applied periodically since (Nasta et al., 2021; Nemes et al., 2003; Romano &
Nasta, 2016; Zakizadeh Abkenar & Rasoulzadeh, 2019), but it remains uncommon.
The design is two-staged: a parametric stage comparing predicted against measured
hydraulic properties, then a functional stage in which the same parameters drive
the model whose output is the quantity of interest. Nasta et al. (2021) ran that
design across three European databases and two functional targets, and reported
that predictive skill deteriorates from the parametric to the functional stage.
Where no measurement exists, the alternative is to compare products with each
other and attribute the divergence to the inputs rather than to the model
(Dhungel et al., 2025). This study follows the two-stage design and reports both
stages in the metrics those studies use, so that the results are comparable to
them rather than only internally consistent.

Aggregate error has a property that matters here. A learner fitted under squared
error estimates the conditional mean of the target given its covariates. Where
the covariates carry little information, that conditional mean approaches the
unconditional mean and the fitted surface approaches a constant. A prediction
that has collapsed in that way is not penalized by a squared-error criterion
relative to any other prediction from the same covariates, because the constant
minimizing squared error is the mean itself, so an acceptable aggregate error
does not on its own establish that between-site information has been preserved.

Smoothing is therefore not evidence of a defective learner. It is what a
correctly fitted conditional-mean predictor does, and pedometrics has met it
before: kriging smooths for the same reason, and where the spatial variability is
itself the quantity of interest the accepted remedy is conditional simulation
rather than the estimate (Goovaerts, 2001). The same question applies to
machine-learning soil mapping. The degree of smoothing is an
empirical property of a particular covariate set applied to a particular target
in a particular region, and no statistic in the standard set reports it.

Three properties of a spatial product are therefore separable, and an aggregate
error statistic does not report them separately.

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

Florida sandy soils provide a particularly demanding test, because shallow release depends strongly on a sparsely sampled part of the near-saturated retention curve. Water tables in the flatwoods are
shallow and seasonally dynamic (Bliss & Comerford, 2002; Hernandez et al.,
2003), so the operationally relevant quantity is not how much water a profile
holds but the water-table depth at which it releases water. That quantity is
governed by the wet end of the retention curve, between saturation and roughly
100 cm of suction, an interval whose wettest part the standardized laboratory
heads sample sparsely: one measured point lies between saturation and 20 cm. Many of these
soils also carry a Bh horizon in which illuvial organic matter and aluminium
bridge the sand grains, altering the pore-size distribution in a way that
particle size and bulk density do not record (Bockheim, 2011; Lipiec et al.,
2018; Rabenhorst & Hill, 1993). Particle size and bulk density are the inputs
of the three arms built on one pedotransfer model, and no product tested takes
organic carbon, extractable aluminium or an index of spodicity. The state holds
an unusually deep laboratory archive (Carlisle et
al., 1988, 1989; Sodek et al., 1990), harmonized in the Global Soil Hydraulic
Properties database (Gupta et al., 2022a).

This study evaluates six published products against that archive, propagates each
to a shallow-drainage diagnostic expressed directly in water-table depth, and
reports regional agreement, dispersion and discrimination separately. Our
hypothesis was that agreement in regional central tendency would not imply
preservation of between-site information. The aim is not to rank the products. It
is to determine whether the criterion under which such products are commonly
accepted is sufficient to establish that they are useful.

## 2. Materials and methods

### 2.1. Reference measurements and evaluated population

Measured water-retention data were taken from the Florida block of the Global
Soil Hydraulic Properties database (GSHP; Gupta et al., 2022a), which harmonizes
laboratory determinations at standardized pressure heads. The Florida records
originate in the University of Florida soil characterization programme (Carlisle
et al., 1988, 1989; Sodek et al., 1990) and substantially predate that
compilation. All are laboratory determinations, and the procedure behind each
individual curve is not recoverable because the method field is unpopulated.

All analyses use the measured water contents at ten standardized heads from 3.5
to 345 cm, interpolated linearly in log *h*. Fitted van Genuchten parameters are
used only where a continuous curve is required.

The Florida block contains 6,008 layers with a complete measured curve in 1,003
profiles, of which 992 have at least two measured layers. Profiles described by a
single layer are excluded because the propagated quantity integrates over a
layered column and one layer carries no vertical structure. Horizons whose
recorded top and bottom depths leave them no thickness cannot contribute to that
integral and are dropped as well, which reduces the 992 to the 989 that build a
column; 26 horizons have no thickness and one inverts, 27 in all across 5
profiles. The single-layer rule alone costs
11 profiles. Sand content has a median of 92.2% (interquartile range 80.2 to
96.2). Layer-scale results are reported for the 4,077 layers containing at least
85% sand, which is the sand content at which the USDA sand class begins (Soil
Science Division Staff, 2017) rather than a value chosen here. The full class
definition
adds a condition on silt and clay, so this criterion also admits some loamy
sands; applying the complete definition leaves the layer-scale result unchanged
(Section 3.1, Supplementary Table S2). Profile-scale results are reported for the
578 profiles in which at least 70% of measured layers meet the sand criterion,
referred to below as the eligible population. A profile criterion is required
because the propagated quantity integrates over the whole profile, so a single
loamy layer within the drained column would govern the result. Unlike the sand
content, the 70% fraction has no external basis; it is therefore swept rather
than defended, and Section 3.8 reports the result across 19 definitions of the
evaluated population. Fig. 1 shows the profiles, the spodic horizons within them,
and the textural range of the archive.

![](/Users/rodrigues.h/Documents/florida-drainage-modeling/manuscript/build_vzj/embed_studyarea_map.png){width=100%}

**Fig. 1.** The evaluated population. (a) The 1,003 Florida profiles carrying a
complete measured retention curve, with the 578 eligible profiles marked; the
inset locates the state. (b) Share of profiles in which a spodic Bh horizon was
described in the field, counted in 0.5° cells and shown only where at least five
profiles fall in a cell; filled symbols are profiles with a described Bh and
crosses are profiles without one. Occurrence is concentrated in the peninsular
flatwoods: the share is 0.15 in the panhandle against 0.34 in the peninsula, a
difference that is present in the profile counts before any cell is drawn and
that survives every cell size and count threshold tested (Supplementary Table
S10). (c) Depth to the top of the shallowest Bh in the 294 profiles that have
one, median 64 cm with a 10th to 90th percentile range of 33 to 142 cm. (d)
Profile median sand content, in six classes.

### 2.2. Products evaluated and their learners

Six products were queried at the coordinate and depth interval of every measured
horizon and converted to canonical units (Table 1). Five supply van Genuchten
parameters or a retention curve directly. The sixth, gSSURGO, does not, and its
curve had to be reconstructed here; it is therefore reported throughout as a
survey-derived comparison rather than on the same footing as the others.

**Table 1.** The six evaluated products, the learner producing each, its inputs,
native resolution, and the number of eligible profiles for which it supplies a
complete parameter set for every layer before screening. Rows run in the order
used throughout: the four products supplying retention parameters and evaluated
as products under test, then the survey-derived comparison, then the in-domain
benchmark.

| Product | Learner | Inputs | Resolution | Profiles |
|---|---|---|---|---|
| POLARIS | Random forest (DSMART-HPC) | environmental covariates, SSURGO | 30 m | 577 |
| ROSETTA 3 | Neural network, 1,000 bootstrap replicas | measured sand, silt, clay (R3H2) | point | 554 |
| SOLUS100 + ROSETTA 3 | Tree ensemble feeding a neural network | covariates to particle size and bulk density, then R3H3 | 100 m | 459 |
| Schaap et al. (2024) | Neural network on machine-learned maps | SoilGrids+ property maps (R3H3) | 100 m, 7 depths | 552 |
| gSSURGO ‡ | Not learned; curve reconstructed here | expert-delineated map unit components | polygon | 309 |
| CoGTF † | Random forest | environmental covariates, global | 1 km | 553 |

† In-domain benchmark, not a product under test: the Florida observations lie
inside its training data. ‡ Survey-derived comparison: gSSURGO supplies no
retention parameters, and its curve was solved here from three anchors. Counts
after screening are in Supplementary Table S1 and in Table 3.

**Artificial neural network ensembles.** ROSETTA 3 (Zhang & Schaap, 2017) is a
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
curve was solved here from the saturated water content together with water contents at
33 and 1500 kPa. No anchor lies between saturation and 336 cm, which is the
interval that determines the release depth, so part of its performance is
attributable to that reconstruction rather than to the survey. It is reported
separately for that reason.

Three points constrain the interpretation. ROSETTA 3 appears in three of the six
arms, so agreement among them is not corroboration by independent evidence. Those
three arms share one pedotransfer model but not one fitted network: the
hierarchy selects its member from the covariates available, and re-querying the
interface and recording the returned model code shows that the standalone arm ran
as R3H2, the particle-size-only member, on 5,883 of 5,951 layers, because measured
bulk density is finite in 0 of 6,008 records. The SOLUS100 arm supplies bulk
density and so ran as R3H3, the member on which the Schaap et al. (2024) maps are
also built (Table 1). What is supplied therefore also fixes which member responds, and
the two cannot be separated in this design. And the
Florida observations lie inside the CoGTF training block, so CoGTF is not treated
as a product under test; it is reported separately as an in-domain benchmark,
and Section 2.5 states what its in-sample result can and cannot establish.

After parameter screening, coverage ranged from 573 of 578 eligible profiles for
POLARIS to 228 for Schaap et al. (Table 3; Supplementary Table S1); before
screening it is given in Table 1. Every comparison is therefore paired within
product against the measurements at the same horizons, and the comparison of
Table 3 is repeated on the profiles common to all six (Section 3.6).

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
because it converts a retention error into a consequence in centimeters of
water-table position. The 1 cm threshold places the target at a reference median
water-table depth of 31.7 cm, inside the range a flatwoods water table occupies
through the year. It is not a universal agronomic criterion, and its influence is
evaluated explicitly in Section 3.7, both by moving the threshold and by
evaluating *V*(*d*) itself at fixed depths.

The quantity on the measured side is derived and not observed. The chain is:
measured water contents at ten heads, linear interpolation in log *h*, assembly
of the layers into a column, hydrostatic integration, and the level set above. We
therefore refer throughout to the **reference** *D*~1~, or to
measurement-derived *D*~1~, and never to an observed *D*~1~. The relation is an
equilibrium construct and therefore an upper bound on what a falling water table
releases in finite time (Duke, 1972; Nachabe, 2002). Applying the identical
construct to measurements and to predictions makes the comparison internally
consistent; it does not make either side a field observation.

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

**Table 2.** The two saturation references. The measurements begin at 3.5 cm
suction; each product defines its own θ~s~ at zero suction. Both references are
computed for every product and every criterion; the clamp is the reporting
default and the alternative is given in full in Supplementary Table S4.

| Reference | What it compares | Advantage | Limitation |
|---|---|---|---|
| Native saturation | the complete product, from its own θ~s~ at *h* = 0 | keeps the product's saturated water content | mixes an error in saturation with an error in curve shape near saturation, where no measurement constrains either |
| Clamped at 3.5 cm | the interval common to the measurements and every product | like-for-like: every side at the same head | does not evaluate error between 0 and 3.5 cm suction |

Moving from the native to the clamped reference shifts *D*~1~ by a paired median
of 2.8 cm for POLARIS, 2.1 cm for gSSURGO, 0.6 cm for Schaap et al., 0.2 cm for
CoGTF and less than 0.1 cm for the two remaining ROSETTA-based arms, the size of
the shift being set by how much a product drains between 0 and 3.5 cm suction.
The sign of every median error, the ordering of every trimmed dispersion ratio
and the ordering of every rank correlation are identical on the two references,
and no product under test reaches a debiased efficiency of zero on either.

### 2.4. Horizon-scale error and its pedological stratification

Horizon-scale error is the bias in water content, prediction minus measurement,
averaged over the 30, 45 and 60 cm heads, the interval a shallow water table traverses. Horizons are
stratified by USDA designation (Soil Survey Staff, 2022).

The spodic comparison is made within profiles, against the eluvial E horizon
immediately above, which controls for site, parent material, climate and
laboratory batch without a statistical model. The measurements place Bh wetter
than its paired E in 91% of profiles, by a median of 0.072 cm^3^ cm^-3^ over
those heads, which is consistent with the greater retention expected from
illuviation of organic matter and aluminium in spodic material. Three quantities are therefore distinguished and
are not interchangeable: whether the product **inverts** that ordering, placing
Bh drier than E; whether it **under-predicts the rise** from E to Bh, which is
the comparison bias~Bh~ < bias~E~ and does not require an inversion; and whether
the Bh **absolute error is larger**, which is a magnitude and depends on the sign
of the product's own bias. Because 6,008 layers come from 1,003 profiles, all
intervals derive from bootstrap resampling of profiles, never of layers. The
physical parameter screen of Section 2.5 is applied here as everywhere else.

### 2.5. Evaluation criteria

**Parameter screening.** Before any integration, each product's parameters were
screened against physical bounds: α between 10^-4^ and 0.5 cm^-1^, *n* > 1,
θ~s~ > θ~r~, and θ~s~ within a possible porosity. The bounds were set on physical
grounds rather than tuned to the outcome. The screen removes 70 divergent gSSURGO
fits, reaching α = 4.09 × 10^10^ cm^-1^, and 1,154 Schaap et al. nodata
sentinels, which carry *n* exactly 1 and which the accompanying status field
reports as valid. An inadmissible parameter set does not produce a large error in
*D*~1~; it does not describe a soil, so any depth computed from it would be
arbitrary rather than merely inaccurate. Counts are in Supplementary Table S1.

Four quantities are then computed across profiles for each product. Notation is
fixed here and used without variation: α, *n*, θ~r~ and θ~s~ are van Genuchten
parameters only; *r* denotes a Pearson correlation and ρ a Spearman rank
correlation; γ denotes the ratio of predicted to reference scale, whereas
γ(*h*), always written with its argument, denotes the semi-variogram in the
spatial-structure paragraphs below.

**Regional agreement.** The difference between median predicted and median
reference *D*~1~ on that product's own profiles. This is a location bias over the
region and carries no information about the error at an individual site.

**Dispersion.** The ratio γ of predicted to reference scale, reported on a
standard deviation trimmed of the extreme 5% at each end. Two further robust
scales and a sweep of the trimming fraction from 0 to 20% are in Supplementary
Table S4; the robust scales rank the products identically, and the ranking is
unchanged for any trimming fraction from 2.5 to 20%.

**Discrimination.** The Spearman rank correlation ρ and the ordinary least
squares slope of predicted on reference values. The correlation addresses whether
a product orders the profiles correctly, which is independent of whether it
spreads them correctly.

**The same three quantities in the metrics of the prior functional evaluations.**
So that the results can be placed beside published work rather than only read on
their own terms, each stage is also reported in the statistics those studies use
(Dhungel et al., 2025; Nasta et al., 2021).

At the parametric stage these are the root mean square error, the mean relative
error MRE = *N*^-1^ Σ(1 − *P*~i~/*O*~i~) × 100 for predictions *P* against
measurements *O*, and the integral mean deviation, which averages the difference
between the measured and the predicted curve over the logarithm of suction:

$$\mathrm{IMD}=\frac{1}{\xi_{u}-\xi_{l}}\int_{\xi_{l}}^{\xi_{u}}
\left[\theta_{\mathrm{obs}}(\xi)-\theta_{\mathrm{pred}}(\xi)\right]\mathrm{d}\xi,
\qquad \xi=\ln h$$

evaluated by the trapezoid rule on the measured heads of each layer and reported
as the median over layers. A positive MRE or a
positive IMD means the product is systematically too dry. IMD is reported over
the full measured span and over the wet end from 3.5 to 100 cm, the interval a
shallow water table traverses.

At the functional stage these are the descriptive block of mean, standard
deviation, range, mean absolute difference, root mean square error and Pearson
correlation, together with the share of each product's sample falling in fixed
depth classes. The class shares carry the same information as the dispersion
ratio without requiring a ratio to be interpreted.

**Spatial structure.** Dispersion as defined above is a marginal property and
says nothing about where the variation is placed. A product consulted as a map is
asked to reproduce spatial structure, which the empirical semi-variogram measures
directly: for values *z* at locations *x* separated by a lag distance *h*, over
the *N*(*h*) pairs falling in each lag class,

$$\gamma(h)=\frac{1}{2N(h)}\sum_{i=1}^{N(h)}
\left[z(x_{i})-z(x_{i}+h)\right]^{2}$$

Each empirical variogram is summarized by the model used in the study this
comparison is drawn from, with a nugget restored and fitted both with one
structure and with two:

$$\gamma(h)=c_{0}+c_{1}\left[1-\exp\!\left(-(h/a_{1})^{1.5}\right)\right]
+c_{2}\left[1-\exp\!\left(-(h/a_{2})^{1.5}\right)\right],\qquad \gamma(0)=0$$

with *c*~2~ = 0 in the single-structure form and *a*~2~ > *a*~1~ otherwise. The
nugget *c*~0~ is the variance left unresolved at the shortest lag sampled, the
sill is *c*~0~ + *c*~1~ + *c*~2~, and the practical range of a component is
√3 *a*. The nested form is adopted only where the corrected Akaike criterion
prefers it by more than two units. Lag classes are uneven and narrow near the
origin, distances are great-circle, and the fitting weights are
*N*(*h*)/γ(*h*)²; Supplementary Table S13 gives those choices and what each of
them changes. Comparing a product's sill with the reference sill asks whether the
prediction carries as much spatial variance as the landscape does.

**From variogram to map.** Each series is then interpolated over Florida by
ordinary kriging on its own fitted model, from the profile locations at which
that series is defined and on one colour scale, which is the comparison the source study makes. Kriging shrinks
toward the local mean in proportion to the nugget, so the spread of a kriged map
is not on its own a merit. What separates a useful map from a merely varying one
is whether it varies in the same places, so the correlation between each kriged
map and the kriged reference map is reported beside it and is the quantity to
read first.

**Why the target is not transformed.** The estimator above squares differences,
so one outlying pair can dominate a lag class, and a skewed target is commonly
transformed before a variogram is estimated. That would be the wrong repair here:
the reference is the one series already close to symmetric, and a logarithm makes
it worse, while the five products under test stay right-skewed after one
(Supplementary Table S13). The heavy tails are handled instead by the robust
estimator of Cressie and Hawkins (1980), which replaces the mean square
difference by

$$\bar{\gamma}(h)=\frac{1}{2}\left[\frac{1}{N(h)}\sum_{i=1}^{N(h)}
\left|z(x_{i})-z(x_{i}+h)\right|^{1/2}\right]^{4}
\Big/\left(0.457+\frac{0.494}{N(h)}+\frac{0.045}{N(h)^{2}}\right)$$

and bounds the influence of any one pair. The robust estimate is the reporting
default.

Supplementary Tables S11 and S12 give both stages in full.

**Utility against a constant.** Debiased Nash-Sutcliffe efficiency, computed
after removing each product's mean offset, so that it answers one question: does
the product carry more information than predicting the population mean at every
site? Zero means it does not.

**The three criteria are linked, and the link sets a ceiling.** For a prediction
from which the mean offset has been removed, the Nash-Sutcliffe efficiency can be
written as a function of the Pearson correlation *r* and the untrimmed
dispersion ratio γ alone. This follows established decompositions of model efficiency (Gupta et al.,
2009; Kling et al., 2012; Murphy, 1988) and is used here as a diagnostic rather
than offered as a result. Maximizing over the affine rescalings available to a
user, which have non-negative slope and therefore γ ≥ 0, gives the largest
efficiency any such rescaling could attain:

$$\mathrm{NSE}_{\mathrm{db}}^{\max} = r^{2}\ \text{if } r \ge 0,
\qquad 0\ \text{if } r < 0 .$$

No choice of dispersion rescues a product whose correlation with the reference is
zero or negative: where *r* < 0 the best available prediction is the population
mean itself, emitting no variation at all. This ceiling is reported per product
in Table 3. The derivation, the calibration condition γ = *r* satisfied by a
conditional-mean predictor, and the per-product diagnostic γ − max(*r*, 0) are
given in Supplementary Text S1. The diagnostic is taken against max(*r*, 0)
rather than against *r* because a negative correlation makes the calibrated
dispersion zero.

Because the ceiling is derived under non-negative slope, the repair was also
tested empirically without it: a free-slope affine model of the reference on the
prediction, fitted out of fold over ten folds formed by mapped soil component.

**Measurement noise, and the role of the in-domain benchmark.** A near-zero
correlation would follow trivially if the reference *D*~1~ were dominated by
measurement noise. Its reliability, estimated by resampling whole
measured-minus-fitted residual curves through the same integrator, is 0.89. The
residuals carry the fit of the van Genuchten model as well as the measurement, so
this is an upper bound on the noise rather than a measurement-error variance, and
it is resampled as complete curves because the residuals are correlated across
heads. Correcting each rank correlation by the classical attenuation multiplier
moves no product under test by more than 0.017 (Supplementary Table S9). That
multiplier is derived for the Pearson coefficient, so on ranks it is read as a
bound on movement rather than as a correction, and it is the conservative choice:
applied to the Pearson coefficients it moves them less. Separately, and for a different purpose, CoGTF reaches
a rank correlation of 0.72 through the same integrator, which bounds what is
attainable on this population. Because its Florida layers lie inside its training
data, that bound establishes only that an ordered prediction is possible here. It
does not validate CoGTF, and it is not the argument that excludes noise.

**Intervals.** Intervals are bootstrap resamples, 2,000 replicates except for the
shape adjustment reported in Section 3.2, which uses 1,000. For quantities
reported at a single target the resampling unit is the profile. For the family of
targets in Section 3.7 it is the mapped soil component, because many profiles
share one, and the band is simultaneous rather than pointwise, so that it covers
all five evaluated targets jointly with 95% probability. The 578 profiles fall in 153 components,
with a median of 2 profiles each and the largest holding 3.3% of the sample.
Construction and multipliers are in Supplementary Table S8.

**Table 3.** The four evaluation criteria for *D*~1~ across eligible profiles,
after parameter screening, on the clamped saturation reference of Table 2. The
columns are the four criteria of Section 2.5 in order: regional agreement,
dispersion, discrimination, and utility against a constant, with the ceiling on
the last. Intervals are 95% bootstrap over profiles, 2,000 replicates.

| Product | Profiles | Median error (cm) | Trimmed γ | Spearman ρ (95% CI) | dbNSE | Ceiling |
|---|---|---|---|---|---|---|
| POLARIS | 573 | −13.8 | 0.12 | 0.03 (−0.05, 0.12) | −0.03 | 0.0005 |
| ROSETTA 3 | 554 | **−2.5** | **0.08** | 0.07 (−0.02, 0.15) | **−0.00** | **0.0017** |
| SOLUS100 + ROSETTA 3 | 459 | −3.6 | 0.10 | 0.00 (−0.10, 0.10) | −0.02 | 0 |
| Schaap et al. | 228 | +4.4 | 0.55 | −0.03 (−0.16, 0.10) | −0.31 | 0.0001 |
| gSSURGO ‡ | 289 | −7.2 | 0.27 | **−0.28 (−0.39, −0.16)** | **−1.20** | 0 |
| CoGTF † | 553 | +0.7 | 0.70 | **0.72 (0.67, 0.77)** | **+0.51** | **0.5110** |

The reference *D*~1~ has a median of 31.7 cm and a 1st to 99th percentile span of
41.6 cm over the 578 eligible profiles. Bold marks the two rank correlations
distinguishable from zero, the ROSETTA 3 combination of best-but-one agreement
with narrowest dispersion, and the efficiencies. The interquartile, median
absolute deviation and untrimmed dispersion ratios, and the same table on the
native reference, are in Supplementary Table S4. † In-domain benchmark, not a
product under test. ‡ Survey-derived comparison whose curve was reconstructed
from three anchors, none in the interval that determines *D*~1~.

### 2.6. Sensitivity analyses

Three sensitivities are reported in the main text because each could change the
reading of the result: the saturation reference (Table 2), the restriction to
profiles common to all products (Section 3.6), and the choice of target and
threshold (Section 3.7). Four further analyses are reported in full in the
supplement and summarized in one paragraph in Section 3.8: a sweep across 19
definitions of the evaluated population, the unrestricted 989-profile run,
demeaning within textural stratum, and the sensitivity of every dispersion ratio
to the robust scale and the trimming fraction. Both stages are additionally
reported in the metrics of the prior functional evaluations (Supplementary
Tables S11 and S12); the semi-variogram comparison testing whether each product
reproduces the spatial structure of the reference is reported in Section 3.5 and
Supplementary Table S13.

The grid on which Fig. 1b is drawn is a display choice rather than a result, and
Supplementary Table S10 sweeps it across nine settings, draws the result in
Supplementary Figure S1, and records what each constant defining the evaluated
population rests on.

### 2.7. Software and reproducibility

All computation is in R 4.6.1 (R Core Team, 2026), using base packages and, for
the Florida outline and the land mask of the kriging grid, the contributed
package maps 3.4.3 (Becker et al., 2025); the platform of record is given with
the code. Every derived quantity has a producing
script, and a record of the population, filters, sampling unit and
interval attaching to each reported number is held with the code. The
Supplemental Material accompanying this article comprises Supplementary Text S1,
Tables S1 to S13 and Figure S1; the code and the derived quantities are in the repository
named in the Data Availability Statement, not in the supplemental files.

## 3. Results

### 3.1. Errors in near-saturated retention are systematic and product-specific

Fig. 2 shows the median difference between each product and the measurements at
the ten standardized heads over the 4,077 layers at 85% sand or more. The
measurements fall steeply between 30 and 60 cm, from a median water content of
0.339 to 0.187 cm^3^ cm^-3^, which is the interval a shallow water table
traverses.

![](/Users/rodrigues.h/Documents/florida-drainage-modeling/manuscript/build_vzj/embed_fig1_retention_bias.png){width=100%}

**Fig. 2.** Water retention and prediction bias over the 4,077 measured layers
containing at least 85% sand, each product on its own layers after the parameter
screen of Section 2.5 (Supplementary Table S2). (a) Median measured water content against matric
suction on a logarithmic abscissa, heavy black with open symbols, with the median
prediction of each product. (b) Median difference, prediction minus measurement,
at each of the ten standardized heads. The shaded band marks 3.5 to 60 cm, the
interval traversed by a shallow water table. Positive values indicate the
prediction is too wet.

Four of the six carry a bias of one sign at every head and two reverse. POLARIS and
gSSURGO are too dry through the steep interval, by 0.088 and 0.080 cm^3^
cm^-3^ at 30 cm, and too wet beyond it, by 0.033 and 0.044 at 100 cm, so their
sign reverses near 60 cm. That combination is consistent with an air-entry region
placed at too low a suction together with an overly shallow slope: the product
drains water the soil still holds, then retains water the soil has released. ROSETTA 3 and SOLUS100 with ROSETTA 3 are too dry throughout, most
severely at 30 to 45 cm. Schaap et al. are too wet throughout, most at 80 to 100
cm. The standalone and SOLUS100-fed ROSETTA 3 arms differ from each other by up
to 0.032 cm^3^ cm^-3^; because supplying SOLUS100 inputs also changes the
hierarchical member (Section 2.2), that difference is not attributable to the
machine-learned inputs alone.

Summarized as an integral mean deviation over the wet end from 3.5 to 100 cm,
four of the six sit too dry across that interval and two too wet: SOLUS100 with
ROSETTA 3 at +0.057 cm^3^ cm^-3^, ROSETTA 3 at +0.048, gSSURGO at +0.035 and
POLARIS at +0.031 against Schaap et al. at −0.044 and CoGTF at −0.018
(Supplementary Table S11). Taken over the full measured span the same statistic
is smaller for all four, and roughly halves for POLARIS and gSSURGO, because the
sign of their bias reverses beyond 60 cm and the two halves partly cancel. The
wet-end value is the one that governs a release depth, and reporting only the
whole-curve value would understate the error in the interval that matters.

Raising the threshold to 92% sand with 6% clay or less, restricting to the USDA
sand class, and excluding compound horizon designations each leave the sign of
every product's bias and the location of its peak unchanged (Supplementary
Table S2). The USDA loamy sand class does move them: its measured curve is far
flatter, falling only from 0.335 to 0.225 cm^3^ cm^-3^ between 30 and 100 cm
against 0.339 to 0.113 in the population at 85% sand or more, and there gSSURGO no longer reverses
sign, CoGTF turns slightly dry beyond 60 cm, and the POLARIS peak bias moves to
45 cm. The patterns reported here are properties of the sandy population and not
of every texture class in the archive.

### 3.2. Every product under-predicts the rise in retention from E to Bh

Within profiles containing both, the measurements rise from E to Bh by a median
of 0.072 cm^3^ cm^-3^ and every product reproduces only part of that rise (Fig.
3). The predicted rise is 0.047 cm^3^ cm^-3^ for ROSETTA 3, which is 64% of the
measured one, and 0.005 to 0.011 for the other five, which is 9 to 15% of the
rise measured on each product's own paired profiles. Counted
per profile, each product under-predicts the rise in 67 to 89% of profiles: 86%
of 279 for POLARIS, 83% of 145 for gSSURGO, 67% of 279 for ROSETTA 3, 81% of 278
for SOLUS100 with ROSETTA 3, 86% of 176 for Schaap et al., and 89% of 269 for
CoGTF.

![](/Users/rodrigues.h/Documents/florida-drainage-modeling/manuscript/build_vzj/embed_fig2_bh_horizon.png){width=100%}

**Fig. 3.** Within-profile comparison of the spodic Bh horizon against the
eluvial E horizon directly above it. Each arrow runs from the median bias at E to
the median bias at Bh for the same product, and the percentage is the share of
paired profiles in which the product under-predicts the measured rise in
retention from E to Bh. Every arrow points down, which means every product falls
further behind the measurement at Bh than at E; it does not mean the product
places Bh drier than E, which happens in 7 to 31% of profiles. For the four
products biased dry the shortfall compounds into a larger absolute error; for the
two biased wet it moves the estimate toward the measurement, which is why
direction and magnitude are reported separately.

Under-predicting a rise is not the same as inverting it, and the products rarely
invert it: they place Bh drier than its own E in 7% of profiles for ROSETTA 3,
13% for gSSURGO, 19% for POLARIS, 23% for CoGTF, 25% for Schaap et al. and 31%
for SOLUS100 with ROSETTA 3. The shortfall is common to all six, including the
in-domain benchmark, which reproduces 15% of the measured rise. It is compatible
with the omission of spodic-horizon properties that texture and bulk density do
not represent, although the responsible mechanism cannot be isolated from the
available data: no product tested carries organic carbon, extractable aluminium
or a quantitative index of spodicity as an input, so the omission cannot be
varied experimentally here.

Whether the shortfall becomes a larger error at Bh depends on the sign of the
product's own bias, and the two must not be conflated. For the four products
already too dry at the E horizon, the shortfall compounds and the Bh error is
larger in 65 to 80% of profiles. For Schaap et al. and CoGTF, which are too wet
at the E horizon, the same shortfall moves the estimate toward the measurement,
and the Bh error is larger in only 36% (95% CI 29 to 43) and 45% (39 to 51) of
profiles.

Adjusting for a non-parametric index of where release occurs along the curve,
computed from the measured points and entered as a covariate, attenuates the Bh
coefficient by 33 to 87% across products. That coefficient contrasts Bh with the
other sandy horizons in a layer-level regression of the signed bias, fitted
across all profiles with the index defined rather than within the paired profiles
above, and its bootstrap interval over profiles still excludes zero in five of
the six. The outcome is the signed bias, consistent with the shortfall reported
above, and not the absolute error.

### 3.3. Horizon error reaches the profile scale through its sign

Within each product, signed net horizon error predicts the sign of the *D*~1~
error across profiles, with Spearman correlations of 0.49 to 0.62 for the five
external products, all *p* < 10^-4^. Mean absolute horizon error is a much weaker
predictor of the absolute *D*~1~ error, at 0.10 to 0.35.

Attributing each product's excess release to depth bands at each profile's own
reference *D*~1~ locates the discrepancy (Supplementary Table S3). At the depth
where the measurements have released 1.0 cm, the 0 to 30 cm interval alone has
already contributed a mean excess of 3.2 cm for POLARIS, 1.9 for SOLUS100 with
ROSETTA 3, 1.7 for gSSURGO and 1.4 for ROSETTA 3, while Schaap et al. and CoGTF
are close to the measurements. The profiles used are those whose
reference *D*~1~ reaches 30 cm, 320 of 578, and by construction they are the
later-releasing ones, so the attribution describes them and is not transferred to
the 258 excluded. A whole-profile mean absolute error
over a fixed depth therefore misrepresents the size of the problem, because it
averages over intervals that had not yet contributed anything before the
operational threshold was reached.

### 3.4. Regional agreement is achieved; dispersion and discrimination are not

Fig. 4 places regional agreement against discrimination, and the one did not
imply the other. The median error spans 18 cm across the six products, while among the
five under test only gSSURGO has a rank correlation distinguishable from zero,
and that one is negative. Table 3 gives the four criteria in full.

![](/Users/rodrigues.h/Documents/florida-drainage-modeling/manuscript/build_vzj/embed_fig3_agreement_vs_discrimination.png){width=100%}

**Fig. 4.** Regional agreement against discrimination for *D*~1~, the water-table
depth releasing 1 cm of water, over the eligible profiles. Symbols are the median
error on the like-for-like saturation reference and the Spearman rank correlation
with the reference values; bars are 95% bootstrap intervals over profiles.
Agreement spans 18 cm across the six products, while among the five under test
only gSSURGO has a rank correlation distinguishable from zero and that one is
negative. In the shaded region a product cannot order sites usefully.

**On regional agreement**, ROSETTA 3 reproduces the reference median *D*~1~ to
within 2.5 cm on its 554 paired profiles, CoGTF to 0.7 cm and SOLUS100 with
ROSETTA 3 to 3.6 cm. POLARIS is 13.8 cm too shallow and gSSURGO 7.2 cm. Judged
only by regional agreement, two of the five under test would appear to perform
well.

**On dispersion**, none of the five under test does. Trimmed standard-deviation
ratios are 0.08 for
ROSETTA 3, 0.10 for SOLUS100 with ROSETTA 3, 0.12 for POLARIS, 0.27 for gSSURGO
and 0.55 for Schaap et al. On the 554 profiles where the measurement and ROSETTA
3 are both defined, the paired 1st to 99th percentile spans are 42.0 cm for the
reference against 4.2 cm predicted, so 98% of those profiles receive a predicted
release depth inside a 4.2 cm window. Every span reported here is computed on the
profiles where the reference and that product are both defined, which is why the
reference span differs slightly among products. Rounded to 0.1 cm, ROSETTA 3
returns 44 distinct values of *D*~1~ across those profiles, with 41% receiving
one of five values, whereas the reference takes 282 distinct values over the 578
eligible profiles, with 5% in the five commonest (Supplementary Table S4).
We report this discretization as observed and do not attribute it to a mechanism.

gSSURGO shows why a standard deviation alone misleads. Its untrimmed ratio of
1.00 would suggest it reproduces the reference variability exactly. Its trimmed
ratio is 0.27, its interquartile ratio 0.19 and its median absolute deviation
ratio 0.18, and its percentile span is 77.5 cm against 41.1 cm on the same
profiles. It has a compressed body and heavy tails, not a reproduced
distribution.

**On discrimination**, no product under test orders the profiles usefully at this
target (Fig. 5). Spearman rank correlations are 0.03 for POLARIS (95% CI −0.05 to
0.12), 0.07 for ROSETTA 3 (−0.02 to 0.15), 0.00 for SOLUS100 with ROSETTA 3
(−0.10 to 0.10) and −0.03 for Schaap et al. (−0.16 to 0.10), none of them
distinguishable from zero. gSSURGO is −0.28 (−0.39 to −0.16), a weak but
detectable inverse association, which is worse than carrying no information.
Fitted slopes are 0.01 or smaller in absolute value for the four, and −0.10 for
gSSURGO.

![](/Users/rodrigues.h/Documents/florida-drainage-modeling/manuscript/build_vzj/embed_fig4_discrimination.png){width=100%}

**Fig. 5.** Predicted against reference *D*~1~, one panel per product, over all
eligible profiles for which that product supplies complete parameters after
screening. Axes are equal, the solid line is 1:1 and the dashed line is the
ordinary least squares fit. Marginal densities show the reference distribution
along the abscissa in grey and the predicted distribution along the ordinate in
the product color; the asymmetry between them is the compression of predicted
variance. CoGTF is framed separately as an in-domain benchmark and gSSURGO as a
survey-derived comparison whose curve was reconstructed from three anchors.

**On whether the product beats a constant at this target**, none of the five under
test does. Debiased
Nash-Sutcliffe efficiency is −0.00 for ROSETTA 3, −0.02 for SOLUS100 with ROSETTA
3, −0.03 for POLARIS, −0.31 for Schaap et al. and −1.20 for gSSURGO. Zero means
the product is worth exactly as much as predicting the population mean at every
site.

The identity of Section 2.5 reproduces every efficiency in Table 3 to within
1.9 × 10^-15^, so the three criteria can be read jointly. The attainable ceiling
is 0.0017 or less for every product under test, and zero for the two whose
Pearson correlations are negative. ROSETTA 3 already sits at its ceiling, so what
limits it is its correlation with the reference rather than a calibration error
the user could repair; the other four fall below their own ceilings because they emit
dispersion their correlations do not justify (Supplementary Text S1).

The in-domain benchmark reaches a rank correlation of 0.72 (0.67 to 0.77) with a
trimmed dispersion ratio of 0.70 and an efficiency of 0.51 on the same reference
values. The target admits an ordered, well-dispersed prediction.

**The same result read as a distribution rather than a ratio.** Sorting each
sample into fixed depth classes makes the compression visible without a statistic
(Supplementary Table S12). The reference distributes across all five classes, at
11.4, 33.2, 37.5, 14.7 and 3.1%. POLARIS places 90.9% of its profiles below 20 cm
and none beyond 40. ROSETTA 3 places 76.4% between 20 and 30 cm and returns no
profile at all below 20 cm or beyond 40 cm, against 29.2% of reference profiles
lying outside that band. SOLUS100 with ROSETTA 3 places 91.7% in the same single
class, and gSSURGO 86.9%. Schaap et al. is displaced rather than narrow, placing
79.8% between 30 and 40 cm. The benchmark is the only prediction whose shape
resembles the reference, at 29.7, 53.5 and 12.8% across the three central
classes. A product that returns one class for nine profiles in ten cannot
separate the fields either side of it, whatever its mean error.

### 3.5. The predictions carry little of the observed spatial variance

A product used as a map is asked to reproduce spatial structure, not only
marginal values, and a semi-variogram tests that directly (Nasta et al., 2021).
Fitted with the model of Section 2.5 over lags to 400 km (Fig. 6), the reference *D*~1~ resolves two
scales: a component of practical range 17 km and a second near 363 km, over a
nugget of 35.65 cm^2^ in a sill of 94.44. The nested form is selected for three of
the seven series. Two are the reference and the in-domain benchmark, which resolves
nearly the same two scales, 16 km and 366 km, over a nugget of only 7% of its sill;
the third is SOLUS100 with ROSETTA 3, at 9 and 313 km. The other four products
under test are each fitted by a single structure: they have nothing to nest.

![](/Users/rodrigues.h/Documents/florida-drainage-modeling/manuscript/build_vzj/embed_variograms.png){width=100%}

**Fig. 6.** Semi-variograms of the water-release depth *D*~1~ over lags to
400 km, on great-circle distances, with lag classes narrow near the origin
because 1,038 pairs lie closer than 10 km. (a) All seven fitted models on one
axis, which is how the sills are compared. (b) to (h) Each series on its own
axis, which is how the nugget and the ranges are read, with (i) a note on how to
read them; a series with a sill of
0.5 cm^2^ drawn on an axis reaching 94 is a flat line whatever its structure.
Symbols are the robust empirical variogram, the solid line the fitted model, the
dashed line the nugget, the dotted line the sill and the vertical lines the
practical ranges. Colours, line types and symbols are those used throughout. The
reference and the in-domain benchmark are two of the three series for which the
corrected Akaike criterion selects a nested model, and both resolve the same two
scales, near 17 km and near 365 km.

No product under test approaches the reference sill. It is 0.5% of it for
ROSETTA 3, 1.0% for SOLUS100 with ROSETTA 3, 1.6% for POLARIS, 12.1% for gSSURGO
and 20.8% for Schaap et al., against 54.9% for the benchmark. The spatial
statement and the marginal statement agree: a prediction that does not vary
cannot vary in the right places.

**The maps make the distinction that the sills cannot.** Interpolated over the
state by ordinary kriging on their own variograms (Fig. 7), the
five products divide into two failures rather than one. POLARIS, ROSETTA 3 and
SOLUS100 with ROSETTA 3 return maps whose standard deviation is 9 to 14% of the
reference map's: they are close to uniform across Florida. gSSURGO returns a map
carrying 103% of the reference variation and Schaap et al. 67%, and neither is an
improvement, because both correlate negatively with the kriged reference map, at
-0.22 and -0.23. Every product under test correlates negatively, from -0.16 to
-0.30. The benchmark reaches +0.82. A map that varies in the wrong places is
worse than a flat one for a user choosing between two fields, because it
substitutes confident misdirection for an honest absence of information.

![](/Users/rodrigues.h/Documents/florida-drainage-modeling/manuscript/build_vzj/embed_kriged_maps.png){width=100%}

**Fig. 7.** Ordinary kriging of the water-release depth over Florida, each series
interpolated on its own fitted variogram from the locations where that series is
defined, 578 for the reference and 228 to 573 for the products, on one colour
scale, with 40 neighbours per system on a 0.10° grid. Beneath each
panel are the standard deviation of the map and its correlation with the kriged
reference map, in red where that correlation is negative, and panel (h) is a note
on how to read them. Three products return
maps that are close to uniform across the state; two, gSSURGO and Schaap et al.,
return maps that vary, at 103 and 67% of the reference map's spread, and disagree
with it. The reference map is itself smooth
because the reference carries 38% of its variance in the nugget, so part of the
structure in the release depth lies below the shortest lag this sampling
resolves. The correlation is the quantity to read first: kriging shrinks toward
the local mean in proportion to the nugget, so map spread alone rewards a small
nugget rather than a useful map.

Two cautions belong with these maps. The reference itself carries 38% of its
variance in the nugget, so part of the structure in the release depth lies below
the shortest lag this sampling resolves and even the reference map is smooth.
And fitted with a single structure rather than two, the reference would read as
48% nugget, because a seventh of what one structure calls nugget is the 17 km
component; the nested form is reported for that reason.

### 3.6. The result holds on the profiles common to all products

Coverage differs among products by a factor of 2.5, so the comparison in Table 3
rests on six different samples. Repeating it on the 78 profiles for which every
product supplies a complete parameter set after screening removes that difference
entirely (Table 4). The ordering of the six products by dispersion is unchanged,
no product under test exceeds a trimmed dispersion ratio of 0.54, none reaches a
positive efficiency, and the benchmark retains ρ = 0.72 (0.57 to 0.83). Regional
agreement improves on this subset for ROSETTA 3, to 0.6 cm, and for SOLUS100 with
ROSETTA 3, to 0.6 cm, which sharpens rather than weakens the contrast: those two
products then agree with the reference median almost exactly and still order the
profiles no better than chance.

**Table 4.** The same criteria on the 78 profiles for which every product supplies
a complete parameter set after screening, so that all six are evaluated on one
sample. The reference *D*~1~ on this subset has a median of 29.1 cm and a 1st to
99th percentile span of 34.7 cm. Columns are as in Table 3.

| Product | Median error (cm) | Trimmed γ | Spearman ρ (95% CI) | dbNSE |
|---|---|---|---|---|
| POLARIS | −10.8 | 0.14 | **−0.31 (−0.49, −0.11)** | −0.13 |
| ROSETTA 3 | +0.6 | 0.09 | 0.03 (−0.21, 0.25) | −0.00 |
| SOLUS100 + ROSETTA 3 | −0.6 | 0.13 | −0.06 (−0.29, 0.17) | −0.03 |
| Schaap et al. | +6.6 | 0.54 | −0.02 (−0.26, 0.21) | −0.27 |
| gSSURGO ‡ | −3.9 | 0.49 | **−0.37 (−0.53, −0.17)** | −0.68 |
| CoGTF † | +1.9 | 0.74 | **0.72 (0.57, 0.83)** | **+0.48** |

The dispersion and efficiency conclusions of Section 3.4 hold unchanged: no
product under test exceeds a trimmed dispersion ratio of 0.54 or reaches a
positive efficiency, and the ordering by dispersion is the same. The one result
that does change, POLARIS, is treated in Section 3.6. † In-domain benchmark.
‡ Survey-derived comparison.

One result does change. On its own 573 profiles POLARIS has a rank correlation of
0.03 that is not distinguishable from zero; on the common set it is −0.31 (−0.49
to −0.11), so two products, not one, carry a detectable inverse association here.
The common set is about one seventh of the size and is drawn toward profiles that every
product can parameterize, so we report the change without treating either
estimate as superseding the other. It does not affect the dispersion or
efficiency conclusions, and it does not soften the discrimination conclusion. The
common set is reported as a confirmation and not as the primary result, because
restricting to it discards 86% of the data.

### 3.7. The result depends on the target, and the dependence has a cause

*D*~1~ fixes both arguments of *V*(*d*): the released volume at 1 cm and the
level set that inverts it. Both were varied.

**Varying the target depth.** Evaluating the drained volume at
water-table depths of 30, 60, 90 and 120 cm shows the correlations rising with
depth for the texture-driven products (Fig. 8, Supplementary Table S5): the Spearman coefficient of ROSETTA 3
rises from 0.07 at *D*~1~ to 0.51 at *V*(120), POLARIS from 0.03 to 0.19 and
SOLUS100 with ROSETTA 3 from 0.00 to 0.31. gSSURGO rises from −0.28 to 0.22 and
the in-domain benchmark is high and flat, at 0.70 to 0.80, which is what a
prediction already carrying the site information looks like across a family of
related targets. A simultaneous component-clustered band over the five targets
leaves the rise significant for ROSETTA 3, SOLUS100 with ROSETTA 3 and gSSURGO. The rise is
inherited from the deep increments: over non-overlapping intervals ROSETTA 3
goes from 0.03 for 0 to 30 cm to 0.55 for 90 to 120 cm, and in the upper 30 cm no
product under test has skill at any target while the benchmark holds 0.70.

![](/Users/rodrigues.h/Documents/florida-drainage-modeling/manuscript/build_vzj/embed_fig5_target_family.png){width=100%}

**Fig. 8.** Correlation with the reference values for the drained volume taken at
four water-table depths. (a) Spearman rank correlation as computed. (b) Pearson
correlation after partialling out depth-weighted measured sand and clay over 0 to
120 cm together with maximum measured depth; the control is linear, so the
partial is taken on the Pearson scale and the two panels are not the same
statistic. The shaded band is where a correlation cannot order sites usefully. The
texture-driven products rise with depth in (a) and return to the band in (b),
while the in-domain benchmark is unaffected.

**Varying the release threshold.** Repeating the evaluation at release
thresholds of 0.5, 2 and 5 cm moves the reference median from 23.2 cm to 41.3 and
58.0 cm and reproduces the same pattern (Supplementary Table S6). At 0.5 cm every
conclusion stated for *D*~1~ holds. At 2 cm they hold except that ROSETTA 3
reaches a rank correlation of 0.19, with an interval excluding zero, and an
efficiency of 0.03. At 5 cm it reaches ρ = 0.32 and 0.08. That is the same rise
the depth family shows, arriving by the same route, because a 5 cm release
requires a median water-table depth of 58 cm and the deeper target is the one
being scored. So that the four thresholds can be read against one another, each
product is followed on one fixed set of profiles, those for which its *D*~q~ is
defined inside the measured column at all four; that costs 5 to 12 profiles per
product against the sample at *D*~1~ alone.

**A texture-adjusted control identifies what rises.** Partialling out
depth-weighted measured sand and clay over 0 to 120 cm, together with maximum
measured depth, collapses the Pearson correlation of ROSETTA 3 from 0.498 to
0.008 at *V*(120) and from 0.292 to 0.094 at *D*~5~, and that of SOLUS100 with
ROSETTA 3 from 0.303 to −0.009 and from 0.124 to 0.002. The in-domain benchmark
is essentially unaffected on both families. Over the same range the correlation
attainable from measured texture alone rises from *r* = 0.16 to 0.51 across the
depth family and from 0.16 to 0.33 across the threshold family.

The apparent improvement as the target deepens largely reflects the increasing
predictability of the target from measured texture rather than an increase in
product-specific information. The target becomes
increasingly predictable from measured texture as it deepens, and for the two
arms whose correlation the control removes, most of the recoverable between-site
information is associated with that textural component: ROSETTA 3 captures 25% of
the texture ceiling at *D*~1~ and 97% of it at *V*(120). For POLARIS, Schaap et
al. and gSSURGO a partial correlation of 0.07 to 0.13 survives at *V*(120), which
is small but not zero, so the statement is about how little is left rather than
about there being nothing.

Cross-validated recalibration reaches the same conclusion without the algebra of
Section 2.5 (Supplementary Table S8). Fitting a free-slope affine recalibration
out of fold, at *D*~1~ no product under test reaches zero, the best being ROSETTA
3 at −0.005, while the benchmark reaches 0.501. Results at *V*(120) differ and are
also reported: a recalibrated ROSETTA 3 reaches 0.234, so at that target a user
could extract usable skill by fitting a local correction. The texture control
identifies that skill as the measured-texture component, which is also available
from a particle-size measurement at the site.

### 3.8. Remaining sensitivities

**The population restriction does not compress predictions mechanically.** A
sweep across 19 definitions of the evaluated population holds the benchmark's
trimmed dispersion ratio between 0.70 and 0.73 and its rank correlation between
0.72 and 0.75 at every setting, including no filter at all, while ROSETTA 3 falls
from 0.40 to 0.06 and from 0.21 to 0.04 over the same range (Fig. 9,
Supplementary Table S7). A texture-only prediction does narrow as the textural
range narrows; what the sweep establishes is that this is a property of the
covariate set, since a product not driven by texture is unaffected by the same
restriction. The sample changes with the setting by construction, from 989
profiles to 312.

![](/Users/rodrigues.h/Documents/florida-drainage-modeling/manuscript/build_vzj/embed_fig6_filter_sweep.png){width=100%}

**Fig. 9.** Trimmed dispersion ratio against the sand threshold defining the
evaluated population, for the unfiltered population and for each threshold at the
70% layer fraction used in the main text; the full sweep of 19 settings is in
Supplementary Table S7. A texture-driven prediction narrows as the textural range
narrows; the benchmark, predicting from environmental covariates, is unaffected by
the same restriction and holds 0.70 to 0.73 across all 19 settings including no
filter at all.

**Relaxing the filter buys spread, and for four of the five products it buys no
skill.** On the unrestricted population ROSETTA 3's trimmed dispersion ratio rises
from 0.08 to 0.40 while its root-mean-square error rises from 9.6 to 12.9 cm and
its efficiency falls from −0.00 to −0.09, on the 915 profiles it covers there. The
exception is POLARIS, whose efficiency crosses from −0.03 to +0.01 and whose rank
correlation rises from 0.03 to 0.11 once the restriction is lifted. We report it
as an exception rather than absorb it: on the wider population POLARIS is
marginally better than a constant, and on the evaluated population it is not.

**The pooled rank correlation that de-restriction appears to recover is a
between-stratum artefact.** Reference median *D*~1~ is 31.7 cm inside the eligible
stratum and 37.5 cm outside it (Wilcoxon *p* = 2.0 × 10^-15^), and ROSETTA 3's
pooled Spearman of 0.21 falls to 0.08 on demeaning within stratum, to 0.01 within
sand decile, and to −0.08 on partialling out profile sand, while CoGTF holds 0.73,
0.71, 0.73 and 0.72 under the identical operations.

**The dispersion result does not depend on the robust scale or the trimming
fraction.** The interquartile and median absolute deviation ratios rank the six
products identically to the trimmed ratio, at a Spearman coefficient of 1.00 in
all three pairings, and the ranking is unchanged for any trimming fraction from
2.5 to 20% (Supplementary Table S4).

## 4. Discussion

### 4.1. A product can agree in the regional median and fail as a map

A squared-error criterion can favor a prediction shrunk toward the conditional
mean wherever the covariates carry little discriminating information, so an
acceptable aggregate error does not on its own establish that between-site
information has been preserved. ROSETTA 3 is the clean demonstration: a median error of
2.5 cm on a quantity whose reference values span 42.0 cm on the same profiles
would be reported as a good result by a validation that stopped at aggregate
error, while its rank
correlation with those values is 0.07 and its efficiency against a constant is
−0.00. The three criteria correspond to three different uses. Agreement in
regional central tendency supports a statement about the regional median, but it
does not by itself validate aggregation through a nonlinear hydrologic model. A
product that also reproduces dispersion supports a distributional statement, such
as the fraction of a region expected to drain within a given depth. Preservation
of ordering is necessary whenever the decision requires ranking locations against
one another.

That third use is what these products are usually consulted for. Drain spacing
and depth are chosen for a field, not for a region. An irrigation scheduler
decides which block to water first. A trafficability assessment ranks parcels
after rain. Each requires knowing that this site differs from that one, and no
product under test orders the profiles usefully at the shallow targets.
Three of the five, POLARIS and the two ROSETTA-based arms, return a release depth
within a few centimeters of the same value for nearly every field in the
population; the other two emit a wider spread that carries no detectable
association with the reference for Schaap et al. and a weak inverse association
for gSSURGO. An aggregate error statistic would not have separated these cases,
because a prediction collapsed toward the mean can still return an acceptable
aggregate error.

**The map is where the failure becomes visible, and it has two forms.**
Section 3.4 separates the products by dispersion, and on that criterion alone the
five fall on a spectrum from a ratio of 0.08 to 0.55. Kriged over the state and
put side by side (Fig. 7), they separate instead into two distinct failures, and
the distinction matters for what a user should do with each. POLARIS, ROSETTA 3
and SOLUS100 with ROSETTA 3 return maps whose standard deviation is an eleventh to a
seventh of the reference map's: they are close to a single colour across Florida,
and a reader can see at once that they carry no site information. gSSURGO and
Schaap et al. return maps that vary, at 103 and 67% of the reference map's spread,
and that variation is the more dangerous of the two outcomes, because it looks
like information. Every product under test correlates negatively with the kriged
reference map, from -0.16 to -0.30, so the variation gSSURGO and Schaap et al.
display is not weak agreement but mild disagreement.

The practical consequence is asymmetric. A near-uniform map advertises its own
uselessness: nobody allocates drain spacing from a constant. A map that varies in
the wrong places does not, and it will be used, because it looks exactly like a
map that carries information. The benchmark shows that the mapping step does not
by itself produce variation in the wrong places: fitted and kriged by the same
procedure and drawn on the same colour scale, it reaches +0.82.

These are comparisons between two reconstructed surfaces and not independent
measures of map accuracy. Both pass through the same irregular sampling, the same
variogram estimation and the same smoothing, so the correlation describes how far
two interpolated patterns agree rather than how accurate either one is.

The variograms behind those maps say the same thing about structure rather than
about values (Fig. 6). The reference resolves two spatial scales, near 17 km and
near 365 km, and so does the benchmark. Of the five products under test, four
are fitted by a single structure, and for POLARIS even that runs to the longest
lag fitted, which is what an essentially flat variogram looks like when a model
is fitted to it; the fifth, SOLUS100 with ROSETTA 3, is nested, at 9 and 313 km,
in a sill that is 1.0% of the reference. A product cannot place variation correctly at
a scale it does not represent at all.

**The phenomenon has been seen before and read as a virtue.** Evaluating four
pedotransfer functions through a Richards-based model on a European transect,
Nasta et al. (2021) found ROSETTA the most precise of the four in simulated water
storage and attributed that precision to the same mechanism reported here: the
method was, in their words, somewhat unable to reflect the large parametric
variability of their dataset. They measured the quantity and named it precision.
The present results argue that when a product is consulted to distinguish one
site from another, the same quantity is a defect rather than a merit, and needs a
criterion of its own rather than an aside. They also report skill deteriorating
from the parametric to the functional stage; the deterioration appears here as
well, and a threshold crossing gives it a direct route, since a bias in the
retention curve becomes a bias in the depth at which the threshold is crossed.

The recommendation is not to abandon these products. It is to use them for the
statements their evaluated properties support, and to treat a site-specific
allocation derived from any of the five under test, at the shallow targets, as no
better informed than one derived from the regional mean.

### 4.2. The covariate set, and the limits of what the data isolate

The results do not support machine learning or squared-error fitting alone as a
sufficient explanation for the compression. CoGTF is also a squared-error tree
ensemble, and across the 19 population definitions tested it holds a trimmed
dispersion ratio between 0.70 and 0.73 and a rank correlation between 0.72 and
0.75. If squared-error training or ensemble averaging were sufficient to produce
the collapse, it would appear there too. The comparison is between products and
not within one, so it refutes sufficiency and does not identify a cause.

A second argument holds the learner exactly fixed. Three of the six arms are the
same ROSETTA 3 pedotransfer model and differ in what is supplied to it: measured
particle size fractions, SOLUS100 predictions of particle size and bulk density,
or the SoilGrids+ maps of Ramcharan et al. (2018). Their trimmed dispersion ratios differ
by a factor of seven, from 0.08 to 0.55, and their retention biases at 60 cm span
0.19 cm^3^ cm^-3^, of which 0.03 separates the arm fed measured particle size
fractions from the arm fed SOLUS100 predictions of particle size and bulk density. One
pedotransfer model, three covariate sets, three outcomes. This comparison is
immune to the objection that the in-domain benchmark is evaluated in sample,
because no benchmark enters it.

The results therefore do not support the class of learner alone as an
explanation for the loss of between-site information: differences in what is
supplied to the models appear to matter. That statement is deliberately weaker
than a demonstration. The three ROSETTA arms
share a pedotransfer model but not a fitted hierarchical member, a training
domain, a spatial support, an input map or a depth-aggregation rule, and the
present design cannot separate those from the covariate set itself. The pedological reading in Section 3.2 is subject to the
same limit: the consistent shortfall at Bh is compatible with the omission of
spodic-horizon properties not represented by texture and bulk density, but no
product tested carries organic carbon or extractable aluminium, so the omission
could not be varied and the mechanism was not tested.

What the data do establish about repair is narrower and firmer. At *D*~1~ the
ceiling for the five products under test lies between 0 and 0.0017, and one of
them, ROSETTA 3, already sits at its ceiling. Because that ceiling is derived under non-negative slope,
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
   whether the product, as issued, is worth more than predicting that mean at
   every site.

These are diagnostics and not objectives. Where a product's dispersion already
matches or exceeds what its correlation justifies, which is the case for every
product under test, raising the dispersion ratio further by rescaling or by
conditional simulation lowers the efficiency, and a product tuned to any one of
the three could misrepresent the other two. The percentile span is the least
stable of the four spread statistics reported here, with a bootstrap standard
error roughly twice as large relative to its value, and should accompany rather
than replace them.

### 4.4. Limitations

**The reference is laboratory retention, not field behavior.** Determinations on
small or repacked cores are known to misstate near-saturated behavior in
structured field soils (Fatichi et al., 2020; Lehmann et al., 2020), and *D*~1~
as computed is an equilibrium quantity describing the drying branch only. No
field validation was performed and none is claimed: the state monitoring network
was screened and 2 of 68 candidate wells met the geometric and land-cover
criteria, none on a Spodosol.

**The Bh contrast carries a depth confound.** The Bh horizon lies below its
paired E by construction, so horizon identity and depth are not separable in this
design, and sampling disturbance may differ systematically between a loose
eluvial horizon and a coherent illuvial one.

**The reference is largely unresolvable by soil class.** The intraclass
correlation of the reference *D*~1~ by mapped soil series is 0.16 over 525
profiles in 100 series, while the same labels resolve profile sand content at
0.59. Only 14% of the within-series variance is attributable to error in
determining the reference, so the variation is real pedon-to-pedon behavior that
a series label does not capture. Stripping within-series variation from both
sides still leaves a between-series dispersion ratio of 0.11 for ROSETTA 3
(Supplementary Table S9).

**The gSSURGO result is a property of a reconstructed curve.** Its three anchors
leave the interval that determines *D*~1~ unconstrained. The reconstruction
consumes survey-supplied water contents, so it cannot be separated from the
survey entirely; what can be said is that part of the performance is attributable
to the reconstruction rather than to the survey. The screening of that product
and of Schaap et al. is in Section 2.5 and Supplementary Table S1.

**The evaluation covers six products, one physiographic setting and one class of
target.** Whether these learners discriminate better for other soil properties or
at coarser aggregation is untested, and Section 3.7 shows that conclusions stated
at a shallow target do not transfer unchanged to a deeper one. What is
established is that regional agreement did not imply discrimination here, which
is sufficient to show that the two must be evaluated separately.

**The domain of validity, stated once.** The conclusions above hold for
laboratory retention determinations made between 1988 and 1990 whose individual
methods are not recoverable; for a reference release depth derived under
hydrostatic equilibrium rather than observed in the field; over an interval whose
wettest 3.5 cm of suction no measurement constrains; on Florida profiles in which
at least 70% of layers carry at least 85% sand; against products whose coverage of
those profiles differs by a factor of 2.5, so that Table 3 rests on six samples
and Table 4 on one; with CoGTF evaluated inside its own training block and
therefore serving as an attainability bound rather than as a validated product;
and at shallow targets, since a recalibrated ROSETTA 3 reaches +0.23 at *V*(120).
They should not be transferred to other soils, other targets, or other products
without repeating the evaluation.

## 5. Conclusions

Six published soil hydraulic products, five of them machine-learning models, were
evaluated against 6,008 measured Florida water-retention curves and propagated to
the water-table depth releasing 1 cm of water on 578 sandy profiles.

Regional agreement, dispersion and discrimination separated. Two of the five
products under test reproduced the reference median release depth to within 3.6
cm, and one placed
98% of profiles inside a 4.2 cm window where the reference values spanned 42.0 cm
on the same profiles. Of the five products under test none preserved the
reference dispersion, none preserved the ordering among profiles, and at this
target none beat a constant prediction of the mean. No affine rescaling could have repaired this,
and out-of-fold recalibration did not. The conclusions hold on the profiles
common to all products and on both saturation references; across the release
thresholds they hold unchanged at 0.5 cm; at 2 cm ROSETTA 3 marginally exceeds
a constant prediction, with an efficiency of 0.03 while its rank correlation
remains 0.19, and at 5 cm it reaches a rank correlation of 0.32 and an
efficiency of 0.08. Section 3.7 traces this target dependence largely to
measured texture.

The result is a property of the target as much as of the products. Correlation
with the reference rises as the target deepens, but partialling out measured
texture removes most of it for the texture-driven arms while leaving the in-domain
benchmark unaffected: what is recoverable at depth is largely the textural
component, and no product under test has skill in the upper 30 cm. The results do
not support the class of learner alone as an explanation, since three arms share
one pedotransfer model and differ sevenfold in dispersion, but the design cannot
separate the covariate set from the training domain, the spatial support or the
hierarchical member each arm invokes.

Regional agreement, dispersion and discrimination are separable properties of a
learned spatial product. Two of the five products under test have the first and
lack the other two at the shallow targets that matter in these soils, and an
acceptable aggregate error would not on its own have established that
between-site information had been preserved.
Where such products inform site-specific decisions, a robust dispersion ratio, a
rank correlation and an efficiency against a constant should be reported
alongside any error statistic.

## Supplemental Material

Supplemental material accompanies this manuscript. Supplementary Text S1 gives
the derivation of the efficiency identity, the calibration condition and the
per-product diagnostic. Supplementary Figure S1 draws the spodic occurrence of
Figure 1b on nine grids. Supplementary Tables S1 to S13 give the parameter screen
counts per product; the retention bias under five population definitions; the
depth-band attribution of excess release; the two saturation references with the
robust-scale, trimming and discreteness sensitivity in full; the depth family of
targets with its texture control; the release-threshold family with its texture
control; the sweep across 19 population definitions with the unrestricted run and
the stratum demeaning; the component-clustered simultaneous band with the
cross-validated recalibration; the reliability of the reference with its
structure by mapped soil series; what each constant defining the evaluated
population rests on, with the grid of Fig. 1b swept across nine settings; and
both evaluation stages restated in the metrics of the prior functional
evaluations, with the semi-variogram comparison and the coupling between the
stages. The Materials and Methods section is
self-contained; the supplemental material extends the sensitivity analyses rather
than carrying any step required to follow the argument.

## Data Availability Statement

The measured data are the Florida block of the GSHP database (Gupta et al.,
2022a), archived by those authors at https://doi.org/10.5281/zenodo.6640246 under
a Creative Commons Attribution 4.0 license. The harmonized Florida extract used
here, the analysis code, and every derived quantity are held in a repository that
will be made publicly available at
https://github.com/HugoMachadoRodrigues/florida-drainage-modeling on acceptance,
and are available from the corresponding author before then; the GSHP extract is
redistributed there under that license with attribution to its authors. Product
extractions rely on POLARIS v1.0, gSSURGO via Soil Data Access, the ROSETTA 3
interface, SOLUS100, CoGTF and the maps of Schaap et al. (2024). The endpoint of
each, the unit conversion it requires and the rule matching a measured horizon to
its native depth interval are given in `analysis/00_acquire_products.R`. That
script also re-fetches from the endpoints and compares what it retrieves against
the stored values: of the 24 product columns it can check, 19 reproduce exactly
and the remaining five, all of them Schaap columns, reproduce exactly except
on rows where the script rejects an undocumented sentinel that the original
extraction had admitted as a value. Those rows do not survive the parameter
screen of Section 2.5 in either case. gSSURGO is excluded from that comparison
because the survey is reissued annually and would drift by design.
The extraction was performed between 25 and 26 July 2026; no retrieval date was
recorded at the time, so that window is inferred from file timestamps and is
documented as inferred in the same script.

## Author Contributions

**Hugo Rodrigues:** Conceptualization; data curation; formal analysis;
investigation; methodology; software; visualization; writing, original draft;
writing, review and editing. **Golmar Golmohammadi:** Conceptualization; project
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

Becker, R. A., Wilks, A. R., Brownrigg, R., Minka, T. P., & Deckmyn, A. (2025).
*maps: Draw geographical maps* (R package version 3.4.3).
https://CRAN.R-project.org/package=maps

Bliss, C. M., & Comerford, N. B. (2002). Forest harvesting influence on water
table dynamics in a Florida flatwoods landscape. *Soil Science Society of America
Journal*, *66*, 1344–1349.

Bockheim, J. G. (2011). Distribution and genesis of ortstein and placic horizons
in soils of the USA: A review. *Soil Science Society of America Journal*, *75*,
994–1005.

Carlisle, V. W., Sodek, F., Collins, M. E., Hammond, L. C., & Harris, W. G.
(1988–1989). *Characterization data for selected Florida soils* (Soil Science
Research Report Nos. 88-1 and 89-1). University of Florida.

Chaney, N. W., Minasny, B., Herman, J. D., Nauman, T. W., Brungard, C. W.,
Morgan, C. L. S., McBratney, A. B., Wood, E. F., & Yimam, Y. (2019). POLARIS soil
properties: 30-m probabilistic maps of soil properties over the contiguous United
States. *Water Resources Research*, *55*, 2916–2938.

Cressie, N., & Hawkins, D. M. (1980). Robust estimation of the variogram: I.
*Journal of the International Association for Mathematical Geology*, *12*,
115–125.

Dhungel, R., Anderson, R. G., French, A. N., Skaggs, T. H., Wang, G. E., Li, N.,
& Scudiero, E. (2025). Impact of soil heterogeneity on evapotranspiration and
irrigation modeling using POLARIS and SSURGO-based soil hydraulic properties.
*Agricultural Water Management*, *319*, 109806.

Duke, H. R. (1972). Capillary properties of soils: Influence upon specific yield.
*Transactions of the ASAE*, *15*, 688–691.

Fatichi, S., Or, D., Walko, R., Vereecken, H., Young, M. H., Ghezzehei, T. A.,
Hengl, T., Kollet, S., Agam, N., & Avissar, R. (2020). Soil structure is an
important omission in Earth System Models. *Nature Communications*, *11*, 522.

Goovaerts, P. (2001). Geostatistical modelling of uncertainty in soil science.
*Geoderma*, *103*, 3–26.

Gupta, H. V., Kling, H., Yilmaz, K. K., & Martinez, G. F. (2009). Decomposition
of the mean squared error and NSE performance criteria: Implications for
improving hydrological modelling. *Journal of Hydrology*, *377*, 80–91.

Gupta, S., Papritz, A., Lehmann, P., Hengl, T., Bonetti, S., & Or, D. (2022a).
Global soil hydraulic properties dataset based on legacy site observations and
robust parameterization. *Scientific Data*, *9*, 444.
https://doi.org/10.1038/s41597-022-01481-5

Gupta, S., Papritz, A., Lehmann, P., Hengl, T., Bonetti, S., & Or, D. (2022b).
Global mapping of soil water characteristics parameters: Fusing curated data with
machine learning and environmental covariates. *Remote Sensing*, *14*, 1947.

Hernandez, T., Nachabe, M., Ross, M., & Obeysekera, J. (2003). Modeling runoff
from variable source areas in humid, shallow water table environments. *Journal
of the American Water Resources Association*, *39*, 75–85.

Kling, H., Fuchs, M., & Paulin, M. (2012). Runoff conditions in the upper Danube
basin under an ensemble of climate change scenarios. *Journal of Hydrology*,
*424–425*, 264–277.

Lehmann, P., Bickel, S., Wei, Z., & Or, D. (2020). Physical constraints for
improved soil hydraulic parameter estimation by pedotransfer functions. *Water
Resources Research*, *56*, e2019WR025963.

Lipiec, J., Świeboda, R., Chodorowski, J., Turski, M., & Hajnos, M. (2018). Pore
size distribution and stability of ortstein and overlying horizons in podzolic
soils under forest. *Geoderma*, *310*, 138–142.

Mualem, Y. (1976). A new model for predicting the hydraulic conductivity of
unsaturated porous media. *Water Resources Research*, *12*, 513–522.

Murphy, A. H. (1988). Skill scores based on the mean square error and their
relationships to the correlation coefficient. *Monthly Weather Review*, *116*,
2417–2424.

Nachabe, M. H. (2002). Analytical expressions for transient specific yield and
shallow water table drainage. *Water Resources Research*, *38*, 1193.

Nasta, P., Szabó, B., & Romano, N. (2021). Evaluation of pedotransfer functions
for predicting soil hydraulic properties: A voyage from regional to field scales
across Europe. *Journal of Hydrology: Regional Studies*, *37*, 100903.

Nauman, T. W., Kienast-Brown, S., Roecker, S. M., Brungard, C., White, D.,
Philippe, J., & Thompson, J. A. (2024). Soil landscapes of the United States
(SOLUS): Developing predictive soil property maps of the conterminous United
States using hybrid training sets. *Soil Science Society of America Journal*,
*88*, 2046–2065.

Nemes, A., Schaap, M. G., & Wösten, J. H. M. (2003). Functional evaluation of
pedotransfer functions derived from different scales of data collection. *Soil
Science Society of America Journal*, *67*, 1093–1102.

R Core Team. (2026). *R: A language and environment for statistical computing*. R
Foundation for Statistical Computing.

Rabenhorst, M. C., & Hill, R. L. (1993). Strength characteristics of spodic
horizons in soils of the Atlantic Coastal Plain, U.S.A. In A. J. Ringrose-Voase &
G. S. Humphreys (Eds.), *Soil micromorphology: Studies in management and genesis*
(Developments in Soil Science 22, pp. 855–863). Elsevier.

Ramcharan, A., Hengl, T., Nauman, T., Brungard, C., Waltman, S., Wills, S., &
Thompson, J. (2018). Soil property and class maps of the conterminous United
States at 100-meter spatial resolution. *Soil Science Society of America
Journal*, *82*, 186–201.

Romano, N., & Nasta, P. (2016). How effective is bimodal soil hydraulic
characterization? Functional evaluations for predictions of soil water balance.
*European Journal of Soil Science*, *67*, 523–535.

Schaap, M. G., Leij, F. J., & van Genuchten, M. T. (2001). ROSETTA: A computer
program for estimating soil hydraulic parameters with hierarchical pedotransfer
functions. *Journal of Hydrology*, *251*, 163–176.

Schaap, M. G., Zhang, Y., & Rasmussen, C. (2024). Soil hydraulic property maps
for the contiguous United States at 100-m resolution and seven depths: Code
design and preliminary results. *Vadose Zone Journal*, *23*, e20377.

Skaggs, R. W. (1980). *A water management model for artificially drained soils*
(Technical Bulletin No. 267). North Carolina Agricultural Research Service.

Sodek, F., Carlisle, V. W., Collins, M. E., Hammond, L. C., & Harris, W. G.
(1990). *Characterization data for selected Florida soils* (Soil Science Research
Report No. 90-1). University of Florida.

Soil Science Division Staff. (2017). *Soil survey manual* (C. Ditzler, K.
Scheffe, & H. C. Monger, Eds.; USDA Handbook No. 18). U.S. Department of
Agriculture.

Soil Survey Staff. (2022). *Keys to soil taxonomy* (13th ed.). USDA Natural
Resources Conservation Service.

Soil Survey Staff. (n.d.). *Gridded Soil Survey Geographic (gSSURGO) database for
the conterminous United States*. USDA Natural Resources Conservation Service.

van Genuchten, M. T. (1980). A closed-form equation for predicting the hydraulic
conductivity of unsaturated soils. *Soil Science Society of America Journal*,
*44*, 892–898.

Van Looy, K., Bouma, J., Herbst, M., Koestel, J., Minasny, B., Mishra, U.,
Montzka, C., Nemes, A., Pachepsky, Y. A., Padarian, J., Schaap, M. G., Tóth, B.,
Verhoef, A., Vanderborght, J., van der Ploeg, M. J., Weihermüller, L., Zacharias,
S., Zhang, Y., & Vereecken, H. (2017). Pedotransfer functions in Earth system
science: Challenges and perspectives. *Reviews of Geophysics*, *55*, 1199–1256.

Vereecken, H., Diels, J., van Orshoven, J., Feyen, J., & Bouma, J. (1992).
Functional evaluation of pedotransfer functions for the estimation of soil
hydraulic properties. *Soil Science Society of America Journal*, *56*, 1371–1378.

Vereecken, H., Weynants, M., Javaux, M., Pachepsky, Y., Schaap, M. G., & van
Genuchten, M. T. (2010). Using pedotransfer functions to estimate the van
Genuchten-Mualem soil hydraulic properties: A review. *Vadose Zone Journal*, *9*,
795–820.

Weber, T. K. D., Weihermüller, L., Nemes, A., Bechtold, M., Degré, A.,
Diamantopoulos, E., Fatichi, S., Filipović, V., Gupta, S., Hohenbrink, T. L.,
Hirmas, D. R., Jackisch, C., de Jong van Lier, Q., Koestel, J., Lehmann, P.,
Marthews, T. R., Minasny, B., Pagel, H., van der Ploeg, M., & Vereecken, H.
(2024). Hydro-pedotransfer functions: A roadmap for future development.
*Hydrology and Earth System Sciences*, *28*, 3391–3433.

Xiao, X., Xu, X., & Huang, G. (2022). Analytical expressions of drainable and
fillable porosity for layered soils under shallow groundwater environments.
*Water Resources Research*, *58*, e2021WR030682.

Zakizadeh Abkenar, F., & Rasoulzadeh, A. (2019). Functional evaluation of
pedotransfer functions for simulation of soil profile drainage. *Irrigation and
Drainage*, *68*, 573–587.

Zhang, Y., & Schaap, M. G. (2017). Weighted recalibration of the Rosetta
pedotransfer model with improved estimates of hydraulic parameter distributions
and summary statistics (Rosetta3). *Journal of Hydrology*, *547*, 39–53.

---


---


---

