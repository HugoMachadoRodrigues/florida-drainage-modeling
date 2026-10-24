## 1. Introduction

In the flatwoods of Florida the water table is shallow and seasonally dynamic
[1,2], and drainage design,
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
[3,4], random forests disaggregate legacy
soil surveys onto 30 m grids [5], and tree ensembles predict
soil properties from environmental covariates across continents [6,7]. Those covariates are geospatial layers, many of
which are remotely sensed or derived from remotely sensed data: 30 m elevation
and airborne radiometric estimates of uranium, thorium and potassium for POLARIS
[5]; terrain attributes, MODIS and Landsat layers, gridded
climate, land cover, geology and legacy soil maps for the SoilGrids+ maps of
Ramcharan et al. [8], on which the Schaap et al. product is built; terrain, climate, vegetation and soil
covariates at 1 km for CoGTF, the covariate-based geotransfer functions [6]; and environmental covariate
stacks joined to soil survey data for SOLUS100, the Soil Landscapes of the United States at 100 m [7]. The outputs
feed irrigation scheduling, drainage design, trafficability assessment and
catchment water balance, often as the only available description of the
subsurface [9–11].

Most of these products are maps. They assign one value to a grid cell 30 m to
1 km across, or to a survey polygon, and an evaluation against measured profiles
compares that value with a single pit. Variation from one profile to the next
that a map's covariates do not resolve at its support cannot be reproduced by any
map, so part of any shortfall measured in this way is expected. How large that
part is has to be measured rather than assumed, and that requires a benchmark
tested only on profiles it has not seen.

Florida sands pose a second difficulty. Many carry a spodic Bh horizon in which
illuvial organic matter and aluminum bridge the sand grains, altering the
pore-size distribution in a way that particle size and bulk density do not record
[12–14]. Particle size and
bulk density are the inputs of the pedotransfer model on which three of the
products evaluated here are built, and no product tested takes organic carbon,
extractable aluminum or an index of spodicity as an input. Whether the products
reproduce the difference in retention between a Bh horizon and the eluvial E
horizon of the same profile bears directly on the wet end of the curve. The state holds an
unusually deep laboratory archive with which to test it [15–17], harmonized in the Global Soil Hydraulic Properties
database [18].

A common evaluation compares predicted with measured hydraulic properties and
reports an aggregate error statistic: root-mean-square error, mean error, or
coefficient of determination. Functional evaluation, in which parameters are
propagated through the model that will consume them, was proposed three decades
ago [19] and applied periodically since [20–23].
Nasta et al. [20] ran its two-stage design, parametric then functional, across
three European databases and two functional targets, found that predictive skill
deteriorates from the first stage to the second, and attributed the precision of
ROSETTA in simulated water storage partly to its being "somewhat unable to
reflect large parametric variability" in their data. Where no measurement exists,
products can only be compared with each other [24]. An
aggregate error does not by itself show whether between-site variation has been
preserved, because a predictor fitted under squared error estimates a conditional
mean, which approaches the population mean where its covariates carry little
information. That smoothing is not a defect of the learner: kriging smooths for
the same reason, and where spatial variability is itself the quantity of
interest the accepted remedy is conditional simulation rather than the estimate
[25]. The components of established efficiency decompositions
separate the properties involved [26–28], and they are reported here under three names: **regional agreement**,
whether the central tendency of the prediction matches that of the reference;
**dispersion**, whether the spread of the predictions matches the reference
spread; and **discrimination**, whether their ordering matches the reference
ordering.

This study defines *D*~1~, the water-table depth at which a profile under
hydrostatic equilibrium has released 1 cm of water, as a shallow-drainage
diagnostic for Florida sands, and propagates six products to it against that
archive. It asks two questions. Do the products reproduce the measured rise in
retention from the E horizon to the Bh horizon of the same profile? And at
*D*~1~, do they reproduce the regional median, the dispersion among profiles and
their ordering, and how much of what they miss could a prediction reach at a
profile it has not seen? Our hypothesis was that agreement in the regional median
would not imply that between-site information had been preserved. The aim is not
to rank the products.

## 2. Materials and Methods

### 2.1. Reference Measurements and Evaluated Population

Measured water-retention data were taken from the Florida block of the Global
Soil Hydraulic Properties database (GSHP) [18], which harmonizes
laboratory determinations at standardized pressure heads. The Florida records
originate in the University of Florida soil characterization program [15–17] and substantially predate that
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
85% sand, which is the sand content at which the USDA sand class begins [29] rather than a value chosen here. The full class
definition
adds a condition on silt and clay, so this criterion also admits some loamy
sands; applying the complete definition leaves the layer-scale result unchanged
(Section 3.1, Table 10). Profile-scale results are reported for the
578 profiles in which at least 70% of the measured layers that carry a
particle-size analysis meet the sand criterion, referred to below as the eligible
population; the 28 layers of those profiles without one, 23 of them organic O
horizons, do not enter the fraction. A profile criterion is required
because the propagated quantity integrates over the whole profile, so a single
loamy layer within the drained column would govern the result. Unlike the sand
content, the 70% fraction has no external basis; it is therefore swept rather
than defended, and Section 3.8 reports the result across 19 definitions of the
evaluated population. Figure 1 shows the profiles, the spodic horizons within them,
and the textural range of the archive.

![](manuscript/build_hydrology/embed_studyarea_map.png){width=5.46in}

**Figure 1.** The evaluated population. (a) The 1,003 Florida profiles carrying a
complete measured retention curve, with the 578 eligible profiles marked.
(b) Share of profiles in which a spodic Bh horizon was described in the field,
in 0.5° cells shown where at least five profiles fall: 0.15 in the panhandle
against 0.34 in the peninsula, a difference present in the profile counts before
any cell is drawn and surviving every cell size and count threshold tested
(Table 8). (c) Depth to the shallowest Bh. (d) Profile median sand content.

### 2.2. Products Evaluated and Their Learners

Six products were queried at the coordinate and depth interval of every measured
horizon and converted to canonical units (Table 1). Five supply van Genuchten
parameters directly, and four of them are the products under test: POLARIS,
ROSETTA 3, SOLUS100 with ROSETTA 3, and the maps of Schaap et al. [30]. The
fifth, CoGTF, was trained on these Florida records; it is reported as an
in-domain comparison, and no conclusion below rests on it. The sixth, gSSURGO, the Gridded Soil Survey Geographic database,
supplies no hydraulic parameters, and its curve had to be reconstructed here; it
is therefore reported throughout as a survey-derived comparison and is not
counted among the products under test.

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
| Schaap et al. [30] | Neural network on machine-learned maps | SoilGrids+ property maps (R3H3) | 100 m, 7 depths | 552 |
| gSSURGO ‡ | Not learned; curve reconstructed here | expert-delineated map unit components | polygon | 309 |
| CoGTF † | Random forest | environmental covariates, global | 1 km | 553 |

⟦TFOOT⟧† In-domain comparison, not a product under test: the Florida observations lie
inside its training data, so its result is in sample. ‡ Survey-derived comparison: gSSURGO supplies no
retention parameters, and its curve was solved here from three anchors. Counts
after screening are in Table 3 and in Table 7.

**Artificial neural network ensembles.** ROSETTA 3 [4] is a
neural network calibrated on 1,000 bootstrap replicas, applied here to measured
sand, silt and clay. Schaap et al. [30] apply the same network to the
machine-learned property maps of Ramcharan et al. [8].

**Tree ensembles.** POLARIS [5] applies random forests within
the DSMART-HPC algorithm to disaggregate the soil survey onto a 30 m grid.
SOLUS100 [7] predicts particle size fractions and bulk density
from environmental covariates with tree-based learners, which are then passed to
ROSETTA 3. CoGTF [6] predicts retention parameters directly
from environmental covariates with random forests.

**Survey-derived, curve reconstructed.** gSSURGO [31]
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
density and so ran as R3H3, the member on which the Schaap et al. [30] maps are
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

### 2.3. The Reference Release Depth and How It Is Constructed

For a profile of layers with van Genuchten parameters (α~j~, *n*~j~,
θ~r,j~, θ~s,j~) and a water table at depth *d*, the water content at depth *y*
below the land surface under hydrostatic equilibrium is θ evaluated at suction
*h* = *d* − *y*, using the parameters of the horizon containing *y*, or of the
nearest described horizon where none does. The drained volume is

$$V(d)=\int_{0}^{d}\left[\theta_{s}(y)-\theta\!\left(y,\;h=d-y\right)\right]\mathrm{d}y$$

This is the hydrostatic, drained-to-equilibrium relation used by field-scale
drainage models [32] and treated analytically for layered profiles by
Xiao et al. [33]. Because suction above a hydrostatic water table equals height
above it, an error in the retention curve appears directly as an error in depth.
The nearest-horizon rule, applied identically to the measurements and to every
product, acts above the reference *D*~1~ in 45 of the 578 profiles: 38 whose
first described horizon begins below the surface, by at most 30 cm, 2 with a gap
between described horizons, and 5 whose reference *D*~1~ lies below the deepest
described horizon. *D*~1~ is not censored at the measured depth, unlike *D*~q~ in Section 3.7.
It was evaluated on a 1 cm grid with water contents following the Mualem
constraint *m* = 1 − 1/*n* [34,35].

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
releases in finite time [36,37]. Applying the identical
construct to measurements and to predictions makes the comparison internally
consistent; it does not make either side a field observation.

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
and 45 cm, for the median profile, and two to six across profiles (Table 12).
And the measurements begin at 3.5 cm suction while each product
defines its own θ~s~ at zero suction, so a decision is required about the
saturation reference. Both saturation references are computed and both are
reported (Table 2). On the clamped reference, the default, θ~s~(*y*) in Eq. (1)
is replaced by θ(*y*, *h* = 3.5 cm), and θ(*y*, *h*) is held at that value for
*h* < 3.5 cm, for the measurements and every product alike. The
like-for-like clamp is the reporting default because it compares products only
over the interval the measurements constrain; the alternative is in Table 12, and no conclusion differs between them.

**Table 2.** The two saturation references. The measurements begin at 3.5 cm
suction; each product defines its own θ~s~ at zero suction. Both references are
computed for every product and every criterion; the clamp is the reporting
default and the alternative is given in full in Table 12.

| Reference | What it compares | Advantage | Limitation |
|---|---|---|---|
| Native saturation | the complete product, from its own θ~s~ at *h* = 0 | keeps the product's saturated water content | mixes an error in saturation with an error in curve shape near saturation, where no measurement constrains either |
| Clamped at 3.5 cm | the interval common to the measurements and every product | like-for-like: every side at the same head | does not evaluate error between 0 and 3.5 cm suction |

⟦TFOOT⟧Moving from the native to the clamped reference shifts *D*~1~ by a paired median
of 2.8 cm for POLARIS, 2.1 cm for gSSURGO, 0.6 cm for Schaap et al., 0.2 cm for
CoGTF and less than 0.1 cm for the two remaining ROSETTA-based arms, the size of
the shift being set by how much a product drains between 0 and 3.5 cm suction.
The sign of every median error, the ordering of every trimmed dispersion ratio
and the ordering of every rank correlation are identical on the two references,
and no product under test reaches a debiased efficiency of zero on either.

### 2.4. Horizon-Scale Error and Its Pedological Stratification

Horizon-scale error is the bias in water content, prediction minus measurement,
averaged over the 30, 45 and 60 cm heads, where the measured curve falls most steeply. Horizons are
stratified by USDA designation [38].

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

### 2.5. Evaluation Criteria

**Parameter screening.** Before any integration, each product's parameters were
screened against physical bounds: α between 10^-4^ and 0.5 cm^-1^, *n* > 1,
θ~s~ > θ~r~, and θ~s~ between 0.15 and 0.80 cm^3^ cm^-3^, the range of a possible
porosity. The bounds were set on physical
grounds rather than tuned to the outcome. The screen removes 70 divergent gSSURGO
fits, reaching α = 4.09 × 10^10^ cm^-1^, and 1,154 Schaap et al. nodata
sentinels, which carry *n* exactly 1 and which the accompanying status field
reports as valid. An inadmissible parameter set does not produce a large error in
*D*~1~; it does not describe a soil, so any depth computed from it would be
arbitrary rather than merely inaccurate. Counts are in Table 3.

**Table 3.** The physical bounds applied to every product's parameters before any integration, with what each bound removes. The bounds are stated rather than tuned. Two products lose material for reasons of the extraction rather than of the model: 1,154 Schaap et al. nodata sentinels, which carry *n* exactly 1, and 70 divergent gSSURGO fits.


| Product | Layers with finite α and *n* | Admissible | Removed | % | Reason |
|---|---|---|---|---|---|
| POLARIS | 5,993 | 5,979 | 14 | 0.2 | 14 with θ~s~ above 0.80 |
| ROSETTA 3 | 5,880 | 5,880 | 0 | 0.0 | none |
| SOLUS100 + ROSETTA 3 | 5,834 | 5,834 | 0 | 0.0 | none |
| Schaap et al. | 5,884 | 4,730 | 1,154 | 19.6 | 1,154 nodata sentinels carrying *n* = 1 exactly, reported as valid by the status field |
| gSSURGO | 2,937 | 2,867 | 70 | 2.4 | 70 divergent fits with α above 0.5 cm^−1^, maximum 4.09 × 10^10^ cm^−1^ |
| CoGTF | 5,844 | 5,842 | 2 | 0.0 | 2 with θ~s~ above 0.80 |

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
scales and a sweep of the trimming fraction from 0 to 20% are in Table 12; the robust scales rank the products identically, and the ranking is
unchanged for any trimming fraction from 2.5 to 20%.

**Discrimination.** The Spearman rank correlation ρ and the ordinary least
squares slope of predicted on reference values. The correlation addresses whether
a product orders the profiles correctly, which is independent of whether it
spreads them correctly.

**The same three quantities in the metrics of the prior functional evaluations.**
So that the results can be placed beside published work rather than only read on
their own terms, each stage is also reported in the statistics those studies use
[20,24].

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

Each empirical variogram is summarized by the model of Nasta et al. [20], with a nugget restored and fitted both with one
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

**Why the target is not transformed.** The estimator above squares differences,
so one outlying pair can dominate a lag class, and a skewed target is commonly
transformed before a variogram is estimated. That would be the wrong repair here:
the reference is the one series already close to symmetric, and a logarithm makes
it worse, while every product under test, and gSSURGO, stays right-skewed after
one (Table 14). The heavy tails are handled instead by the robust
estimator of Cressie and Hawkins [39], which replaces the mean square
difference by

$$\bar{\gamma}(h)=\frac{1}{2}\left[\frac{1}{N(h)}\sum_{i=1}^{N(h)}
\left|z(x_{i})-z(x_{i}+h)\right|^{1/2}\right]^{4}
\Big/\left(0.457+\frac{0.494}{N(h)}+\frac{0.045}{N(h)^{2}}\right)$$

and reduces the influence of any one pair. The robust estimate is the reporting
default.

Table 9 and Table 13 give both stages in full.

**Utility against a constant.** Debiased Nash-Sutcliffe efficiency (dbNSE, written NSE~db~ in Eqs. (7) and (8)), computed
after removing each product's mean offset, so that it answers one question: does
the product carry more information than predicting the population mean at every
site? Zero means it does not.

**The three criteria are linked, and the link sets a ceiling.** For a prediction
from which the mean offset has been removed, the Nash-Sutcliffe efficiency can be
written as a function of the Pearson correlation *r* and the untrimmed
dispersion ratio γ alone. This follows established decompositions of model efficiency [26–28] and is used here as a diagnostic rather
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
benchmark draws on nothing finer than the coarsest product grid; exclusion radii
of 0, 5 and 10 km are reported as well. The texture benchmark, the fair comparison for ROSETTA 3, is a linear model of the reference *D*~1~ on depth-weighted
measured sand and clay over 0 to 120 cm and on maximum measured depth, the
covariates of the texture control of Section 3.7, fitted on nine folds and
applied to the tenth. The series benchmark predicts each profile by the mean
reference *D*~1~ of the other profiles mapped to the same soil component,
excluding any within 1 km, and by the mean of the training folds where no such
profile exists. Each benchmark uses reference values from other profiles, which
no product has, so it shows how much between-site information is attainable at
this sampling density, not what a product should be expected to recover.

**Table 4.** The reference *D*~1~: its reliability, its structure by mapped soil series, and what a prediction reaches at profiles it has not seen. The reliability recomputes the reference 500 times per profile with whole measured-minus-fitted residual curves resampled; an error that displaces a whole curve leaves no residual, so it is a partial estimate.

⟦TFOOT⟧**(a) Reliability, and each product's Spearman ρ with the reference as computed and as corrected for attenuation by it.**

| Quantity | Value |
|---|---|
| Variance of the reference *D*~1~ across profiles | 88.00 cm^2^ |
| Variance within profiles across replicates | 9.88 cm^2^ |
| **Reliability, 1 − Var(error)/Var(total)** | **0.89** |


| Product | As computed | Disattenuated | Shift |
|---|---|---|---|
| POLARIS | +0.032 | +0.034 | +0.002 |
| ROSETTA 3 | +0.066 | +0.070 | +0.004 |
| SOLUS100 + ROSETTA 3 | +0.001 | +0.002 | 0.000 |
| Schaap et al. | −0.026 | −0.027 | −0.002 |
| gSSURGO | −0.280 | −0.297 | −0.017 |
| CoGTF | +0.720 | +0.764 | +0.044 |

⟦TFOOT⟧**(b) Structure by mapped soil series: the intraclass correlation (ICC), over the series holding at least two profiles, with the within-series variance.**

| Quantity | ICC | Profiles | Series | Within-series variance |
|---|---|---|---|---|
| Reference *D*~1~ | 0.155 | 525 | 100 | 73.16 cm^2^ |
| Profile sand | 0.589 | 525 | 100 | 3.2 %^2^ |

⟦TFOOT⟧**(c) Between-series dispersion ratio: the SD of the series means of the prediction over that of the reference.**

| Product | Series | SD of series mean reference (cm) | SD of series mean prediction (cm) | Ratio |
|---|---|---|---|---|
| POLARIS | 100 | 6.44 | 1.23 | 0.192 |
| ROSETTA 3 | 95 | 6.34 | 0.70 | 0.110 |
| SOLUS100 + ROSETTA 3 | 87 | 6.63 | 0.75 | 0.113 |
| Schaap et al. | 40 | 4.39 | 2.85 | 0.649 |
| gSSURGO | 59 | 6.58 | 9.29 | 1.412 |
| CoGTF | 97 | 6.21 | 5.29 | 0.851 |

⟦TFOOT⟧**(d) Out-of-sample benchmarks over the 578 eligible profiles, each profile predicted without its own value.**

| Benchmark | Profiles | Median error (cm) | Trimmed γ | *r* | Spearman ρ (95% CI) | dbNSE |
|---|---|---|---|---|---|---|
| Map: kriged from other profiles, no exclusion | 578 | −0.3 | 0.545 | +0.483 | +0.479 (+0.41, +0.55) | +0.227 |
| Map: kriged from other profiles, none within 1 km (reported) | 578 | −0.2 | 0.526 | +0.437 | +0.432 (+0.35, +0.50) | +0.180 |
| Map: kriged from other profiles, none within 5 km | 578 | +0.4 | 0.454 | +0.345 | +0.363 (+0.29, +0.44) | +0.109 |
| Map: kriged from other profiles, none within 10 km | 578 | +0.5 | 0.365 | +0.278 | +0.286 (+0.21, +0.36) | +0.069 |
| Series: mean of the other profiles in the same mapped component | 578 | −0.3 | 0.477 | +0.263 | +0.249 (+0.17, +0.32) | −0.027 |
| Texture: measured texture, out of fold | 578 | −0.5 | 0.147 | +0.093 | +0.063 (−0.02, +0.14) | +0.002 |

⟦TFOOT⟧**(e) The map benchmark on each product's own profiles, beside the product.**

| Product | Profiles | Benchmark ρ (95% CI) | Benchmark dbNSE | Product ρ | Product dbNSE |
|---|---|---|---|---|---|
| POLARIS | 573 | +0.440 (+0.37, +0.51) | +0.187 | +0.032 | −0.029 |
| ROSETTA 3 | 554 | +0.442 (+0.37, +0.51) | +0.188 | +0.066 | −0.001 |
| SOLUS100 + ROSETTA 3 | 459 | +0.424 (+0.34, +0.50) | +0.179 | +0.001 | −0.021 |
| Schaap et al. | 228 | +0.289 (+0.15, +0.41) | +0.023 | −0.026 | −0.315 |
| gSSURGO | 289 | +0.453 (+0.36, +0.54) | +0.196 | −0.280 | −1.202 |
| CoGTF | 553 | +0.418 (+0.34, +0.49) | +0.159 | +0.720 | +0.509 |

**Intervals.** Intervals are bootstrap resamples, 2,000 replicates except for the
shape adjustment reported in Section 3.2, which uses 1,000. Two sets of
intervals are not bootstrapped: the regional shares of Table 8(b) carry score
intervals and their difference a normal-approximation interval, and the partial
correlations of Section 3.7 carry Fisher *z* intervals. For quantities
reported at a single target the resampling unit is the profile. For the depth family of
Section 3.7 (Table 5) it is the mapped soil component, because many profiles
share one, and the band is simultaneous rather than pointwise, so that it covers
all five evaluated targets jointly with 95% probability; the threshold family
of Table 17 carries pointwise intervals over profiles. The 578 profiles fall in 153 components,
with a median of 2 profiles each and the largest holding 3.3% of the sample. The
component of a profile is the dominant gSSURGO map-unit component at its
coordinate, named for its soil series; the 100 components holding at least two
profiles, 525 profiles in all, are the series of the intraclass correlation of Table 4(b); the between-series
ratio of Table 4(c) uses, for each product, the components holding at least two
of its own profiles, 40 to 100. A profile with no mapped component, 3 here, is
its own singleton.
Construction and multipliers are in Table 5.

**Table 5.** The component-clustered simultaneous band and the cross-validated recalibration. The band resamples mapped soil components rather than profiles, reuses one draw at every target and applies a sup-t multiplier, so that it covers all five targets jointly with 95% probability; the multipliers are 2.32 to 2.43 against the 1.96 a pointwise normal interval would use. The slope in (b) is that of the in-sample recalibration of the reference on the prediction, *r*/γ, not the slope of prediction on reference that Section 3.4 reports.

