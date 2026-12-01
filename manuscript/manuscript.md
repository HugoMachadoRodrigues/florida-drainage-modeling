# Evaluation of four soil hydraulic products and two comparisons against water-release depth in Florida sands

Hugo Rodrigues, Golmar Golmohammadi\*, Kourosh Mohammadi

Range Cattle Research and Education Center, Institute of Food and Agricultural
Sciences, University of Florida, 3401 Experiment Station, Ona, FL 33865, USA
(H. Rodrigues, G. Golmohammadi); PLANET Engineering Inc., Mississauga, ON,
Canada (K. Mohammadi)

\* Corresponding author. E-mail address: g.golmohammadi@ufl.edu (G. Golmohammadi).
H. Rodrigues: rodrigues.h@ufl.edu; K. Mohammadi: kourosh.mohammadi@planeteng.ca

## Abbreviations

CI, confidence interval; CoGTF, covariate-based geotransfer function; *D*~1~, water-table depth releasing
1 cm of water; dbNSE, debiased Nash-Sutcliffe efficiency; GSHP, Global Soil
Hydraulic Properties database; gSSURGO, Gridded Soil Survey Geographic database;
ICC, intraclass correlation; IMD, integral mean deviation; IQR, interquartile
range; MAD, median absolute deviation; MAE, mean absolute error; MRE, mean
relative error; RMSE, root mean square error; SD, standard deviation; SE, standard error; SOLUS100,
Soil Landscapes of the United States at 100 m; USDA, United States Department of
Agriculture.

## 1. Introduction

In the flatwoods of Florida the water table is shallow and seasonally dynamic
(Bliss & Comerford, 2002; Hernandez et al., 2003), and drainage design,
water-table management and trafficability are all set against how much water a
sandy profile releases as the water table falls. The operationally relevant
quantity is therefore not how much water a profile holds but the water-table
depth at which it has released a given amount. Under hydrostatic equilibrium the
suction at any height above the water table equals that height, so this depth is
governed by the wet end of the retention curve, between saturation and roughly
100 cm of suction, an interval whose wettest part the standardized laboratory
heads sample sparsely: one measured point lies between saturation and 20 cm.

Where retention has not been measured it is taken from soil hydraulic products.
Neural networks map particle size fractions to water-retention parameters
(Schaap et al., 2001; Zhang & Schaap, 2017), random forests disaggregate legacy
soil surveys onto 30 m grids (Chaney et al., 2019), and tree ensembles predict
soil properties from environmental covariates across continents (Gupta et al.,
2022b; Nauman et al., 2024). Those covariates are geospatial layers, many of
which are remotely sensed or derived from remotely sensed data: 30 m elevation
and airborne radiometric estimates of uranium, thorium and potassium for POLARIS
(Chaney et al., 2019); terrain attributes, MODIS and Landsat layers, gridded
climate, land cover, geology and legacy soil maps for the SoilGrids+ maps of
Ramcharan et al. (2018), on which the Schaap et al. product is built; terrain, climate, vegetation and soil
covariates at 1 km for CoGTF, the covariate-based geotransfer functions (Gupta et al., 2022b); and environmental covariate
stacks joined to soil survey data for SOLUS100, the Soil Landscapes of the United States at 100 m (Nauman et al., 2024). The outputs
feed irrigation scheduling, drainage design, trafficability assessment and
catchment water balance, often as the only available description of the
subsurface (Van Looy et al., 2017; Vereecken et al., 2010; Weber et al., 2024).

Most of these products are maps. They assign one value to a grid cell 30 m to
1 km across, or to a survey polygon, and an evaluation against measured profiles
compares that value with a single pit. Variation from one profile to the next
that a map's covariates do not resolve at its support cannot be reproduced by any
map, so part of any shortfall measured in this way is expected. How large that
part is has to be measured rather than assumed, and that requires a benchmark
tested only on profiles it has not seen.

Florida sands pose a second difficulty. In soils that are almost entirely sand,
near-saturated retention is set largely by the size of the sand grains and by
their packing, which a total sand content does not describe. Many also carry a spodic Bh horizon in which
illuvial organic matter and aluminum bridge the sand grains, altering the
pore-size distribution in a way that particle size and bulk density do not record
(Bockheim, 2011; Lipiec et al., 2018; Rabenhorst & Hill, 1993). Particle size and
bulk density are the inputs of the pedotransfer model on which three of the
products evaluated here are built, and no product tested takes organic carbon,
extractable aluminum or an index of spodicity as an input. Whether the products
reproduce the difference in retention between a Bh horizon and the eluvial E
horizon of the same profile bears directly on the wet end of the curve. The state holds an
unusually deep laboratory archive with which to test it (Carlisle et al., 1988,
1989; Sodek et al., 1990), harmonized in the Global Soil Hydraulic Properties
database (Gupta et al., 2022a).

A common evaluation compares predicted with measured hydraulic properties and
reports an aggregate error statistic: root-mean-square error, mean error, or
coefficient of determination. Functional evaluation, in which parameters are
propagated through the model that will consume them, was proposed three decades
ago (Vereecken et al., 1992) and applied periodically since (Nasta et al., 2021;
Nemes et al., 2003; Romano & Nasta, 2016; Zakizadeh Abkenar & Rasoulzadeh, 2019).
Nasta et al. (2021) ran its two-stage design, parametric then functional, across
three European databases and two functional targets, found that predictive skill
deteriorates from the first stage to the second, and attributed the precision of
ROSETTA in simulated water storage partly to its being "somewhat unable to
reflect large parametric variability" in their data. Where no measurement exists,
products can only be compared with each other (Dhungel et al., 2025). An
aggregate error does not by itself show whether between-site variation has been
preserved, because a predictor fitted under squared error estimates a conditional
mean, which approaches the population mean where its covariates carry little
information. That smoothing is not a defect of the learner: kriging smooths for
the same reason, and where spatial variability is itself the quantity of
interest the accepted remedy is conditional simulation rather than the estimate
(Goovaerts, 2001). The components of established efficiency decompositions
separate the properties involved (Gupta et al., 2009; Kling et al., 2012; Murphy,
1988), and they are reported here under three names: **regional agreement**,
whether the central tendency of the prediction matches that of the reference;
**dispersion**, whether the spread of the predictions matches the reference
spread; and **discrimination**, whether their ordering matches the reference
ordering.

This study defines *D*~1~, the water-table depth at which a profile under
hydrostatic equilibrium has released 1 cm of water, as a shallow-drainage
diagnostic for Florida sands, and propagates four soil hydraulic products to it
against that archive, with a survey-derived and an in-domain comparison. It asks two questions. Do the products reproduce the measured rise in
retention from the E horizon to the Bh horizon of the same profile? And at
*D*~1~, do they reproduce the regional median, the dispersion among profiles and
their ordering, and how much of what they miss could a prediction reach at a
profile it has not seen? Our hypothesis was that agreement in the regional median
would not imply that between-site information had been preserved. The aim is not
to rank the products.

## 2. Materials and methods

### 2.1. Reference measurements and evaluated population

Measured water-retention data were taken from the Florida block of the Global
Soil Hydraulic Properties database (GSHP; Gupta et al., 2022a), which harmonizes
laboratory determinations at standardized pressure heads. The Florida records
originate in the University of Florida soil characterization program (Carlisle
et al., 1988, 1989; Sodek et al., 1990) and substantially predate that
compilation. All are laboratory determinations, and the procedure behind each
individual curve is not recoverable because the method field is unpopulated. In
particular, the records do not state whether the low-suction determinations were
made on intact or on repacked samples, so both possibilities are carried into the
interpretation (Section 4.4).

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
(Section 3.1). Profile-scale results are reported for the
578 profiles in which at least 70% of the measured layers that carry a
particle-size analysis meet the sand criterion, referred to below as the eligible
population; the 28 layers of those profiles without one, 23 of them organic O
horizons, do not enter the fraction. A profile criterion is required
because the propagated quantity integrates over the whole profile, so a single
loamy layer within the drained column would govern the result. Unlike the sand
content, the 70% fraction has no external basis; it is therefore swept rather
than defended, and Section 3.8 reports the result across 19 definitions of the
evaluated population. Because the target is governed by the upper profile, two
stricter criteria were also tested, requiring every layer above 30 cm, or above
60 cm, to carry at least 85% sand, and the profiles with an organic horizon were
excluded in a third test (Section 3.8). Fig. 1 shows the profiles, the spodic horizons within them,
and the textural range of the archive.

### 2.2. Products evaluated and their learners

Six products were queried at the coordinate and depth interval of every measured
horizon and converted to canonical units (Table 1). Five supply van Genuchten
parameters directly, and four of them are the products under test: POLARIS,
ROSETTA 3, SOLUS100 with ROSETTA 3, and the maps of Schaap et al. (2024). The
fifth, CoGTF, was trained on these Florida records; it is reported as an
in-domain comparison, and no conclusion below rests on it. The sixth, gSSURGO, the Gridded Soil Survey Geographic database,
supplies no hydraulic parameters, and its curve had to be reconstructed here; it
is therefore reported throughout as a survey-derived comparison and is not
counted among the products under test.

<!-- place: Table 1 -->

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
as R3H2, the particle-size-only member, on every one of the 5,880 layers for
which it returned parameters, because measured bulk density is finite in 0 of
6,008 records. The SOLUS100 arm supplies bulk
density and so ran as R3H3, the member on which the Schaap et al. (2024) maps are
also built (Table 1). What is supplied therefore also fixes which member responds, and
the two cannot be separated in this design. And the
Florida observations lie inside the CoGTF training block, so its result is in
sample and is not used as evidence.

**What is compared with what.** POLARIS, SOLUS100 with ROSETTA 3 and the maps of
Schaap et al. are maps, with cells of 30 to 100 m, as are CoGTF at 1 km and the
survey polygons of gSSURGO, and each is compared here with single profiles.
ROSETTA 3 is not a map: it is applied at each profile to that profile's own
measured particle size fractions, so its shortfall cannot be attributed to
support. Mapped soil
series explain 16% of the variance of the reference *D*~1~ (Table 4), so most of
the difference between two profiles is of a kind no map at series resolution
could reproduce, and part of any shortfall in discrimination by the mapped
products is expected. How much is attainable is measured rather than assumed, by
benchmarks that never see the profile they predict (Section 2.5): a map kriged
from the other profiles for the mapped products, and a model of measured texture
for ROSETTA 3.