⟦TFOOT⟧**(a) Spearman ρ with the reference at each target of the depth family, with simultaneous and pointwise 95% intervals.**

| Product | Target | Spearman | Simultaneous 95% | Pointwise 95% |
|---|---|---|---|---|
| POLARIS | *D*~1~ | +0.032 | (−0.08, +0.15) | (−0.06, +0.13) |
|  | V(30) | +0.022 | (−0.09, +0.13) | (−0.07, +0.12) |
|  | V(60) | +0.023 | (−0.10, +0.14) | (−0.07, +0.12) |
|  | V(90) | +0.084 | (−0.04, +0.20) | (−0.01, +0.19) |
|  | V(120) | +0.192 | (+0.07, +0.31) | (+0.09, +0.29) |
| ROSETTA 3 | *D*~1~ | +0.066 | (−0.03, +0.16) | (−0.01, +0.14) |
|  | V(30) | +0.034 | (−0.07, +0.14) | (−0.05, +0.12) |
|  | V(60) | +0.336 | (+0.21, +0.47) | (+0.23, +0.44) |
|  | V(90) | +0.411 | (+0.29, +0.54) | (+0.31, +0.51) |
|  | V(120) | +0.508 | (+0.40, +0.62) | (+0.42, +0.60) |
| SOLUS100 + ROSETTA 3 | *D*~1~ | +0.001 | (−0.13, +0.13) | (−0.11, +0.10) |
|  | V(30) | −0.011 | (−0.14, +0.12) | (−0.12, +0.09) |
|  | V(60) | +0.144 | (+0.01, +0.27) | (+0.04, +0.25) |
|  | V(90) | +0.209 | (+0.08, +0.34) | (+0.11, +0.32) |
|  | V(120) | +0.311 | (+0.19, +0.43) | (+0.21, +0.41) |
| Schaap et al. | *D*~1~ | −0.026 | (−0.21, +0.16) | (−0.18, +0.13) |
|  | V(30) | −0.036 | (−0.23, +0.15) | (−0.19, +0.12) |
|  | V(60) | +0.049 | (−0.15, +0.25) | (−0.12, +0.21) |
|  | V(90) | +0.136 | (−0.06, +0.33) | (−0.03, +0.30) |
|  | V(120) | +0.206 | (+0.02, +0.39) | (+0.05, +0.36) |
| gSSURGO | *D*~1~ | −0.280 | (−0.44, −0.12) | (−0.41, −0.15) |
|  | V(30) | −0.261 | (−0.43, −0.10) | (−0.39, −0.13) |
|  | V(60) | −0.061 | (−0.26, +0.13) | (−0.22, +0.10) |
|  | V(90) | +0.104 | (−0.10, +0.30) | (−0.06, +0.26) |
|  | V(120) | +0.216 | (+0.02, +0.41) | (+0.05, +0.37) |
| CoGTF | *D*~1~ | +0.720 | (+0.65, +0.80) | (+0.65, +0.77) |
|  | V(30) | +0.704 | (+0.63, +0.78) | (+0.64, +0.76) |
|  | V(60) | +0.800 | (+0.74, +0.86) | (+0.74, +0.85) |
|  | V(90) | +0.762 | (+0.70, +0.82) | (+0.71, +0.81) |
|  | V(120) | +0.728 | (+0.66, +0.79) | (+0.67, +0.78) |

⟦TFOOT⟧**(b) Efficiency as issued (debiased), and after a free-slope affine recalibration fitted in sample and out of fold.**

| Product | Target | *n* | As issued | Best in-sample | Out-of-fold | Slope, reference on prediction |
|---|---|---|---|---|---|---|
| POLARIS | *D*~1~ | 573 | −0.029 | 0.000 | −0.008 | +0.113 |
| ROSETTA 3 | *D*~1~ | 554 | −0.001 | +0.002 | −0.005 | +0.425 |
| SOLUS100 + ROSETTA 3 | *D*~1~ | 459 | −0.021 | 0.000 | −0.011 | −0.074 |
| Schaap et al. | *D*~1~ | 228 | −0.315 | 0.000 | −0.025 | +0.016 |
| gSSURGO | *D*~1~ | 289 | −1.202 | +0.011 | −0.408 | −0.103 |
| CoGTF | *D*~1~ | 553 | +0.509 | +0.511 | +0.501 | +0.940 |
| POLARIS | V(120) | 573 | +0.029 | +0.050 | +0.035 | +0.605 |
| ROSETTA 3 | V(120) | 554 | +0.239 | +0.248 | +0.234 | +1.242 |
| SOLUS100 + ROSETTA 3 | V(120) | 459 | +0.063 | +0.092 | +0.071 | +0.641 |
| Schaap et al. | V(120) | 228 | −0.215 | +0.050 | +0.002 | +0.303 |
| gSSURGO | V(120) | 289 | −0.057 | +0.058 | +0.020 | +0.415 |
| CoGTF | V(120) | 553 | +0.542 | +0.546 | +0.535 | +0.921 |

**The identity, the ceiling and the calibration condition, derived.** Write *o*
for the reference values, *p* for a prediction from which the mean offset has
been removed, *r* for the Pearson correlation between them, and γ = SD(*p*)/SD(*o*)
for the dispersion ratio. The debiased Nash-Sutcliffe efficiency is then

$$\mathrm{NSE}_{\mathrm{db}} = 2\gamma r - \gamma^{2}$$

This is the Nash-Sutcliffe decomposition of Gupta et al. [26], specialized to a
mean-debiased prediction so that the bias term vanishes; the corresponding
mean-square-error skill decomposition is Murphy [28], and the efficiency built
directly from the three components is the Kling-Gupta efficiency of Gupta et al. [26], modified by Kling et al. [27]. It is an algebraic
identity and not an approximation: evaluated against the efficiencies computed
directly from the residuals, the largest absolute difference over the six
products is 1.8 × 10^-15^.

A user who cannot retrain a product can still rescale it. Differentiating with
respect to γ gives a maximum at γ = *r* of value *r*². The recalibrations
available in practice are affine with non-negative slope, which leaves *r*
unchanged, so where *r* < 0 the maximum over γ ≥ 0 is instead at γ = 0
with value 0, attained by predicting the population mean everywhere. The
attainable ceiling is therefore *r*² where *r* is non-negative and 0 where it is
negative. Quoting *r*² for a product whose Pearson correlation is negative would
overstate what rescaling can reach.

The same algebra supplies a calibration reference. For the population-optimal
squared-error predictor *f*\*(*X*) = E[*Y*|*X*], the tower property gives
Cov(*f*\*, *Y*) = Var(*f*\*), so *r* = SD(*f*\*)/SD(*Y*) = γ. A conditional-mean
predictor satisfies γ = *r*. This is a calibration condition rather than a
guarantee for a fitted model evaluated out of sample, so the excess over the
calibrated dispersion is reported as a diagnostic, in Table 6. It is taken
against max(*r*, 0) rather than against *r*, because where the correlation is
negative the calibrated dispersion is zero: a positive value means the product
emits dispersion its covariates do not justify. Here *r* and γ are Pearson-scale
quantities; the Spearman coefficient reported under discrimination is the
ordering statistic and the two are never substituted for one another.

**Table 6.** The efficiency identity evaluated per product: the untrimmed dispersion ratio γ = SD(*p*)/SD(*o*), on which the identity is exact, the Pearson correlation, the achieved debiased efficiency, the attainable ceiling with its 95% interval, and the calibration diagnostic γ − max(*r*, 0).

| Product | *n* | γ (untrimmed) | *r* (Pearson) | Achieved dbNSE | Ceiling | 95% CI on the ceiling | γ − max(*r*, 0) |
|---|---|---|---|---|---|---|---|
| POLARIS | 573 | 0.192 | +0.022 | −0.0286 | 0.0005 | 0.000 to 0.009 | 0.170 |
| ROSETTA 3 | 554 | 0.096 | +0.041 | −0.0014 | 0.0017 | 0.000 to 0.014 | 0.055 |
| SOLUS100 + ROSETTA 3 | 459 | 0.136 | −0.010 | −0.0212 | 0.0000 | 0.000 to 0.005 | 0.136 |
| Schaap et al. | 228 | 0.570 | +0.009 | −0.3148 | 0.0001 | 0.000 to 0.019 | 0.561 |
| gSSURGO | 289 | 0.998 | −0.103 | −1.2016 | 0.0000 | 0.000 to 0.000 | 0.998 |
| CoGTF | 553 | 0.760 | +0.715 | +0.5089 | 0.5110 | 0.440 to 0.588 | 0.046 |

**Table 7.** The four evaluation criteria for *D*~1~ across eligible profiles,
after parameter screening, on the clamped saturation reference of Table 2. The
columns are the four criteria of Section 2.5 in order: regional agreement,
dispersion, discrimination, and utility against a constant, with the ceiling on
the last, and below them the two out-of-sample benchmarks of Table 4 for scale.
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

⟦TFOOT⟧The reference *D*~1~ has a median of 31.7 cm and a 1st to 99th percentile span of
41.6 cm over the 578 eligible profiles. Bold marks the rank correlations
distinguishable from zero and the ROSETTA 3 combination of the closest agreement
among the products under test with the narrowest dispersion. The interquartile,
median absolute deviation and untrimmed dispersion ratios, and the same table on
the native reference, are in Table 12. † In-domain comparison, trained on these
records, not a product under test. ‡ Survey-derived comparison whose curve was
reconstructed from three anchors, none in the interval that determines *D*~1~.
§ Out-of-sample benchmark, each profile predicted without its own value: the map
benchmark by kriging from other profiles with none within 1 km, the texture
benchmark by a model of measured texture fitted out of fold (Section 2.5).

### 2.6. Sensitivity Analyses

Four sensitivities are reported with the results because each could change the
reading of the result: the saturation reference (Table 2), the restriction to
profiles common to all products and the construction of the measured curve
between its heads (Section 3.6), and the choice of target and threshold (Section
3.7). Four further analyses are reported in full in Tables 12 and 18, and summarized in Section 3.8: a sweep across 19
definitions of the evaluated population, the unrestricted 989-profile run,
demeaning within textural stratum, and the sensitivity of every dispersion ratio
to the robust scale and the trimming fraction. Both stages are additionally
reported in the metrics of the prior functional evaluations (Table 9 and Table 13); the semi-variogram comparison testing whether each product
reproduces the spatial structure of the reference is reported in Section 3.5 and
Table 14.

The grid on which Figure 1b is drawn is a display choice rather than a result, and
Table 8 sweeps it across nine settings and records what each constant defining
the evaluated population rests on; Section 3.8 reports the sweep.

**Table 8.** The five constants that decide which profiles are evaluated and how Figure 1b is drawn, with what each rests on. They do not have the same standing, and the difference is stated here rather than left to be inferred.

⟦TFOOT⟧**(a) Standing of each constant.**

| Constant | Value | What it rests on |
|---|---|---|
| Layer sand content | 85% | External. The sand content at which the USDA sand class begins [29]. The full class definition adds a condition on silt and clay, so this criterion also admits some loamy sands; Table 10 reports the strict class separately |
| Fraction of layers meeting it | 0.70 | A convention with no external basis, and swept for that reason. Table 18 crosses six sand thresholds with three fractions and adds the unfiltered population, 19 definitions in all |
| Minimum measured layers | 2 | Structural. The target integrates over a layered column, and one layer carries no vertical structure. Costs 11 of 1,003 profiles; the thickness rule then reduces the 992 to 989 |
| Grid cell of Figure 1b | 0.50 degrees | Display only. Swept in (b) below |
| Profiles required per cell | 5 | Display only. Swept in (b) below |

⟦TFOOT⟧**(b) The two display constants. The panhandle is taken as west of 83.5° W and the peninsula is divided at 29° N; the shares carry score intervals, and their difference a normal-approximation interval with a chi-square test, without continuity correction.**

| Check | Result |
|---|---|
| Share with a described Bh, panhandle, no grid | 0.150 of 247 profiles, 95% CI 0.111 to 0.200 |
| Share with a described Bh, north peninsula, no grid | 0.348 of 365 profiles, 95% CI 0.301 to 0.398 |
| Share with a described Bh, central and south peninsula, no grid | 0.332 of 391 profiles, 95% CI 0.288 to 0.381 |
| Peninsula minus panhandle, no grid | 0.190, 95% CI 0.134 to 0.246, *p* = 1.2 × 10^−8^ |
| Nine grids, cell 0.25/0.50/1.00 by floor 3/5/10 | difference 0.191 to 0.240, positive in 9 of 9 |
| Panhandle boundary moved from 85.0° W to 82.5° W (default 83.5° W) | difference 0.183 to 0.197, positive in 11 of 11 |
| Agreement between resolutions, floor removed | Spearman 0.791 for 0.25 against 0.50 degrees, 0.691 for 0.50 against 1.00 and 0.546 for 0.25 against 1.00 |

⟦TFOOT⟧**(c) The nine grids in full.**

| Cell, degrees | Profiles per cell required | Cells shaded | Profiles in a shaded cell | Panhandle, mean cell share | Peninsula, mean cell share | Difference |
|---|---|---|---|---|---|---|
| 0.25 | 3 | 110 | 85% | 0.127 | 0.361 | +0.234 |
| 0.25 | 5 | 80 | 75% | 0.122 | 0.362 | +0.240 |
| 0.25 | 10 | 25 | 37% | 0.139 | 0.355 | +0.216 |
| 0.50 | 3 | 47 | 82% | 0.120 | 0.336 | +0.216 |
| 0.50 | 5 | 42 | 80% | 0.120 | 0.317 | +0.197 |
| 0.50 | 10 | 31 | 73% | 0.114 | 0.346 | +0.232 |
| 1.00 | 3 | 12 | 72% | 0.132 | 0.357 | +0.225 |
| 1.00 | 5 | 12 | 72% | 0.132 | 0.357 | +0.225 |
| 1.00 | 10 | 11 | 71% | 0.132 | 0.322 | +0.191 |

### 2.7. Software and Reproducibility

All computation is in R 4.6.1 [40], using base packages and, for
the Florida outline and land mask of the study-area figures, the contributed
package maps 3.4.3 [41], and the acquisition script that re-fetches the product values uses the contributed packages terra and httr2; the platform of record is given with
the code. Every derived quantity has a producing
script, and a record of the population, filters, sampling unit and
interval attaching to each reported number is held with the code. Every table and figure the argument relies on is in the article itself; there is no supplemental file. The code and the derived quantities are in the repository named in the Data Availability Statement.

During the preparation of this work the authors used Grammarly to check grammar and improve the readability of the text. After using this tool the authors reviewed and edited the content as needed and take full responsibility for the content of the published article.

## 3. Results

### 3.1. Errors in Near-Saturated Retention Are Systematic and Product-Specific

Figure 2 shows the median difference between each product and the measurements at
the ten standardized heads over the 4,077 layers at 85% sand or more. The
measurements fall steeply between 30 and 60 cm, from a median water content of
0.339 to 0.187 cm^3^ cm^-3^, the steepest part of the measured curve.

![](manuscript/build_hydrology/embed_fig1_retention_bias.png){width=5.46in}

**Figure 2.** Retention and prediction bias over the 4,077 measured layers
containing at least 85% sand, each product on its own layers after the parameter
screen of Section 2.5 (Table 10). (a) Median measured water content against
matric suction, with each product's median prediction. (b) Median difference,
prediction minus measurement, at each of the ten standardized heads; positive
means too wet. The shaded band marks 3.5 to 60 cm. CoGTF, trained on these
records, is in sample.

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
(Table 9). Taken over the full measured span the same statistic is smaller for all four that sit too dry, and roughly halves for POLARIS and gSSURGO, because the
sign of their bias reverses beyond 60 cm and the two halves partly cancel. The
wet-end value is the one that governs a release depth, and reporting only the
whole-curve value would understate the error in the interval that matters.

**Table 9.** Predicted against measured water content over the layers containing at least 85% sand, after the parameter screen, in the metrics of Nasta et al. [20]. A positive MRE or IMD means the product is systematically too dry, which is their sign convention. IMD integrates over ln(*h*) for each layer and is reported as the median over layers, over the full measured span and over the wet end from 3.5 to 100 cm. Here *r*^2^ is the squared Pearson correlation over the pooled layer-by-head cells, not 1 − SSE/SST. For POLARIS and gSSURGO, MRE and IMD differ in sign: MRE averages relative errors, which are largest at the dry heads, where water contents are small and both products are too wet, while IMD keeps the larger dry bias of the steep interval.


| Product | Layers | RMSE | *r*^2^ | MRE % | IMD, full span | IMD, wet end |
|---|---|---|---|---|---|---|
| POLARIS | 4,072 | 0.0869 | 0.57 | −25.5 | +0.0157 | +0.0308 |
| ROSETTA 3 | 4,062 | 0.0857 | 0.72 | +15.9 | +0.0420 | +0.0476 |
| SOLUS100 + ROSETTA 3 | 3,935 | 0.1022 | 0.62 | +22.8 | +0.0498 | +0.0569 |
| Schaap et al. | 3,120 | 0.1174 | 0.49 | −88.3 | −0.0571 | −0.0444 |
| gSSURGO | 2,035 | 0.0874 | 0.57 | −27.3 | +0.0165 | +0.0345 |
| CoGTF | 3,943 | 0.0695 | 0.75 | −31.6 | −0.0179 | −0.0177 |

Raising the threshold to 92% sand with 6% clay or less, restricting to the USDA
sand class, and excluding compound horizon designations each leave the sign of every product's bias, apart from POLARIS at 60 cm, where it lies within 0.001 of zero, and the location of its peak unchanged (Table 10). The USDA loamy sand class does move them: its measured curve is far
flatter, falling only from 0.335 to 0.225 cm^3^ cm^-3^ between 30 and 100 cm
against 0.339 to 0.113 in the population at 85% sand or more, and there neither POLARIS nor gSSURGO turns wet beyond 60 cm, CoGTF turns slightly dry beyond 60 cm, and the peak moves for four of the
six products, to 45 cm for POLARIS and to the dry end, at 200 to 345 cm, for the
two ROSETTA 3 arms and CoGTF. The patterns reported here are properties of the sandy population and not
of every texture class in the archive.

**Table 10.** Median difference in volumetric water content, prediction minus measurement, at the ten standardized heads under five definitions of the evaluated population, after the screen of Table 3. Positive means too wet. The sign of every product's bias and the head at which each bias peaks are unchanged across the three sand-class definitions, and the same in (e) except that POLARIS at 60 cm, within 0.001 of zero, turns negative there; the ordering among products is unchanged except that POLARIS and ROSETTA 3 exchange places at 30 cm in (b).

⟦TFOOT⟧*(a) sand at least 85%, the population used throughout*

| Head (cm) | 3.5 | 20 | 30 | 45 | 60 | 80 | 100 | 150 | 200 | 345 | n |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Measured | 0.387 | 0.361 | 0.339 | 0.261 | 0.187 | 0.137 | 0.113 | 0.090 | 0.080 | 0.068 | 4,077 |
| POLARIS | +0.021 | −0.073 | −0.088 | −0.046 | 0.000 | +0.027 | +0.033 | +0.032 | +0.027 | +0.018 | 4,072 |
| ROSETTA 3 | −0.023 | −0.041 | −0.083 | −0.081 | −0.055 | −0.037 | −0.027 | −0.020 | −0.017 | −0.011 | 4,062 |
| SOLUS100 + ROSETTA 3 | −0.017 | −0.041 | −0.106 | −0.113 | −0.082 | −0.055 | −0.042 | −0.029 | −0.023 | −0.014 | 3,935 |
| Schaap et al. | +0.021 | +0.022 | +0.023 | +0.067 | +0.103 | +0.120 | +0.118 | +0.098 | +0.084 | +0.061 | 3,120 |
| gSSURGO | −0.023 | −0.065 | −0.080 | −0.033 | +0.015 | +0.037 | +0.044 | +0.038 | +0.031 | +0.018 | 2,035 |
| CoGTF | +0.012 | +0.010 | +0.005 | +0.021 | +0.034 | +0.036 | +0.031 | +0.017 | +0.011 | +0.007 | 3,943 |

⟦TFOOT⟧*(b) sand at least 92% and clay at most 6%*

| Head (cm) | 3.5 | 20 | 30 | 45 | 60 | 80 | 100 | 150 | 200 | 345 | n |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Measured | 0.387 | 0.360 | 0.336 | 0.238 | 0.161 | 0.114 | 0.092 | 0.073 | 0.064 | 0.055 | 3,019 |
| POLARIS | +0.021 | −0.076 | −0.089 | −0.031 | +0.019 | +0.043 | +0.048 | +0.043 | +0.037 | +0.025 | 3,015 |
| ROSETTA 3 | −0.024 | −0.043 | −0.094 | −0.086 | −0.052 | −0.032 | −0.022 | −0.014 | −0.009 | −0.003 | 3,009 |
| SOLUS100 + ROSETTA 3 | −0.016 | −0.042 | −0.115 | −0.116 | −0.075 | −0.046 | −0.032 | −0.019 | −0.013 | −0.005 | 2,881 |
| Schaap et al. | +0.020 | +0.022 | +0.024 | +0.081 | +0.121 | +0.134 | +0.131 | +0.108 | +0.092 | +0.067 | 2,255 |
| gSSURGO | −0.022 | −0.065 | −0.079 | −0.022 | +0.030 | +0.052 | +0.055 | +0.046 | +0.038 | +0.023 | 1,582 |
| CoGTF | +0.013 | +0.012 | +0.007 | +0.030 | +0.045 | +0.047 | +0.040 | +0.024 | +0.017 | +0.012 | 2,904 |

⟦TFOOT⟧*(c) USDA texture class sand*

| Head (cm) | 3.5 | 20 | 30 | 45 | 60 | 80 | 100 | 150 | 200 | 345 | n |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Measured | 0.388 | 0.361 | 0.339 | 0.256 | 0.180 | 0.130 | 0.108 | 0.085 | 0.076 | 0.064 | 3,797 |
| POLARIS | +0.021 | −0.075 | −0.091 | −0.045 | +0.005 | +0.030 | +0.037 | +0.034 | +0.030 | +0.020 | 3,792 |
| ROSETTA 3 | −0.024 | −0.043 | −0.087 | −0.086 | −0.056 | −0.037 | −0.027 | −0.019 | −0.016 | −0.009 | 3,782 |
| SOLUS100 + ROSETTA 3 | −0.017 | −0.042 | −0.110 | −0.118 | −0.083 | −0.054 | −0.040 | −0.027 | −0.021 | −0.012 | 3,655 |
| Schaap et al. | +0.020 | +0.021 | +0.022 | +0.069 | +0.106 | +0.123 | +0.121 | +0.100 | +0.086 | +0.063 | 2,897 |
| gSSURGO | −0.024 | −0.067 | −0.083 | −0.034 | +0.017 | +0.040 | +0.046 | +0.040 | +0.033 | +0.019 | 1,922 |
| CoGTF | +0.012 | +0.010 | +0.005 | +0.023 | +0.037 | +0.039 | +0.034 | +0.019 | +0.013 | +0.008 | 3,666 |

⟦TFOOT⟧*(d) USDA texture class loamy sand*

| Head (cm) | 3.5 | 20 | 30 | 45 | 60 | 80 | 100 | 150 | 200 | 345 | n |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Measured | 0.375 | 0.351 | 0.335 | 0.304 | 0.277 | 0.245 | 0.225 | 0.199 | 0.181 | 0.160 | 551 |
| POLARIS | +0.029 | −0.040 | −0.061 | −0.062 | −0.056 | −0.047 | −0.042 | −0.039 | −0.038 | −0.038 | 551 |
| ROSETTA 3 | −0.006 | −0.014 | −0.023 | −0.027 | −0.025 | −0.024 | −0.026 | −0.033 | −0.037 | −0.044 | 545 |
| SOLUS100 + ROSETTA 3 | −0.007 | −0.017 | −0.039 | −0.060 | −0.065 | −0.064 | −0.065 | −0.069 | −0.070 | −0.067 | 550 |
| Schaap et al. | +0.035 | +0.042 | +0.045 | +0.056 | +0.068 | +0.076 | +0.074 | +0.061 | +0.053 | +0.040 | 445 |
| gSSURGO | −0.011 | −0.025 | −0.031 | −0.021 | −0.016 | −0.004 | −0.005 | −0.009 | −0.014 | −0.013 | 240 |
| CoGTF | +0.012 | +0.010 | +0.004 | +0.002 | −0.000 | −0.000 | −0.006 | −0.015 | −0.022 | −0.029 | 547 |

⟦TFOOT⟧*(e) sand at least 85%, compound horizon designations excluded*

| Head (cm) | 3.5 | 20 | 30 | 45 | 60 | 80 | 100 | 150 | 200 | 345 | n |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Measured | 0.388 | 0.361 | 0.340 | 0.262 | 0.189 | 0.139 | 0.115 | 0.092 | 0.082 | 0.069 | 3,861 |
| POLARIS | +0.021 | −0.073 | −0.088 | −0.047 | −0.001 | +0.025 | +0.032 | +0.031 | +0.026 | +0.017 | 3,856 |
| ROSETTA 3 | −0.024 | −0.042 | −0.083 | −0.082 | −0.056 | −0.038 | −0.028 | −0.021 | −0.018 | −0.012 | 3,847 |
| SOLUS100 + ROSETTA 3 | −0.017 | −0.041 | −0.105 | −0.114 | −0.083 | −0.056 | −0.043 | −0.030 | −0.024 | −0.015 | 3,719 |
| Schaap et al. | +0.021 | +0.022 | +0.024 | +0.067 | +0.102 | +0.118 | +0.117 | +0.097 | +0.083 | +0.061 | 2,978 |
| gSSURGO | −0.023 | −0.066 | −0.080 | −0.034 | +0.014 | +0.036 | +0.043 | +0.038 | +0.031 | +0.017 | 1,907 |
| CoGTF | +0.012 | +0.010 | +0.005 | +0.020 | +0.034 | +0.035 | +0.030 | +0.017 | +0.010 | +0.006 | 3,734 |