After parameter screening, coverage ranged from 573 of 578 eligible profiles for
POLARIS to 228 for Schaap et al. (Table 7; Table 3); before
screening it is given in Table 1. Every comparison is therefore paired within
product against the measurements at the same horizons, and the comparison of
Table 7 is repeated on the profiles common to all six (Section 3.6).

### 2.3. The reference release depth and how it is constructed

For a profile of layers with van Genuchten parameters (α~j~, *n*~j~,
θ~r,j~, θ~s,j~) and a water table at depth *d*, the water content at depth *y*
below the land surface under hydrostatic equilibrium is θ evaluated at suction
*h* = *d* − *y*, using the parameters of the horizon containing *y*, or of the
nearest described horizon where none does. The drained volume is

$$V(d)=\int_{0}^{d}\left[\theta_{s}(y)-\theta\!\left(y,\;h=d-y\right)\right]\mathrm{d}y$$

This is the hydrostatic, drained-to-equilibrium relation used by field-scale
drainage models (Skaggs, 1980) and treated analytically for layered profiles by
Xiao et al. (2022). Because suction above a hydrostatic water table equals height
above it, an error in the retention curve appears directly as an error in depth.
The nearest-horizon rule, applied identically to the measurements and to every
product, acts above the reference *D*~1~ in 45 of the 578 profiles: 38 whose
first described horizon begins below the surface, by at most 30 cm, 2 with a gap
between described horizons, and 5 whose reference *D*~1~ lies below the deepest
described horizon; repeating the evaluation without these 45 profiles changes no
conclusion (Section 3.8). *D*~1~ is not censored at the measured depth, unlike *D*~q~ in Section 3.7.
It was evaluated on a 1 cm grid with water contents following the Mualem
constraint *m* = 1 − 1/*n* (Mualem, 1976; van Genuchten, 1980).

The evaluated target is

$$D_{q}=\min\{d:\;V(d)\ge q\},\qquad D_{1}\equiv D_{q=1\,\mathrm{cm}}$$

the water-table depth at which the profile has released *q* cm of water. Because
*V*(*d*) is evaluated at whole centimeters, *D*~q~ is located by linear
interpolation between the two depths that bracket the crossing, and it takes
values between them. We use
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

Before interpolation the measured water contents were checked for monotonicity
with suction. Of the 3,456 layers of the eligible profiles, 157 rise somewhere
with suction, 22 of them by more than 0.01 cm^3^ cm^-3^, and they are used as
measured. Replacing each such sequence by the closest non-increasing one, by
pool-adjacent-violators regression, moves the reference *D*~1~ by at most 1.1 cm
and leaves every criterion of Table 7 unchanged to two decimals, apart from one
interval limit that moves by 0.01.

The two sides are nevertheless drawn differently between the measured heads: the
measured curve is interpolated linearly in log *h*, and each product curve is a
smooth van Genuchten function, which could move *D*~1~ for the same soil. To
test whether that difference drives any result, a van Genuchten curve with the
same Mualem constraint was fitted by least squares to the measured water contents
of every layer, with α inside the bounds of Section 2.5, *n* between 1.01 and 10,
θ~r~ between 0 and the smallest measured water content of the layer, and θ~s~
between the largest, or 0.15 cm^3^ cm^-3^ where that is larger, and 0.80 cm^3^
cm^-3^, and the reference was recomputed through the same integrator and the same
saturation reference. A second fitted reference uses the parameters distributed
with the database, so that the test does not rest on fitting choices made here.
The 55 layers whose measured water content exceeds 0.80 cm^3^ cm^-3^ admit no θ~s~
inside those bounds and are left unfitted, which removes 7 of the 578 profiles from the first
fitted reference. Section 3.6 reports both.

Three further properties must be carried through the interpretation. *D*~1~ is a
near-surface statistic: with a reference median of 31.7 cm, the integral is
governed by the wettest part of the curve in the upper profile, and the layered
propagation is faithful but does not make the result a statement about the whole
retention curve. It also rests on few measurements: the interpolated curve
between saturation and *D*~1~ is set by the water contents at the heads at or
below *D*~1~ and at the next head above it, which is four heads, at 3.5, 20, 30
and 45 cm, for the median profile, and two to six across profiles.
And the measurements begin at 3.5 cm suction while each product
defines its own θ~s~ at zero suction, so a decision is required about the
saturation reference. Both saturation references are computed and both are
reported (Table 2). On the clamped reference, the default, θ~s~(*y*) in Eq. (1)
is replaced by θ(*y*, *h* = 3.5 cm), and θ(*y*, *h*) is held at that value for
*h* < 3.5 cm, for the measurements and every product alike. The
like-for-like clamp is the reporting default because it compares products only
over the interval the measurements constrain; the alternative is in Table 12(a), and no conclusion differs between them.

<!-- place: Table 2 -->

### 2.4. Horizon-scale error and its pedological stratification

Horizon-scale error is the bias in water content, prediction minus measurement,
averaged over the 30, 45 and 60 cm heads, where the measured curve falls most steeply. Horizons are
stratified by USDA designation (Soil Survey Staff, 2022).

The spodic comparison is made within profiles: in each profile with both, the
median over its Bh layers is compared with the median over its E layers, all of
at least 85% sand, which controls for site, parent material, climate and
laboratory batch without a statistical model. The measurements place Bh wetter
than its paired E in 91% of profiles, by a median of 0.072 cm^3^ cm^-3^ over
those heads, which is consistent with the greater retention expected from
illuviation of organic matter and aluminum in spodic material. Three quantities are therefore distinguished and
are not interchangeable: whether the product **inverts** that ordering, placing
Bh drier than E; whether it **under-predicts the rise** from E to Bh, which is
the comparison bias~Bh~ < bias~E~ and does not require an inversion; and whether
the Bh **absolute error is larger**, which is a magnitude and depends on the sign
of the product's own bias. Because 6,008 layers come from 1,003 profiles, all
intervals derive from bootstrap resampling of profiles, never of layers. The
physical parameter screen of Section 2.5 is applied here as everywhere else.

Where release occurs along the measured curve is indexed by P60 = (θ~20~ −
θ~60~)/(θ~20~ − θ~100~), the fraction of the measured drainage between 20 and 100
cm of suction completed by 60 cm, on layers where θ~20~ − θ~100~ is at least 0.05
cm^3^ cm^-3^. The signed bias is regressed on a Bh indicator, against the A, E
and non-argillic B horizons of at least 85% sand, with and without a natural
spline of P60 with four degrees of freedom, with 1,000 bootstrap resamples of
profiles. At the profile scale the same horizon bias is averaged over the column
to 150 cm with thickness weights, on profiles with at least three admissible
layers, as the signed net horizon error and as the mean absolute horizon error.

### 2.5. Evaluation criteria

**Parameter screening.** Before any integration, each product's parameters were
screened against physical bounds: α between 10^-4^ and 0.5 cm^-1^, *n* > 1,
θ~s~ > θ~r~, and θ~s~ between 0.15 and 0.80 cm^3^ cm^-3^, the range of a possible
porosity. The bounds were set on physical
grounds rather than tuned to the outcome. The screen removes 70 divergent gSSURGO
fits, reaching α = 4.09 × 10^10^ cm^-1^, and 1,154 Schaap et al. nodata
sentinels, which carry *n* exactly 1 and which the accompanying status field
reports as valid. An inadmissible parameter set does not produce a large error in
*D*~1~; it does not describe a soil, so any depth computed from it would be
arbitrary rather than merely inaccurate. Counts are in Table 3. For Schaap et al.
the screen removes 324 of the 552 eligible profiles that carry a complete
parameter set, every one of them through the nodata sentinels rather than through
a bound. The profiles kept do not differ from those removed in reference *D*~1~
(medians 30.8 and 32.1 cm, Wilcoxon *p* = 0.42), but they are slightly less sandy
(profile medians 94.7 and 95.9% sand, *p* < 10^-6^) and lie more often in the
panhandle (31 against 10%), so the Schaap et al. sample is spatially less even
than the others. Relaxing the bounds to α ≤ 1 cm^-1^ and θ~s~ between 0.10 and
0.90 cm^3^ cm^-3^ admits 26 further gSSURGO layers and 5 POLARIS layers and changes
no other product.

<!-- place: Table 3 -->

Four quantities are then computed across profiles for each product. Notation is
fixed here and used without variation: α, *n*, θ~r~ and θ~s~ are van Genuchten
parameters only; *r* denotes a Pearson correlation and ρ a Spearman rank
correlation; γ denotes the ratio of predicted to reference scale, whereas
γ(*h*), always written with its argument, denotes the semi-variogram in the
spatial-structure paragraphs below, where *h* is a lag distance rather than a
suction; a column headed *n* is a count.

**Regional agreement.** The difference between median predicted and median
reference *D*~1~ on that product's own profiles. This is a location bias over the
region and carries no information about the error at an individual site.

**Dispersion.** The ratio γ of predicted to reference scale, reported on a
standard deviation trimmed of the extreme 5% at each end. Two further robust
scales, the interquartile and the median absolute deviation ratios, rank the
products identically, and the ranking is unchanged for any trimming fraction from
2.5 to 20%.

**Discrimination.** The Spearman rank correlation ρ and the ordinary least
squares slope of predicted on reference values. The correlation addresses whether
a product orders the profiles correctly, which is independent of whether it
spreads them correctly.

**The same three quantities in the metrics of the prior functional evaluations.**
So that the results can be placed beside published work rather than only read on
their own terms, each stage is also reported in the statistics those studies use
(Dhungel et al., 2025; Nasta et al., 2021).

At the parametric stage these are the root mean square error (RMSE), the mean relative
error MRE = *N*^-1^ Σ(1 − *P*~i~/*O*~i~) × 100 for predictions *P* against
measurements *O*, and the integral mean deviation, which averages the difference
between the measured and the predicted curve over the logarithm of suction:

$$\mathrm{IMD}=\frac{1}{\xi_{u}-\xi_{l}}\int_{\xi_{l}}^{\xi_{u}}
\left[\theta_{\mathrm{obs}}(\xi)-\theta_{\mathrm{pred}}(\xi)\right]\mathrm{d}\xi,
\qquad \xi=\ln h$$

evaluated by the trapezoid rule on the measured heads of each layer and reported
as the median over layers. A positive MRE or a
positive IMD means the product is systematically too dry. IMD is reported over
the full measured span and over the wet end from 3.5 to 100 cm, which contains every reference *D*~1~ (12.1 to 67.1 cm).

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

Each empirical variogram is summarized by the model of Nasta et al. (2021), with a nugget restored and fitted both with one
structure and with two:

$$\gamma(h)=c_{0}+c_{1}\left[1-\exp\!\left(-(h/a_{1})^{1.5}\right)\right]
+c_{2}\left[1-\exp\!\left(-(h/a_{2})^{1.5}\right)\right],\qquad \gamma(0)=0$$

with *c*~2~ = 0 in the single-structure form and *a*~2~ > *a*~1~ otherwise. The
nugget *c*~0~ is the variance left unresolved at the shortest lag sampled, the
sill is *c*~0~ + *c*~1~ + *c*~2~, and the range of a component is reported as √3
*a*, following that study; for this exponent it is the lag at which a component
reaches 90% of its partial sill, the 95% lag being 2.08 *a*. No reported range may
exceed 400 km, the longest lag fitted, so a range at that bound is a limit
of the fit rather than an estimate. The nested form is adopted only where the corrected Akaike criterion
prefers it by more than two units. Lag classes are uneven and narrow near the
origin, distances are great-circle, and the fitting weights are
*N*(*h*)/γ(*h*)². Comparing a product's sill with the reference sill asks whether the
prediction carries as much spatial variance as the landscape does.

**Why the target is not transformed.** The reference is close to symmetric and a
logarithm makes it more skewed, while every product under test, and gSSURGO,
stays right-skewed after one (Table 14). The heavy tails are handled instead by
the robust estimator of Cressie and Hawkins (1980), the reporting default:

$$\bar{\gamma}(h)=\frac{1}{2}\left[\frac{1}{N(h)}\sum_{i=1}^{N(h)}
\left|z(x_{i})-z(x_{i}+h)\right|^{1/2}\right]^{4}
\Big/\left(0.457+\frac{0.494}{N(h)}+\frac{0.045}{N(h)^{2}}\right)$$

which reduces the influence of any one pair.

Table 9 and Table 13 give both stages in full.

**Utility against a constant.** Debiased Nash-Sutcliffe efficiency (dbNSE, written NSE~db~ in Eqs. (7) and (8)), computed
after removing each product's mean offset, so that it answers one question: does
the product carry more information than predicting the population mean at every
site? Zero means it does not.

**The three criteria are linked, and the link sets a ceiling.** For a prediction
from which the mean offset has been removed, the Nash-Sutcliffe efficiency can be
written as a function of the Pearson correlation *r* and the untrimmed
dispersion ratio γ alone. This follows established decompositions of model efficiency (Gupta et al.,
2009; Kling et al., 2012; Murphy, 1988) and is used here as a diagnostic rather
than offered as a result. Maximizing over the affine rescalings available to a
user, which have non-negative slope and therefore leave *r* unchanged while γ
ranges over [0, ∞), gives the largest
efficiency any such rescaling could attain:

$$\mathrm{NSE}_{\mathrm{db}}^{\max} = r^{2}\ \text{if } r \ge 0,
\qquad 0\ \text{if } r < 0 .$$

No choice of dispersion rescues a product whose correlation with the reference is
zero or negative: where *r* < 0 the best available prediction is the population
mean itself, emitting no variation at all. This ceiling is reported per product
in Table 7. The derivation, the calibration condition γ = *r* satisfied by a
conditional-mean predictor, and the per-product diagnostic γ − max(*r*, 0) are derived at the end of this section. The diagnostic is taken against max(*r*, 0)
rather than against *r* because a negative correlation makes the calibrated
dispersion zero.

Because the ceiling is derived under non-negative slope, the repair was also
tested empirically without it: a free-slope affine model of the reference on the
prediction, fitted out of fold over ten folds formed by mapped soil component.

**Measurement noise.** A near-zero correlation would follow trivially if the
reference *D*~1~ were dominated by measurement noise. Resampling whole
measured-minus-fitted residual curves through the same integrator gives a
reliability of 0.89 (Table 4); the residuals are resampled as complete curves
because they are correlated across heads. This is a partial estimate and not a
bound. The residuals measure how far the measured points sit from their fitted
curve, which mixes measurement error with lack of fit of the van Genuchten model;
an error that displaces a whole curve, such as an error in bulk density or a
disturbance of the sample, is absorbed by the fit and leaves no residual, so the
true reliability could be lower. Because *D*~1~ rests on about four measured heads for the median profile (Section 2.3), such an error would pass into it nearly undiluted. Two
observations limit its consequence. Correcting each rank correlation by the
classical attenuation multiplier moves no product under test by more than 0.004,
and gSSURGO by 0.017 (Table 4); the multiplier is derived for the Pearson
coefficient, so on ranks it is read as a measure of how far a correlation could
move rather than as a correction, and the largest correlation of a product under
test would reach 0.2 only if the reliability were 0.11 or lower. And the map
benchmark described next orders the reference at profiles it never saw, which
noise could not do unless the noise were itself spatially structured, as an
effect of laboratory or survey campaign could be.

**Out-of-sample benchmarks.** CoGTF was trained on the Florida records evaluated
here, so its result is in sample and is reported for completeness only. What a
prediction can reach at a profile it has not seen is measured instead by three
benchmarks, each scored with the criteria above and each predicting a profile
without its own reference value (Table 4). The map benchmark predicts each
profile's reference *D*~1~ by ordinary kriging from other profiles: the profiles
are divided into the ten folds of the recalibration above, formed by mapped soil
component, the variogram is refitted on the nine training folds with the model
and selection rule of this section, each prediction uses the 40 nearest training
profiles, and no profile within 1 km of the one predicted is used, so that the
benchmark draws on nothing finer than the coarsest product grid. Exclusion radii
of 0, 5, 10, 17, 25 and 50 km are reported as well, and the cross-validation is
repeated with folds formed by cells of 0.5° and 1.0°, so that whole regions are
withheld together. The texture benchmark, the fair comparison for ROSETTA 3, is a linear model of the reference *D*~1~ on depth-weighted
measured sand and clay over 0 to 120 cm and on maximum measured depth, the
covariates of the texture control of Section 3.7, fitted on nine folds and
applied to the tenth. The series benchmark predicts each profile by the mean
reference *D*~1~ of the other profiles mapped to the same soil component,
excluding any within 1 km, and by the mean of the training folds where no such
profile exists. Each benchmark uses reference values from other profiles, which
no product has, so it shows how much between-site information is attainable at
this sampling density, not what a product should be expected to recover. The
map benchmark in particular exploits the short-range spatial dependence of the
reference itself, which a covariate-driven product can reproduce only where its
covariates vary at the same scale.

<!-- place: Table 4 -->

**Intervals.** Intervals are bootstrap resamples, 2,000 replicates except for the
shape adjustment reported in Section 3.2, which uses 1,000. The partial
correlations of Section 3.7 carry Fisher *z* intervals instead. For quantities
reported at a single target the resampling unit is the profile. For the depth family of
Section 3.7 (Table 5) it is the mapped soil component, because many profiles
share one, and the band is simultaneous rather than pointwise, so that it covers
all five evaluated targets jointly with 95% probability; the threshold family
of Table 16 carries pointwise intervals over profiles. Because nearby profiles are
not independent, the intervals of Table 7 were also recomputed by a spatially
clustered bootstrap that resamples cells of 0.25° and 0.5° rather than profiles
(Section 3.4). The 578 profiles fall in 153 components,
with a median of 2 profiles each and the largest holding 3.3% of the sample. The
component of a profile is the dominant gSSURGO map-unit component at its
coordinate, named for its soil series; the 100 components holding at least two
profiles, 525 profiles in all, are the series of the intraclass correlation of Table 4(b); the between-series
ratio of Table 4(c) uses, for each product, the components holding at least two
of its own profiles, 40 to 100. A profile with no mapped component, 3 here, is
its own singleton.
Construction and multipliers are in Table 5.

<!-- place: Table 5 -->

**The identity, the ceiling and the calibration condition, derived.** Write *o*
for the reference values, *p* for a prediction from which the mean offset has
been removed, *r* for the Pearson correlation between them, and γ = SD(*p*)/SD(*o*)
for the dispersion ratio. The debiased Nash-Sutcliffe efficiency is then

$$\mathrm{NSE}_{\mathrm{db}} = 2\gamma r - \gamma^{2}$$

the Nash-Sutcliffe decomposition of Gupta et al. (2009) specialized to a
mean-debiased prediction, equivalent to the skill decomposition of Murphy (1988).
It is an algebraic identity: against the efficiencies computed directly from the
residuals, the largest absolute difference over the six products is
1.8 × 10^-15^. Differentiating with respect to γ gives a maximum at γ = *r* of
value *r*². An affine recalibration with non-negative slope leaves *r* unchanged,
so where *r* < 0 the maximum over γ ≥ 0 is 0, attained by predicting the
population mean everywhere. For the population-optimal squared-error predictor
*f*\*(*X*) = E[*Y*|*X*], the tower property gives Cov(*f*\*, *Y*) = Var(*f*\*), so
a conditional-mean predictor satisfies γ = *r*. This is a calibration condition
rather than a guarantee out of sample, so the excess γ − max(*r*, 0) is reported
as a diagnostic in Table 6; a positive value means the product emits dispersion
its covariates do not justify. Here *r* and γ are Pearson-scale quantities, and
the Spearman coefficient reported under discrimination is never substituted for
them.

<!-- place: Table 6 -->

<!-- place: Table 7 -->

### 2.6. Sensitivity analyses

Four sensitivities could change the reading of the result and are reported with
it: the saturation reference (Table 2), the restriction to profiles common to all
products and the construction of the measured curve between its heads (Section
3.6), and the choice of target and threshold (Section 3.7). Further checks are
summarized in Section 3.8: 19 definitions of the evaluated population, the
unrestricted 989-profile run, the stricter population criteria of Section 2.1,
and the extrapolation and monotonicity checks of Section 2.3. Both stages are
also reported in the metrics of the prior functional evaluations (Tables 9 and
13), and the semi-variogram comparison is in Section 3.5 and Table 14. The grid
on which Figure 1b is drawn is a display choice, and Table 8 records what each
constant defining the evaluated population rests on.

<!-- place: Table 8 -->

### 2.7. Software and reproducibility

All computation is in R 4.6.1 (R Core Team, 2026), using base packages and, for
the Florida outline and land mask of the study-area figures, the contributed
package maps 3.4.3 (Becker et al., 2025), and the acquisition script that re-fetches the product values uses the contributed packages terra and httr2; the platform of record is given with
the code. Every derived quantity has a producing
script, and a record of the population, filters, sampling unit and
interval attaching to each reported number is held with the code. Every table and figure the argument relies on is in the article itself; there is no supplemental file. The code and the derived quantities are in the repository named in the Data Availability Statement.

## 3. Results

### 3.1. Errors in near-saturated retention are systematic and product-specific

Fig. 2 shows the median difference between each product and the measurements at
the ten standardized heads over the 4,077 layers at 85% sand or more. The
measurements fall steeply between 30 and 60 cm, from a median water content of
0.339 to 0.187 cm^3^ cm^-3^, the steepest part of the measured curve.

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
four of the six sit too dry and two too wet. SOLUS100 with ROSETTA 3 is at
+0.057 cm^3^ cm^-3^, ROSETTA 3 at +0.048, gSSURGO at +0.035 and POLARIS at
+0.031, against Schaap et al. at −0.044 and CoGTF at −0.018 (Table 9). Over the
full measured span the same statistic is smaller for all four that sit too dry,
and roughly halves for POLARIS and gSSURGO, because the sign of their bias
reverses beyond 60 cm and the two halves partly cancel. The wet-end value is the
one that governs a release depth, and the whole-curve value alone would
understate the error in the interval that matters.

<!-- place: Table 9 -->

Raising the threshold to 92% sand with 6% clay or less, restricting to the USDA
sand class, and excluding compound horizon designations each leave the sign of
every product's bias and the head at which it peaks unchanged, apart from POLARIS
at 60 cm, where the bias lies within 0.001 of zero. The USDA loamy sand class
differs. Its measured curve is far flatter, falling only from 0.335 to 0.225
cm^3^ cm^-3^ between 30 and 100 cm, against 0.339 to 0.113 at 85% sand or more.
There neither POLARIS nor gSSURGO turns wet beyond 60 cm, and the bias peaks at
45 cm for POLARIS and at the dry end, 200 to 345 cm, for the two ROSETTA 3 arms.
The patterns reported here are therefore properties of the sandy population and
not of every texture class in the archive.

<!-- place: Table 10 -->

### 3.2. Every product under-predicts the rise in retention from E to Bh, a horizon-scale result

Within profiles containing both, the measurements rise from E to Bh by a median
of 0.072 cm^3^ cm^-3^, and every product reproduces only part of that rise (Fig.
3). The comparison carries a depth confound from the outset: the Bh layers of a
profile lie below most of the E layers they are paired with, so horizon identity
and depth cannot be separated here (Section 4.4). The predicted rise is 0.047
cm^3^ cm^-3^ for ROSETTA 3, 64% of the measured one. For the other three products
under test and gSSURGO it is 0.005 to 0.011, which is 9 to 15% of the rise
measured on each product's own paired profiles. Counted per profile, the products
under test under-predict the rise in 67 to 86% of profiles: 86% of 279 for
POLARIS, 67% of 279 for ROSETTA 3, 81% of 278 for SOLUS100 with ROSETTA 3 and
86% of 176 for Schaap et al.; gSSURGO does so in 83% of 145.

Under-predicting a rise is not the same as inverting it, and the products rarely
invert it. They place Bh drier than its own E in 7% of profiles for ROSETTA 3,
13% for gSSURGO, 19% for POLARIS, 25% for Schaap et al. and 31% for SOLUS100
with ROSETTA 3. The shortfall is common to every product evaluated. It is
compatible with the omission of spodic-horizon properties that texture and bulk
density do not represent, but the mechanism cannot be isolated from these data:
no product tested carries organic carbon, extractable aluminum or a quantitative
index of spodicity as an input, so the omission cannot be varied here.

Whether the shortfall becomes a larger error at Bh depends on the sign of the
product's own bias, and the two must not be conflated. For POLARIS, ROSETTA 3,
SOLUS100 with ROSETTA 3 and gSSURGO, all already too dry at the E horizon, the
shortfall compounds and the Bh error is larger in 65 to 80% of profiles. For
Schaap et al., which is too wet at the E horizon, the same shortfall moves the
estimate toward the measurement, and the Bh error is larger in only 36% (95% CI
29 to 43) of profiles.

Adjusting for P60 (Section 2.4) attenuates the Bh coefficient by 33 to 87%
across products. That coefficient contrasts Bh with the A, E and non-argillic B
horizons in a layer-level regression of the signed bias, fitted across all
profiles with the index defined rather than within the paired profiles above. Its
bootstrap interval over profiles still excludes zero in five of the six products.

**The Bh horizons rarely lie inside the drained column at *D*~1~.** Of the 578
eligible profiles, 254 carry a described Bh, at a median depth of 66 cm, and its
top lies above the reference *D*~1~ in only 27. It lies above 60 cm in 106
profiles, above 90 cm in 176 and above 120 cm in 206. Under hydrostatic
equilibrium a horizon below the water table releases no water, so at *D*~1~ the
Bh contrast can act in fewer than 5% of profiles, and the E-to-Bh shortfall
cannot account for the *D*~1~ result. Consistent with that, the per-profile
shortfall is only weakly rank-correlated with the *D*~1~ error of the products
under test, at −0.15 to −0.02, and among the 11 to 24 profiles of each product
whose Bh lies above *D*~1~ no association is detectable (*p* ≥ 0.34). The
shortfall bears instead on deeper targets: at water-table depths of 60 to 120 cm
the Bh enters the drained column in 18 to 36% of profiles. Even there its
association with the error in *V*(60), *V*(90) and *V*(120) is weak, with rank
correlations of 0.21 or less in absolute value. The E-to-Bh result is therefore
a statement about the retention curves of spodic horizons, not an explanation of
the shallow-target result.

### 3.3. Horizon error reaches the profile scale through its sign

Within each product, the signed net horizon error (Section 2.4) is rank-correlated
across profiles with the signed *D*~1~ error, at 0.49 to 0.56 for the four
products under test and 0.62 for gSSURGO, all *p* < 10^-4^. The mean absolute
horizon error is much more weakly associated with the absolute *D*~1~ error, at
0.10 to 0.35 for the four and 0.22 for gSSURGO. Measured with relative errors, as
Nasta et al. (2021) measure it, the same coupling is negative, only because of
the sign conventions (Table 13).

Attributing each product's excess release to depth bands at each profile's own
reference *D*~1~ locates the discrepancy (Table 11). At the depth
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

<!-- place: Table 11 -->

### 3.4. Regional agreement does not bring dispersion or discrimination with it

Fig. 4 places regional agreement against discrimination, and the one did not
imply the other. The median error spans 18 cm across the four products under
test, while none of them has a rank correlation distinguishable from zero.
Table 7 gives the four criteria in full, with the benchmarks of Section 2.5 for
scale.

**On regional agreement**, ROSETTA 3 reproduces the reference median *D*~1~ to
within 2.5 cm on its 554 paired profiles, and SOLUS100 with ROSETTA 3 to 3.6 cm.
POLARIS is 13.8 cm too shallow and Schaap et al. 4.4 cm too deep; gSSURGO is 7.2
cm too shallow. Judged only by regional agreement, two of the four products under
test would appear to perform well.

**On dispersion**, none of the four does. Trimmed standard-deviation ratios are
0.08 for ROSETTA 3, 0.10 for SOLUS100 with ROSETTA 3, 0.12 for POLARIS and 0.55
for Schaap et al., and 0.27 for gSSURGO. On the 554 profiles where the reference
and ROSETTA 3 are both defined, the paired 1st to 99th percentile spans are 42.0
cm for the reference against 4.2 cm predicted, so 98% of those profiles receive a
predicted release depth inside a 4.2 cm window. Every span reported here is
computed on the profiles where the reference and that product are both defined,
which is why the reference span differs slightly among products.

**ROSETTA 3 returns a handful of values.** Rounded to 0.1 cm, it returns 44
distinct values of *D*~1~ across its 554 profiles, and 41% of those profiles
receive one of only five values. The reference takes 282 distinct values over
the 578 eligible profiles, with 5% in the five commonest (Table 12). SOLUS100
with ROSETTA 3 and POLARIS are nearly as discrete, with 52 and 74 distinct
values. We report this discretization as observed and do not attribute it to a
mechanism; it means that for many fields these products cannot return different
answers at all.

<!-- place: Table 12 -->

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
distinguishable from zero, and their fitted slopes are 0.01 or smaller in
absolute value. gSSURGO is −0.28 (−0.39 to −0.16), with a slope of −0.10, a weak
but detectable inverse association, which is worse than carrying no information.
Resampling cells of 0.25° or 0.5° rather than profiles, so that nearby profiles
are drawn together, widens these intervals slightly and changes none of these
readings: every interval for a product under test still spans zero, and that of
gSSURGO still excludes it.

**On whether the product beats a constant at this target**, none of the four
does. Debiased Nash-Sutcliffe efficiency is −0.00 for ROSETTA 3, −0.02 for
SOLUS100 with ROSETTA 3, −0.03 for POLARIS and −0.31 for Schaap et al., and −1.20
for gSSURGO. Zero means the product is worth exactly as much as predicting the
population mean at every site. Under the clustered resampling the upper limits
of these efficiencies are +0.015 or less.

Because the identity of Section 2.5 is exact, the three criteria can be read jointly. The attainable ceiling
is 0.0017 or less for every product under test, and zero for SOLUS100 with
ROSETTA 3 and for gSSURGO, whose Pearson correlations are negative. ROSETTA 3
already sits at its ceiling, so what limits it is its correlation with the
reference rather than a calibration error the user could repair; the other three
products under test, and gSSURGO, fall below their own ceilings because they emit
dispersion their correlations do not justify (Table 6).

**What a prediction can reach at a profile it has not seen.** The benchmarks of
Section 2.5 put these values in scale (Table 4). Predicted from other profiles
only, by kriging cross-validated over mapped soil components with no profile
within 1 km, the reference *D*~1~ is ordered with a rank correlation of 0.43
(0.35 to 0.50), a trimmed dispersion ratio of 0.53 and an efficiency of +0.18.
On the profiles of each product under test the same benchmark reaches 0.29 to
0.44, where the four products under test reach −0.03 to 0.07. Most of that skill
comes from near neighbors. Excluding every profile within 5, 10 or 17 km lowers
it to 0.36, 0.29 and 0.21 (0.13 to 0.29), and within 25 or 50 km to 0.12 (0.04
to 0.21) and 0.09 (0.00 to 0.16), where it is no longer clearly above the
products under test. Withholding whole cells of 0.5° gives 0.18 (0.10 to 0.27)
with an efficiency of +0.00. The between-site information a map could resolve
therefore sits largely at the scale of the 17 km component of the variogram
(Section 3.5), and the products under test carry no detectable part of it. The
mean of the other profiles mapped to the same soil component reaches 0.25 (0.17
to 0.32).

Measured texture, fitted out of fold, reaches 0.06 (−0.02 to 0.14) with an
efficiency of +0.00, which is where ROSETTA 3, a prediction from the same
measured texture, also sits. At this target the total sand, silt and clay of a
profile therefore carry almost no information about its release depth, and since
ROSETTA 3 owes nothing to map support, the discrimination shortfall is not only a
consequence of comparing maps with single pits. CoGTF's values in Table 7 are in
sample and serve only as an illustration of an upper bound.

**The same result read as a distribution rather than a ratio.** Sorting each
sample into fixed depth classes makes the compression visible without a statistic
(Table 13). The reference distributes across all five classes, at
11.4, 33.2, 37.5, 14.7 and 3.1%. POLARIS places 90.9% of its profiles below 20 cm
and none beyond 40. ROSETTA 3 places 76.4% between 20 and 30 cm and returns no
profile at all below 20 cm or beyond 40 cm, against 29.2% of reference profiles
lying outside that band. SOLUS100 with ROSETTA 3 places 91.7% in the same single
class, and gSSURGO 86.9%. Schaap et al. is displaced rather than narrow, placing
79.8% between 30 and 40 cm. A product that returns one class for nine profiles in
ten cannot separate the fields either side of it, whatever its mean error.

<!-- place: Table 13 -->

### 3.5. The spatial structure of the reference and of the predictions

A mapped product is asked to reproduce spatial structure as well as marginal
values, and a semi-variogram tests that directly (Nasta et al., 2021). Fitted
with the model of Section 2.5 over lags to 400 km (Fig. 6, Table 14), the reference *D*~1~
resolves two scales, a component of range 17 km and a second near
363 km, over a nugget of 35.65 cm^2^ in a sill of 94.44. The nugget, 38% of the
sill, is the variation between profiles closer together than the shortest lag
class resolves, 2 km, together with error in determining the reference; a map can
reproduce that part only if its covariates vary at that scale. Fitted with a
single structure rather than two, the reference would read as 48% nugget, because
a seventh of what one structure calls nugget is the 17 km component; the nested
form is reported for that reason.

The nested form is selected for three of the seven series: the reference, CoGTF,
at 16 and 366 km, and SOLUS100 with ROSETTA 3, at 9 and 313 km in a sill that is
0.9% of the reference sill on its own profiles. POLARIS, ROSETTA 3, Schaap et al. and gSSURGO are each
fitted by a single structure, and for POLARIS the range reaches the upper bound
imposed on the fit, which is what an essentially flat variogram does. No product
under test approaches the sill of the reference fitted on that product's own
profiles: it is 0.5% of it for ROSETTA 3, 0.9% for SOLUS100 with ROSETTA 3, 1.6%
for POLARIS and 25.4% for Schaap et al., and 12.6% for gSSURGO. Against the
reference sill over all 578 profiles the ratios differ by at most 0.05, so the
difference in spatial coverage among products does not drive them (Table 14). The spatial statement and the marginal
statement agree: a prediction that does not vary cannot vary in the right places.

<!-- place: Table 14 -->

### 3.6. The result on the profiles common to all products and against a fitted reference

Coverage differs among products by a factor of 2.5, so Table 7 rests on six
different samples. On the 78 profiles for which every product supplies a complete
parameter set after screening, the ordering by dispersion is unchanged, no
product under test exceeds a trimmed dispersion ratio of 0.54, and none reaches a
positive efficiency. ROSETTA 3 and SOLUS100 with ROSETTA 3 then agree with the
reference median to within 0.6 cm and still order the profiles no better than
chance, at 0.03 and −0.06. One result changes. POLARIS, at 0.03 on its own 573
profiles, is at −0.31 (−0.49 to −0.11) on the common set, joining gSSURGO, at
−0.37 (−0.53 to −0.17), in a detectable inverse association.

The common set is not a random seventh of the sample. It is drawn toward the
north and the panhandle, where 41% of its profiles lie against 18% of all
eligible ones (Kolmogorov-Smirnov *p* < 0.001 for latitude and for longitude).
Its profiles are also slightly less sandy, at a median of 94.2 against 95.5% sand
(*p* = 0.003). Its reference *D*~1~ does not differ detectably, at a median of
29.1 against 31.7 cm (*p* = 0.14). We therefore report the change for POLARIS without
treating either estimate as superseding the other. It does not affect the
dispersion or efficiency conclusions and does not soften the discrimination
conclusion. The map benchmark orders the common profiles at 0.31 (0.08 to 0.52).

**A reference built from fitted curves.** Fitting a van Genuchten curve to the
measured water contents of each layer and recomputing the reference through the
same integrator moves the reference *D*~1~ by a paired median of +2.5 cm, with an
interquartile range of +0.8 to +3.8 cm, and preserves its ordering, with a rank
correlation of 0.96 against the interpolated reference. Against it the
four products under test have trimmed dispersion ratios of 0.09 to 0.61, rank
correlations of −0.02 to 0.07 with every interval spanning zero, and efficiencies
of −0.31 to −0.00; gSSURGO has a rank correlation of −0.30 (−0.41 to −0.18) and
an efficiency of −0.63. The parameters supplied
with the database give the same reading, with dispersion ratios of 0.09 to 0.60,
rank correlations of −0.08 to 0.05 and no positive efficiency. Regional agreement
does move, because the fitted reference releases later: ROSETTA 3 is 4.3 cm and
SOLUS100 with ROSETTA 3 5.6 cm short of its median, against 2.5 and 3.6 cm on the
interpolated reference, and Schaap et al. moves from +4.4 to +1.9 cm. How the measured curve is drawn between its heads shifts
the location of the reference by about 2 cm and leaves the dispersion,
discrimination and efficiency conclusions unchanged.

### 3.7. The result depends on the target, and the dependence tracks measured texture

*D*~1~ fixes two choices: the released volume, 1 cm, and reading the depth at
which that volume is reached rather than the volume released at a fixed depth.
Both were varied.

**Varying the target depth.** Evaluating the drained volume at
water-table depths of 30, 60, 90 and 120 cm shows the correlations rising with
depth for the texture-driven products (Fig. 7, Table 15): the Spearman coefficient of ROSETTA 3
rises from 0.07 at *D*~1~ to 0.51 at *V*(120), POLARIS from 0.03 to 0.19 and
SOLUS100 with ROSETTA 3 from 0.00 to 0.31, and gSSURGO rises from −0.28 to 0.22. A simultaneous component-clustered band over the five targets
leaves the rise significant for ROSETTA 3, SOLUS100 with ROSETTA 3 and gSSURGO. The rise is
inherited from the deeper increments of water-table depth: ROSETTA 3 goes from
0.03 for *V*(30) to 0.55 for *V*(120) − *V*(90). While the water table is within
30 cm of the surface, *V*(30), no product under test has skill.

<!-- place: Table 15 -->

**Varying the release threshold.** Repeating the evaluation at release
thresholds of 0.5, 2 and 5 cm moves the reference median from 23.2 cm to 41.3 and
58.0 cm and reproduces the same pattern (Table 16). Each product is followed on
one fixed set of profiles, those for which its *D*~q~ is defined inside the
measured column at all four thresholds, which costs 7 to 17 profiles against the
samples of Table 7. At 0.5 cm every conclusion stated for *D*~1~ holds. At 2 cm
they hold with two exceptions. ROSETTA 3 reaches a rank correlation of 0.19, with
an interval excluding zero, and an efficiency of 0.03; and no product under test
stays within 3.6 cm of the reference median, the nearest, ROSETTA 3, falling
5.0 cm short. At 5 cm ROSETTA 3 reaches ρ = 0.32 and an efficiency of 0.08 while
falling 7.1 cm short of the reference median. Three other results move there:
SOLUS100 with ROSETTA 3 reaches a rank correlation of 0.14 (0.05 to 0.23) with an
efficiency still below zero, gSSURGO's inverse association is no longer
detectable, and Schaap et al. becomes over-dispersed, with a trimmed dispersion
ratio of 1.18. This is the same rise the depth family shows, arriving by the same
route: a 5 cm release requires a median water-table depth of 58 cm, so the deeper
target is the one being scored.

<!-- place: Table 16 -->

**A texture-adjusted control identifies what rises.** Partialling out
depth-weighted measured sand and clay over 0 to 120 cm, together with maximum
measured depth, collapses the Pearson correlation of ROSETTA 3 from 0.498 to
0.008 at *V*(120) and from 0.292 to 0.094 at *D*~5~, and that of SOLUS100 with
ROSETTA 3 from 0.303 to −0.009 and from 0.124 to 0.002. Over the same range the in-sample
correlation of the reference with measured sand and clay rises from *r* = 0.16 to
0.51 across the depth family and from 0.16 to 0.33 across the threshold family;
out of fold, measured texture reaches only *r* = 0.09 at *D*~1~ (Table 4). The
control is linear while discrimination is measured by rank correlation, so it was
repeated on ranks and with natural cubic splines in each covariate. Neither form
changes the reading: at *V*(120) the partial correlation of ROSETTA 3 is −0.03 on
ranks and 0.01 (−0.08 to 0.11) with splines, and that of SOLUS100 with ROSETTA 3
is 0.00 and −0.04. At *D*~5~ a small residual survives for ROSETTA 3 under the
spline control, 0.12 (0.04 to 0.21), as it does under the linear one.

The apparent improvement as the target deepens therefore reflects the growing
predictability of the target from measured texture rather than information
specific to the products. For ROSETTA 3 and SOLUS100 with ROSETTA 3 the control
removes the correlation almost entirely, and ROSETTA 3 reaches 97% of the
in-sample texture correlation at *V*(120). At *D*~1~ the texture fit is itself
weak, and ROSETTA 3 orders the profiles no better than measured texture fitted
out of fold, at rank correlations of 0.07 and 0.06. For POLARIS, Schaap et al.
and gSSURGO a partial correlation of 0.07 to 0.13 survives at *V*(120). It is
small and, for POLARIS and Schaap et al., not distinguishable from zero.

Cross-validated recalibration reaches the same conclusion without the algebra of
Section 2.5 (Table 5). Fitting a free-slope affine recalibration
out of fold, at *D*~1~ no product under test reaches zero, the best being ROSETTA
3 at −0.005, while the map benchmark of Section 3.4, which needs no
recalibration, reaches +0.18. Results at *V*(120) differ and are
also reported: a recalibrated ROSETTA 3 reaches 0.234, so at that target a user
could extract usable skill by fitting a local correction. The texture control
identifies that skill as the measured-texture component, which is also available
from a particle-size measurement at the site. Skill that appears at deeper
targets is therefore largely skill a particle-size analysis already supplies.

**A candidate control that total texture misses: the sand-size distribution.** In
soils of at least 85% sand, near-saturated retention depends on the size of the
sand grains as much as on how much sand there is, and the total sand, silt and
clay that ROSETTA 3 and the texture benchmark use do not record it. The Florida
records carry no sand subfractions, and they hold no identifier of the original
pedon that would link them to the subfractions printed in the University of
Florida reports. The one set attached to these profiles is predicted: SOLUS100
maps very coarse to very fine sand at 100 m. Its share of fine and very fine sand
in the total sand, averaged over the upper 60 cm, has a median of 75.8%
(interquartile range 55.0 to 86.8) over 573 eligible profiles. It is
rank-correlated with the reference *D*~1~ at 0.46 (0.39 to 0.54), and at 0.47
with measured texture held constant. Each percentage point of fine share deepens
the reference *D*~1~ by 0.24 cm, the direction expected when finer sand holds
water to a higher suction. Added to the texture benchmark, the share raises the
out-of-fold rank correlation from 0.07 to 0.47 and the efficiency from +0.01 to
+0.27. It does so as well when whole cells of 0.5° are withheld, from −0.01 to
0.46 and from −0.01 to +0.26. A mapped proxy for the sand-size distribution thus
orders the profiles about as well as kriging from neighbors at 1 km, and better
than kriging once neighbors within 17 km are excluded. SOLUS100 carries this
information, but the SOLUS100 arm evaluated here discards it, because ROSETTA 3
takes total sand, silt and clay and bulk density only. The proxy is predicted, and
SOLUS100 is trained on laboratory pedon data that may include sites near these
profiles, so this identifies a candidate control rather than an independent test
of one.

### 3.8. Remaining sensitivities

**The population restriction does not compress the reference, nor a prediction
built from it.** Across 19 definitions of the evaluated population, from no
filter at all to the strictest, the reference's own trimmed standard deviation
stays between 7.3 and 8.5 cm. The map benchmark, refitted and cross-validated
within each population, holds a trimmed dispersion ratio between 0.48 and 0.59
and a rank correlation between 0.41 and 0.50 (Fig. 8). Over the same range
ROSETTA 3 falls from a trimmed ratio of 0.40 with no filter to 0.06 at the
strictest setting. A texture-only prediction narrows as the textural range
narrows; the map benchmark, which does not use texture, does not. The sample
changes with the setting by construction, from 989 profiles to 312.

**Relaxing the filter buys spread, not skill.** On the unrestricted population
ROSETTA 3's trimmed dispersion ratio rises from 0.08 to 0.40 while its efficiency
falls from −0.00 to −0.09. Its pooled rank correlation of 0.21 falls to 0.08 on
demeaning within the eligible stratum and to −0.08 on partialling out profile
sand, so the spread gained is between strata. POLARIS is the exception: on the
wider population its efficiency crosses from −0.03 to +0.01 and its rank
correlation rises from 0.03 to 0.11, so there it is marginally better than a
constant, and on the evaluated population it is not.

**Neither the population criterion nor the construction of the reference drives
the result.** Five checks were run: requiring every layer above 30 cm, or above
60 cm, to carry at least 85% sand (563 and 554 profiles); excluding the 11
profiles with an organic horizon, all within 30 cm of the surface; excluding the
45 profiles in which the nearest-horizon rule fills a cell above the reference
*D*~1~; and making the measured curves monotone. None moves a rank correlation
or a trimmed dispersion ratio of a product under test by more than 0.02. Every
rank correlation of a product under test stays between −0.03 and 0.07, and no
efficiency rises above zero. The profiles with an organic horizon release
earlier, at a median reference *D*~1~ of 26.5 against 31.8 cm, but they are too
few to move the criteria.

**The display constants of Figure 1b do not change what it shows.** The
peninsula-minus-panhandle difference in the share of profiles with a described
Bh is 0.19 to 0.24 and positive on all nine grids formed by three cell sizes and
three floors on the number of profiles per cell (Table 8).

## 4. Discussion

### 4.1. Regional agreement without discrimination

A squared-error criterion favors the conditional mean, which shrinks toward the
population mean wherever the covariates carry little discriminating information,
so an
acceptable aggregate error does not on its own establish that between-site
information has been preserved. ROSETTA 3 is the clearest case: a median error of
2.5 cm on a quantity whose reference values span 42.0 cm between their 1st and
99th percentiles on the same profiles
would be reported as a good result by a validation that stopped at aggregate
error, while its rank correlation with those values is 0.07 and its efficiency
against a constant is −0.00. The three criteria correspond to three different uses.
Agreement in regional central tendency supports a statement about the regional
median, but it does not by itself validate aggregation through a nonlinear
hydrologic model. A product that also reproduces dispersion supports a
distributional statement, such as the fraction of a region expected to drain
within a given depth. Preservation of ordering is necessary whenever the decision
requires ranking locations against one another.

That third use is common. Drain spacing and depth are chosen for a field, not for
a region. An irrigation scheduler decides which block to water first. A
trafficability assessment ranks parcels after rain. Each requires knowing that
this site differs from that one, and no product under test orders the profiles
usefully at the shallow targets, the release depths *D*~0.5~ and *D*~1~, whose
reference medians are 23.2 and 31.7 cm. Three of the four, POLARIS, ROSETTA 3 and
SOLUS100 with ROSETTA 3, return a release depth within a few centimeters of the same
value for nearly every field in the population; the fourth, Schaap et al., emits
a wider spread that carries no detectable association with the reference, and
gSSURGO a spread with a weak inverse association. An aggregate error statistic
would not have separated these cases, because a prediction collapsed toward the
mean can still return an acceptable aggregate error.

**How much of the shortfall is expected.** A map compared with single profiles is
held to a standard it cannot fully meet. Mapped soil series explain 16% of the
variance of the reference, 38% of the sill of its variogram lies in the nugget,
and the kriged benchmark reaches an efficiency of only +0.18 at the profiles it
did not see. Its rank correlation of 0.43 falls to 0.21 once neighbors within
17 km are excluded and to about 0.1 beyond 25 km, so what is resolvable from the
reference itself lies mostly at short range. The comparison is also not
symmetric. The benchmark uses measured reference values from neighboring
profiles, which no product has, so it shows how much spatial information exists
at this sampling density, not how much a covariate-driven map should be expected
to recover; a map could carry that information only if its covariates varied at
the scale of the 17 km component. The point-scale result is the sharper one.
ROSETTA 3 is applied to each profile's own measured texture, so its shortfall owes
nothing to map support, and it orders the profiles no better than measured
texture fitted out of fold. The discrimination shortfall is therefore not only a
support issue: at this target the inputs themselves carry almost no information.

**The phenomenon has been seen before and read as a virtue.** Evaluating four
pedotransfer functions with Hydrus-1D along an experimental transect in southern
Italy, Nasta et al. (2021) found ROSETTA the most precise of the four in simulated
water storage and attributed that precision partly to the same mechanism reported
here: the method, in their words, is "somewhat unable to reflect large parametric
variability in the European data set". They measured the quantity and named it precision.
The present results argue that when a product is consulted to distinguish one
site from another, the same quantity is a defect rather than a merit. They also
report skill deteriorating from the parametric to the functional stage; the
deterioration appears here as well, and a threshold crossing gives it a direct
route, since a bias in the retention curve becomes a bias in the depth at which
the threshold is crossed.

The recommendation is not to abandon these products. It is to use them for the
statements their evaluated properties support, and to treat a site-specific
allocation derived from any of the four under test, at the shallow targets, as no
better informed than one derived from the regional mean.

### 4.2. The covariate set, and the limits of what the data isolate

One comparison holds the pedotransfer model fixed, though not its fitted
hierarchical member. Three of the six arms are the
same ROSETTA 3 pedotransfer model and differ in what is supplied to it: measured
particle size fractions, SOLUS100 predictions of particle size and bulk density,
or the SoilGrids+ maps of Ramcharan et al. (2018). Their trimmed dispersion ratios differ
by a factor of seven, from 0.08 to 0.55, and their retention biases at 60 cm span
0.19 cm^3^ cm^-3^, of which 0.03 separates the arm fed measured particle size
fractions from the arm fed SOLUS100 predictions of particle size and bulk density. One
pedotransfer model, three covariate sets, three outcomes. No in-sample result
enters this comparison.

The results therefore do not support the class of learner alone as an
explanation for the loss of between-site information: differences in what is
supplied to the models appear to matter. That statement is deliberately weaker
than a demonstration. The three ROSETTA arms
share a pedotransfer model but not a fitted hierarchical member, a training
domain, a spatial support, an input map or a depth-aggregation rule, and the
present design cannot separate those from the covariate set itself. The pedological reading in Section 3.2 is subject to the
same limit: the consistent shortfall at Bh is compatible with the omission of
spodic-horizon properties not represented by texture and bulk density, but no
product tested takes organic carbon or extractable aluminum as an input to its
hydraulic parameters, so the omission
could not be varied and the mechanism was not tested.

**What total texture misses.** The SOLUS100 share of fine and very fine sand
orders the profiles at 0.47 with measured texture held constant and adds as much
out of fold, while total sand, silt and clay carry almost nothing at *D*~1~
(Section 3.7). In these soils the variation that matters near saturation lies
within the sand fraction, which the inputs of ROSETTA 3 do not resolve. The
SOLUS100 arm shows the consequence: the map supplies sand subfractions that carry
information about *D*~1~, and the pedotransfer step discards them. The proxy is
predicted rather than measured and need not be independent of these sites, so it
identifies a candidate control rather than establishing one. Measured
subfractions and packing density, linked to the retention records, would be
needed to test it, and a pedotransfer function for these sands that took the
sand-size distribution as an input is the most direct repair the results suggest.
At deeper targets the texture-driven products do order the profiles, but that
skill is largely the measured-texture component (Section 3.7), already available
from a particle-size analysis at the site, so it does not show that the products
carry site information of their own.

What the data do establish about repair is narrower and firmer. At *D*~1~ the
ceiling for the four products under test lies between 0 and 0.0017, and one of
them, ROSETTA 3, already sits at its ceiling. Because that ceiling is derived under non-negative slope,
the repair was also tested empirically with a free slope and out of fold, and no
product under test reached zero. A product whose covariates carry no information
about the target cannot be rescaled into one that does.

### 4.3. The three statistics and the decompositions they come from

The bias, the ratio of standard deviations and the correlation are the components
into which Gupta et al. (2009) decompose the mean squared error and the
Nash-Sutcliffe efficiency, and from which they build the Kling-Gupta efficiency,
later modified by Kling et al. (2012); the compression of between-site variation
by a pedotransfer function was reported by Nasta et al. (2021). What this study
adds is their use at the functional stage, on a target expressed in water-table
depth, with two departures the data required. The dispersion ratio is taken on a
trimmed scale, because an untrimmed ratio can conceal a compressed body with
heavy tails, as gSSURGO's ratio of 1.00 does; and discrimination is measured by a
rank correlation, because several predicted distributions are heavy-tailed and
partly discrete (Table 12). These are diagnostics and not objectives. Where a
product's dispersion already exceeds what its correlation justifies, which is the
case for every product under test, raising the dispersion further by rescaling or
by conditional simulation lowers the efficiency.

### 4.4. Limitations

**The reference is laboratory retention, not field behavior.** Whether the
low-suction determinations were made on intact or on repacked samples is not
recorded in the harmonized records. If they were repacked, the cementation of the
Bh horizons would have been destroyed and the packing of every sample altered,
which in sands changes near-saturated retention; the measured E-to-Bh rise would
then understate the field contrast, and the reference would describe a packing
state rather than the soil in place. Determinations on
small or repacked cores are known to misstate near-saturated behavior in
structured field soils (Fatichi et al., 2020; Lehmann et al., 2020), and *D*~1~
as computed is an equilibrium quantity describing the drying branch only.
Between the measured heads it is interpolated, and fitting the van Genuchten
function instead moves its location by a median of 2.5 cm (Section 3.6). No
field validation was performed and none is claimed.

**The Bh contrast carries a depth confound.** The Bh horizons of a profile lie
below most of the E layers they are paired with, so horizon identity and depth are not separable in this
design, and sampling disturbance may differ systematically between a loose
eluvial horizon and a coherent illuvial one. The limitation applies to the
horizon-scale result only, since the Bh lies above the reference *D*~1~ in 27 of
the 578 profiles.

**The Schaap et al. sample is spatially uneven.** The parameter screen keeps 228
of its 552 profiles, every removal being a nodata sentinel, and the profiles kept
lie more often in the panhandle; their reference *D*~1~ does not differ from that
of the profiles removed (Section 2.5).

**The reference is largely unresolvable by soil class.** The intraclass
correlation of the reference *D*~1~ by mapped soil series is 0.16 over 525
profiles in 100 series, while the same labels resolve profile sand content at
0.59. The residual-based estimate of Section 2.5 attributes 14% of the
within-series variance to error in determining the reference (Table 4); because
that estimate is partial the share could be larger, but most of the
within-series variation is likely to be pedon-to-pedon behavior that a series
label does not capture.

**The gSSURGO result is a property of a reconstructed curve.** Its three anchors
leave the interval that determines *D*~1~ unconstrained. The reconstruction
consumes survey-supplied water contents, so it cannot be separated from the
survey entirely; what can be said is that part of the performance is attributable
to the reconstruction rather than to the survey. The screening of that product
and of Schaap et al. is in Section 2.5 and Table 3.

**The evaluation covers four products and two comparisons, one physiographic
setting and one class of target.** Whether these learners discriminate better for other soil properties or
at coarser aggregation is untested, and Section 3.7 shows that conclusions stated
at a shallow target do not transfer unchanged to a deeper one. What is
established is that regional agreement did not imply discrimination here, which
is sufficient to show that the two must be evaluated separately.

**What the conclusions cover.** They hold for laboratory retention, derived
under hydrostatic equilibrium, on Florida profiles in which at least 70% of the
layers with a particle-size analysis carry at least 85% sand, and at shallow
targets. They should not be transferred to other soils, other targets, or other
products without repeating the evaluation.

## 5. Conclusions

The water-table depth at which a profile releases 1 cm of water converts an
error in a retention curve into an error in water-table position, which is what
drainage and water-table management in the Florida flatwoods are set against. In
578 sandy Florida profiles its reference value has a median of 31.7 cm and rests
on the wettest part of the curve, which the standardized laboratory heads sample
at four points for the median profile.

Propagated to *D*~1~, two of the four products under test reproduced the
reference median within 3.6 cm. None preserved the reference dispersion, ordered
the profiles detectably or beat a constant prediction of the mean at this target,
and out-of-fold recalibration lifted none above zero. ROSETTA 3 placed 98% of
profiles inside a 4.2 cm window, where the central 98% of the reference values
spanned 42.0 cm on the same profiles, and returned only 44 distinct values across
554 profiles. gSSURGO, reported apart because its curve was reconstructed here,
ordered the profiles inversely.

Part of this shortfall is expected, because single profiles differ in ways no map
at 30 m to 1 km resolves, but not all of it. A map kriged from the other
profiles reached a rank correlation of 0.43 at profiles it never saw, mostly
from neighbors within 17 km. ROSETTA 3, which runs on each profile's measured
texture and owes nothing to map support, ordered the profiles no better than
measured texture fitted out of fold, at 0.07 and 0.06: at this target total sand,
silt and clay carry almost no information. A mapped share of fine and very fine
sand did carry it, at 0.47 out of fold, which points to the sand-size
distribution, an input no product tested uses, as a property that distinguishes
these sands near saturation.

The conclusions hold on both saturation references, against references built
from fitted van Genuchten curves, with monotone measured curves, under stricter
population criteria and under spatially clustered intervals. On the profiles
common to all products POLARIS joins gSSURGO in a detectable inverse association.
At deeper targets and larger release thresholds the texture-driven products order
the profiles better, but that skill is largely the measured-texture component,
already available from a particle-size analysis at the site.

Every product under test, and gSSURGO, under-predicted the rise in retention from
the eluvial E horizon to the spodic Bh horizon of the same profile, in 67 to 86%
of profiles. Because the Bh lies above the reference *D*~1~ in only 27 of 578
profiles, this is a property of the retention curves of spodic horizons that
bears on deeper targets rather than on *D*~1~. No product takes organic carbon,
extractable aluminum or an index of spodicity as an input, which is consistent
with, but does not establish, the omission of spodic-horizon properties as the
cause.

Regional agreement, dispersion and discrimination are separable properties of a
predicted hydraulic surface, and they are the components of established
efficiency decompositions. Reported beside an aggregate error statistic they
separated products that the error statistic alone would not have, and where such
products inform site-specific decisions in these soils they should be reported.


## Data Availability Statement

The measured data are the Florida block of the GSHP database (Gupta et al.,
2022a), archived by those authors at https://doi.org/10.5281/zenodo.6640246 under
a Creative Commons Attribution 4.0 license. The harmonized Florida extract used
here, the analysis code, and every derived quantity are held in a repository that
will be made publicly available at
https://github.com/HugoMachadoRodrigues/florida-drainage-modeling on acceptance,
and are available from the corresponding author before then; a copy was provided
to the editorial office for verification during review; the GSHP extract is
redistributed there under that license with attribution to its authors. Product
extractions rely on POLARIS v1.0, gSSURGO via Soil Data Access, the ROSETTA 3
interface, SOLUS100, CoGTF and the maps of Schaap et al. (2024). The endpoint of
each, the unit conversion it requires and the rule matching a measured horizon to
its native depth interval are given in `analysis/00_acquire_products.R`. That
script also re-fetches a random sample of eight stored layers from the endpoints
and compares what it retrieves against the stored values: of the 24 product
columns it can check, 19 reproduce exactly on every sampled layer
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
administration; resources; supervision; writing, review and editing. **Kourosh
Mohammadi:** Writing, review and editing.

## Conflict of Interest Statement

The authors declare no conflict of interest.

## Declaration of Generative AI and AI-Assisted Technologies

During the preparation of this work the authors used Grammarly in order to check
grammar and improve the readability and language of the manuscript. After using
this tool the authors reviewed and edited the content as needed and take full
responsibility for the content of the published article.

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
(1988). *Characterization data for selected Florida soils* (Soil Science Research
Report No. 88-1). University of Florida.

Carlisle, V. W., Sodek, F., Collins, M. E., Hammond, L. C., & Harris, W. G.
(1989). *Characterization data for selected Florida soils* (Soil Science Research
Report No. 89-1). University of Florida.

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

## Figure captions

**Fig. 1.** The evaluated population. (a) The 1,003 Florida profiles carrying a
complete measured retention curve, with the 578 eligible profiles marked, those in
which at least 70% of the layers with a particle-size analysis carry at least 85%
sand.
(b) Share of profiles in which a spodic Bh horizon was described in the field,
in 0.5° cells shown where at least five profiles fall: 0.15 in the panhandle
against 0.34 in the peninsula, a difference present in the profile counts before
any cell is drawn and surviving every cell size and count threshold tested
(Table 8). (c) Depth to the shallowest Bh. (d) Profile median sand content.

**Fig. 2.** Retention and prediction bias over the 4,077 measured layers
containing at least 85% sand, each product on its own layers after the parameter
screen of Section 2.5 (Table 10). (a) Median measured water content against
matric suction, with each product's median prediction. (b) Median difference,
prediction minus measurement, at each of the ten standardized heads; positive
means too wet. The shaded band marks 3.5 to 60 cm. The four products under test
are POLARIS, ROSETTA 3, SOLUS100 with ROSETTA 3 and the maps of Schaap et al. (2024); gSSURGO is the
survey-derived comparison, whose curve was reconstructed from three anchors, and
CoGTF, trained on these records, is in sample and shown only as an illustration
of an upper bound.

**Fig. 3.** The spodic Bh horizons against the eluvial E horizons of the same
profile, each taken as the median over its layers containing at least 85% sand.
Bias is prediction minus measurement in volumetric water content, averaged over
the 30, 45 and 60 cm heads. Each arrow runs from the median bias at E to the median bias
at Bh, and the percentage is the share of paired profiles in which the product
under-predicts the measured rise. Every arrow points down: each product's bias is
lower at Bh than at E, so its predicted rise from E to Bh falls short of the
measured one, which for the two products too wet at E moves the estimate toward
the measurement. It does not mean the product places Bh drier than E, which
happens in 7 to 31% of profiles. The Bh lies above the reference *D*~1~ in only
27 of the 578 eligible profiles, so this is a horizon-scale result. CoGTF,
trained on these records, is in sample.
Schaap et al. in the figure denotes the maps of Schaap et al. (2024).

**Fig. 4.** Regional agreement against discrimination for *D*~1~, the water-table depth at which a profile under hydrostatic equilibrium has released 1 cm of water, over the
578 eligible profiles: the median error (median prediction minus median
reference) on the like-for-like saturation reference
against the Spearman rank correlation with the reference values, with 95%
bootstrap intervals over profiles. None of the four products under test has a
rank correlation distinguishable from zero, and gSSURGO's is negative. The black
symbols are two of the out-of-sample benchmarks of Table 4, the map kriged with no
profile within 1 km and measured texture fitted out of fold, neither of which sees
the profile it predicts. CoGTF, trained on these records, is in sample and drawn
only as an illustration of an upper bound, not as a competing product. In the
shaded region a product cannot order sites usefully.
Schaap et al. in the figure denotes the maps of Schaap et al. (2024).

**Fig. 5.** Predicted against reference *D*~1~, the water-table depth at which a profile under hydrostatic equilibrium has released 1 cm of water, one panel per product, over the
eligible profiles for which that product supplies complete parameters after the
physical parameter screen. The solid line is 1:1, the dashed line the least squares fit, and the
marginal densities show the reference distribution against the predicted one;
their asymmetry is the compression of predicted variance. The panel labeled
Schaap et al. shows the maps of Schaap et al. (2024). CoGTF is the in-domain
comparison, trained on these records and so in sample, and gSSURGO the survey-derived comparison
whose curve was reconstructed from three anchors; one gSSURGO profile, at 106.9
cm, lies beyond the axes.

**Fig. 6.** Semi-variograms of *D*~1~, the water-table depth at which a profile under hydrostatic equilibrium has released 1 cm of water, estimated with the robust
estimator of Cressie and Hawkins over lags to 400 km on great-circle distances,
each product on its own profiles. (a) All seven fitted models on one axis, which is how the sills are
compared: a series with a sill of 0.5 cm^2^ drawn on an axis reaching 94 is a
flat line whatever its structure. (b) to (h) Each series on its own axis, which
is how the nugget and the ranges are read; the ninth slot gives the key and a note on how to read them. CoGTF, trained on these records, is in sample.
Schaap et al. in the figure denotes the maps of Schaap et al. (2024).

**Fig. 7.** Correlation with the reference values for the drained volume *V*(*d*),
the water released by the profile when the water table stands at depth *d*, at
four water-table depths and at *D*~1~. (a) Spearman rank correlation as computed.
(b) Pearson correlation after partialling out depth-weighted measured sand and
clay over 0 to 120 cm and maximum measured depth; the control is linear, so the
two panels are not the same statistic. The shaded band is where a
correlation cannot order sites usefully. CoGTF, trained on these records, is drawn
for completeness; its correlations are in sample.
Schaap et al. in the figure denotes the maps of Schaap et al. (2024).

**Fig. 8.** Trimmed dispersion ratio of *D*~1~ (standard deviation of the
prediction over that of the reference, each trimmed of 5% at each end) against
the sand threshold defining the evaluated population, for the unfiltered
population and for each threshold at the 70% layer fraction used throughout. A texture-driven prediction narrows as the textural range narrows,
while the out-of-sample map benchmark of Table 4, refitted within each population
and drawn in black, holds 0.48 to 0.59 across all 19 population definitions
tested, including no filter at all. CoGTF, trained on these records, is in sample.
Schaap et al. in the figure denotes the maps of Schaap et al. (2024).


---

## Tables

**Table 1.** The six evaluated products, the learner producing each, its inputs,
native resolution, and the number of eligible profiles for which it supplies a
complete parameter set for every layer before screening. Rows run in the order
used throughout: the four products under test, which supply retention parameters
directly and were not trained on these records, then the survey-derived
comparison, then the in-domain comparison.

| Product | Learner | Inputs | Resolution | Profiles |
|---|---|---|---|---|
| POLARIS | Random forest (DSMART-HPC) | environmental covariates, SSURGO | 30 m | 577 |
| ROSETTA 3 | Neural network, 1,000 bootstrap replicas | measured sand, silt, clay (R3H2) | point | 554 |
| SOLUS100 + ROSETTA 3 | Tree ensemble feeding a neural network | covariates to particle size and bulk density, then R3H3 | 100 m | 459 |
| Schaap et al. (2024) | Neural network on machine-learned maps | SoilGrids+ property maps (R3H3) | 100 m, 7 depths | 552 |
| gSSURGO ‡ | Not learned; curve reconstructed here | expert-delineated map unit components | polygon | 309 |
| CoGTF † | Random forest | environmental covariates, global | 1 km | 553 |

† In-domain comparison, not a product under test: the Florida observations lie
inside its training data, so its result is in sample. ‡ Survey-derived comparison: gSSURGO supplies no
retention parameters, and its curve was solved here from three anchors. Counts
after screening are in Table 3 and in Table 7.

**Table 2.** The two saturation references. The measurements begin at 3.5 cm
suction; each product defines its own θ~s~ at zero suction. Both references are
computed for every product and every criterion; the clamp is the reporting
default and the alternative is given in full in Table 12.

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

**Table 7.** The four evaluation criteria for *D*~1~, the water-table depth at which a profile under hydrostatic equilibrium has released 1 cm of water, across the 578 eligible
profiles, each product on its own profiles after parameter screening, on the
clamped saturation reference of Table 2. The columns are the four criteria of
Section 2.5 in order: regional agreement (median prediction minus median
reference), dispersion (trimmed γ, the ratio of predicted to reference standard
deviation, each trimmed of 5% at each end), discrimination (Spearman ρ) and utility
against a constant (debiased Nash-Sutcliffe efficiency, dbNSE, which is zero for a
constant prediction of the mean), with the attainable ceiling on the last; below
them are the two out-of-sample benchmarks of Table 4 for scale.
Intervals are 95% bootstrap over profiles, 2,000 replicates.

| Product | Profiles | Median error (cm) | Trimmed γ | Spearman ρ (95% CI) | dbNSE | Ceiling |
|---|---|---|---|---|---|---|
| POLARIS | 573 | −13.8 | 0.12 | 0.03 (−0.05, 0.12) | −0.03 | 0.0005 |
| ROSETTA 3 | 554 | **−2.5** | **0.08** | 0.07 (−0.02, 0.15) | −0.00 | 0.0017 |
| SOLUS100 + ROSETTA 3 | 459 | −3.6 | 0.10 | 0.00 (−0.10, 0.10) | −0.02 | 0 |
| Schaap et al. | 228 | +4.4 | 0.55 | −0.03 (−0.16, 0.10) | −0.31 | 0.0001 |
| gSSURGO ‡ | 289 | −7.2 | 0.27 | **−0.28 (−0.39, −0.16)** | −1.20 | 0 |
| CoGTF † | 553 | +0.7 | 0.70 | **0.72 (0.67, 0.77)** | +0.51 | 0.5110 |
| Map benchmark § | 578 | −0.2 | 0.53 | **0.43 (0.35, 0.50)** | +0.18 | 0.1906 |
| Texture benchmark § | 578 | −0.5 | 0.15 | 0.06 (−0.02, 0.14) | +0.00 | 0.0087 |

The reference *D*~1~ has a median of 31.7 cm and a 1st to 99th percentile span of
41.6 cm over the 578 eligible profiles. Bold marks the rank correlations
distinguishable from zero and the ROSETTA 3 combination of the closest agreement
among the products under test with the narrowest dispersion. The same criteria on
the native saturation reference are in Table 12. † In-domain comparison, trained
on these records, not a product under test; its values are in sample and
illustrate an upper bound only. ‡ Survey-derived comparison whose curve was
reconstructed from three anchors, none in the interval that determines *D*~1~.
§ Out-of-sample benchmark, each profile predicted without its own value: the map
benchmark by kriging from other profiles with none within 1 km, the texture
benchmark by a model of measured texture fitted out of fold (Section 2.5).