### 3.2. Every Product Under-Predicts the Rise in Retention from E to Bh

Within profiles containing both, the measurements rise from E to Bh by a median
of 0.072 cm^3^ cm^-3^ and every product reproduces only part of that rise (Figure 3). The predicted rise is 0.047 cm^3^ cm^-3^ for ROSETTA 3, which is 64% of the
measured one, and 0.005 to 0.011 for the other five, which is 9 to 15% of the
rise measured on each product's own paired profiles. Counted
per profile, each product under-predicts the rise in 67 to 89% of profiles: 86%
of 279 for POLARIS, 83% of 145 for gSSURGO, 67% of 279 for ROSETTA 3, 81% of 278
for SOLUS100 with ROSETTA 3, 86% of 176 for Schaap et al., and 89% of 269 for
CoGTF.

![](manuscript/build_hydrology/embed_fig2_bh_horizon.png){width=5.46in}

**Figure 3.** The spodic Bh horizons against the eluvial E horizons of the same
profile, each taken as the median over its layers. Each arrow runs from the median bias at E to the median bias
at Bh, and the percentage is the share of paired profiles in which the product
under-predicts the measured rise. Every arrow points down: each product's bias is
lower at Bh than at E, so its predicted rise from E to Bh falls short of the
measured one, which for the two products too wet at E moves the estimate toward
the measurement. It does not mean the product places Bh drier than E, which
happens in 7 to 31% of profiles. CoGTF, trained on these records, is in sample.

Under-predicting a rise is not the same as inverting it, and the products rarely
invert it: they place Bh drier than its own E in 7% of profiles for ROSETTA 3,
13% for gSSURGO, 19% for POLARIS, 23% for CoGTF, 25% for Schaap et al. and 31%
for SOLUS100 with ROSETTA 3. The shortfall is common to all six products. It is compatible
with the omission of spodic-horizon properties that texture and bulk density do
not represent, although the responsible mechanism cannot be isolated from the
available data: no product tested carries organic carbon, extractable aluminum
or a quantitative index of spodicity as an input, so the omission cannot be
varied experimentally here.

Whether the shortfall becomes a larger error at Bh depends on the sign of the
product's own bias, and the two must not be conflated. For POLARIS, ROSETTA 3,
SOLUS100 with ROSETTA 3 and gSSURGO, all already too dry at the E horizon, the
shortfall compounds and the Bh error is larger in 65 to 80% of profiles. For Schaap et al. and CoGTF, which are too wet
at the E horizon, the same shortfall moves the estimate toward the measurement,
and the Bh error is larger in only 36% (95% CI 29 to 43) and 45% (39 to 51) of
profiles.

Adjusting for P60 (Section 2.4) attenuates the Bh
coefficient by 33 to 87% across products. That coefficient contrasts Bh with the
A, E and non-argillic B horizons in a layer-level regression of the signed bias, fitted
across all profiles with the index defined rather than within the paired profiles
above, and its bootstrap interval over profiles still excludes zero in five of
the six. The outcome is the signed bias, consistent with the shortfall reported
above, and not the absolute error.

### 3.3. Horizon Error Reaches the Profile Scale through Its Sign

Within each product, the signed net horizon error (Section 2.4) is rank-correlated
across profiles with the signed *D*~1~ error, at 0.49 to 0.56 for the four
products under test and 0.62 for gSSURGO, all *p* < 10^-4^. The mean absolute
horizon error is much more weakly associated with the absolute *D*~1~ error, at
0.10 to 0.35 for the four and 0.22 for gSSURGO. Measured with relative errors, as
Nasta et al. [20] measure it, the same coupling is negative, only because of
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

**Table 11.** Excess water released by each product at each profile's own reference *D*~1~, attributed to the depth band it came from, as means over each product's profiles among the 320 eligible profiles whose reference *D*~1~ reaches 30 cm (last column), so the bands sum to the total exactly. This is the contribution of the 0 to 30 cm interval and not a decomposition of the whole profile. Both sides are on the clamped reference, except in the column that repeats the total on the native one.

⟦TFOOT⟧

| Product | 0 to 10 cm | 10 to 20 cm | 20 to 30 cm | Total, clamped | Total, native | Profiles |
|---|---|---|---|---|---|---|
| POLARIS | 1.246 | 1.238 | 0.749 | 3.233 | 3.956 | 319 |
| ROSETTA 3 | 0.757 | 0.473 | 0.128 | 1.358 | 1.366 | 314 |
| SOLUS100 + ROSETTA 3 | 1.101 | 0.633 | 0.159 | 1.893 | 1.897 | 256 |
| Schaap et al. | 0.045 | 0.124 | 0.029 | 0.197 | 0.233 | 158 |
| gSSURGO | 0.611 | 0.686 | 0.397 | 1.694 | 2.182 | 167 |
| CoGTF | 0.190 | 0.103 | −0.013 | 0.280 | 0.295 | 312 |

### 3.4. Regional Agreement Does Not Bring Dispersion or Discrimination with It

Figure 4 places regional agreement against discrimination, and the one did not
imply the other. The median error spans 18 cm across the four products under
test, while none of them has a rank correlation distinguishable from zero.
Table 7 gives the four criteria in full, with the benchmarks of Section 2.5 for
scale.

![](manuscript/build_hydrology/embed_fig3_agreement_vs_discrimination.png){width=5.46in}

**Figure 4.** Regional agreement against discrimination for *D*~1~ over the
eligible profiles: the median error on the like-for-like saturation reference
against the Spearman rank correlation with the reference values, with 95%
bootstrap intervals over profiles. None of the four products under test has a
rank correlation distinguishable from zero, and gSSURGO's is negative. The black
symbols are two of the out-of-sample benchmarks of Table 4, the map kriged with no
profile within 1 km and measured texture fitted out of fold, neither of which sees
the profile it predicts. CoGTF, trained on these records, is drawn for completeness; its
correlation is in sample. In the shaded region a product cannot order sites usefully.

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
which is why the reference span differs slightly among products. Rounded to 0.1
cm, ROSETTA 3 returns 44 distinct values of *D*~1~ across those profiles, with
41% receiving one of five values, whereas the reference takes 282 distinct values
over the 578 eligible profiles, with 5% in the five commonest (Table 12). We
report this discretization as observed and do not attribute it to a mechanism.

**Table 12.** Four choices that could each be argued to drive the result, varied in turn: the saturation reference, the scale statistic, the trimming fraction, and how the measured curve is drawn between the measured heads. The defaults used throughout are the clamped reference, the trimmed standard deviation, 5% trimming and linear interpolation in log *h*. (d) gives the bootstrap standard error of each spread statistic and, as rel., that error divided by the statistic; (e) the number of distinct values of *D*~1~ at 0.1 cm and the share of profiles in the five commonest; (f) the reference itself under each construction, the measured heads that set it, and the four criteria per product on each.

⟦TFOOT⟧**(a) The two saturation references.**

| Product | Profiles | Median error, native (cm) | Median error, clamped (cm) | trimmed γ, native | trimmed γ, clamped | Spearman, native | Spearman, clamped | dbNSE, native | dbNSE, clamped |
|---|---|---|---|---|---|---|---|---|---|
| POLARIS | 573 | −16.6 | −13.8 | 0.126 | 0.122 | +0.028 | +0.032 | −0.031 | −0.029 |
| ROSETTA 3 | 554 | −2.5 | −2.5 | 0.074 | 0.081 | +0.065 | +0.066 | −0.001 | −0.001 |
| SOLUS100 + ROSETTA 3 | 459 | −3.6 | −3.6 | 0.098 | 0.102 | +0.002 | +0.001 | −0.018 | −0.021 |
| Schaap et al. | 228 | +3.8 | +4.4 | 0.512 | 0.552 | −0.024 | −0.026 | −0.274 | −0.315 |
| gSSURGO | 289 | −9.1 | −7.2 | 0.367 | 0.269 | −0.278 | −0.280 | −1.366 | −1.202 |
| CoGTF | 553 | +0.5 | +0.7 | 0.721 | 0.704 | +0.719 | +0.720 | +0.507 | +0.509 |

⟦TFOOT⟧**(b) Four scale statistics on the clamped reference.**

| Product | Profiles | SD ratio | Trimmed 5% | IQR ratio | MAD ratio |
|---|---|---|---|---|---|
| POLARIS | 573 | 0.192 | 0.122 | 0.111 | 0.105 |
| ROSETTA 3 | 554 | 0.096 | 0.081 | 0.067 | 0.061 |
| SOLUS100 + ROSETTA 3 | 459 | 0.136 | 0.102 | 0.102 | 0.089 |
| Schaap et al. | 228 | 0.570 | 0.552 | 0.602 | 0.555 |
| gSSURGO | 289 | 0.998 | 0.269 | 0.185 | 0.184 |
| CoGTF | 553 | 0.760 | 0.704 | 0.676 | 0.676 |

⟦TFOOT⟧**(c) The trimming fraction.**

| Product | 0% | 1% | 2.5% | 5% | 10% | 20% |
|---|---|---|---|---|---|---|
| POLARIS | 0.192 | 0.145 | 0.131 | 0.122 | 0.119 | 0.112 |
| ROSETTA 3 | 0.096 | 0.087 | 0.084 | 0.081 | 0.075 | 0.067 |
| SOLUS100 + ROSETTA 3 | 0.136 | 0.115 | 0.109 | 0.102 | 0.098 | 0.101 |
| Schaap et al. | 0.570 | 0.557 | 0.551 | 0.552 | 0.565 | 0.600 |
| gSSURGO | 0.998 | 0.671 | 0.304 | 0.269 | 0.214 | 0.177 |
| CoGTF | 0.760 | 0.720 | 0.713 | 0.704 | 0.694 | 0.657 |

⟦TFOOT⟧**(d) Which spread statistic is the most stable?**

| Product | SE trimmed | SE IQR | SE MAD | SE span | rel. trimmed | rel. IQR | rel. MAD | rel. span |
|---|---|---|---|---|---|---|---|---|
| POLARIS | 0.008 | 0.010 | 0.008 | 0.049 | 0.07 | 0.09 | 0.07 | 0.21 |
| ROSETTA 3 | 0.005 | 0.006 | 0.005 | 0.011 | 0.07 | 0.08 | 0.08 | 0.11 |
| SOLUS100 + ROSETTA 3 | 0.008 | 0.008 | 0.008 | 0.025 | 0.08 | 0.07 | 0.09 | 0.18 |
| Schaap et al. | 0.050 | 0.066 | 0.061 | 0.072 | 0.09 | 0.11 | 0.11 | 0.12 |
| gSSURGO | 0.034 | 0.020 | 0.020 | 0.539 | 0.13 | 0.11 | 0.11 | 0.29 |
| CoGTF | 0.025 | 0.045 | 0.043 | 0.070 | 0.04 | 0.07 | 0.06 | 0.09 |

⟦TFOOT⟧**(e) Discreteness of the predicted distribution.**

| Series | Profiles | Distinct values | Share in the five commonest |
|---|---|---|---|
| Reference | 578 | 282 | 5% |
| POLARIS | 573 | 74 | 25% |
| ROSETTA 3 | 554 | 44 | 41% |
| SOLUS100 + ROSETTA 3 | 459 | 52 | 33% |
| Schaap et al. | 228 | 121 | 11% |
| gSSURGO | 289 | 88 | 17% |
| CoGTF | 553 | 229 | 6% |

⟦TFOOT⟧**(f) The measured curve interpolated, or fitted with the van Genuchten function the products use.**

| Reference built by | Profiles | Median (cm) | Trimmed SD (cm) | Spearman with the default | Median shift (cm) |
|---|---|---|---|---|---|
| Linear interpolation in log *h* (default) | 578 | 31.7 | 7.52 | 1.000 | 0.0 |
| van Genuchten fitted here | 571 | 33.7 | 6.96 | 0.961 | +2.5 |
| van Genuchten supplied with GSHP | 565 | 32.1 | 6.82 | 0.907 | +1.1 |

⟦TFOOT⟧Measured heads that set the interpolated reference between saturation and *D*~1~, those at or below *D*~1~ and the next one above it: 2 heads in 66 profiles (11%); 3 heads in 192 profiles (33%); 4 heads in 279 profiles (48%); 5 heads in 39 profiles (7%); 6 heads in 2 profiles (<1%).

| Product | Reference | Profiles | Median error (cm) | Trimmed γ | Spearman ρ (95% CI) | dbNSE |
|---|---|---|---|---|---|---|
| POLARIS | interpolated | 573 | −13.8 | 0.122 | +0.032 (−0.05, +0.12) | −0.029 |
|  | fitted here | 570 | −15.8 | 0.130 | +0.038 (−0.05, +0.12) | −0.017 |
|  | fitted, GSHP | 564 | −14.2 | 0.133 | +0.052 (−0.03, +0.14) | −0.017 |
| ROSETTA 3 | interpolated | 554 | −2.5 | 0.081 | +0.066 (−0.02, +0.15) | −0.001 |
|  | fitted here | 554 | −4.3 | 0.088 | +0.072 (−0.01, +0.15) | −0.002 |
|  | fitted, GSHP | 548 | −2.8 | 0.089 | −0.024 (−0.10, +0.06) | −0.020 |
| SOLUS100 + ROSETTA 3 | interpolated | 459 | −3.6 | 0.102 | +0.001 (−0.10, +0.10) | −0.021 |
|  | fitted here | 452 | −5.6 | 0.105 | +0.012 (−0.08, +0.11) | −0.020 |
|  | fitted, GSHP | 447 | −3.9 | 0.107 | −0.052 (−0.15, +0.04) | −0.036 |
| Schaap et al. | interpolated | 228 | +4.4 | 0.552 | −0.026 (−0.16, +0.10) | −0.315 |
|  | fitted here | 226 | +1.9 | 0.606 | −0.022 (−0.16, +0.11) | −0.313 |
|  | fitted, GSHP | 224 | +4.0 | 0.599 | −0.080 (−0.21, +0.05) | −0.415 |
| gSSURGO | interpolated | 289 | −7.2 | 0.269 | −0.280 (−0.39, −0.16) | −1.202 |
|  | fitted here | 285 | −9.0 | 0.282 | −0.298 (−0.41, −0.18) | −0.629 |
|  | fitted, GSHP | 283 | −7.4 | 0.280 | −0.253 (−0.37, −0.13) | −0.588 |
| CoGTF | interpolated | 553 | +0.7 | 0.704 | +0.720 (+0.67, +0.77) | +0.509 |
|  | fitted here | 547 | −1.2 | 0.749 | +0.804 (+0.76, +0.84) | +0.632 |
|  | fitted, GSHP | 544 | +0.4 | 0.750 | +0.826 (+0.79, +0.86) | +0.665 |

gSSURGO shows why a standard deviation alone misleads. Its untrimmed ratio of
1.00 would suggest it reproduces the reference variability exactly. Its trimmed
ratio is 0.27, its interquartile ratio 0.19 and its median absolute deviation
ratio 0.18, and its percentile span is 77.5 cm against 41.1 cm on the same
profiles. It has a compressed body and heavy tails, not a reproduced
distribution.

**On discrimination**, no product under test orders the profiles usefully at this
target (Figure 5). Spearman rank correlations are 0.03 for POLARIS (95% CI −0.05 to
0.12), 0.07 for ROSETTA 3 (−0.02 to 0.15), 0.00 for SOLUS100 with ROSETTA 3
(−0.10 to 0.10) and −0.03 for Schaap et al. (−0.16 to 0.10), none of them
distinguishable from zero, and their fitted slopes are 0.01 or smaller in
absolute value. gSSURGO is −0.28 (−0.39 to −0.16), with a slope of −0.10, a weak
but detectable inverse association, which is worse than carrying no information.

![](manuscript/build_hydrology/embed_fig4_discrimination.png){width=5.46in}

**Figure 5.** Predicted against reference *D*~1~, one panel per product, over the
eligible profiles for which that product supplies complete parameters after
screening. The solid line is 1:1, the dashed line the least squares fit, and the
marginal densities show the reference distribution against the predicted one;
their asymmetry is the compression of predicted variance. CoGTF is the in-domain
comparison, trained on these records, and gSSURGO the survey-derived comparison
whose curve was reconstructed from three anchors; one gSSURGO profile, at 106.9
cm, lies beyond the axes.

**On whether the product beats a constant at this target**, none of the four
does. Debiased Nash-Sutcliffe efficiency is −0.00 for ROSETTA 3, −0.02 for
SOLUS100 with ROSETTA 3, −0.03 for POLARIS and −0.31 for Schaap et al., and −1.20
for gSSURGO. Zero means the product is worth exactly as much as predicting the
population mean at every site.

The identity of Section 2.5 reproduces every efficiency in Table 7 to within
1.8 × 10^-15^, so the three criteria can be read jointly. The attainable ceiling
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
0.44, and 0.45 on those of gSSURGO, where the four products under test reach −0.03
to 0.07. Excluding every profile within 5 or
10 km lowers it to 0.36 and 0.29, still above every product under test. The mean
of the other profiles mapped to the same soil component reaches 0.25 (0.17 to
0.32). Measured texture, fitted out of fold, reaches 0.06 (−0.02 to 0.14) with an
efficiency of +0.00, which is where ROSETTA 3, a prediction from the same measured
texture, also sits. The reference therefore carries between-site information that
a map at this resolution could in principle represent, the mapped products under
test carry no detectable part of it at *D*~1~, and at this target measured texture
carries almost none. CoGTF's values are given in Table 7 for completeness; they
are in sample, and no conclusion rests on them.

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

**Table 13.** The release depth *D*~1~ in cm, on the clamped saturation reference, over each product's own screened profiles, in the format of Dhungel et al. [24]. MAE is the mean absolute error, the mean absolute difference from the reference, and the SD ratio is the standard deviation of the prediction against that of the reference on those same profiles. In (c) the parametric error is the profile mean of 1 − *P*/*O* over the heads from 3.5 to 100 cm, positive when the product is too dry as in Table 9, and the functional error is the relative *D*~1~ error, (predicted − reference)/reference, positive when the predicted *D*~1~ is too deep; a product that is too dry releases water sooner, so the correlation is negative. Section 3.3 reports the same coupling with both errors as prediction minus measurement, where it is positive.

⟦TFOOT⟧**(a) Descriptive comparison.**

| Series | n | Mean | SD | Min | Max | Median | MAE | RMSE | Pearson *r* | SD ratio |
|---|---|---|---|---|---|---|---|---|---|---|
| reference | 578 | 31.7 | 9.38 | 12.1 | 67.1 | 31.7 | - | - | - | 1.000 |
| POLARIS | 573 | 18.4 | 1.80 | 15.7 | 35.6 | 17.9 | 13.85 | 16.40 | +0.022 | 0.192 |
| ROSETTA 3 | 554 | 29.7 | 0.90 | 28.6 | 37.0 | 29.4 | 7.73 | 9.61 | +0.041 | 0.096 |
| SOLUS100 + ROSETTA 3 | 459 | 28.5 | 1.29 | 27.1 | 40.0 | 28.2 | 8.01 | 10.04 | −0.010 | 0.136 |
| Schaap et al. | 228 | 36.5 | 4.78 | 29.3 | 55.1 | 35.3 | 8.68 | 10.96 | +0.009 | 0.570 |
| gSSURGO | 289 | 25.6 | 9.69 | 14.8 | 106.9 | 24.8 | 11.58 | 15.60 | −0.103 | 0.998 |
| CoGTF | 553 | 32.9 | 7.04 | 16.1 | 74.9 | 32.6 | 4.87 | 6.54 | +0.715 | 0.760 |

⟦TFOOT⟧**(b) Share of each sample in fixed depth classes, percent.**

| Series | under 20 | 20 to 30 | 30 to 40 | 40 to 50 | 50 or more |
|---|---|---|---|---|---|
| reference | 11.4 | 33.2 | 37.5 | 14.7 | 3.1 |
| POLARIS | 90.9 | 8.6 | 0.5 | 0.0 | 0.0 |
| ROSETTA 3 | 0.0 | 76.4 | 23.6 | 0.0 | 0.0 |
| SOLUS100 + ROSETTA 3 | 0.0 | 91.7 | 8.3 | 0.0 | 0.0 |
| Schaap et al. | 0.0 | 0.4 | 79.8 | 18.0 | 1.8 |
| gSSURGO | 9.7 | 86.9 | 1.4 | 0.3 | 1.7 |
| CoGTF | 2.7 | 29.7 | 53.5 | 12.8 | 1.3 |

⟦TFOOT⟧**(c) Does the parametric error predict the functional error?**

| Product | n | Pearson *r* | Spearman ρ |
|---|---|---|---|
| POLARIS | 573 | −0.495 | −0.498 |
| ROSETTA 3 | 554 | −0.552 | −0.506 |
| SOLUS100 + ROSETTA 3 | 459 | −0.500 | −0.481 |
| Schaap et al. | 228 | −0.454 | −0.434 |
| gSSURGO | 289 | −0.534 | −0.567 |
| CoGTF | 553 | −0.313 | −0.219 |

### 3.5. The Spatial Structure of the Reference and of the Predictions

A mapped product is asked to reproduce spatial structure as well as marginal
values, and a semi-variogram tests that directly [20]. Fitted
with the model of Section 2.5 over lags to 400 km (Figure 6, Table 14), the reference *D*~1~
resolves two scales, a component of range 17 km and a second near
363 km, over a nugget of 35.65 cm^2^ in a sill of 94.44. The nugget, 38% of the
sill, is the variation between profiles closer together than the shortest lag
class resolves, 2 km, together with error in determining the reference; a map can
reproduce that part only if its covariates vary at that scale. Fitted with a
single structure rather than two, the reference would read as 48% nugget, because
a seventh of what one structure calls nugget is the 17 km component; the nested
form is reported for that reason.

![](manuscript/build_hydrology/embed_variograms.png){width=5.46in}

**Figure 6.** Semi-variograms of *D*~1~ over lags to 400 km on great-circle
distances. (a) All seven fitted models on one axis, which is how the sills are
compared: a series with a sill of 0.5 cm^2^ drawn on an axis reaching 94 is a
flat line whatever its structure. (b) to (h) Each series on its own axis, which
is how the nugget and the ranges are read; the ninth slot gives the key and a note on how to read them. CoGTF, trained on these records, is in sample.

The nested form is selected for three of the seven series: the reference, CoGTF,
at 16 and 366 km, and SOLUS100 with ROSETTA 3, at 9 and 313 km in a sill that is
1.0% of the reference. POLARIS, ROSETTA 3, Schaap et al. and gSSURGO are each
fitted by a single structure, and for POLARIS the range reaches the upper bound
imposed on the fit, which is what an essentially flat variogram does. No product under test approaches the reference sill, taken over all 578
profiles: it is 0.5% of
it for ROSETTA 3, 1.0% for SOLUS100 with ROSETTA 3, 1.6% for POLARIS and 20.8% for
Schaap et al., and 12.1% for gSSURGO. The spatial statement and the marginal
statement agree: a prediction that does not vary cannot vary in the right places.

**Table 14.** The spatial half of the functional evaluation: the fitted semi-variograms and the distribution checks behind Figure 6. Whether to transform the target was tested rather than assumed. Ranges are √3 *a*, the lag at which a component reaches 90% of its partial sill; a range of 400 km is the upper bound imposed on the fit, not an estimate. Sill/reference divides each sill by the reference sill over all 578 profiles, whereas each product's variogram is fitted on its own profiles.

⟦TFOOT⟧**(a) Is a transformation needed?**

| Series | n | Skewness | Excess kurtosis | Skewness, log | Excess kurtosis, log |
|---|---|---|---|---|---|
| reference | 578 | +0.28 | −0.02 | −0.52 | −0.06 |
| POLARIS | 573 | +4.23 | +28.94 | +2.92 | +15.13 |
| ROSETTA 3 | 554 | +2.42 | +10.07 | +2.18 | +7.81 |
| SOLUS100 + ROSETTA 3 | 459 | +3.17 | +17.58 | +2.65 | +12.18 |
| Schaap et al. | 228 | +1.24 | +1.72 | +0.88 | +0.52 |
| gSSURGO | 289 | +6.27 | +43.56 | +3.26 | +19.52 |
| CoGTF | 553 | +0.79 | +3.30 | −0.24 | +0.73 |

⟦TFOOT⟧**(b) Fitted variograms.**

| Series | Model | Nugget | Sill | Nugget/sill | Range 1, km | Range 2, km | *R*^2^ | Sill/reference |
|---|---|---|---|---|---|---|---|---|
| reference | nested | 35.65 | 94.44 | 0.38 | 17 | 363 | 0.95 | 1.000 |
| POLARIS | single | 1.17 | 1.56 | 0.75 | 400 (bound) | - | 0.87 | 0.016 |
| ROSETTA 3 | single | 0.20 | 0.50 | 0.39 | 19 | - | 0.60 | 0.005 |
| SOLUS100 + ROSETTA 3 | nested | 0.15 | 0.91 | 0.16 | 9 | 313 | 0.91 | 0.010 |
| Schaap et al. | single | 7.14 | 19.66 | 0.36 | 119 | - | 0.80 | 0.208 |
| gSSURGO | single | 3.72 | 11.41 | 0.33 | 91 | - | 0.86 | 0.121 |
| CoGTF | nested | 3.51 | 51.82 | 0.07 | 16 | 366 | 0.99 | 0.549 |

### 3.6. The Result on the Profiles Common to All Products and against a Fitted Reference

Coverage differs among products by a factor of 2.5, so the comparison in Table 7
rests on six different samples. Repeating it on the 78 profiles for which every
product supplies a complete parameter set after screening removes that difference
entirely (Table 15). The ordering of the six products by dispersion is unchanged,
no product under test exceeds a trimmed dispersion ratio of 0.54, and none
reaches a positive efficiency. Regional agreement improves on this subset for
ROSETTA 3, to 0.6 cm, and for SOLUS100 with ROSETTA 3, to 0.6 cm, which sharpens
rather than weakens the contrast: those two products then agree with the
reference median almost exactly and still order the profiles no better than
chance. The map benchmark orders the same profiles with ρ = 0.31 (0.08 to 0.52),
although on this smaller and narrower subset it does not beat a constant either,
at −0.02.

**Table 15.** The same criteria on the 78 profiles for which every product supplies
a complete parameter set after screening, so that all six are evaluated on one
sample, with the two benchmarks of Table 7 evaluated on the same profiles. The
reference *D*~1~ on this subset has a median of 29.1 cm and a 1st to 99th
percentile span of 34.7 cm. Columns are those of Table 7 without the profile
count, which is 78 throughout, and the ceiling.

| Product | Median error (cm) | Trimmed γ | Spearman ρ (95% CI) | dbNSE |
|---|---|---|---|---|
| POLARIS | −10.8 | 0.14 | **−0.31 (−0.49, −0.11)** | −0.13 |
| ROSETTA 3 | +0.6 | 0.09 | 0.03 (−0.21, 0.25) | −0.00 |
| SOLUS100 + ROSETTA 3 | −0.6 | 0.13 | −0.06 (−0.29, 0.17) | −0.03 |
| Schaap et al. | +6.6 | 0.54 | −0.02 (−0.26, 0.21) | −0.27 |
| gSSURGO ‡ | −3.9 | 0.49 | **−0.37 (−0.53, −0.17)** | −0.68 |
| CoGTF † | +1.9 | 0.74 | **0.72 (0.57, 0.83)** | +0.48 |
| Map benchmark § | +1.0 | 0.53 | **0.31 (0.08, 0.52)** | −0.02 |
| Texture benchmark § | +2.6 | 0.14 | −0.06 (−0.30, 0.17) | −0.03 |

⟦TFOOT⟧The dispersion and efficiency conclusions of Section 3.4 hold unchanged: no
product under test exceeds a trimmed dispersion ratio of 0.54 or reaches a
positive efficiency, and the ordering by dispersion is the same. The one result
that does change, POLARIS, is treated in the text below. † In-domain comparison.
‡ Survey-derived comparison. § Out-of-sample benchmark.

One result does change. On its own 573 profiles POLARIS has a rank correlation of
0.03 that is not distinguishable from zero; on the common set it is −0.31 (−0.49
to −0.11), so POLARIS joins gSSURGO, at −0.37 (−0.53 to −0.17), in a detectable
inverse association here.
The common set is about one seventh of the size and is drawn toward profiles that every
product can parameterize, so we report the change without treating either
estimate as superseding the other. It does not affect the dispersion or
efficiency conclusions, and it does not soften the discrimination conclusion. The
common set is reported as a confirmation and not as the primary result, because
restricting to it discards 87% of the data.

**A reference built from fitted curves.** Fitting a van Genuchten curve to the
measured water contents of each layer and recomputing the reference through the
same integrator moves the reference *D*~1~ by a paired median of +2.5 cm, with an
interquartile range of +0.8 to +3.8 cm, and preserves its ordering, with a rank
correlation of 0.96 against the interpolated reference (Table 12). Against it the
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

### 3.7. The Result Depends on the Target, and the Dependence Tracks Measured Texture

*D*~1~ fixes two choices: the released volume, 1 cm, and reading the depth at
which that volume is reached rather than the volume released at a fixed depth.
Both were varied.

**Varying the target depth.** Evaluating the drained volume at
water-table depths of 30, 60, 90 and 120 cm shows the correlations rising with
depth for the texture-driven products (Figure 7, Table 16): the Spearman coefficient of ROSETTA 3
rises from 0.07 at *D*~1~ to 0.51 at *V*(120), POLARIS from 0.03 to 0.19 and
SOLUS100 with ROSETTA 3 from 0.00 to 0.31, and gSSURGO rises from −0.28 to 0.22. A simultaneous component-clustered band over the five targets
leaves the rise significant for ROSETTA 3, SOLUS100 with ROSETTA 3 and gSSURGO. The rise is
inherited from the deeper increments of water-table depth: ROSETTA 3 goes from
0.03 for *V*(30) to 0.55 for *V*(120) − *V*(90). While the water table is within
30 cm of the surface, *V*(30), no product under test has skill.

![](manuscript/build_hydrology/embed_fig5_target_family.png){width=5.46in}

**Figure 7.** Correlation with the reference values for the drained volume at four
water-table depths. (a) Spearman rank correlation as computed. (b) Pearson
correlation after the measured-texture control of Section 3.7; the control is
linear, so the two panels are not the same statistic. The shaded band is where a
correlation cannot order sites usefully. CoGTF, trained on these records, is drawn
for completeness; its correlations are in sample.

**Table 16.** Correlation with the reference for the drained volume at four water-table depths, with the measured-texture control; *D*~1~ is one level set of *V*(*d*). The raw columns are Spearman rank correlations and the partials are Pearson, so the two sets of columns are not the same statistic.

⟦TFOOT⟧**(a) The drained volume at each water-table depth: Spearman ρ as computed, and Pearson *r* after partialling out depth-weighted measured sand and clay over 0 to 120 cm and maximum measured depth.**

| Product | V(30) Spearman | V(60) Spearman | V(90) Spearman | V(120) Spearman | V(30) Pearson partial | V(60) Pearson partial | V(90) Pearson partial | V(120) Pearson partial |
|---|---|---|---|---|---|---|---|---|
| POLARIS | +0.022 | +0.023 | +0.084 | +0.192 | +0.015 | −0.001 | +0.023 | +0.068 |
| ROSETTA 3 | +0.034 | +0.336 | +0.411 | +0.508 | +0.009 | +0.103 | +0.059 | +0.008 |
| SOLUS100 + ROSETTA 3 | −0.011 | +0.144 | +0.209 | +0.311 | −0.025 | −0.003 | −0.016 | −0.009 |
| Schaap et al. | −0.036 | +0.049 | +0.136 | +0.206 | −0.100 | −0.042 | +0.029 | +0.072 |
| gSSURGO | −0.261 | −0.061 | +0.104 | +0.216 | −0.141 | −0.059 | +0.072 | +0.126 |
| CoGTF | +0.704 | +0.800 | +0.762 | +0.728 | +0.799 | +0.842 | +0.770 | +0.709 |

⟦TFOOT⟧**(b) Spearman ρ for the increments of drained volume between successive water-table depths. These are increments of water-table depth, not bands of soil depth: each includes water released by the whole column above the deeper water table.**

| Product | V(30) | V(60) − V(30) | V(90) − V(60) | V(120) − V(90) |
|---|---|---|---|---|
| POLARIS | +0.022 | +0.018 | +0.179 | +0.333 |
| ROSETTA 3 | +0.034 | +0.372 | +0.370 | +0.548 |
| SOLUS100 + ROSETTA 3 | −0.011 | +0.173 | +0.191 | +0.308 |
| Schaap et al. | −0.036 | +0.078 | +0.236 | +0.265 |
| gSSURGO | −0.261 | +0.036 | +0.250 | +0.409 |
| CoGTF | +0.704 | +0.784 | +0.624 | +0.565 |

**Varying the release threshold.** Repeating the evaluation at release
thresholds of 0.5, 2 and 5 cm moves the reference median from 23.2 cm to 41.3 and
58.0 cm and reproduces the same pattern (Table 17). At 0.5 cm every
conclusion stated for *D*~1~ holds. At 2 cm they hold except that ROSETTA 3
reaches a rank correlation of 0.19, with an interval excluding zero, and an efficiency of 0.03, and no product under test stays within 3.6 cm of the reference median, the nearest, ROSETTA 3, falling 5.0 cm short. At 5 cm it reaches ρ = 0.32 and an efficiency of 0.08 while falling 7.1 cm short of the reference median, and
three other results move: SOLUS100 with ROSETTA 3 reaches a rank correlation of
0.14 (0.05 to 0.23) with an efficiency still below zero, gSSURGO's inverse
association is no longer detectable, at −0.06 (−0.19 to 0.07), and Schaap et al.
becomes over-dispersed, with a trimmed dispersion ratio of 1.18. That is the same rise
the depth family shows, arriving by the same route, because a 5 cm release
requires a median water-table depth of 58 cm and the deeper target is the one
being scored. So that the four thresholds can be read against one another, each
product is followed on one fixed set of profiles, those for which its *D*~q~ is
defined inside the measured column at all four; that costs 5 to 12 profiles per
product against *D*~1~ under the same censoring, and 7 to 17 against the samples
of Table 7.

**Table 17.** *D*~q~ at four release thresholds, holding the depth implicit and moving the threshold. Two censoring rules apply: *D*~q~ must fall inside the 1 to 200 cm integration grid and inside the profile's own maximum measured depth, so each product is followed on one fixed set of profiles, those for which its *D*~q~ is defined at all four thresholds.

⟦TFOOT⟧**(a) The fixed sample of each product, and what it costs against *q* = 1 cm under the same censoring.**

| Product | Fixed sample | Defined at q = 1 alone | Cost |
|---|---|---|---|
| POLARIS | 556 | 568 | 12 |
| ROSETTA 3 | 537 | 548 | 11 |
| SOLUS100 + ROSETTA 3 | 445 | 455 | 10 |
| Schaap et al. | 221 | 226 | 5 |
| gSSURGO | 277 | 285 | 8 |
| CoGTF | 536 | 546 | 10 |

⟦TFOOT⟧**(b) The four criteria at each threshold, on the fixed samples.**

⟦TFOOT⟧*q* = 0.5 cm released. Reference *D*~q~: n = 575, median 23.2 cm, 1st to 99th percentile span 35.8 cm.

| Product | Profiles | Median error (cm) | Trimmed γ | Spearman ρ (95% CI) | dbNSE |
|---|---|---|---|---|---|
| POLARIS | 556 | −9.8 | 0.092 | +0.026 (−0.05, +0.11) | −0.021 |
| ROSETTA 3 | 537 | +1.0 | 0.030 | −0.028 (−0.11, +0.05) | −0.005 |
| SOLUS100 + ROSETTA 3 | 445 | +0.6 | 0.044 | +0.008 (−0.09, +0.11) | −0.008 |
| Schaap et al. | 221 | +4.7 | 0.364 | −0.040 (−0.17, +0.09) | −0.151 |
| gSSURGO | 277 | −4.7 | 0.229 | −0.226 (−0.34, −0.11) | −0.970 |
| CoGTF | 536 | +2.5 | 0.650 | +0.656 (+0.59, +0.71) | +0.403 |

⟦TFOOT⟧*q* = 1 cm released. Reference *D*~q~: n = 573, median 31.6 cm, 1st to 99th percentile span 41.7 cm.

| Product | Profiles | Median error (cm) | Trimmed γ | Spearman ρ (95% CI) | dbNSE |
|---|---|---|---|---|---|
| POLARIS | 556 | −13.7 | 0.116 | +0.017 (−0.06, +0.10) | −0.028 |
| ROSETTA 3 | 537 | −2.4 | 0.078 | +0.071 (−0.02, +0.15) | −0.001 |
| SOLUS100 + ROSETTA 3 | 445 | −3.5 | 0.098 | −0.000 (−0.09, +0.10) | −0.020 |
| Schaap et al. | 221 | +4.2 | 0.545 | −0.047 (−0.18, +0.09) | −0.323 |
| gSSURGO | 277 | −7.2 | 0.276 | −0.269 (−0.38, −0.15) | −0.969 |
| CoGTF | 536 | +0.8 | 0.698 | +0.727 (+0.67, +0.78) | +0.519 |

⟦TFOOT⟧*q* = 2 cm released. Reference *D*~q~: n = 567, median 41.3 cm, 1st to 99th percentile span 50.2 cm.

| Product | Profiles | Median error (cm) | Trimmed γ | Spearman ρ (95% CI) | dbNSE |
|---|---|---|---|---|---|
| POLARIS | 556 | −16.6 | 0.149 | +0.002 (−0.08, +0.09) | −0.038 |
| ROSETTA 3 | 537 | −5.0 | 0.154 | +0.186 (+0.10, +0.26) | +0.026 |
| SOLUS100 + ROSETTA 3 | 445 | −7.2 | 0.157 | +0.055 (−0.04, +0.15) | −0.024 |
| Schaap et al. | 221 | +5.5 | 0.805 | −0.042 (−0.18, +0.10) | −0.601 |
| gSSURGO | 277 | −7.0 | 0.336 | −0.232 (−0.35, −0.11) | −0.880 |
| CoGTF | 536 | +0.4 | 0.762 | +0.783 (+0.73, +0.82) | +0.602 |

⟦TFOOT⟧*q* = 5 cm released. Reference *D*~q~: n = 560, median 58.0 cm, 1st to 99th percentile span 58.1 cm.

| Product | Profiles | Median error (cm) | Trimmed γ | Spearman ρ (95% CI) | dbNSE |
|---|---|---|---|---|---|
| POLARIS | 556 | −17.7 | 0.198 | −0.007 (−0.09, +0.08) | −0.063 |
| ROSETTA 3 | 537 | −7.1 | 0.246 | +0.321 (+0.24, +0.39) | +0.085 |
| SOLUS100 + ROSETTA 3 | 445 | −12.2 | 0.202 | +0.139 (+0.05, +0.23) | −0.015 |
| Schaap et al. | 221 | +11.9 | 1.179 | +0.029 (−0.11, +0.16) | −1.110 |
| gSSURGO | 277 | −2.8 | 0.424 | −0.064 (−0.19, +0.07) | −0.586 |
| CoGTF | 536 | +1.9 | 0.794 | +0.802 (+0.75, +0.84) | +0.601 |

⟦TFOOT⟧**(c) The texture control: Pearson *r* with the reference, raw and after partialling out depth-weighted measured sand and clay over 0 to 120 cm and maximum measured depth, on the profiles for which *D*~q~ is defined at that threshold rather than on the fixed samples above.**

| Product | q = 0.5 raw | q = 0.5 partial | q = 1 raw | q = 1 partial | q = 2 raw | q = 2 partial | q = 5 raw | q = 5 partial |
|---|---|---|---|---|---|---|---|---|
| POLARIS | +0.010 | +0.006 | +0.021 | +0.010 | +0.027 | +0.015 | +0.011 | −0.010 |
| ROSETTA 3 | −0.034 | −0.052 | +0.041 | −0.038 | +0.157 | +0.027 | +0.292 | +0.094 |
| SOLUS100 + ROSETTA 3 | −0.029 | −0.047 | −0.011 | −0.056 | +0.041 | −0.033 | +0.124 | +0.002 |
| Schaap et al. | +0.014 | +0.022 | +0.005 | −0.001 | +0.007 | −0.023 | +0.066 | −0.010 |
| gSSURGO | −0.103 | −0.102 | −0.108 | −0.102 | −0.085 | −0.073 | +0.050 | +0.050 |
| CoGTF | +0.639 | +0.641 | +0.724 | +0.728 | +0.782 | +0.786 | +0.782 | +0.784 |

**A texture-adjusted control identifies what rises.** Partialling out
depth-weighted measured sand and clay over 0 to 120 cm, together with maximum
measured depth, collapses the Pearson correlation of ROSETTA 3 from 0.498 to
0.008 at *V*(120) and from 0.292 to 0.094 at *D*~5~, and that of SOLUS100 with
ROSETTA 3 from 0.303 to −0.009 and from 0.124 to 0.002. Over the same range the in-sample
correlation of the reference with measured sand and clay rises from *r* = 0.16 to
0.51 across the depth family and from 0.16 to 0.33 across the threshold family;
out of fold, measured texture reaches only *r* = 0.09 at *D*~1~ (Table 4).

The apparent improvement as the target deepens largely reflects the increasing
predictability of the target from measured texture rather than an increase in
product-specific information. For the two arms whose correlation the control
removes, most of the recoverable between-site information is associated with the
textural component: ROSETTA 3 reaches 97% of the in-sample texture correlation at
*V*(120), while at *D*~1~ the texture fit is itself weak and ROSETTA 3 orders the
profiles no better than measured texture fitted out of fold, at rank correlations
of 0.07 and 0.06. For POLARIS, Schaap et al. and gSSURGO a partial correlation of
0.07 to 0.13 survives at *V*(120), which is small and, for POLARIS and Schaap et
al., not distinguishable from zero, so the statement is about how little is left
rather than about there being nothing.

Cross-validated recalibration reaches the same conclusion without the algebra of
Section 2.5 (Table 5). Fitting a free-slope affine recalibration
out of fold, at *D*~1~ no product under test reaches zero, the best being ROSETTA
3 at −0.005, while the map benchmark of Section 3.4, which needs no
recalibration, reaches +0.18. Results at *V*(120) differ and are
also reported: a recalibrated ROSETTA 3 reaches 0.234, so at that target a user
could extract usable skill by fitting a local correction. The texture control
identifies that skill as the measured-texture component, which is also available
from a particle-size measurement at the site.

### 3.8. Remaining Sensitivities

**The population restriction does not compress the reference, nor a prediction built from it.**
Across 19 definitions of the evaluated population, from no filter at all to the
strictest, the reference's own trimmed standard deviation stays between 7.3 and
8.5 cm, and the map benchmark, refitted and cross-validated within each
population, holds a trimmed dispersion ratio between 0.48 and 0.59 and a rank
correlation between 0.41 and 0.50. Over the same range ROSETTA 3 falls from a
trimmed ratio of 0.40 with no filter to 0.06 at the strictest setting, and its
rank correlation from 0.21 to as low as 0.04 (Figure 8, Table 18). A texture-only prediction does
narrow as the textural range narrows; what the sweep establishes is that this is
a property of the covariate set and not of the restriction, since the map
benchmark, which does not use texture, is unaffected by it. The sample changes
with the setting by construction, from 989 profiles to 312. The occurrence panel
of Figure 1b does not depend on its grid either: the peninsula-minus-panhandle
difference in the mean cell share of profiles with a described Bh is 0.19 to 0.24 and
positive on all nine grids (Figure 9, Table 8).

![](manuscript/build_hydrology/embed_fig6_filter_sweep.png){width=5.46in}

**Figure 8.** Trimmed dispersion ratio against the sand threshold defining the
evaluated population, for the unfiltered population and for each threshold at the
70% layer fraction used throughout; the full sweep of 19 settings is in
Table 18. A texture-driven prediction narrows as the textural range narrows,
while the out-of-sample map benchmark of Table 4, refitted within each population
and drawn in black, holds 0.48 to 0.59 across all 19 settings, including no
filter at all. CoGTF, trained on these records, is drawn for completeness.

**Table 18.** The restriction objection answered three ways, every quantity on the clamped reference. The control is the out-of-sample map benchmark of Table 4, refitted and cross-validated within each population: if restriction compressed the reference, the benchmark would fall with the products. The number of profiles changes with the setting by construction, from 989 to 312, so these are not the same profiles throughout.

⟦TFOOT⟧

⟦TFOOT⟧**(a) A sweep across 19 population definitions: trimmed dispersion ratio, with the reference's own trimmed standard deviation.**

| Sand threshold | Fraction of layers | n profiles | Reference trimmed SD (cm) | Benchmark | POLARIS | ROSETTA 3 | SOLUS100 + ROSETTA 3 | Schaap et al. | gSSURGO | CoGTF |
|---|---|---|---|---|---|---|---|---|---|---|
| none | n/a | 989 | 8.50 | 0.555 | 0.194 | 0.396 | 0.343 | 0.599 | 0.533 | 0.706 |
| 60% | 50% | 927 | 8.23 | 0.550 | 0.165 | 0.247 | 0.234 | 0.581 | 0.413 | 0.706 |
| 70% | 50% | 881 | 8.21 | 0.559 | 0.148 | 0.172 | 0.177 | 0.551 | 0.350 | 0.715 |
| 75% | 50% | 852 | 8.15 | 0.588 | 0.140 | 0.141 | 0.155 | 0.548 | 0.334 | 0.711 |
| 80% | 50% | 806 | 8.14 | 0.584 | 0.128 | 0.110 | 0.127 | 0.517 | 0.266 | 0.705 |
| 85% | 50% | 758 | 8.07 | 0.580 | 0.123 | 0.092 | 0.109 | 0.516 | 0.240 | 0.697 |
| 90% | 50% | 646 | 7.94 | 0.579 | 0.119 | 0.069 | 0.085 | 0.476 | 0.232 | 0.696 |
| 60% | 70% | 889 | 8.17 | 0.530 | 0.154 | 0.209 | 0.205 | 0.562 | 0.392 | 0.715 |
| 70% | 70% | 798 | 8.08 | 0.577 | 0.133 | 0.126 | 0.146 | 0.540 | 0.306 | 0.716 |
| 75% | 70% | 740 | 7.90 | 0.572 | 0.128 | 0.109 | 0.130 | 0.544 | 0.256 | 0.704 |
| 80% | 70% | 653 | 7.71 | 0.542 | 0.119 | 0.094 | 0.114 | 0.558 | 0.259 | 0.708 |
| 85% | 70% | 578 | 7.52 | 0.526 | 0.122 | 0.081 | 0.102 | 0.552 | 0.269 | 0.704 |
| 90% | 70% | 473 | 7.39 | 0.511 | 0.122 | 0.063 | 0.082 | 0.509 | 0.294 | 0.722 |
| 60% | 90% | 817 | 8.03 | 0.550 | 0.144 | 0.165 | 0.174 | 0.578 | 0.383 | 0.718 |
| 70% | 90% | 674 | 7.80 | 0.554 | 0.125 | 0.102 | 0.121 | 0.561 | 0.252 | 0.710 |
| 75% | 90% | 584 | 7.48 | 0.563 | 0.125 | 0.097 | 0.119 | 0.602 | 0.250 | 0.723 |
| 80% | 90% | 472 | 7.35 | 0.515 | 0.126 | 0.091 | 0.109 | 0.611 | 0.270 | 0.721 |
| 85% | 90% | 391 | 7.37 | 0.480 | 0.126 | 0.075 | 0.094 | 0.561 | 0.301 | 0.714 |
| 90% | 90% | 312 | 7.36 | 0.495 | 0.127 | 0.056 | 0.080 | 0.514 | 0.304 | 0.728 |

⟦TFOOT⟧**The same sweep: Spearman rank correlation.**

| Sand threshold | Fraction of layers | n profiles | Benchmark | POLARIS | ROSETTA 3 | SOLUS100 + ROSETTA 3 | Schaap et al. | gSSURGO | CoGTF |
|---|---|---|---|---|---|---|---|---|---|
| none | n/a | 989 | +0.455 | +0.108 | +0.211 | +0.134 | +0.053 | −0.270 | +0.718 |
| 60% | 50% | 927 | +0.462 | +0.061 | +0.159 | +0.090 | +0.006 | −0.295 | +0.729 |
| 70% | 50% | 881 | +0.460 | +0.047 | +0.139 | +0.078 | +0.009 | −0.299 | +0.738 |
| 75% | 50% | 852 | +0.477 | +0.059 | +0.139 | +0.072 | +0.003 | −0.298 | +0.746 |
| 80% | 50% | 806 | +0.473 | +0.057 | +0.144 | +0.082 | +0.019 | −0.305 | +0.743 |
| 85% | 50% | 758 | +0.481 | +0.067 | +0.137 | +0.074 | +0.060 | −0.301 | +0.732 |
| 90% | 50% | 646 | +0.473 | +0.049 | +0.094 | +0.037 | +0.029 | −0.293 | +0.730 |
| 60% | 70% | 889 | +0.435 | +0.050 | +0.138 | +0.072 | −0.020 | −0.300 | +0.734 |
| 70% | 70% | 798 | +0.476 | +0.053 | +0.121 | +0.064 | −0.025 | −0.298 | +0.743 |
| 75% | 70% | 740 | +0.464 | +0.048 | +0.130 | +0.072 | +0.030 | −0.277 | +0.732 |
| 80% | 70% | 653 | +0.464 | +0.020 | +0.076 | +0.015 | −0.022 | −0.274 | +0.721 |
| 85% | 70% | 578 | +0.432 | +0.032 | +0.066 | +0.001 | −0.026 | −0.280 | +0.720 |
| 90% | 70% | 473 | +0.495 | +0.046 | +0.043 | −0.029 | −0.102 | −0.274 | +0.737 |
| 60% | 90% | 817 | +0.455 | +0.050 | +0.129 | +0.067 | −0.025 | −0.293 | +0.732 |
| 70% | 90% | 674 | +0.449 | +0.071 | +0.116 | +0.054 | −0.001 | −0.286 | +0.743 |
| 75% | 90% | 584 | +0.482 | +0.057 | +0.076 | −0.006 | −0.024 | −0.272 | +0.734 |
| 80% | 90% | 472 | +0.407 | +0.067 | +0.055 | +0.015 | −0.029 | −0.311 | +0.721 |
| 85% | 90% | 391 | +0.442 | +0.056 | +0.052 | +0.003 | −0.017 | −0.275 | +0.732 |
| 90% | 90% | 312 | +0.454 | +0.037 | +0.056 | −0.068 | −0.101 | −0.273 | +0.722 |

⟦TFOOT⟧**(b) The unrestricted population**

| Product | n eligible | trimmed γ | Spearman | RMSE (cm) | dbNSE | n all | trimmed γ | Spearman | RMSE (cm) | dbNSE |
|---|---|---|---|---|---|---|---|---|---|---|
| POLARIS | 573 | 0.122 | +0.032 | 16.40 | −0.03 | 970 | 0.194 | +0.108 | 19.44 | +0.01 |
| ROSETTA 3 | 554 | 0.081 | +0.066 | 9.61 | −0.00 | 915 | 0.396 | +0.211 | 12.85 | −0.09 |
| SOLUS100 + ROSETTA 3 | 459 | 0.102 | +0.001 | 10.04 | −0.02 | 852 | 0.343 | +0.134 | 13.14 | −0.04 |
| Schaap et al. | 228 | 0.552 | −0.026 | 10.96 | −0.31 | 471 | 0.599 | +0.053 | 15.12 | −0.21 |
| gSSURGO | 289 | 0.269 | −0.280 | 15.60 | −1.20 | 445 | 0.533 | −0.270 | 20.55 | −2.50 |
| CoGTF | 553 | 0.704 | +0.720 | 6.54 | +0.51 | 955 | 0.706 | +0.718 | 9.54 | +0.36 |

⟦TFOOT⟧**(c) Is the pooled association a between-stratum artifact? Computed on the profiles with a measured sand median, 981 of the 989, so the pooled column differs slightly from the Spearman correlation of (b).**

| Product | Profiles | Pooled | Demeaned within stratum | Demeaned within sand decile | Partialled on profile sand |
|---|---|---|---|---|---|
| POLARIS | 967 | +0.111 | +0.032 | +0.047 | −0.023 |
| ROSETTA 3 | 915 | +0.211 | +0.083 | +0.009 | −0.083 |
| SOLUS100 + ROSETTA 3 | 844 | +0.148 | +0.048 | −0.014 | −0.053 |
| Schaap et al. | 469 | +0.062 | −0.087 | −0.086 | −0.095 |
| gSSURGO | 439 | −0.263 | −0.289 | −0.248 | −0.309 |
| CoGTF | 950 | +0.729 | +0.712 | +0.725 | +0.716 |

![](manuscript/build_hydrology/embed_studyarea_cellsweep.png){width=5.46in}

**Figure 9.** The spodic occurrence of Figure 1b redrawn on nine grids, three cell
sizes crossed with three thresholds on the number of profiles a cell must hold;
the setting used for Figure 1b, 0.50° cells with at least five profiles, is
outlined. Color is the share of profiles in the cell with a described Bh, on one
scale in every panel. The peninsula-minus-panhandle difference runs 0.19 to 0.24
and is positive in all nine: the two constants change how much of the map is
shaded, not what the shading says.

**Relaxing the filter buys spread, and for three of the four products under test
it buys no skill.** On the unrestricted population ROSETTA 3's trimmed dispersion ratio rises
from 0.08 to 0.40 while its root-mean-square error rises from 9.6 to 12.9 cm and
its efficiency falls from −0.00 to −0.09, on the 915 profiles it covers there. The
exception is POLARIS, whose efficiency crosses from −0.03 to +0.01 and whose rank
correlation rises from 0.03 to 0.11 once the restriction is lifted. We report it
as an exception rather than absorb it: on the wider population POLARIS is
marginally better than a constant, and on the evaluated population it is not.
gSSURGO gains no skill either, falling from −1.20 to −2.50.

**The pooled rank correlation that de-restriction appears to recover is a
between-stratum artifact.** Reference median *D*~1~ is 31.7 cm inside the eligible
stratum and 37.5 cm outside it (Wilcoxon *p* = 2.0 × 10^-15^), and ROSETTA 3's
pooled Spearman of 0.21 falls to 0.08 on demeaning within stratum, to 0.01 within
sand decile, and to −0.08 on partialling out profile sand.

**The dispersion result does not depend on the robust scale or the trimming
fraction.** The interquartile and median absolute deviation ratios rank the six
products identically to the trimmed ratio, at a Spearman coefficient of 1.00 in
all three pairings, and the ranking is unchanged for any trimming fraction from
2.5 to 20% (Table 12).

## 4. Discussion

### 4.1. Regional Agreement without Discrimination

A squared-error criterion favors the conditional mean, which shrinks toward the
population mean wherever the covariates carry little discriminating information,
so an
acceptable aggregate error does not on its own establish that between-site
information has been preserved. ROSETTA 3 is the clearest case: a median error of
2.5 cm on a quantity whose reference values span 42.0 cm between their 1st and
99th percentiles on the same profiles
would be reported as a good result by a validation that stopped at aggregate
error, while its rank correlation with those values is 0.07 and its efficiency
against a constant is −0.00. Because ROSETTA 3 runs on each profile's own
measured texture, that result owes nothing to the support of a map: a model
fitted to the measured texture of these profiles and tested out of fold orders
them no better, at 0.06, so at this target measured texture carries almost no
information about release, and the pedotransfer model cannot extract what its
inputs do not hold. The three criteria correspond to three different uses.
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
variance of the reference, 38% of the sill of its variogram lies in the nugget, and the kriged benchmark, which draws on the reference values of the
other profiles, reaches an efficiency of only +0.18 at the profiles it did not
see. No mapped product could be expected to order these profiles closely. The
resolvable part is nevertheless not negligible: the same benchmark orders them
with a rank correlation of 0.43, and with 0.29 to 0.44 on the profiles of each
product under test, where the mapped products under test reach no detectable part
of it.
The comparison is not symmetric. The benchmark uses measured reference values
from neighboring profiles, which no product has, so it shows how much spatial
information exists at this sampling density rather than how much a
covariate-driven map should be expected to recover.

**The phenomenon has been seen before and read as a virtue.** Evaluating four
pedotransfer functions with Hydrus-1D along an experimental transect in southern
Italy, Nasta et al. [20] found ROSETTA the most precise of the four in simulated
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

### 4.2. The Covariate Set, and the Limits of What the Data Isolate

One comparison holds the pedotransfer model fixed, though not its fitted
hierarchical member. Three of the six arms are the
same ROSETTA 3 pedotransfer model and differ in what is supplied to it: measured
particle size fractions, SOLUS100 predictions of particle size and bulk density,
or the SoilGrids+ maps of Ramcharan et al. [8]. Their trimmed dispersion ratios differ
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

What the data do establish about repair is narrower and firmer. At *D*~1~ the
ceiling for the four products under test lies between 0 and 0.0017, and one of
them, ROSETTA 3, already sits at its ceiling. Because that ceiling is derived under non-negative slope,
the repair was also tested empirically with a free slope and out of fold, and no
product under test reached zero. A product whose covariates carry no information
about the target cannot be rescaled into one that does.

### 4.3. The Three Statistics and the Decompositions They Come from

The three quantities that separated these results are not new. The bias, the
ratio of standard deviations and the correlation are the components into which
Gupta et al. [26] decompose the mean squared error and the Nash-Sutcliffe
efficiency, and from which they build the Kling-Gupta efficiency, later modified
by Kling et al. [27]; the compression of between-site variation by a
pedotransfer function was reported by Nasta et al. [20]. What this study adds
is their use at the functional stage, on a target expressed in water-table depth,
with two departures the data required. The dispersion ratio is taken on a
trimmed scale, because an untrimmed ratio can conceal a compressed body with
heavy tails, as gSSURGO's ratio of 1.00 does; and discrimination is measured by a
rank correlation, because several predicted distributions are heavy-tailed and
partly discrete (Table 12). The efficiency against a constant is reported beside
them because it says whether a product, as issued, is worth more than the
regional mean, and the identity of Section 2.5 ties the three together.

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
structured field soils [42,43], and *D*~1~
as computed is an equilibrium quantity describing the drying branch only.
Between the measured heads it is interpolated, and fitting the van Genuchten
function instead moves its location by a median of 2.5 cm (Section 3.6). No
field validation was performed and none is claimed.

**The Bh contrast carries a depth confound.** The Bh horizons of a profile lie
below most of the E layers they are paired with, so horizon identity and depth are not separable in this
design, and sampling disturbance may differ systematically between a loose
eluvial horizon and a coherent illuvial one.

**The reference is largely unresolvable by soil class.** The intraclass
correlation of the reference *D*~1~ by mapped soil series is 0.16 over 525
profiles in 100 series, while the same labels resolve profile sand content at
0.59. The residual-based estimate of Section 2.5 attributes 9.88 of the 73.16 cm^2^
of within-series variance, 14%, to error in determining the reference (Table 4). Because that
estimate is partial the share could be larger, but most of the within-series
variation is likely to be pedon-to-pedon behavior that a series label does not
capture. Averaging each series over its profiles
still leaves a between-series dispersion ratio of 0.11 for ROSETTA 3
(Table 4).

**The gSSURGO result is a property of a reconstructed curve.** Its three anchors
leave the interval that determines *D*~1~ unconstrained. The reconstruction
consumes survey-supplied water contents, so it cannot be separated from the
survey entirely; what can be said is that part of the performance is attributable
to the reconstruction rather than to the survey. The screening of that product
and of Schaap et al. is in Section 2.5 and Table 3.

**The evaluation covers six products, one physiographic setting and one class of
target.** Whether these learners discriminate better for other soil properties or
at coarser aggregation is untested, and Section 3.7 shows that conclusions stated
at a shallow target do not transfer unchanged to a deeper one. What is
established is that regional agreement did not imply discrimination here, which
is sufficient to show that the two must be evaluated separately.

**The domain of validity, stated once.** The conclusions above hold for
laboratory retention determinations compiled in the University of Florida
characterization reports of 1988 to 1990, whose individual methods are not
recoverable; for a reference release depth derived under
hydrostatic equilibrium rather than observed in the field, and interpolated
between measured heads; over an interval whose
wettest 3.5 cm of suction no measurement constrains; on Florida profiles in which at least 70% of the layers with a particle-size analysis carry at least 85% sand; against products whose coverage of
those profiles differs by a factor of 2.5, so that Table 7 rests on six samples
and Table 15 on one; with CoGTF evaluated inside its own training block and
therefore not used as evidence; with what is attainable measured by benchmarks
that draw on reference values from neighboring profiles, which no product has;
and at shallow targets, since a recalibrated ROSETTA 3 reaches +0.23 at *V*(120).
They should not be transferred to other soils, other targets, or other products
without repeating the evaluation.

## 5. Conclusions

The water-table depth at which a profile releases 1 cm of water converts an
error in a retention curve into an error in water-table position, which is what
drainage and water-table management in the Florida flatwoods are set against. In
578 sandy Florida profiles its reference value has a median of 31.7 cm and rests
on the wettest part of the curve, which the standardized laboratory heads sample
at four points for the median profile.

All six soil hydraulic products evaluated under-predicted the rise in retention
from the eluvial E horizon to the spodic Bh horizon of the same profile, in 67 to
89% of profiles, reproducing 9 to 64% of the rise measured on each product's own
paired profiles, 0.063 to 0.072 cm^3^ cm^-3^.
No product takes organic carbon, extractable aluminum or an index of spodicity
as an input, which is consistent with, but does not establish, the omission of
spodic-horizon properties as the cause.

Propagated to *D*~1~, two of the four products under test reproduced the
reference median within 3.6 cm, and one placed 98% of profiles inside a 4.2 cm
window where the central 98% of the reference values spanned 42.0 cm on the same
profiles. None of
the four preserved the reference dispersion or ordered the profiles detectably,
none beat a constant prediction of the mean at this target, and out-of-fold
recalibration lifted none above zero; gSSURGO, reported apart because its curve
was reconstructed here, ordered them inversely. Part of this shortfall is
expected, because single profiles differ in ways no map at 30 m to 1 km
resolves, but not all of it: a map kriged from the other profiles, tested at
profiles it never saw, reached a rank correlation of 0.43. ROSETTA 3, which runs
on each profile's measured texture, ordered the profiles no better than a model
of measured texture fitted out of fold, at rank correlations of 0.07 and 0.06, and
at this target that model is itself almost uninformative.

The conclusions hold on both saturation references. On the profiles common to all
products the dispersion and efficiency conclusions hold and no product under test
orders the profiles usefully, but POLARIS joins gSSURGO in a detectable inverse
association. Against a reference built from fitted van Genuchten curves
the dispersion, discrimination and efficiency conclusions hold, while the
reference median moves by about 2 cm and ROSETTA 3 and SOLUS100 with ROSETTA 3
fall 4.3 and 5.6 cm short of it. The conclusions hold unchanged at a release
threshold of 0.5 cm; at 2 and 5 cm no product under test stays within 3.6 cm of the reference median, and at 2 cm ROSETTA 3 marginally
exceeds a constant prediction, with an efficiency of 0.03 and a rank correlation
of 0.19, and at 5 cm it reaches 0.08 and 0.32 while SOLUS100 with ROSETTA 3
orders the profiles weakly, at 0.14, without beating a constant, a target
dependence that Section 3.7 traces largely to measured texture. The results do not support the class of
learner alone as an explanation, since three arms share one pedotransfer model
and differ sevenfold in dispersion, but the design cannot separate the covariate
set from the training domain, the spatial support or the hierarchical member each
arm invokes.

Regional agreement, dispersion and discrimination are separable properties of a
predicted hydraulic surface, and they are the components of established
efficiency decompositions. Reported beside an aggregate error statistic they
separated products that the error statistic alone would not have, and where such
products inform site-specific decisions in these soils they should be reported.

⟦BACK⟧**Author Contributions:** Conceptualization, H.R. and G.G.; methodology, H.R.; software, H.R.; formal analysis, H.R.; investigation, H.R.; data curation, H.R.; visualization, H.R.; writing, original draft, H.R.; writing, review and editing, H.R. and G.G.; project administration, G.G.; resources, G.G.; supervision, G.G. All authors have read and agreed to the published version of the manuscript.

⟦BACK⟧**Funding:** This research received no external funding.

⟦BACK⟧**Data Availability Statement:** The measured data are the Florida block of the GSHP database [18], archived by those authors at https://doi.org/10.5281/zenodo.6640246 under
a Creative Commons Attribution 4.0 license. The harmonized Florida extract used
here, the analysis code, and every derived quantity are held in a repository that
will be made publicly available at
https://github.com/HugoMachadoRodrigues/florida-drainage-modeling on acceptance,
and are available from the corresponding author before then; the GSHP extract is
redistributed there under that license with attribution to its authors. Product
extractions rely on POLARIS v1.0, gSSURGO via Soil Data Access, the ROSETTA 3
interface, SOLUS100, CoGTF and the maps of Schaap et al. [30]. The endpoint of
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

⟦BACK⟧**Conflicts of Interest:** The authors declare no conflicts of interest.

## Abbreviations

The following abbreviations are used in this manuscript:

| | |
|---|---|
| CI | confidence interval |
| CoGTF | covariate-based geotransfer function |
| *D*~1~ | water-table depth releasing 1 cm of water |
| dbNSE | debiased Nash-Sutcliffe efficiency |
| GSHP | Global Soil Hydraulic Properties database |
| gSSURGO | Gridded Soil Survey Geographic database |
| ICC | intraclass correlation |
| IMD | integral mean deviation |
| IQR | interquartile range |
| MAD | median absolute deviation |
| MAE | mean absolute error |
| MRE | mean relative error |
| RMSE | root mean square error |
| SD | standard deviation |
| SE | standard error |
| SOLUS100 | Soil Landscapes of the United States at 100 m |
| USDA | United States Department of Agriculture |

## References

⟦REF⟧Bliss, C.M.; Comerford, N.B. Forest harvesting influence on water table dynamics in a Florida flatwoods landscape. *Soil Sci. Soc. Am. J.* 2002, 66, 1344–1349. https://doi.org/10.2136/sssaj2002.1344

⟦REF⟧Hernandez, T.; Nachabe, M.; Ross, M.; Obeysekera, J. Modeling runoff from variable source areas in humid, shallow water table environments. *J. Am. Water Resour. Assoc.* 2003, 39, 75–85. https://doi.org/10.1111/j.1752-1688.2003.tb01562.x

⟦REF⟧Schaap, M.G.; Leij, F.J.; van Genuchten, M.T. ROSETTA: A computer program for estimating soil hydraulic parameters with hierarchical pedotransfer functions. *J. Hydrol.* 2001, 251, 163–176. https://doi.org/10.1016/s0022-1694(01)00466-8

⟦REF⟧Zhang, Y.; Schaap, M.G. Weighted recalibration of the Rosetta pedotransfer model with improved estimates of hydraulic parameter distributions and summary statistics (Rosetta3). *J. Hydrol.* 2017, 547, 39–53. https://doi.org/10.1016/j.jhydrol.2017.01.004

⟦REF⟧Chaney, N.W.; Minasny, B.; Herman, J.D.; Nauman, T.W.; Brungard, C.W.; Morgan, C.L.S.; McBratney, A.B.; Wood, E.F.; Yimam, Y. POLARIS soil properties: 30-m probabilistic maps of soil properties over the contiguous United States. *Water Resour. Res.* 2019, 55, 2916–2938. https://doi.org/10.1029/2018wr022797

⟦REF⟧Gupta, S.; Papritz, A.; Lehmann, P.; Hengl, T.; Bonetti, S.; Or, D. Global mapping of soil water characteristics parameters: Fusing curated data with machine learning and environmental covariates. *Remote Sens.* 2022, 14, 1947. https://doi.org/10.3390/rs14081947

⟦REF⟧Nauman, T.W.; Kienast-Brown, S.; Roecker, S.M.; Brungard, C.; White, D.; Philippe, J.; Thompson, J.A. Soil landscapes of the United States (SOLUS): Developing predictive soil property maps of the conterminous United States using hybrid training sets. *Soil Sci. Soc. Am. J.* 2024, 88, 2046–2065. https://doi.org/10.1002/saj2.20769

⟦REF⟧Ramcharan, A.; Hengl, T.; Nauman, T.; Brungard, C.; Waltman, S.; Wills, S.; Thompson, J. Soil property and class maps of the conterminous United States at 100-meter spatial resolution. *Soil Sci. Soc. Am. J.* 2018, 82, 186–201. https://doi.org/10.2136/sssaj2017.04.0122

⟦REF⟧Van Looy, K.; Bouma, J.; Herbst, M.; Koestel, J.; Minasny, B.; Mishra, U.; Montzka, C.; Nemes, A.; Pachepsky, Y.A.; Padarian, J.; Schaap, M.G.; Tóth, B.; Verhoef, A.; Vanderborght, J.; van der Ploeg, M.J.; Weihermüller, L.; Zacharias, S.; Zhang, Y.; Vereecken, H. Pedotransfer functions in Earth system science: Challenges and perspectives. *Rev. Geophys.* 2017, 55, 1199–1256. https://doi.org/10.1002/2017rg000581

⟦REF⟧Vereecken, H.; Weynants, M.; Javaux, M.; Pachepsky, Y.; Schaap, M.G.; van Genuchten, M.T. Using pedotransfer functions to estimate the van Genuchten-Mualem soil hydraulic properties: A review. *Vadose Zone J.* 2010, 9, 795–820. https://doi.org/10.2136/vzj2010.0045

⟦REF⟧Weber, T.K.D.; Weihermüller, L.; Nemes, A.; Bechtold, M.; Degré, A.; Diamantopoulos, E.; Fatichi, S.; Filipović, V.; Gupta, S.; Hohenbrink, T.L.; Hirmas, D.R.; Jackisch, C.; de Jong van Lier, Q.; Koestel, J.; Lehmann, P.; Marthews, T.R.; Minasny, B.; Pagel, H.; van der Ploeg, M.; Shojaeezadeh, S.A.; Svane, S.F.; Szabó, B.; Vereecken, H.; Verhoef, A.; Young, M.; Zeng, Y.; Zhang, Y.; Bonetti, S. Hydro-pedotransfer functions: A roadmap for future development. *Hydrol. Earth Syst. Sci.* 2024, 28, 3391–3433. https://doi.org/10.5194/hess-28-3391-2024

⟦REF⟧Bockheim, J.G. Distribution and genesis of ortstein and placic horizons in soils of the USA: A review. *Soil Sci. Soc. Am. J.* 2011, 75, 994–1005. https://doi.org/10.2136/sssaj2010.0214

⟦REF⟧Lipiec, J.; Świeboda, R.; Chodorowski, J.; Turski, M.; Hajnos, M. Pore size distribution and stability of ortstein and overlying horizons in podzolic soils under forest. *Geoderma* 2018, 310, 138–142. https://doi.org/10.1016/j.geoderma.2017.09.021

⟦REF⟧Rabenhorst, M.C.; Hill, R.L. Strength characteristics of spodic horizons in soils of the Atlantic Coastal Plain, U.S.A. In *Soil Micromorphology: Studies in Management and Genesis*; Ringrose-Voase, A.J., Humphreys, G.S., Eds.; Developments in Soil Science 22; Elsevier: Amsterdam, The Netherlands, 1993; pp. 855–863. https://doi.org/10.1016/s0166-2481(08)70469-0

⟦REF⟧Carlisle, V.W.; Sodek, F.; Collins, M.E.; Hammond, L.C.; Harris, W.G. *Characterization Data for Selected Florida Soils*; Soil Science Research Report No. 88-1; University of Florida: Gainesville, FL, USA, 1988.

⟦REF⟧Carlisle, V.W.; Sodek, F.; Collins, M.E.; Hammond, L.C.; Harris, W.G. *Characterization Data for Selected Florida Soils*; Soil Science Research Report No. 89-1; University of Florida: Gainesville, FL, USA, 1989.

⟦REF⟧Sodek, F.; Carlisle, V.W.; Collins, M.E.; Hammond, L.C.; Harris, W.G. *Characterization Data for Selected Florida Soils*; Soil Science Research Report No. 90-1; University of Florida: Gainesville, FL, USA, 1990.

⟦REF⟧Gupta, S.; Papritz, A.; Lehmann, P.; Hengl, T.; Bonetti, S.; Or, D. Global soil hydraulic properties dataset based on legacy site observations and robust parameterization. *Sci. Data* 2022, 9, 444. https://doi.org/10.1038/s41597-022-01481-5

⟦REF⟧Vereecken, H.; Diels, J.; van Orshoven, J.; Feyen, J.; Bouma, J. Functional evaluation of pedotransfer functions for the estimation of soil hydraulic properties. *Soil Sci. Soc. Am. J.* 1992, 56, 1371–1378. https://doi.org/10.2136/sssaj1992.03615995005600050007x

⟦REF⟧Nasta, P.; Szabó, B.; Romano, N. Evaluation of pedotransfer functions for predicting soil hydraulic properties: A voyage from regional to field scales across Europe. *J. Hydrol. Reg. Stud.* 2021, 37, 100903. https://doi.org/10.1016/j.ejrh.2021.100903

⟦REF⟧Nemes, A.; Schaap, M.G.; Wösten, J.H.M. Functional evaluation of pedotransfer functions derived from different scales of data collection. *Soil Sci. Soc. Am. J.* 2003, 67, 1093–1102. https://doi.org/10.2136/sssaj2003.1093

⟦REF⟧Romano, N.; Nasta, P. How effective is bimodal soil hydraulic characterization? Functional evaluations for predictions of soil water balance. *Eur. J. Soil Sci.* 2016, 67, 523–535. https://doi.org/10.1111/ejss.12354

⟦REF⟧Zakizadeh Abkenar, F.; Rasoulzadeh, A. Functional evaluation of pedotransfer functions for simulation of soil profile drainage. *Irrig. Drain.* 2019, 68, 573–587. https://doi.org/10.1002/ird.2328

⟦REF⟧Dhungel, R.; Anderson, R.G.; French, A.N.; Skaggs, T.H.; Wang, G.E.; Li, N.; Scudiero, E. Impact of soil heterogeneity on evapotranspiration and irrigation modeling using POLARIS and SSURGO-based soil hydraulic properties. *Agric. Water Manag.* 2025, 319, 109806. https://doi.org/10.1016/j.agwat.2025.109806

⟦REF⟧Goovaerts, P. Geostatistical modelling of uncertainty in soil science. *Geoderma* 2001, 103, 3–26. https://doi.org/10.1016/s0016-7061(01)00067-2

⟦REF⟧Gupta, H.V.; Kling, H.; Yilmaz, K.K.; Martinez, G.F. Decomposition of the mean squared error and NSE performance criteria: Implications for improving hydrological modelling. *J. Hydrol.* 2009, 377, 80–91. https://doi.org/10.1016/j.jhydrol.2009.08.003

⟦REF⟧Kling, H.; Fuchs, M.; Paulin, M. Runoff conditions in the upper Danube basin under an ensemble of climate change scenarios. *J. Hydrol.* 2012, 424–425, 264–277. https://doi.org/10.1016/j.jhydrol.2012.01.011

⟦REF⟧Murphy, A.H. Skill scores based on the mean square error and their relationships to the correlation coefficient. *Mon. Weather Rev.* 1988, 116, 2417–2424. https://doi.org/10.1175/1520-0493(1988)116<2417:ssbotm>2.0.co;2

⟦REF⟧Soil Science Division Staff. *Soil Survey Manual*; Ditzler, C., Scheffe, K., Monger, H.C., Eds.; USDA Handbook No. 18; U.S. Department of Agriculture: Washington, DC, USA, 2017.

⟦REF⟧Schaap, M.G.; Zhang, Y.; Rasmussen, C. Soil hydraulic property maps for the contiguous United States at 100-m resolution and seven depths: Code design and preliminary results. *Vadose Zone J.* 2024, 23, e20377. https://doi.org/10.1002/vzj2.20377

⟦REF⟧Soil Survey Staff. Gridded Soil Survey Geographic (gSSURGO) Database for the Conterminous United States; USDA Natural Resources Conservation Service. Available online: https://sdmdataaccess.nrcs.usda.gov/ (accessed on 25 July 2026).

⟦REF⟧Skaggs, R.W. *A Water Management Model for Artificially Drained Soils*; Technical Bulletin No. 267; North Carolina Agricultural Research Service: Raleigh, NC, USA, 1980.

⟦REF⟧Xiao, X.; Xu, X.; Huang, G. Analytical expressions of drainable and fillable porosity for layered soils under shallow groundwater environments. *Water Resour. Res.* 2022, 58, e2021WR030682. https://doi.org/10.1029/2021wr030682

⟦REF⟧Mualem, Y. A new model for predicting the hydraulic conductivity of unsaturated porous media. *Water Resour. Res.* 1976, 12, 513–522. https://doi.org/10.1029/wr012i003p00513

⟦REF⟧van Genuchten, M.T. A closed-form equation for predicting the hydraulic conductivity of unsaturated soils. *Soil Sci. Soc. Am. J.* 1980, 44, 892–898. https://doi.org/10.2136/sssaj1980.03615995004400050002x

⟦REF⟧Duke, H.R. Capillary properties of soils: Influence upon specific yield. *Trans. ASAE* 1972, 15, 688–691. https://doi.org/10.13031/2013.37986

⟦REF⟧Nachabe, M.H. Analytical expressions for transient specific yield and shallow water table drainage. *Water Resour. Res.* 2002, 38, 1193. https://doi.org/10.1029/2001wr001071

⟦REF⟧Soil Survey Staff. *Keys to Soil Taxonomy*, 13th ed.; USDA Natural Resources Conservation Service: Washington, DC, USA, 2022.

⟦REF⟧Cressie, N.; Hawkins, D.M. Robust estimation of the variogram: I. *Math. Geol.* 1980, 12, 115–125. https://doi.org/10.1007/bf01035243

⟦REF⟧R Core Team. *R: A Language and Environment for Statistical Computing*; R Foundation for Statistical Computing: Vienna, Austria, 2026.

⟦REF⟧Becker, R.A.; Wilks, A.R.; Brownrigg, R.; Minka, T.P.; Deckmyn, A. *maps: Draw Geographical Maps*, R package version 3.4.3; 2025. Available online: https://CRAN.R-project.org/package=maps (accessed on 2 September 2026).

⟦REF⟧Fatichi, S.; Or, D.; Walko, R.; Vereecken, H.; Young, M.H.; Ghezzehei, T.A.; Hengl, T.; Kollet, S.; Agam, N.; Avissar, R. Soil structure is an important omission in Earth System Models. *Nat. Commun.* 2020, 11, 522. https://doi.org/10.1038/s41467-020-14411-z

⟦REF⟧Lehmann, P.; Bickel, S.; Wei, Z.; Or, D. Physical constraints for improved soil hydraulic parameter estimation by pedotransfer functions. *Water Resour. Res.* 2020, 56, e2019WR025963. https://doi.org/10.1029/2019wr025963