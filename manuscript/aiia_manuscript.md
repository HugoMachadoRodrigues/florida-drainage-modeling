# Accurate but not discriminating: machine-learning soil hydraulic products can reproduce the regional mean of water-release depth without preserving differences among fields

H. R. Machado<sup>a</sup>, G. Golmohammadi<sup>a,\*</sup>

<sup>a</sup> Range Cattle Research and Education Center, Institute of Food and
Agricultural Sciences, University of Florida, Ona, FL 33865, USA

\* Corresponding author. E-mail address: g.golmohammadi@ufl.edu (G. Golmohammadi)

---

## Abstract

Machine-learning models now supply soil hydraulic parameters for irrigation
scheduling, drainage design and hydrological decision support over whole
countries. They are accepted almost exclusively on aggregate error, which a model
minimises by predicting the conditional mean. We asked whether products that pass
that criterion retain the between-field information a map exists to supply. Six
published products, five of them machine-learning models, were evaluated against
a Florida archive of 6,008 measured water-retention curves, on the 4,077 layers
containing at least 85% sand. Each parameter set was propagated under hydrostatic
equilibrium through a layered drained-volume relation to *D*<sub>1</sub>, the
water-table depth releasing 1 cm of water, on 579 profiles in which at least 70%
of layers met that threshold. Retention errors were systematic and
product-specific, reversing sign with pressure head in four of the six. Every
product placed horizons designated Bh drier than the paired eluvial E horizon of
the same profile, in 68 to 89% of profiles. At the profile scale the neural
network ROSETTA 3 reproduced the
observed median *D*<sub>1</sub> to 2.5 cm, yet on the same 555 profiles its 1st to
99th percentile span was 3.7 cm against 42.0 cm measured, its trimmed
standard-deviation ratio 0.07 and its rank correlation 0.06 (95% CI −0.02 to
0.14). No external product's rank correlation exceeded 0.06, the non-learned
survey product was weakly inverse at −0.29, and none beat a constant prediction
of the population mean (debiased Nash-Sutcliffe −1.38 to −0.00). Across 19
population definitions the compression tracked the covariate set, not the
sampling. A product returning nearly the same depth for every field cannot
indicate where to place drains or which parcel carries greater trafficability
risk. Accuracy, dispersion and discrimination are separable, and a robust
dispersion ratio, a rank correlation and an efficiency against a constant should
accompany every reported error statistic.

**Keywords:** machine learning evaluation; digital soil mapping; pedotransfer
functions; functional evaluation; variance shrinkage; drainable porosity;
agricultural decision support

---

## 1. Introduction

Machine learning is now the default method for producing continuous soil property
surfaces at national and global scale. Artificial neural networks map
particle-size fractions to water-retention parameters (Schaap et al., 2001; Zhang
and Schaap, 2017). Random forests disaggregate legacy survey polygons onto a 30 m
grid (Chaney et al., 2019). Tree ensembles predict soil properties, and in some
products the retention parameters themselves, from environmental covariates
across continents (Gupta et al., 2022b; Nauman et al., 2024). The outputs are
consumed by irrigation scheduling, drainage design, trafficability assessment and
catchment water balance, in many places as the only description of the subsurface
available at the site where the decision is taken (Van Looy et al., 2017;
Vereecken et al., 2010; Weber et al., 2024).

These products are accepted on a consistent criterion. A held-out or independent
set of measurements is assembled, the product is queried at those locations, and
an error statistic aggregated over the set is reported: root-mean-square error,
mean error, a coefficient of determination, or a concordance coefficient. Two
features of that practice matter here. The statistic is an average over sites,
and it is computed on the property the product emits rather than on the quantity
the user needs. Functional evaluation, in which predicted parameters are
propagated through the model that will consume them and the outputs are compared
(Vereecken et al., 1992), addresses the second and has been applied periodically
(Nemes et al., 2003; Romano and Nasta, 2016; Zakizadeh Abkenar and Rasoulzadeh,
2019). It remains uncommon, and on its own it does not address the first.

The first has a precise statistical consequence. A model fitted by minimising
squared error estimates the conditional mean of the target given its covariates.
The variance of a conditional mean is the variance of the target less the average
conditional variance, so the conditional mean itself is necessarily less variable
than the property it predicts, and the shortfall is governed by how much of the
between-site variance the covariates explain. Where the prediction is the
conditional mean, three quantities coincide: the ratio of the predicted to the
observed standard deviation, the product-moment correlation between prediction
and observation, and the square root of the fraction of variance explained.
Smoothing is therefore not evidence of a defective learner. It is what a
correctly fitted conditional-mean predictor does, and pedometrics has met it
before. Kriging smooths for the same reason, and where the spatial variability is
itself the quantity of interest the accepted remedy is conditional simulation
rather than the estimate (Goovaerts, 2001). What has not carried across into
machine-learning soil mapping is the diagnostic. The degree of smoothing is an
empirical property of a particular covariate set applied to a particular target
in a particular region, and no statistic in the standard set reports it.

The standard criterion does not merely fail to report the collapse. Under
conditions that are easy to meet, it rewards it. The constant that minimises
squared error is the mean of the target, so a prediction that has collapsed
toward the unconditional mean attains a mean error of zero and a root-mean-square
error equal to the standard deviation of the target. A collapsed prediction can
therefore be exactly unbiased. Whether the resulting number reads as a good
result is decided by the units of the target and by the reader's expectations,
not by the statistic.

The consequence for a spatial product is specific. A map exists in order to state
that this location differs from that one. If its predictions occupy a narrow
band, it can reproduce the regional average of a property while carrying no
information about which field within the region drains early and which drains
late. Three properties of a prediction are therefore separately reportable, and
only the first is routinely reported:

1. **Accuracy**, whether the central tendency of the predictions matches the
   central tendency of the observations. It supports a statement about the region
   taken as a whole.
2. **Dispersion**, whether the spread of the predictions matches the spread of
   the observations. It supports a distributional statement, such as the fraction
   of a region expected to drain within a given depth.
3. **Discrimination**, whether the ordering of the predictions matches the
   ordering of the observations. It is what a site-specific decision requires,
   and it is the reason a map is preferred to a single regional number.

None of the three implies either of the others. A prediction can match the
regional mean while occupying a narrow band, and it can reproduce the observed
spread while assigning that spread to the wrong sites. The three are nonetheless
algebraically linked, and Section 2.5 gives the relation that ties them together.
It is that link which makes the recommendation of Section 4.3 coherent rather
than arbitrary.

Florida sandy soils supply a demanding test of all three. Water tables in the
flatwoods are shallow and seasonally dynamic (Bliss and Comerford, 2002;
Hernandez et al., 2003). Drainage design, subirrigation control and runoff
generation in such settings are governed by one relation, between the depth of
the water table and the volume of water the profile above it gives up. The
operationally decisive quantity is therefore not how much water the profile
holds, but the water-table depth at which it releases a specified amount. Many of
these soils carry a spodic Bh horizon in which illuvial organic matter and
aluminium coat and bridge the sand grains and alter the pore-size distribution in
a way that particle-size distribution and bulk density do not record (Bockheim,
2011; Lipiec et al., 2018; Rabenhorst and Hill, 1993). Particle-size fractions,
together with bulk density where a product has it, are the principal inputs of
every pedotransfer arm tested here. The setting is therefore diagnostic: the
covariates on which those arms rely are close to constant across the population
while the target is not. The state also holds an unusually deep laboratory
archive of retention measurements (Carlisle et al., 1988, 1989; Sodek et al.,
1990), now harmonised in the Global Soil Hydraulic Properties database (Gupta et
al., 2022a).

Two objections to such a comparison must be answered by design rather than by
argument, and both shape the evaluation reported below. The first is that a
near-zero correlation would follow trivially if the reference were itself
dominated by measurement error, since that attenuates every association. The
second, and the stronger, is that restricting an evaluation to a narrow textural
class must attenuate the association between a texture-driven predictor and any
target, by the ordinary mechanism of range restriction. The design answers the
first with a direct estimate of the reliability of the reference, and the second
with a sweep across 19 definitions of the evaluated population and with an
in-domain benchmark, CoGTF (Gupta et al., 2022b), which predicts from
environmental covariates rather than from particle-size fractions and whose
Florida layers lie inside its training block. That benchmark is not a product
under test. It is used for one purpose: to establish what dispersion and what
ordering are attainable on these observations through this propagation.

This study therefore has three objectives:

1. to quantify the error of six published products across the near-saturated
   range of the water-retention curve, and to determine whether that error is
   specific to a horizon that particle-size distribution does not describe;
2. to propagate each product to *D*<sub>1</sub>, the water-table depth releasing
   1 cm of water, and to report accuracy, dispersion and discrimination
   separately;
3. to establish whether the outcome is a property of the products' inputs or an
   artefact of the population on which they were evaluated.

The aim is not to rank the products. It is to ask whether the criterion under
which such products are normally accepted is sufficient to establish that they
are useful for the decisions they inform.

## 2. Materials and methods

### 2.1. Reference measurements and evaluated population

Measured water-retention data were taken from the Florida block of the Global
Soil Hydraulic Properties database (GSHP; Gupta et al., 2022a), which harmonises
laboratory determinations at standardised pressure heads and supplies van
Genuchten parameters fitted per sample. The Florida records originate in the
University of Florida soil characterization programme (Carlisle et al., 1988,
1989; Sodek et al., 1990) and substantially predate that compilation. All are
laboratory determinations, and all are desorption curves, which is the correct
branch for a drainage target. The method field records "unknown" for every
Florida record, so the laboratory procedure behind an individual curve is not
recoverable. Bulk density is effectively absent from these records, which fixes
which member of the ROSETTA hierarchy the standalone arm can run (Section 2.2).
The records as harmonised carry no organic carbon determination either, which
removes the one measured property that would have indexed the pedogenic feature
described below.

The profiles are those of the Florida flatwoods and the associated sand ridges:
thick, quartzose, siliceous marine and aeolian sands on very low relief, with a
shallow and seasonally dynamic water table (Bliss and Comerford, 2002; Hernandez
et al., 2003). The series represented are dominated by Spodosols of the Alaquods
and Alorthods great groups, the former on the flatwoods and the latter on the
ridges, with Quartzipsamments and Psammaquents on positions where no spodic
horizon has formed, and a small number of profiles in other orders. In the
Spodosols, organic acids and aluminium, with iron where it is present, are
translocated from the surface and accumulate at depth as coatings on the sand
grains and as bridges between them. The product is an illuvial spodic Bh horizon
beneath an eluvial E horizon (Bockheim, 2011; Rabenhorst and Hill, 1993).

Two properties of that sequence govern what this evaluation can detect.

First, the E and the Bh of a single pedon differ only slightly in particle-size
distribution. Podzolisation translocates organic matter, aluminium and fines
rather than quartz, so the particle-size distribution separates the two horizons
weakly, and in the direction that should make the Bh the wetter of the two. Their
pore systems are not similarly close. In a clean quartz sand the pore-size
distribution is narrow and dominated by intergranular voids, which is why the
measured curves of this material fall steeply over a short range of suction. The
median measured water content falls from 0.339 to 0.187 cm<sup>3</sup>
cm<sup>-3</sup> between 30 and 60 cm suction (Table 2). Illuvial coatings and
bridges subdivide those intergranular voids and shift water release toward higher
suctions, in the interval where the curve is steepest (Lipiec et al., 2018). A
horizon description consisting of particle size and bulk density carries no term
for that process, and particle size and bulk density are the principal covariates
of the pedotransfer arms evaluated here.

Second, the feature is vertically local and its expression is not fixed by the
map unit. The depth to the spodic horizon, its thickness and the degree to which
it is expressed vary from pedon to pedon within a single series concept. Section
4.4 gives the consequence for the reference itself.

All analyses use the measured water contents at ten standardised heads from 3.5
to 345 cm, interpolated linearly in log *h*. Fitted van Genuchten parameters are
used only where a continuous curve is required. The wettest measured point lies
at 3.5 cm of suction, which sets the like-for-like saturation reference described
in Section 2.3.

The Florida block contains **6,008 layers with a complete measured curve in 1,003
profiles**, of which 992 have at least two measured layers. Sand content across
the block has a median of 92.2% (interquartile range 80.2 to 96.2). Layer-scale
results are reported for the **4,077 layers containing at least 85% sand**, and
profile-scale results for the **579 profiles in which at least 70% of measured
layers meet that threshold**, referred to below as the eligible population (Fig.
1). Sensitivity to the layer criterion is reported in Section 3.1 and
Supplementary Table S2, which also gives the layer-scale result recomputed on the
USDA sand class (3,797 layers) and on the loamy sand class (551 layers) taken
separately. Sensitivity to the profile criterion is reported in Section 3.5 and
Supplementary Table S3.

*D*<sub>1</sub> is a property of a profile, which is why a profile criterion is
imposed in addition to the layer criterion. A layer threshold alone would admit
profiles in which a single finer-textured layer governs release, and the
propagated quantity would then describe that layer rather than a sandy profile.
The rule is deliberately strict, and it makes the eligible population narrow in
texture by construction. Whether that narrowness manufactures the profile-scale
result is tested in Section 3.5 rather than assumed away.

Horizons are stratified by USDA designation (Table 3). Across the Florida block,
242 layers, or 4%, carry a compound designation such as Bw/Bh. The routing rule is
asymmetric and is stated here because it affects the stratum that carries the
pedological result: a designation containing the symbol Bh anywhere was assigned
to the Bh stratum, and every other compound designation was assigned to the
stratum of its leading symbol. Routing a designation such as Bw/Bh to the other B
stratum instead would make the Bh stratum purer and the contrast of Section 3.2
larger, so the rule used is the more conservative of the two. The layer-scale
result recomputed with compound designations excluded altogether, which leaves
3,861 of the sandy layers, is given in Supplementary Table S2(e). A minority of
records are analytical sub-layers of a single described field horizon, carrying
annotations such as "E (middle)"; these are treated as separate layers at layer
scale and are aggregated within horizon type at profile scale (Section 2.4).

### 2.2. Products evaluated and their learners

Six products were queried at the coordinate and depth interval of every measured
horizon and converted to canonical units (Table 1). They fall into three groups
by the manner in which the prediction is produced.

**Artificial neural network arms.** ROSETTA 3 (Zhang and Schaap, 2017) is a
neural network calibrated on 1,000 bootstrap replicas, applied here to the
measured sand, silt and clay fractions. Schaap et al. (2024) apply the same
network to the machine-learned soil property maps of Ramcharan et al. (2018).

**Tree ensembles.** POLARIS (Chaney et al., 2019) applies random forests within
the DSMART-HPC algorithm to disaggregate the soil survey onto a 30 m grid.
SOLUS100 (Nauman et al., 2024) predicts texture and bulk density from
environmental covariates with tree-based learners; those predictions are then
passed to ROSETTA 3, making this arm a tree ensemble feeding a neural network.
CoGTF (Gupta et al., 2022b) predicts retention parameters directly from
environmental covariates with random forests.

**Not learned.** gSSURGO (Soil Survey Staff, n.d.) supplies expert-delineated map
unit components. It provides no van Genuchten parameters and was fitted here to
its reported water contents at 33 and 1500 kPa together with a satiated water
content. It is the non-learned comparison, not a control in the sense in which
CoGTF is used.

Three points constrain the interpretation and are stated in advance.

First, **the ROSETTA 3 network appears in three of the six arms**, so agreement
among ROSETTA 3, SOLUS100 with ROSETTA 3 and Schaap et al. (2024) is not
corroboration by independent evidence. Two of the three, the standalone arm and
the SOLUS100 arm, were queried through the ROSETTA interface here; the third is a
published map.

Second, **the member of the hierarchy differs between the two arms queried
directly**. ROSETTA selects a model from the inputs supplied: H2 from
particle-size fractions alone, H3 with bulk density added. Re-querying the
interface and recording the returned model code shows that the standalone arm ran
as R3H2 on 5,883 of 5,951 layers, because measured bulk density is finite in 0
of 6,008 records,
whereas the SOLUS100 arm ran as R3H3 on machine-learned bulk density. The
standalone arm is therefore the weakest member of the hierarchy, and not by
choice. It is what a legacy characterization archive without bulk density
affords, which is the common case.

Third, **the Florida observations lie inside the CoGTF training block.** CoGTF is
consequently not treated as a product under test. It is reported separately
throughout and used for the one purpose given in Section 2.5.

Coverage differs among products (Table 1), and two coverage counts must be
distinguished. Table 1 reports the number of eligible profiles for which a
product supplies a complete parameter set for every layer, before the parameter
screen of Section 2.5. Table 5 reports the number for which *D*<sub>1</sub> is
defined after that screen, which is smaller for POLARIS and for gSSURGO and
unchanged for the other four. Every comparison is paired within product against
the measurements at the same horizons, and no statistic is computed across
products at different horizons. Because that leaves open whether differences
among products reflect their populations, all cross-product comparisons are
repeated on the 78 profiles for which every product supplies a complete parameter
set after screening (Supplementary Table S6). That subset is never the primary analysis, as it
discards most of the data.

### 2.3. Propagation to the agronomic target

Under hydrostatic equilibrium above a water table, the matric suction at any
point equals the height of that point above the water table. A water table at
depth *d* therefore imposes a suction *h* = *d* − *z* at depth *z*, and each
layer holds water according to its own retention function evaluated at that
suction. The volume released when the water table falls from the soil surface to
depth *d* is

$$V(d)=\int_{0}^{d}\left[\theta_{\mathrm{s}}(z)-\theta\!\left(z,\;h=d-z\right)\right]\mathrm{d}z$$

where θ(*z*, *h*) is the retention function of the layer containing depth *z* and
θ<sub>s</sub>(*z*) is its water content at the saturation reference defined
below. Material below *d* remains saturated and contributes nothing. This is the
drainage-volume against water-table-depth relation used by field-scale drainage
models (Skaggs, 1980) and treated analytically for layered profiles by Xiao et
al. (2022). Its derivative d*V*/d*d* is the differential drainable porosity, or
specific yield, at that water-table depth, while the average over the drawdown
interval, *V*(*d*)/*d*, is the drainable porosity that enters a steady-state
spacing design. Drainable porosity in either form is the property that converts a
drained volume into a water-table displacement in the water balance of a
field-scale water management model, and it appears in transient spacing
formulations (Skaggs, 1980).

The evaluated target is

$$D_{1}=\min\{d:\;V(d)\ge 1\ \mathrm{cm}\}$$

the water-table depth at which the profile has released 1 cm of water. Because
*V* is non-decreasing in *d*, the minimum is well defined; it was obtained by
linear interpolation on the integration grid. The threshold of 1 cm is a stated
convention rather than a fitted quantity, and every product was evaluated at the
identical threshold.

Three properties recommend *D*<sub>1</sub> as the evaluated target. First, it is
the form in which a shallow water-table soil enters design and management, since
it is the cumulative drained-volume relation evaluated at one specified volume.
Second, it is expressed in the unit in which the decision is taken. A designer
selects a drain depth, a subirrigation system is operated to a control elevation,
and a runoff model tracks the position of the water table. Each of these is a
depth, so an error reported in centimetres of water-table position is directly
interpretable, whereas an error in water content at a nominated pressure head is
not. Third, the identity between the two axes is what makes the propagation
informative. Suction above a hydrostatic water table is a height, so an error in
the retention curve is returned by the construct as an error in depth. If a
product mis-states retention such that its released volume at a given depth is in
error by Δ*V*, the depth at which the 1 cm threshold is reached moves by
approximately −Δ*V* divided by the differential drainable porosity at that depth.
A retention error therefore reads as a water-table position, and it reads larger
where the profile drains reluctantly and smaller where it drains freely.
Propagation is what establishes which retention errors carry operational weight,
and a layer-scale error statistic cannot do so.

*V*(*d*) was evaluated on a 1 cm grid to 150 cm, each slice taking the parameters
of the layer containing it, with water contents following the Mualem constraint
*m* = 1 − 1/*n* (Mualem, 1976; van Genuchten, 1980). Depths outside the measured
layers extend the nearest layer, which is a stated convention rather than an
interpolation. The integrator was rebuilt independently and reproduced the stored
per-profile results in `data/d1_all_eligible.rds` at exactly zero difference on
all 579 profiles, is exact against analytic solutions for uniform profiles, and
is converged at the 1 cm grid.

The relation is an equilibrium construct and therefore an upper bound on what a
falling water table releases in finite time (Duke, 1972; Nachabe, 2002). The
drawdown required to release a given volume during a real event is at least as
deep as *D*<sub>1</sub>. The equilibrium value is approached at a rate set by the
unsaturated conductivity of the material above the water table, and more slowly
where a spodic horizon of reduced conductivity intervenes. Because the identical
construct is applied to measurements and to predictions, the comparison among
them is unaffected.

**Saturation reference.** The measured curves begin at 3.5 cm suction and nothing
is measured between zero and that head. The measured released volume is therefore
referenced to the measured water content at 3.5 cm, so that *V* at the observed
*D*<sub>1</sub> is 0.999 cm by construction. Each product supplies
θ<sub>s</sub> at zero suction, and each was integrated twice: once from its own
θ<sub>s</sub>, which is the definition of the relation, and once clamped to its
own water content at 3.5 cm, which is the like-for-like comparison against a
measurement that cannot see the interval above it. The clamped reference is not a
correction applied to the product. It removes from the product's volume budget an
interval the measurement never contributed. A laboratory θ<sub>s</sub> determined
at zero head also exceeds the field-satiated water content because of entrapped
air, so clamping removes an interval that is doubtful on both sides.

The two references differ by the water a product releases between zero and 3.5 cm
suction, integrated over the drained column, and that quantity is a property of
each fitted curve rather than of the comparison. In the van Genuchten form the
fraction released by 3.5 cm suction is governed almost entirely by whether the
characteristic head 1/α lies above or below 3.5 cm, with *n* setting only how
sharply the transition occurs. Clamping accordingly moved the median
*D*<sub>1</sub> by 2.77 cm for POLARIS, 0.64 cm for Schaap et al., 0.16 cm for
CoGTF, 0.04 cm for ROSETTA 3 and 0.01 cm for SOLUS100 with ROSETTA 3, whose
fitted curves hold essentially all their water at that suction, and it moved
gSSURGO appreciably as well. Every shift is toward a deeper *D*<sub>1</sub>,
because clamping can only remove water from the product's budget. These are
medians of the paired shift, which is not in general the same statistic as the
difference between the two accuracy columns of Table 5, and the two diverge for
any product whose shift distribution is skewed.

***D*<sub>1</sub> interrogates only the wet end of the retention curve.** A water
table at depth *d* imposes suctions between zero at the water table and *d* at
the soil surface, so no head greater than *d* enters *V*(*d*). With an observed
median *D*<sub>1</sub> of 31.7 cm, the target at the median profile is determined
by the retention curve between saturation and roughly that depth, and heads
beyond each profile's own *D*<sub>1</sub> are never expressed at all. The
integration continues to 150 cm because *V*(*d*) must be evaluated over the full
grid before the threshold is located, and because the later-releasing profiles
use it, but the answer returned is governed by the wettest part of the curve in
the upper few decimetres. Products are evaluated at the same heads as the
measurements, so the comparison is fair, and *D*<sub>1</sub> is not presented as
a summary of the whole retention curve. A larger release threshold would place
the water table deeper and bring heads beyond 60 cm into the calculation; the
results below are stated for a 1 cm release and are not extended beyond it
(Section 4.4).

### 2.4. Horizon-scale error and its pedological stratification

Horizon-scale error is the difference between predicted and measured volumetric
water content, averaged over the 30, 45 and 60 cm heads, and aggregated as the
median bias per horizon type per profile. That window is chosen because it is the
interval over which the measured curves of this material fall most steeply, from
a median of 0.339 to 0.187 cm<sup>3</sup> cm<sup>-3</sup> (Table 2), so it is
where a given error in a fitted parameter produces the largest error in water
content, and because it is the interval a seasonal flatwoods water table
traverses. It is wider than the interval that reaches *D*<sub>1</sub>, which by
the geometry of Section 2.3 ends at each profile's own release depth. The two
scales are coupled through the sign of the bias rather than through a shared
head window, and Section 3.3 reports that coupling directly.

The comparison against the spodic horizon is made within profiles, against the
eluvial E horizon of the same pedon. The pairing carries the design. It holds
site, parent material, climate, landscape position, depositional history and
laboratory batch constant, and it does so without a statistical model, because
the two horizons compared are two horizons of one pedon. It also isolates what
each product has available to separate them. The arm supplied with measured
particle size can separate an E from the Bh beneath it only in so far as their
measured particle-size distributions differ, which in this material is little.
The five mapped products return both horizons from the same pixel or polygon, so
they can separate them only through their own depth dimension. Neither route
carries a variable that records illuviation. The comparison therefore asks a
narrow and answerable question: given inputs that do not record the feature, what
does a product do at the horizon the feature defines?

Two distinct quantities are reported for that contrast and they are not
interchangeable. The first is directional: whether the product places the Bh
**drier** than its own E, that is, whether its signed bias is more negative at Bh
than at E. The second is a magnitude: whether the **absolute error** at Bh
exceeds the absolute error at E. The two agree only where a product is already
biased dry at the E horizon. Where a product is biased wet, a more negative bias
at the Bh is a bias closer to zero, so the same displacement reduces the error
rather than enlarging it. Both statistics are reported for every product in
Section 3.2, and neither is used to support a statement about the other.

Because the 6,008 layers come from 1,003 profiles, layers are not independent.
Every interval reported for a horizon-scale quantity derives from bootstrap
resampling of profiles, never of layers, and no layer-level *p*-value is
reported. The paired Bh and E contrast is available on 150 to 279 profiles per
product, according to coverage.

A profile that releases its water at shallower suction will differ from one that
releases later, whatever its horizons. To ask whether the Bh contrast is
separable from that, the contrast was repeated with an adjustment for a
non-parametric index of curve position computed from the measured points alone:
*P*<sub>60</sub> = (θ<sub>20</sub> − θ<sub>60</sub>) / (θ<sub>20</sub> −
θ<sub>100</sub>), the fraction of the 20 to 100 cm drainage completed by 60 cm.
The index uses no fitted parameter and no product output, and it is defined on
260 to 270 profiles per product. It is computed from the measured points of the
same horizon, so it is a consequence of what the horizon is rather than a
variable that precedes it. The adjusted coefficient is accordingly not an
estimate of a direct effect, and only the negative reading is taken from it: the
contrast either is or is not accounted for by curve position as this index
records it.

### 2.5. Evaluation of accuracy, dispersion and discrimination

The sampling unit at this stage is the profile. Every statistic below was
computed within product, on the profiles for which that product supplied a
complete parameter set for every layer, against the measurements at those same
profiles. No statistic was computed across products at different profiles.

**Parameter screening.** Before any integration, each product's parameters were
screened against physical bounds: α between 10<sup>-4</sup> and 0.5
cm<sup>-1</sup>, *n* > 1, θ<sub>s</sub> > θ<sub>r</sub>, and θ<sub>s</sub> within
a possible porosity. The bounds were set on physical grounds rather than tuned to
the outcome, and they span every published sandy value with margin. They
superseded a more permissive guard that tested only α > 0 and *n* > 1, and both
were run. Two products lose material to the screen, for reasons that are
properties of the extraction rather than of the learner: 70 divergent gSSURGO
fits, reaching α = 4.09 × 10<sup>10</sup> cm<sup>-1</sup>, and 1,154 Schaap et al.
nodata sentinels, which carry *n* exactly 1 and which the accompanying status
field reports as valid. Counts removed are given per product in Supplementary
Table S1. The screen precedes integration because an inadmissible parameter set
does not produce a large error in *D*<sub>1</sub>. It produces an arbitrary one,
and a dispersion or correlation statistic computed over arbitrary values
describes the extraction rather than the model. Because the screen operates
layer by layer and a profile is lost if any of its layers is inadmissible,
coverage after the screen differs sharply among products (Table 5).

**Accuracy.** The difference between the median predicted and the median observed
*D*<sub>1</sub> on that product's own profiles, on the clamped saturation
reference. This is a difference of two marginal medians and not a median of
paired differences. It compares the location of two distributions and is
satisfied by any product whose predictions are centred correctly, whether or not
the prediction at a given site bears any relation to the measurement there. It is
the location comparison a conventional validation reports, and it is deliberately
the most generous of the four criteria applied here.

**Dispersion.** The ratio of predicted to observed standard deviation, the same
ratio after each sample is trimmed at its own 5th and 95th percentiles, the ratio
of interquartile ranges, and the 1st to 99th percentile span in centimetres. A
standard deviation is a second moment and can be carried by a small number of
extreme values, so the untrimmed ratio alone is not a description of the
distribution. A trimmed standard deviation is not an unbiased estimate of σ, but
the same trimming is applied to both samples and only their ratio is reported, so
the scale constant cancels for distributions of similar shape; the interquartile
ratio, which makes no shape assumption, is reported alongside for that reason.
The untrimmed ratio is retained because the discrepancy between the two is itself
diagnostic: a ratio near unity untrimmed and far below it trimmed identifies a
distribution with a compressed body and heavy tails, which is not a reproduction
of the observed spread.

**Discrimination.** The Spearman rank correlation between predicted and observed
*D*<sub>1</sub> is the primary statistic. It is invariant to any monotone
transformation of either axis, so it isolates the ordering of the profiles from
both their location and their spread, which is exactly what separates the third
criterion from the first two. The ordinary least squares slope of predicted on
observed is reported with it in Table 5, and the Pearson correlation is annotated
on Fig. 4. Lin's concordance coefficient is used here only for its algebra,
ρ<sub>c</sub> = *r* · *C*<sub>b</sub>, where *C*<sub>b</sub> = 2/(*v* + 1/*v* +
*u*<sup>2</sup>), *v* = σ<sub>p</sub>/σ<sub>o</sub> is the scale shift and *u* =
(μ<sub>p</sub> − μ<sub>o</sub>)/√(σ<sub>p</sub>σ<sub>o</sub>) the location shift
(Lin, 1989). Since *C*<sub>b</sub> ≤ 1, with equality only at *v* = 1 and *u* =
0, ρ<sub>c</sub> is bounded by *r*. A single concordance coefficient near zero
therefore cannot distinguish a product that orders sites badly from one that
orders them well but is mis-scaled or offset. That distinction is the subject of
this paper, so the components are reported separately rather than combined into
one coefficient, and no concordance value is tabulated.

**Utility against a constant.** The debiased Nash-Sutcliffe efficiency,

$$\mathrm{dbNSE}=1-\frac{\sum_{i}\left[(p_{i}-\bar{p})-(o_{i}-\bar{o})\right]^{2}}{\sum_{i}(o_{i}-\bar{o})^{2}}$$

where *o* is observed and *p* predicted, computed after each product's mean
offset has been removed. It answers one question: does the product carry
information beyond predicting a single constant at every site? Zero means it does
not, and a negative value means it is worth less than that constant. Because the
offset is removed from the product and the benchmark constant is the observed
mean, both competitors are given the correct central tendency, so the statistic
contains no penalty for bias and is a test of between-site information alone.
Writing *s* = σ<sub>p</sub>/σ<sub>o</sub> for the dispersion ratio and *r* for
the Pearson correlation, the same statistic is exactly

$$\mathrm{dbNSE}=2rs-s^{2},$$

which is maximised over *s* at *s* = *r*, where it equals *r*<sup>2</sup>. The
efficiency against a constant is therefore bounded above by the squared
correlation, and it attains that bound only when the product's dispersion matches
its correlation rather than the observations. Three consequences follow and are
used below. A product cannot beat a constant without ordering sites correctly.
Widening a poorly ordered prediction lowers the efficiency rather than raising
it, so neither post hoc rescaling nor conditional simulation of a compressed
surface repairs the failure reported here: both restore dispersion and leave the
ordering untouched. And a correctly calibrated conditional mean, for which *s* =
*r*, always beats a constant, by *r*<sup>2</sup>.

**Saturation reference in the reported statistics.** Accuracy is reported on the
clamped, like-for-like reference, with the value on each product's own saturation
reference in parentheses. The dispersion, correlation, slope, efficiency and span
statistics of Table 5 are reported on the products' own saturation reference.
Both references were computed for every statistic, and the reference attaching to
each column is stated in the caption of Table 5.

**Intervals.** All intervals are percentile intervals from bootstrap resamples of
profiles under a fixed seed, 2,000 resamples for the profile-scale statistics of
Table 5 and 1,000 to 2,000 for the horizon-scale quantities. Profiles are
resampled, never layers, because layers within a profile are not independent.

**Reliability of the reference.** A near-zero correlation would follow trivially
if observed *D*<sub>1</sub> were dominated by measurement error, since error in
the reference attenuates every association toward zero. This was tested directly
rather than inferred from the behaviour of any product. Resampling the residual
scatter of the measured retention points and re-propagating each realisation
through the identical integrator isolates the component of the variance of
observed *D*<sub>1</sub> attributable to measurement, and gives a reliability of
0.89 on the eligible population. At most about a tenth of the total variance of
the reference is measurement error, and the largest disattenuation this permits
is a factor of 1/√0.89. Attenuation of that size cannot convert a near-zero
correlation into a useful one. The estimate has a stated scope: residual
resampling captures measurement error within a curve together with lack of fit of
the retention form, and it does not capture core-to-core sampling variance or
variation of method across a multi-decade archive. It is therefore an upper bound
on reliability with respect to those two components.

**The role of the in-domain benchmark.** CoGTF is not a product under test,
because its Florida layers lie inside its training block. It is carried through
the identical propagation and the identical statistics for one purpose: to bound
what an ordered and well-dispersed prediction of this target looks like on this
population and through this integrator. A benchmark evaluated on its own training
data does not validate itself, and no statement about CoGTF's accuracy as a
product is made or implied. It is not used to argue that the reference is free of
measurement error; that argument is made directly, above, and does not depend on
any product.

### 2.6. Software and reproducibility

All computation is in R (R Core Team, 2025). Every derived quantity, the script
that produces it, and a record of the population, filters, sampling unit and
interval attaching to each reported number are deposited with the article. No
generative artificial intelligence was used to create or alter any image, datum
or result.

## 3. Results

### 3.1. Errors in near-saturated retention are systematic and specific to each product

Table 2 and Fig. 2 give the median difference between each product and the
measurements at ten standardised pressure heads over the 4,077 layers containing
at least 85% sand. Nothing is fitted on the measured side: predicted and measured
water contents are compared at the same heads in the same layers. The number of
layers entering each row differs with coverage after the parameter screen, from
4,072 for POLARIS to 2,035 for gSSURGO, and is given in the table.

The measurements have the form expected of a well-sorted sand. Median water
content falls from 0.387 cm<sup>3</sup> cm<sup>-3</sup> at the wettest head to
0.339 at 30 cm suction, then to 0.187 at 60 cm, and thereafter declines slowly to
0.068 at 345 cm. Taken as a row of head-by-head medians, close to half of the
decline over the whole measured range occurs within that single interval of
suction between 30 and 60 cm. A curve of this form describes a pore system with a
narrow and sharply defined mode of neck sizes, which is what a uniform fine sand
produces, and the interval in which it drains is the interval a shallow water
table traverses.

No product reproduces that concentration, and the manner of failure differs by
product.

POLARIS and gSSURGO release water too early and then hold too much. Both are too
dry through the steep interval, by 0.088 and 0.080 cm<sup>3</sup> cm<sup>-3</sup>
at 30 cm suction, and too wet beyond it, by 0.033 and 0.044 at 100 cm, so the
sign of the error reverses close to 60 cm. POLARIS is additionally too wet at the
wettest head, by 0.021, whereas gSSURGO is too dry there by 0.023.

ROSETTA 3 and SOLUS100 with ROSETTA 3 are too dry at every head and cross the
measurements nowhere. The deficit peaks between 30 and 45 cm, at 0.083 and 0.081
for ROSETTA 3 and 0.106 and 0.113 for SOLUS100 with ROSETTA 3, and decays to
0.011 and 0.014 at 345 cm.

Schaap et al. are too wet at every head, least at the wet end, rising from 0.021
at the wettest head to 0.023 at 30 cm, and most in the dry range, at 0.120 at
80 cm and 0.118 at 100 cm. CoGTF, the in-domain benchmark, lies within 0.012 of
the measurements from the wettest head to 30 cm and reaches 0.036 at 80 cm.

Read as pore-size distributions, these are three distinct failures. A bias that is
negative through the steep interval and positive beyond it, as in POLARIS and
gSSURGO, is the signature of a curve that is too flat. The predicted pore system
assigns too little volume to the dominant mode of necks that empties between 30
and 60 cm suction, and too much both to coarser pores, which have already
emptied, and to finer pores, which have not. Such a curve releases its water over
a wider range of suctions than the soil does. For gSSURGO the origin is
documented rather than inferred: its curve was solved from a satiated water
content and water contents at 33 and 1500 kPa, that is at 336 and about 15,300 cm
of head, so no measurement constrains it anywhere between saturation and 336 cm,
and the shape of the curve throughout the window that determines *D*<sub>1</sub>
is supplied by the assumed functional form rather than by data.

A bias that is negative at every head, as in the two arms queried through the
ROSETTA 3 interface, is a statement about the position of the distribution rather
than its width. The predicted curve releases comparable water in a comparable
manner, but at suctions that are too small, which places the modal pore neck too
coarse. Since α is a scale parameter on the head axis, much of this discrepancy
can be absorbed by displacing the predicted curve horizontally, although not all
of it.

A bias that is positive at every head and grows into the dry range, as in Schaap
et al., is the signature of a predicted pore system carrying too much fine
porosity. Water held beyond 100 cm suction in these sands resides in textural
micropores associated with the fines and, in the illuvial horizons, in pores
created by organic and aluminium coatings on the grains. A product whose texture
is drawn from a smoothed property map, applied in a population of quartz sands,
will over-assign fines, and fines raise retention most where they govern it. That
the same product's smallest bias falls at the wet end, where the sand fraction
governs, is consistent with this reading.

A sign reversal is not evidence of partial correctness. Two curves that cross
once hold the same water at the crossing head and differ on both sides of it, so
a reversal near 60 cm means the predicted release is spread over a wider range of
suctions than the measured release while remaining centred near the right place.
The compensation this implies is not available to *D*<sub>1</sub>. Because a
water table at the observed median depth imposes no suction greater than that
depth anywhere in the profile (Section 2.3), the too-wet limb beyond 60 cm is
never reached, and only the too-dry limb at smaller suctions enters the
calculation. A product can therefore be close to unbiased when averaged over the
whole measured curve and still release far too much water at the depths that
decide the operational answer.

The two arms queried through the ROSETTA 3 interface differ from each other by up
to 0.032 cm<sup>3</sup> cm<sup>-3</sup>, at 45 cm suction. Both call the same
trained network, so the difference is attributable to the input pathway alone.
That pathway differs in two respects which the data available here cannot
separate: the standalone arm receives measured sand, silt and clay and runs the
texture-only member of the hierarchy, while the SOLUS100 arm receives
machine-learned texture and bulk density and runs the member that accepts bulk
density. Substituting predicted covariates for measured ones is not a
second-order matter at this scale. It is comparable in size to the difference
between two separate products.

These patterns are not artefacts of the population definition. Raising the sand
threshold to 92% with a clay cap of 6%, restricting to the USDA sand class,
restricting to loamy sand, and excluding the compound horizon designations, which
leaves 3,861 layers, each leave the sign of every product and the ordering among
products unchanged (Supplementary Table S2). The head at which each bias peaks is
also unchanged in the sand-dominated definitions, but not in the loamy sand class
taken separately, where the deficit of the two ROSETTA-based arms is largest in
the dry range instead.

### 3.2. Every product places the Bh horizon drier than the horizon above it

Stratified by horizon designation (Table 3, Fig. 3a), the signed bias at 30 to 60
cm is most negative in the Bh stratum for all six products. CoGTF, which is too
wet in every other stratum, crosses to a dry bias in Bh. Absolute bias is largest
in Bh for only four of the six. For Schaap et al. the Bh stratum carries the
smallest absolute bias in its row, at +0.013 against +0.065 in E, and for CoGTF
the Bh stratum is not the largest either. These are two different statements
about the same displacement, and the second does not follow from the first.

Within profiles (Fig. 3b), every product places the Bh drier than its own E in a
large majority of paired profiles: 87% of 279 profiles for POLARIS (95% CI 83 to
91), 83% of 150 for gSSURGO (77 to 88), 68% of 279 for ROSETTA 3 (62 to 73), 81%
of 278 for SOLUS100 with ROSETTA 3 (76 to 85), 69% of 275 for Schaap et al. (64
to 75) and 89% of 269 for CoGTF (85 to 93). The direction is the same in every
product, including the in-domain benchmark, whose Florida layers lie inside its
training block.

Whether that displacement is also a larger error depends on the sign of the
product's own bias at the E horizon. Four products are already too dry there, on
the paired within-profile medians, from −0.015 cm<sup>3</sup> cm<sup>-3</sup> for
gSSURGO to −0.096 for SOLUS100 with ROSETTA 3. For those four the extra dryness
at the Bh compounds, and the Bh absolute error exceeds the E absolute error in 65
to 80% of profiles. Two products are too wet at the E horizon on the same paired
statistic, Schaap et al. at +0.073 and CoGTF at +0.039. For those two the same
dryness moves the prediction toward the measurement, and the Bh absolute error is
the larger in only 41% of profiles (95% CI 35 to 46) and 47% (41 to 53). The
displacement is general; its cost is not. The stratum-level values in Table 3 are
computed over all sandy layers and are a different statistic from these paired
within-profile medians, and the two are not compared.

The agreement in direction is evidence about the inputs rather than about the
soil. The six products reach the Bh by four distinct routes: measured particle
size passed to a pedotransfer function, expert-delineated survey components,
machine-learned texture and bulk density passed to a pedotransfer function, and
retention parameters predicted directly from environmental covariates. None of
the four contains a variable that records illuvial organic matter or aluminium.
Any contrast a product draws between an E horizon and the Bh below it must
therefore be generated from particle size and depth. That the contrast so
generated carries the same sign in all six, at the horizon defined by a process
none of them observes, is the horizon-scale expression of a covariate set that
does not represent the material.

Adjusting for the measured position of water release along the curve attenuates
the Bh coefficient by 33% for CoGTF, 47% for SOLUS100 with ROSETTA 3, 58% for
Schaap et al., 61% for POLARIS, 63% for gSSURGO and 87% for ROSETTA 3. The
adjusted coefficient still excludes zero in five of the six; only ROSETTA 3 falls
to −0.004 (−0.009 to +0.001). The reading taken from this is the negative one:
the Bh contrast is not accounted for by curve position as *P*<sub>60</sub>
records it, in five of the six products. Because *P*<sub>60</sub> is computed
from the measured points of the same horizon, the adjusted coefficient does not
estimate a direct effect, and no mechanism internal to the Bh is asserted from
these data. What the horizon designation does and does not establish is set out
in Section 4.4.

### 3.3. Horizon error reaches the profile scale through its sign, not its magnitude

Within each product, the signed net horizon error predicted the signed error in
*D*<sub>1</sub> across profiles, with Spearman correlations of 0.50 to 0.68 for
the five external products, all *p* < 10<sup>-4</sup>. The mean absolute horizon
error was a much weaker predictor of the absolute error in *D*<sub>1</sub>, at
0.07 to 0.33. For the in-domain benchmark the same signed coupling was 0.18,
consistent with horizon errors that are both small and less systematic in sign.

The asymmetry is a property of the integral rather than of any product.
*D*<sub>1</sub> is reached by accumulating the difference between saturated and
equilibrium water content over depth, so layer errors of the same sign add and
layer errors of opposite sign cancel. Because each product's horizon errors are
systematic within a profile (Section 3.1), that accumulation is a sum of
concordant terms and survives aggregation. An absolute error discards the sign
that carries the coupling, and it additionally counts depths that the integral
has not yet reached when the 1 cm threshold is crossed, which contribute nothing.
A layer error is therefore not a quantity from which the consequence at profile
scale can be read off. Only its signed accumulation over the traversed depth is.

Attributing each product's excess release to the depth band it came from,
evaluated at each profile's own observed *D*<sub>1</sub> (Table 4), locates that
accumulation in depth. At the depth where the measurements have released 1 cm,
POLARIS had already released 3.949 cm more, gSSURGO 2.413 cm, SOLUS100 with
ROSETTA 3 1.892 cm and ROSETTA 3 1.367 cm, while Schaap et al. and CoGTF were
close to the measurements at 0.234 and 0.295 cm. These band values are means, so
they sum to the tabulated total exactly. A separate check on the attribution is
that the measured profile has released 0.999 cm at that depth, unity to within
the 1 cm integration grid, against a POLARIS released volume of 5.354 cm, while
the median of the paired POLARIS excess is 4.09 cm (interquartile range 3.24 to
5.03). The band total, the difference of the two released volumes and the median
paired excess are three different aggregations, and none is compared with
another; the bands cover the 0 to 30 cm interval only, and a residual remains
wherever *D*<sub>1</sub> exceeds 30 cm.

The share of the excess arising in the uppermost 10 cm differed among products,
from 25% for Schaap et al. to 67% for CoGTF, with POLARIS at 38% and ROSETTA 3 at
56%. The product with the largest total excess is therefore not the product whose
excess is most concentrated near the surface, and the two properties should not
be conflated.

Two constraints apply to Table 4 and are not relaxed anywhere in this paper. The
values are the contribution of the 0 to 30 cm interval and not a decomposition of
the whole profile. The profiles used are those whose observed *D*<sub>1</sub>
reaches 30 cm, 320 of them, of which each product covers between 158 and 320; the
set is by construction one with later observed release. Those 320 are
compositionally similar to the 259 excluded profiles in sand content, 95.4
against 95.5%, in profile depth, in layer count and in the frequency of a Bh
horizon, 42 against 46%, but the table describes them and is not transferred to
the excluded profiles.

A whole-profile mean absolute error over a fixed depth interval consequently
misstates the size of the problem in two ways at once. It averages over intervals
that had not contributed anything before the operational threshold was reached,
and it discards the sign by which layer errors accumulate.

### 3.4. Accuracy is achieved; dispersion and discrimination are not

Fig. 5 and Table 5 place four criteria side by side, and they separate sharply.

**On accuracy**, ROSETTA 3 reproduced the observed median *D*<sub>1</sub> to
within 2.5 cm on its 555 paired profiles, CoGTF to 0.7 cm on 554 and SOLUS100
with ROSETTA 3 to 3.4 cm on 459. POLARIS was 13.8 cm too shallow on 574 profiles
and gSSURGO 7.1 cm too shallow on 290, and Schaap et al. was 4.4 cm too deep on
229. By the criterion under which such products are normally accepted, ROSETTA 3
and SOLUS100 with ROSETTA 3 pass. That criterion compares the location of two
marginal distributions, and it is satisfied without any correspondence between
prediction and measurement site by site.

**On dispersion**, they do not. Trimmed standard-deviation ratios were 0.07 for
ROSETTA 3, 0.10 for SOLUS100 with ROSETTA 3, 0.13 for POLARIS, 0.37 for gSSURGO
and 0.51 for Schaap et al.; the corresponding interquartile ratios were 0.06,
0.10, 0.11, 0.24 and 0.53. Measured *D*<sub>1</sub> spans 41.6 cm between the 1st
and 99th percentiles across the 579 eligible profiles. On the 555 profiles where
the measurement and ROSETTA 3 are both defined, the paired spans are 42.0 cm
measured against 3.7 cm predicted, a ratio of 0.089, so 98% of those profiles
receive a predicted release depth inside a 3.7 cm window. ROSETTA 3 returns 43
distinct values of *D*<sub>1</sub> across those profiles, with 41% receiving one
of five values, whereas the measurements take 283 distinct values with 5% in the
five commonest. We report this discretisation as observed and do not attribute it
to a mechanism. The corresponding
paired spans are 42.0 against 5.5 cm for SOLUS100 with ROSETTA 3, 41.6 against
9.7 cm for POLARIS and 37.3 against 20.4 cm for Schaap et al.

gSSURGO is the case that establishes the value of robust statistics. Its
untrimmed standard-deviation ratio of 1.05 would place it alone among the five as
reproducing the observed variability. Its trimmed ratio is 0.37, its
interquartile ratio 0.24, and its 1st to 99th percentile span 82.9 cm against
41.0 cm measured on the same profiles. It does not reproduce the observed
distribution. It has a compressed body and heavy tails, and the second moment
that matches is carried by the tails alone. An untrimmed standard-deviation ratio
reported without a robust companion would have returned the wrong verdict here,
and would have returned it for the one product in the set that is not a
machine-learning model.

**On discrimination**, no external product carries usable information (Fig. 4).
Spearman rank correlations with observed *D*<sub>1</sub> were 0.03 for POLARIS
(95% CI −0.06 to 0.11), 0.06 for ROSETTA 3 (−0.02 to 0.14), 0.00 for SOLUS100
with ROSETTA 3 (−0.09 to 0.10) and −0.02 for Schaap et al. (−0.16 to 0.11). All
four intervals contain zero, and for each of the four taken separately the upper
limit is 0.14 or lower, so the result is not merely inconclusive. Fitted slopes
of predicted on observed were 0.01 or smaller in absolute value for all four.
gSSURGO returned −0.29 (−0.40 to −0.17) with a slope of −0.14, a weak inverse
association that is statistically detectable and points the wrong way; Section
4.4 gives the reading, which is that no measurement constrains its curve inside
the head window that determines *D*<sub>1</sub>.

**On whether the product beats a constant**, none does. The debiased
Nash-Sutcliffe efficiency against a constant prediction of the population mean
was −0.00 for ROSETTA 3, −0.02 for SOLUS100 with ROSETTA 3, −0.03 for POLARIS,
−0.27 for Schaap et al. and −1.38 for gSSURGO. A value of zero means the product
is worth exactly as much as predicting the population mean at every site, and a
negative value means it is worth less. ROSETTA 3 sits at zero to two decimal
places: the product that passes the accuracy criterion most comfortably is the
product that adds least to a constant. Each product's mean offset was removed
before the comparison, so none of these values contains a penalty for bias, and
the constant they are measured against is the best constant on their own profiles
rather than an external standard. This is the most direct statement the data
support. It requires no dispersion ratio, and it requires no assumption that the
evaluated population is representative of anything wider, because both terms of
the comparison are computed on the same profiles.

A change-of-support concession belongs here rather than only in the limitations,
because it is the most respectable alternative explanation available. The
products predict over a support of 30 m to 1 km and the measurements are pedons,
so some deflation of predicted variance relative to point observations is
expected on geostatistical grounds alone, a block value being less variable than
a point value by the within-block variance. Two facts bound how much of the
result that can explain. CoGTF, the coarsest product in the set at 1 km support,
holds a trimmed dispersion ratio of 0.72. And stripping within-series variation
from both sides of the comparison, which places the comparison at the support on
which the products operate, still leaves a between-series dispersion ratio of
0.13 for ROSETTA 3.

The in-domain benchmark reached a Spearman correlation of 0.72 (0.67 to 0.77) on
the same observations through the identical integrator, with a slope of 0.54, a
trimmed dispersion ratio of 0.72 and a debiased Nash-Sutcliffe efficiency of
+0.51, on paired spans of 41.8 cm measured against 34.4 cm predicted. The target
therefore admits an ordered and well-dispersed prediction, and this bounds what
is attainable on this population. Two readings of that bound are needed. Its
slope of 0.54 and its dispersion ratio of 0.72 are themselves below unity, so
even a prediction carrying substantial site-level information shrinks toward the
mean, and the external products are not being measured against an unattainable
standard. And the benchmark does not validate itself, since its Florida layers
lie inside its training data; it establishes what the observations can support,
not what CoGTF is worth as a product.

Finally, the near-zero correlations are not an artefact of a noisy reference. The
reliability of observed *D*<sub>1</sub> is 0.89 (Section 2.5), so the maximum
attenuation the measurements permit is small, and correcting a correlation of
0.06 for attenuation of that size leaves it near zero.

### 3.5. The result is not produced by the population restriction

The eligible population is defined by texture. Particle-size fractions are the
whole of the input to the standalone ROSETTA 3 arm and, together with bulk
density, the input to the two arms that call the same network on machine-learned
property maps. Restricting an evaluation to a narrow band of a predictor
attenuates its correlation with any target by a mechanism that requires no
failure of the predictor, and the restriction here is severe. That mechanism must
be conceded rather than refuted: a texture-driven predictor evaluated inside a
narrow textural class will be attenuated, and the invariance of a
covariate-driven product under the same restriction does not by itself show
otherwise, because restriction of texture is not expected to attenuate a
predictor that does not use texture. What the design can establish is narrower
and sufficient, and it rests on three tests, all reported in full in
Supplementary Tables S3 to S5.

First, a sweep across 19 definitions of the evaluated population (Fig. 6, Table
S3), combining six sand thresholds with three requirements on the fraction of a
profile's layers that must meet them, and including no textural filter at all.
CoGTF, which predicts from environmental covariates rather than from
particle-size fractions, holds a trimmed dispersion ratio between 0.71 and 0.74
at every one of the 19 settings, including no filter. ROSETTA 3 falls
monotonically as the sand threshold rises within each requirement on the fraction
of layers, from 0.35 with no filter to 0.05 at the strictest setting. The
behaviour of the remaining arms is given in Table S3, and it is not uniform:
Schaap et al. is nearly flat across the sweep, and POLARIS and gSSURGO are not
monotone. The inference the sweep licenses is therefore restricted to two points.
The narrowing of a texture-only prediction as the textural range narrows is a
statement about texture. And the restricted population still contains
between-site variation that some covariate set resolves, since the benchmark
resolves it at every setting. The second point does not depend on where CoGTF's
skill comes from. Its Florida layers lie inside its training block, which may
explain the level at which it sits, but in-sample fitting does not explain
invariance to a filter that acts on both sides of the comparison.

Second, relaxing the filter buys spread but not skill. On every profile with at
least two measured layers for which it is defined, ROSETTA 3's trimmed dispersion
ratio rises from 0.07 to 0.35 while its root-mean-square error rises from 9.63 to
12.82 cm and its debiased Nash-Sutcliffe efficiency against a constant prediction
of the population mean falls from −0.00 to −0.08. The wider distribution is not
better placed. The spread that de-restriction returns is spread across textural
classes, and the question a spatial product is asked in the flatwoods is a
question within one.

Third, the pooled rank correlation that de-restriction appears to recover is a
between-stratum artefact, and this is the test that carries the argument.
Observed median *D*<sub>1</sub> is 31.7 cm inside the eligible stratum and 37.5
cm outside it (Wilcoxon *p* = 1.1 × 10<sup>-15</sup>), so pooling two populations
that differ in both the predictor and the target manufactures an association that
neither of them contains. ROSETTA 3's pooled Spearman correlation of 0.20 falls
to 0.08 when predictions and observations are demeaned within stratum, to 0.01
when they are demeaned within sand decile, and to −0.07 when profile sand is
partialled out. The clean statement is the sand-decile one, at 0.01: removing the
textural contrast removes the apparent skill. CoGTF returns 0.72, 0.71, 0.73 and
0.72 under the identical four operations.

Together the three tests place the compression in the products' inputs rather
than in the evaluated population. They do not show that texture-driven
pedotransfer is uninformative in general. Texture is a strong predictor of
retention across the full textural range, which is why these functions exist and
why the pooled correlation is positive before the stratum contrast is removed.
What they show is that in a population where texture is nearly constant and the
target is not, texture-driven products return nearly constant predictions, and
that this is the population in which the operational question is posed. A
flatwoods drainage decision is a choice among sandy fields, not a choice between
a sand and a clay.

## 4. Discussion

### 4.1. Why aggregate error conceals the failure

The pattern reported here is the expected behaviour of a conditional-mean
predictor supplied with covariates that carry little information about the
target, and not a pathology of machine learning. Where the covariates are weakly
informative the conditional mean approaches the unconditional mean, and the
fitted surface approaches a constant.

The explanation is not squared-error training, and it is not the variance
reduction of ensemble averaging. The design rules both out twice over.

The first demonstration holds the estimator class fixed. CoGTF is also a tree
ensemble fitted under squared error, and on the identical profiles through the
identical integrator it holds a trimmed dispersion ratio of 0.72 and a rank
correlation of 0.72, with the dispersion ratio between 0.71 and 0.74 at every one
of the 19 population definitions tested (Section 3.5). What separates it from the
pedotransfer arms is not the estimator but what the estimator is given.

The second demonstration is stronger, because it holds the trained network
exactly fixed, and it is immune to the objection that CoGTF is evaluated
in-sample. Three of the six arms call the same ROSETTA 3 network. Their median
retention biases at 45 cm suction are −0.081 cm<sup>3</sup> cm<sup>-3</sup> for
the standalone arm, −0.113 for the SOLUS100 arm and +0.067 for the published
maps of Schaap et al.; at 80 cm they are −0.037, −0.055 and +0.120. One learner,
one architecture and one calibration produce biases that span roughly 0.18
cm<sup>3</sup> cm<sup>-3</sup> and reverse sign, and the three arms differ in
accuracy on *D*<sub>1</sub> from −3.4 cm to +4.4 cm. Nothing about the learner
distinguishes them. What is supplied to it does.

Two features of the covariate supply matter for the arms under test. Bulk density
is effectively absent from the measured records, so the standalone ROSETTA 3 arm
ran in the texture-only member of its hierarchy and not by choice (Section 2.2).
And the two products built on environmental covariates differ in what they were
trained to reproduce. POLARIS predicts the properties of the mapped survey
component, whereas CoGTF was fitted to measured retention parameters, these
observations among them. The operative condition is therefore not the covariates
alone but their pairing with a training target that contains pedon-level
variation. A prediction cannot carry more between-site information than its
inputs contain, and no choice of learner raises that ceiling.

A mean or root-mean-square error criterion does not penalise a collapse of this
kind, because the constant that minimises squared error is the mean itself.
ROSETTA 3 is the clean demonstration. It reproduces the observed median
*D*<sub>1</sub> to 2.5 cm on the 555 profiles where both it and the measurement
are defined, a quantity whose measured values span 42.0 cm on those same
profiles, and it is the most accurate of the five products under test on that
criterion. Its rank correlation with those measurements is 0.06 (95% CI −0.02 to
0.14) and its debiased Nash-Sutcliffe efficiency against a constant prediction of
the population mean is −0.00. The product is worth what the population mean is
worth, and the accuracy statistic reports it as the best of the five.

The relation set out in Section 2.5 sharpens what can and cannot be inferred from
this. The efficiency against a constant equals 2*rs* − *s*<sup>2</sup>, is
bounded above by *r*<sup>2</sup>, and attains that bound only where the
dispersion ratio equals the correlation. A prediction that were an exactly
calibrated conditional mean of *D*<sub>1</sub> would therefore beat a constant,
by *r*<sup>2</sup>. The four learned products under test do not, which places
them at or below that boundary rather than on it. No stronger diagnosis is
attempted here, for a reason worth stating: the identity is defined for the
conditional mean of the evaluated target on the evaluated population, and none of
these products is that. Each estimates a conditional mean of retention
parameters, fitted on a different population, and *D*<sub>1</sub> is a nonlinear
functional of those parameters, so the identity cannot be carried across a
nonlinear propagation and a domain shift. That is precisely the reason functional
evaluation exists.

The same algebra identifies gSSURGO as a different kind of failure. Its trimmed
dispersion ratio is 0.37 and its untrimmed ratio 1.05, while its rank correlation
is −0.29. Dispersion in excess of correlation, with the correlation negative, is
not the signature of a conditional mean at all. It is what a curve unconstrained
by measurement inside the head window that determines *D*<sub>1</sub> produces
(Section 4.4): variation between sites that is not information about them.

Two features of ordinary validation keep this out of view. The reported statistic
is computed on the property the model emits, generally water content at a small
number of standard pressures or the fitted parameters, and not on a functional
target that a decision consumes; propagation to *D*<sub>1</sub> weights the
near-saturated part of the curve heavily and accumulates layer errors within a
profile. The reported statistic is also an aggregate. Lin's concordance
coefficient is a partial exception, since its decomposition contains a term that
responds to a mismatch in dispersion, but it is normally reported as a single
number in which the two contributions are not separated, and the diagnostic value
lies in the separation.

Two objections would dispose of the finding if they held, and neither does. The
first is that the reference is noise. The reliability of observed *D*<sub>1</sub>,
estimated directly by residual resampling and without appeal to any product, is
0.89, so at most about a tenth of its total variance is measurement error and
only 13% of the within-series component is; those two figures are the same fact
under two denominators, since the intraclass correlation of observed
*D*<sub>1</sub> by mapped soil series is 0.16. The observed variation is real
pedon-to-pedon behaviour. The second objection concerns support rather than
noise, and Section 3.4 concedes it and bounds it. The reference is largely
unresolvable by soil class: the same series labels that resolve observed
*D*<sub>1</sub> at 0.16 resolve profile sand content at 0.59. No product working
from class membership or from a landscape-scale covariate stack should be
expected to reproduce within-series pedon variation, and that limits what any of
them could have achieved. The concession does not rescue them, because the
between-series dispersion ratio for ROSETTA 3 remains 0.13. The contrast between
the two intraclass correlations is itself the physical content of the result:
what makes one flatwoods pedon release water at 25 cm and its neighbour at 45 cm
is not carried by the class label, and it is not carried by texture.

The soil physics states plainly why the covariates are weak here. Neither
particle-size distribution nor bulk density records the illuvial organic matter
and aluminium that distinguish a Bh horizon from the E horizon above it. Within a
single flatwoods profile the two differ little in particle-size distribution, so
a texture-driven product returns nearly the same curve for both, while the
measurement does not, because the organic and aluminium coatings that bridge the
sand grains add retention at moderate suction that the particle-size distribution
does not announce. That reading is consistent with the direction being identical
in all six products, and it is not tested here; the archive carries no organic
carbon determination, so the constructive test, adding measured organic carbon as
a covariate and showing that the contrast shrinks, cannot be run on these data.
Section 3.2 is offered as direct evidence about the covariate space at the one
horizon where the omission is visible and measurable. It is not offered as the
proximate cause of the profile-scale compression, which is governed by the upper
part of the profile, where the same covariates are equally uninformative about
what differentiates one sandy A and E sequence from another. That the in-domain
benchmark shows the same horizon-scale displacement while still ordering the
profiles locates its own skill by elimination: its discrimination does not come
from resolving the spodic horizon. Covariates that index landscape position,
drainage class and depth to the water table are the more likely source. That was
not tested here and no claim depends on it.

One further consequence deserves statement. The entire result is decided in the
wet end of the retention curve, which is the part of the curve that most
retention databases sample least densely and that laboratory determination on
small cores represents least securely for structured field soils (Fatichi et al.,
2020; Lehmann et al., 2020). For gSSURGO the deficiency there is documented: no
measurement constrains its curve inside the window. For the neural network arms
it is not, because those networks were calibrated on retention curves that
include wet-end determinations, so their deficit at moderate suction is a
prediction error and not an artefact of extrapolating outside their calibration
range.

What generalises from this is not a magnitude. Six products, one target and one
physiographic setting cannot establish how far learned hydraulic surfaces
compress elsewhere, and the flatwoods were chosen because they are demanding.
What generalises is the gap in the diagnostic. An aggregate error computed on the
emitted property leaves the question of between-site information unanswered in
either direction, and the answer is not recoverable from the error statistic
after the fact. Where a product is published for site-specific use, its evaluation
should state whether the between-site variance of the target is reproduced and
whether the ordering among sites is preserved, on the quantity of use and within
the domain of use. The statistics that would do so are given in Section 4.3.

### 4.2. Consequences for agricultural decision support

Accuracy, dispersion and discrimination are not three views of one quantity. They
are the requirements of three different classes of use, and a product can satisfy
one of them while failing the other two.

**Regional accounting requires accuracy.** A water balance aggregated over a
county or a drainage district depends on the central tendency of the release
relation, and site-level errors of opposite sign cancel within the sum. Judged
against that requirement alone, ROSETTA 3 at 2.5 cm and SOLUS100 with ROSETTA 3
at 3.4 cm are adequate, and POLARIS at 13.8 cm, against an observed median
*D*<sub>1</sub> of 31.7 cm, is not. The protection that aggregation offers is
conditional on the aggregate being linear in *D*<sub>1</sub>, and in shallow
water-table landscapes it frequently is not. Saturation-excess runoff is
generated where the storage above the water table has been exhausted, so the
runoff response of a region is carried by the fraction of its area whose storage
is exhausted at the shallowest water-table depth, which is the shallow tail of
the *D*<sub>1</sub> distribution and not its centre. A product whose trimmed
dispersion ratio is 0.07 places almost no area in that tail. On the 555 profiles
where ROSETTA 3 is also defined, measured *D*<sub>1</sub> spans 42.0 cm between
the 1st and 99th percentiles and ROSETTA 3 spans 3.7 cm. A regional total can
therefore be correct while the timing and the location of the response that
produces it are wrong.

**A distributional statement requires dispersion.** The acreage within a district
that will drain to a target depth, the share of a service area for which one
control elevation is adequate, and the proportion of fields likely to be
untrafficable after a given rainfall are all statements about the distribution
rather than its centre. The trimmed dispersion ratios of the five products under
test lie between 0.07 and 0.51, and the predicted 1st to 99th percentile spans
are 3.7 cm for ROSETTA 3, 5.5 cm for SOLUS100 with ROSETTA 3 and 9.7 cm for
POLARIS, against paired measured spans of 42.0, 42.0 and 41.6 cm. A criterion
expressed as a depth then partitions a nearly degenerate distribution. The
estimated fraction of the region that meets it is close to zero or close to one,
and which of the two is returned is decided by the position of a band a few
centimetres wide relative to the criterion. An estimate that moves between none
and all under a shift of that size is not a distributional statement.

**A site-specific decision requires ordering, and ordering is what a map is
normally bought for.** Field-scale decisions are comparative. Which parcel is
drained first and at what spacing, which block is irrigated first where
irrigation is by seepage or subirrigation and the decision variable is a
water-table control elevation, which field can be entered with machinery two days
after a storm, and where within a farm the next lateral is placed are all
questions about relative position, and none of them requires the absolute value
to be right. On the eligible profiles the four learned products under test return
Spearman rank correlations with observed *D*<sub>1</sub> of 0.03 for POLARIS,
0.06 for ROSETTA 3, 0.00 for SOLUS100 with ROSETTA 3 and −0.02 for Schaap et al.,
with intervals that include zero, and debiased Nash-Sutcliffe efficiencies of
−0.03, −0.00, −0.02 and −0.27 respectively against a constant prediction of the
population mean. Ranking the fields of a region on any of these products is
statistically indistinguishable from ranking them at random. The upper confidence
limit is 0.14 for the strongest of the four, so a weak ordering is not excluded
by these data, but nothing that would support a capital allocation is compatible
with them either.

The non-learned product is a separate case and a worse one. Its rank correlation
of −0.29 (−0.40 to −0.17) is an ordering weakly opposed to the observed one, and
an inverted ordering is more damaging than no ordering, because a rule that
selects the parcels it ranks as latest-releasing will select parcels that release
earlier than average. Section 4.4 gives the reason: that product supplies no van
Genuchten parameters, and its curve had to be reconstructed with no measurement
constraining it anywhere inside the range a shallow water table traverses. The
lesson is not that survey products are uninformative, but that a curve anchored
only outside the near-saturated range cannot be relied upon within it.

Compression should not be mistaken for a conservative default. A prediction that
has collapsed toward the regional mean is approximately unbiased at the centre of
the distribution and wrong at both ends, and the fields at the ends are precisely
those for which a site-specific decision departs from the regional default. For a
late-releasing field, the drawdown required to create a given storage volume is
deeper than the product predicts, so a system sized on the product's release
depth provides less storage than intended; for an early-releasing field the
converse holds and the system is sized beyond its requirement. In a flatwoods
setting the two errors do not carry equal cost, since a field held too wet loses
yield and trafficability in the wet season, while a field drained beyond its
requirement loses the water table that seepage irrigation and subirrigation
depend upon in the dry season. The error is largest where the decision is most
consequential, and none of this is visible in an error statistic averaged over
the region.

The failure is also silent once the product is inside a simulation. When a
compressed hydraulic input is supplied to a field-scale water management model,
it enters as the soil's drained-volume relation, that is as a soil property
table, and a compressed *D*<sub>1</sub> is a compressed table. The between-field
contrast in the simulated water table is then inherited almost entirely from the
inputs that do vary, which are topography, drain geometry, weather and land
cover. Soil contributes little to the simulated differences, and the modeller may
reasonably conclude that soil hydraulic variation is unimportant in the landscape
under study. The measurements do not support that conclusion. Observed
*D*<sub>1</sub> spans 41.6 cm across the 579 eligible profiles, and its
reliability, estimated directly by resampling the measurement residuals, is 0.89,
so the variation is a property of the soils rather than of the determination. A
conclusion about the landscape would in that case have been produced by the input
product.

Calibration conceals the problem one site at a time. A water management model
applied to an instrumented field is normally calibrated against an observed water
table, and a compressed hydraulic input can be calibrated to reproduce that
field, because the site-specific offset is absorbed into the fitted parameters.
The calibration does not transfer, since the product carried no information about
how the neighbouring field differs from the calibrated one. Compression therefore
converts a mapped-parameter problem into a per-site calibration problem, which is
the problem the map was intended to remove.

Two things follow for practice. The products remain usable where the decision is
regional and the quantity of interest is a sum, provided the dispersion of the
input does not enter the answer. Where the decision is comparative, the
differentiation must come from site observation, and the reference data indicate
that this is not a deficiency a finer map would repair. The intraclass
correlation of observed *D*<sub>1</sub> by mapped soil series is 0.16, while the
same labels resolve profile sand content at 0.59, and a single series, Leon,
spans 46.2 cm across 19 profiles. Only 13% of the within-series variance is
measurement error. The information that orders these fields is therefore
pedon-scale and is not carried by the map unit label, so no product predicting
from class membership or from texture alone should be expected to supply it. A
small number of retention determinations on the horizons above the intended drain
depth, or a drawdown observation on an existing system, addresses the question
the map cannot, at a cost that is small beside the capital being allocated. An
in-domain benchmark reached a rank correlation of 0.72 on the same observations
through the same integrator (Section 3.4), so an ordered prediction of this
target is attainable in principle; that benchmark is not a validated product and
is not recommended for use.

These consequences are stated in the units of the propagated quantity and follow
from the comparison reported in Section 3.4. None of them was tested against an
observed water table. A field test requires sites with known drain spacing and
depth alongside a monitoring well, and a screen of the available network returned
2 of 68 candidate wells meeting the geometric criteria, none of them on a
Spodosol (Section 4.4). The magnitudes given here are therefore discrepancies
between a product and a laboratory-referenced calculation, not measured errors in
field water-table depth.

### 4.3. A minimal addition to the evaluation protocol

Three statistics, none of them costly and none of them requiring data beyond the
held-out set already used for the error statistic, would have exposed the failure
reported here in every case.

1. **A dispersion ratio computed with robust statistics.** The ratio of predicted
   to observed standard deviation after trimming the extreme 5% at each end, or
   the ratio of interquartile ranges. Reporting the untrimmed ratio alone is not
   sufficient. gSSURGO's untrimmed ratio of 1.05 would place it alone among the
   five as reproducing the observed spread, while its trimmed ratio is 0.37, its
   interquartile ratio 0.24, and its 1st to 99th percentile span 82.9 cm against
   41.0 cm measured on the same profiles. Reporting the untrimmed and the robust
   ratio together is more informative than reporting either, because the gap
   between them identifies a compressed body with heavy tails.
2. **A rank correlation between predicted and observed values, with an
   interval.** A rank correlation is insensitive to the monotone transformations
   and calibration offsets that a mean-error statistic already handles, and it
   answers directly whether the product can order sites. The interval is not
   optional. A point estimate near zero reported without one cannot distinguish a
   product that carries no information from a validation set too small to detect
   the information it carries. Here the intervals are narrow enough that, for
   each of the four learned products under test taken separately, a rank
   correlation above 0.14 is excluded, which is a stronger statement than the
   absence of significance.
3. **An efficiency against a constant prediction of the population mean**,
   computed after the product's mean offset has been removed. It is the only one
   of the three that answers the operational question in a single number: is the
   product worth more than assuming that every site is average? It is
   dimensionless and therefore comparable across targets and units, its zero
   point is fixed by construction, and it is self-contained, because the constant
   it is measured against is estimated on the same sample. It consequently does
   not require the evaluation population to be representative of any wider
   population, which is what makes it the statistic least exposed to a dispute
   about how the evaluation set was assembled.

The three are complementary rather than interchangeable, and the algebra makes
the relation explicit. The efficiency against a constant equals 2*rs* −
*s*<sup>2</sup>, where *r* is the correlation and *s* the dispersion ratio, so it
cannot exceed *r*<sup>2</sup>, and reporting any one of the three leaves the
others unconstrained. None of the three replaces an error statistic either, since
a product may order sites correctly and remain uniformly biased.

One caution attaches to the first of the three, and the same algebra supplies it.
The three statistics are diagnostics and not objectives. Because the efficiency
is maximised at *s* = *r*, inflating the dispersion of a poorly ordered
prediction to bring its ratio toward unity lowers the efficiency rather than
raising it, and increases the mean squared error. A dispersion ratio near unity
is therefore not a target to be engineered; it is informative only when read
against the correlation. We suggest that all three accompany any reported error
metric for a machine-learning agricultural data product intended for spatial use.

Where the target has an operational unit, we suggest one further habit that costs
little. Report the 1st to 99th percentile spans of the observed and the predicted
values on the same sites, in that unit. A statement that the measurements span
42.0 cm of water-table depth while the predictions span 3.7 cm on the same 555
profiles conveys the consequence to a drainage designer in a form that a
dimensionless ratio does not. A percentile span estimated from the extreme order
statistics of a few hundred observations is not a stable quantity, so it should
carry an interval or be reported alongside a less extreme pair of percentiles.

### 4.4. Limitations

**The reference is laboratory retention, not field behaviour.** Determinations on
small or repacked cores are known to misstate the near-saturated behaviour of
structured field soils (Fatichi et al., 2020; Lehmann et al., 2020), and that is
exactly the part of the curve on which this result depends. The counterweight is
that the variation in the reference is not noise: its reliability is 0.89, only
13% of the within-series variance is measurement error, and the comparison is
internally consistent because the identical construct is applied to products and
measurements. Near-saturated retention in a sand is nonetheless highly sensitive
to core packing and to whether the core was intact, and the Bh is the horizon
most likely to be fragmented on sampling. This study cannot refute a
differential-disturbance explanation of part of the E to Bh contrast. The
comparison remains internally valid in that the products are asked to reproduce
the archive, whatever the archive's own limitations.

**The archived pedon coordinates carry a stated locational tolerance coarser than
the finest product grid evaluated here.** In flatwoods terrain a displacement of
that order can cross from a Spodosol to an adjacent Quartzipsamment. Positional
error attenuates the products' correlations rather than the measurements, so it
is a partial alternative explanation for the discrimination result, and it is one
that none of the controls in this paper addresses: the filter sweep answers the
population objection, the reliability estimate answers the reference-noise
objection, and the between-series ratio answers the support objection. Its reach
is limited by the fact that the most compressed arm, ROSETTA 3 on measured
particle-size fractions at point support, is the one arm positional error cannot
touch.

***D*<sub>1</sub> is a near-surface, equilibrium, drainage-branch statistic.** By
the geometry of Section 2.3 the answer is governed by the retention curve between
saturation and each profile's own release depth, whose median is 31.7 cm, so the
result should not be read as a statement about the whole retention curve or about
deeper horizons. The relation is hydrostatic, so it is an upper bound on the
volume a falling water table yields in finite time, and it describes drainage
only: the fillable porosity that governs a rising water table under subirrigation
is a different quantity on the wetting branch, and hysteresis was not considered.
No sensitivity sweep over the release threshold was run, so the results are
stated for a 1 cm release and are not extended to a much larger threshold, which
would place the water table deeper and bring heads beyond the present window into
the calculation. Depths outside the measured layers extend the nearest layer; for
the small number of profiles whose shallowest measured layer begins below the
soil surface, that convention operates inside the depth interval that determines
*D*<sub>1</sub>.

**The horizon result and the profile result are separate findings.** In this
material the horizon designated Bh generally lies below the water-table depth at
which the profile has released its first centimetre of water, so for most
profiles it contributes nothing to *D*<sub>1</sub> at that depth. Section 3.2 is
evidence that the products' covariate space does not represent a pedogenic
feature which changes retention. It is not the proximate cause of the
profile-scale compression reported in Section 3.4. A spodic horizon of reduced
conductivity below that depth does govern the transient behaviour which the
equilibrium target bounds, but that is outside what is evaluated here.

**Horizon designation is a field judgement, not a measurement.** The Bh stratum
is defined by the designation recorded by the describer at the time of sampling,
across a characterization programme spanning years and describers. The harmonised
records carry no organic carbon, no extractable aluminium or iron and no
micromorphology, so the designation cannot be checked against a measured index of
illuviation, and the degree of expression within the stratum cannot be graded.
The finding of Section 3.2 is bounded accordingly: the products misplace the
horizon a field pedologist identified as spodic, relative to the eluvial horizon
above it in the same pedon. Nothing here states how much illuvial material is
required to produce that displacement, and no mechanism involving cementation is
asserted, since the archive documents none. The Bh also lies deeper than its
paired E, and the five mapped products predict on depth slices, so a depth effect
is not separated from a horizon effect by this design. The *P*<sub>60</sub>
adjustment does not address that, because it indexes curve position and not
depth.

**The reference itself is mostly unresolvable by soil class.** The intraclass
correlation of observed *D*<sub>1</sub> by mapped soil series is 0.16, across 526
profiles and 100 series, while the same labels resolve profile sand content at
0.59. One series, Leon, spans 46.2 cm across 19 profiles. A series concept fixes
particle-size class, mineralogy, reaction and temperature regime, and it fixes
the presence of a spodic horizon, but it does not fix the depth to that horizon,
its thickness, or the degree to which it is expressed, and *D*<sub>1</sub>
responds to all three. Two pedons correctly mapped to the same series can
therefore release their first centimetre of water at substantially different
water-table depths. This cuts in two directions and both matter. Variation that a
series label does not resolve is variation that no product working from class
membership, or from a texture vector, at survey resolution can be expected to
reproduce, and a product should not be faulted for missing it. But it is real
pedon-to-pedon behaviour rather than noise, and it is precisely the variation on
which a site-specific decision turns. The series label is taken from the dominant
mapped component rather than from a field-verified classification, so part of the
within-series variance is map unit impurity, which cuts against the paper.

**Coverage is unequal and was not tested for selection.** Two products lose
substantial coverage to the parameter screen, and because a profile is lost if
any of its layers is inadmissible, the profiles retained for those products are
selected by their own parameter admissibility. Whether the retained profiles
differ from the excluded ones in the target was not tested.

**Two products carry data defects that had to be screened before integration.**
gSSURGO supplies no van Genuchten parameters; its curve was solved from a
satiated water content and water contents at 33 and 1500 kPa, so no measurement
constrains it anywhere between saturation and 336 cm of head, and the entire
window that determines *D*<sub>1</sub> is supplied by the assumed two-parameter
form. That is the correct reading of its inverse rank correlation. In the Schaap
et al. extraction, 1,154 rows removed by the screen are nodata sentinels carrying
*n* exactly 1 while the accompanying status field reports them as valid; that
field is therefore not a usability filter. Per-product counts are in
Supplementary Table S1, and the loss is why Schaap et al. covers 229 of 579
profiles.

**Three of the six arms share a pedotransfer core**, so the number of independent
lines of evidence is smaller than the number of products. That is a limitation
for the retention comparison and, as Section 4.1 sets out, an asset for the
attribution of the failure to the inputs.

**No field validation was performed and none is claimed.** Whether the
displacement reported here moves an observed water table in a drained field
requires sites with known drain spacing and depth. The state monitoring network
was screened and 2 of 68 candidate wells met the geometric and land-cover
criteria, none of them on a Spodosol. It also remains possible that the
between-field ordering of observed water-table behaviour is governed by saturated
and unsaturated conductivity and by drain geometry rather than by retention, in
which case a failure to order on retention need not produce a failure to order in
the field.

**The evaluation is of six products on one target in one physiographic setting.**
Whether these learners discriminate better for other soil properties, other
targets, or at coarser aggregation is not tested. What is established is that
aggregate accuracy did not imply discrimination here, which is sufficient to show
that the two must be evaluated separately.

## 5. Conclusions

Six published soil hydraulic products, five of them machine-learning models, were
evaluated against a Florida archive of 6,008 measured water-retention curves, on
the 4,077 layers containing at least 85% sand, and propagated under hydrostatic
equilibrium to the water-table depth releasing 1 cm of water on 579 sandy
profiles.

Errors in near-saturated retention were systematic and specific to each product,
and robust to the textural threshold, the class boundary and the treatment of
compound horizon designations. Every product placed the horizon designated Bh
drier than the eluvial horizon immediately above it in the same pedon, in 68 to
89% of paired profiles, which became a larger absolute error only in the products
already biased dry.

At the profile scale the evaluation criteria separated. Two products reproduced
the observed median release depth to within 3.4 cm. None of the five products
under test preserved the observed dispersion, with trimmed standard-deviation
ratios from 0.07 to 0.51; none preserved the ordering among profiles, with rank
correlations from −0.29 to 0.06; and none beat a constant prediction of the
population mean, with debiased Nash-Sutcliffe efficiencies from −1.38 to −0.00. A
neural network product placed 98% of profiles within a 3.7 cm range of release
depth where the same profiles span 42.0 cm measured, while reproducing the
regional median to 2.5 cm.

The failure is a property of the covariate set rather than of the learner. An
in-domain benchmark predicting from environmental covariates held a trimmed
dispersion ratio of 0.71 to 0.74 across all 19 population definitions tested,
including no textural filter at all, and a rank correlation of 0.72 on the
eligible population which survived demeaning within stratum, demeaning within
sand decile and partialling on profile sand. Three of the six arms call one
trained neural network and return retention biases of opposite sign and
*D*<sub>1</sub> accuracies spanning nearly 8 cm, which holds the learner fixed
and leaves only the inputs. Bulk density was effectively absent from the measured
records, so the standalone pedotransfer arm ran in the weakest member of its
hierarchy; the two arms supplied with machine-learned bulk density ran a stronger
member and discriminated no better.

Accuracy, dispersion and discrimination are separable properties of a learned
spatial product. The products evaluated here possess the first and lack the other
two, and the evaluation practice that accepted them could not have detected the
difference. Where such products inform site-specific agricultural decisions, we
recommend that a robust dispersion ratio, a rank correlation with an interval,
and an efficiency against a constant prediction be reported alongside any error
statistic, on the quantity of use and within the domain of use.

---

## CRediT authorship contribution statement

**H. R. Machado:** Conceptualization, Data curation, Formal analysis,
Investigation, Methodology, Software, Visualization, Writing (original draft),
Writing (review and editing). **G. Golmohammadi:** Conceptualization, Funding
acquisition, Project administration, Resources, Supervision, Writing (review and
editing).

## Declaration of competing interest

The authors declare that they have no known competing financial interests or
personal relationships that could have appeared to influence the work reported in
this paper.

## Declaration of generative AI in scientific writing

During the preparation of this work the authors used Grammarly in order to check
grammar and improve the readability and language of the manuscript. After using
this tool the authors reviewed and edited the content as needed and take full
responsibility for the content of the published article. No generative AI or
AI-assisted tool was used to create or alter any figure, image, datum or result,
and no AI tool is listed or cited as an author.

## Data availability

The measured data are the Florida block of GSHP (Gupta et al., 2022a), publicly
archived by those authors and not redistributed here. All analysis code and every
derived quantity are available from the corresponding author on reasonable
request. Supplementary material accompanies the article: Table S1 gives the
parameter screen counts per product, Table S2 the retention bias under five
population definitions, Table S3 the 19-setting filter sweep, Table S4 the
unrestricted 992-profile run, Table S5 the stratum-demeaning and partialling
analysis, and Table S6 the profiles common to all six products. Product
extractions rely on POLARIS, gSSURGO via Soil Data Access, the ROSETTA 3
interface, SOLUS100, CoGTF and the maps of Schaap et al. (2024); the access route
for each is documented in the code.

---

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

Hernandez, T., Nachabe, M., Ross, M., Obeysekera, J., 2003. Modeling runoff from
variable source areas in humid, shallow water table environments. J. Am. Water
Resour. Assoc. 39, 75–85.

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

## Highlights

- Six soil hydraulic products propagated to the water-table depth releasing 1 cm.
- A neural network reproduced the regional median release depth to 2.5 cm.
- The same product placed 98% of profiles within 3.7 cm, against 42.0 cm measured.
- None beat a constant prediction: debiased Nash-Sutcliffe from -1.38 to -0.00.
- Three arms share one network and fail differently, so the inputs are the cause.

---

## Figure captions

**Fig. 1.** Evaluation design. Measured retention curves and each product's
predicted parameters follow an identical path: propagation through a layered
hydrostatic relation to *D*<sub>1</sub>, the water-table depth releasing 1 cm of
water, then evaluation on three separable properties. Products are grouped by the
learner that produced them. gSSURGO, an expert-delineated survey product, is the
non-learned comparison; CoGTF is an in-domain benchmark and not a product under
test.

**Fig. 2.** Water retention and prediction bias over the 4,077 measured layers
containing at least 85% sand. (a) Median measured water content against matric
suction on a logarithmic abscissa, heavy black with open symbols, and the median
prediction of each product. (b) Median difference, prediction minus measurement,
at each of the ten standardised pressure heads, the wettest of which is 3.5 cm.
The shaded band marks 30 to 60 cm, the interval over which the measured curves
fall most steeply and which a seasonal shallow water table traverses. Positive
values indicate the prediction is too wet. The number of layers entering each
product's row differs with coverage after the parameter screen and is given in
Table 2. CoGTF is an in-domain benchmark, not a product under test.

**Fig. 3.** Horizon specificity of the prediction error. (a) Bias at 30 to 60 cm
suction by USDA horizon designation, over layers containing at least 85% sand.
Symbols are medians and bars are 95% intervals from bootstrap resamples of
profiles, not of layers. The Bh stratum is shaded. (b) Within-profile comparison
of the horizon designated Bh against the eluvial E horizon of the same profile:
the percentage of profiles in which Bh is placed drier than its own E, and the
percentage in which the Bh absolute error is larger. The two diverge for the
products whose bias at E is wet, where extra dryness at Bh moves the prediction
toward the measurement. Panel (a) is a stratum-level statistic over all sandy
layers and panel (b) a paired within-profile statistic; the two are not compared.

**Fig. 4.** Predicted against observed *D*<sub>1</sub>, one panel per product,
over all eligible profiles for which that product supplies complete parameters
after the screen. Axes are equal, the solid line is 1:1 and the dashed line is
the ordinary least squares fit. Marginal densities show the observed distribution
along the abscissa in grey and the predicted distribution along the ordinate in
the product colour; the asymmetry between them is the compression of predicted
variance. Annotations give the Pearson correlation with its 95% bootstrap
interval over profiles, the fitted slope, the ratio of standard deviations, and
the number of profiles. CoGTF is framed separately as an in-domain benchmark.

**Fig. 5.** The four evaluation criteria, side by side. (1) Accuracy, the
difference between median predicted and median observed *D*<sub>1</sub> on the
like-for-like saturation reference, which is what a conventional validation
reports. (2) Dispersion, the ratio of predicted to observed standard deviation,
shown untrimmed in pale and after discarding the extreme 5% at each end in solid;
1.0 would reproduce the observed spread. (3) Discrimination, the Spearman rank
correlation with 95% bootstrap intervals over profiles; zero indicates no
information about which site is which. (4) Debiased Nash-Sutcliffe efficiency
against a constant prediction of the population mean; the shaded region is where
a product is worth no more than that constant. Criteria 2 to 4 are computed on
the products' own saturation reference and criterion 1 on the clamped reference,
as in Table 5. ROSETTA 3 is second best on the first criterion and worst on the
second, and sits at zero on the fourth.

**Fig. 6.** Trimmed dispersion ratio against the textural threshold defining the
evaluated population, across 19 filter settings. The in-domain benchmark, which
predicts from environmental covariates rather than from particle-size fractions,
holds 0.71 to 0.74 at every setting including no filter at all, so the restricted
population retains between-site variation that a covariate set can resolve.
ROSETTA 3 falls monotonically as the sand threshold rises within each requirement
on the fraction of a profile's layers; the remaining arms do not fall uniformly,
and the panel is read together with the demeaning analysis of Section 3.5, which
is the test that separates a between-stratum artefact from within-stratum skill.

**Graphical abstract.** Distribution of *D*<sub>1</sub> across the 555 Florida
sandy profiles where the measurement and the ROSETTA 3 neural network are both
defined. The measured distribution spans 42.0 cm between the 1st and 99th
percentiles; the predicted distribution spans 3.7 cm. The median error is 2.5 cm,
the rank correlation is 0.06, and the debiased Nash-Sutcliffe efficiency against
a constant prediction of the mean is −0.00, so conventional accuracy metrics are
satisfied while no site-level information is carried.

---

## Tables

**Table 1.** The six evaluated products, the learner that produces each, its
inputs, native resolution, and the number of eligible profiles for which it
supplies a complete parameter set for every layer, before the parameter screen of
Section 2.5. Coverage after the screen, on which every statistic of Table 5 is
computed, is given in Table 5.

| Product | Learner | Inputs | Resolution | Profiles |
|---|---|---|---|---|
| POLARIS | Random forest (DSMART-HPC) | environmental covariates, SSURGO | 30 m | 578 |
| ROSETTA 3 | Neural network, 1,000 bootstrap replicas | measured sand, silt, clay (R3H2) | point | 555 |
| CoGTF <sup>a</sup> | Random forest | environmental covariates, global | 1 km | 554 |
| SOLUS100 + ROSETTA 3 | Tree ensemble feeding a neural network | covariates to texture and bulk density, then R3H3 | 100 m | 459 |
| gSSURGO | Not learned | expert-delineated map unit components | polygon | 310 |
| Schaap et al. (2024) | Neural network on machine-learned maps | SoilGrids+ property maps (R3H3) | 100 m, 7 depths | 229 |

<sup>a</sup> In-domain benchmark, not a product under test: the Florida
observations lie inside its training data.

**Table 2.** Median difference in volumetric water content, prediction minus
measurement (cm<sup>3</sup> cm<sup>-3</sup>), at ten standardised pressure heads,
over the measured layers containing at least 85% sand. Positive values indicate
the prediction is too wet. The number of layers entering each row differs with
coverage after the parameter screen and is given in the final column.

| Head (cm) | 3.5 | 20 | 30 | 45 | 60 | 80 | 100 | 150 | 200 | 345 | *n* |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Measured θ | 0.387 | 0.361 | 0.339 | 0.261 | 0.187 | 0.137 | 0.113 | 0.090 | 0.080 | 0.068 | 4,077 |
| POLARIS | +0.021 | −0.073 | −0.088 | −0.046 | 0.000 | +0.027 | +0.033 | +0.032 | +0.027 | +0.018 | 4,072 |
| gSSURGO | −0.023 | −0.065 | −0.080 | −0.033 | +0.015 | +0.037 | +0.044 | +0.038 | +0.031 | +0.018 | 2,035 |
| ROSETTA 3 | −0.023 | −0.041 | −0.083 | −0.081 | −0.055 | −0.037 | −0.027 | −0.020 | −0.017 | −0.011 | 4,062 |
| SOLUS100 + ROSETTA 3 | −0.017 | −0.041 | −0.106 | −0.113 | −0.082 | −0.055 | −0.042 | −0.029 | −0.023 | −0.014 | 3,935 |
| Schaap et al. | +0.021 | +0.022 | +0.023 | +0.067 | +0.103 | +0.120 | +0.118 | +0.098 | +0.084 | +0.061 | 3,120 |
| CoGTF <sup>a</sup> | +0.012 | +0.010 | +0.005 | +0.021 | +0.034 | +0.036 | +0.031 | +0.017 | +0.011 | +0.007 | 3,943 |

<sup>a</sup> In-domain benchmark, not a product under test.

**Table 3.** Mean of the median biases at 30, 45 and 60 cm suction
(cm<sup>3</sup> cm<sup>-3</sup>) by USDA horizon designation, over layers
containing at least 85% sand. Negative values indicate the prediction is too dry.
These are stratum-level values over all sandy layers and are a different
statistic from the paired within-profile medians quoted in Section 3.2.

| Product | A (898) | E (1,089) | Bh (559) | other B (1,282) | Bt (87) | C (145) |
|---|---|---|---|---|---|---|
| POLARIS | −0.068 | −0.030 | **−0.093** | −0.024 | −0.050 | −0.038 |
| gSSURGO | −0.055 | −0.018 | **−0.088** | −0.010 | −0.028 | −0.064 |
| ROSETTA 3 | −0.098 | −0.070 | **−0.104** | −0.049 | −0.030 | −0.084 |
| SOLUS100 + ROSETTA 3 | −0.127 | −0.091 | **−0.158** | −0.076 | −0.046 | −0.078 |
| Schaap et al. | +0.037 | +0.065 | **+0.013** | +0.085 | +0.051 | +0.031 |
| CoGTF <sup>a</sup> | +0.011 | +0.032 | **−0.017** | +0.029 | +0.002 | +0.027 |

Number of layers per stratum in parentheses; layers whose designation falls in
none of these strata are not shown. A designation containing the symbol Bh
anywhere is assigned to the Bh stratum, and every other compound designation to
the stratum of its leading symbol (Section 2.1). Bold marks the driest, that is
most negative, bias in each row, which falls in the Bh stratum for all six
products. This is not the same as the largest absolute bias, which falls in Bh
for only four: for Schaap et al. the Bh stratum has the smallest absolute bias in
its row, and for CoGTF the Bh stratum is not the largest either.
<sup>a</sup> In-domain benchmark.

**Table 4.** Excess water released (cm) by each product at each profile's own
observed *D*<sub>1</sub>, attributed to the depth band it came from. Means over
eligible profiles whose observed *D*<sub>1</sub> reaches 30 cm, so the bands sum
to the total exactly. This is the contribution of the 0 to 30 cm interval, not a
decomposition of the whole profile, and a residual remains wherever
*D*<sub>1</sub> exceeds 30 cm. Those profiles are by construction a set with
later observed release.

| Product | 0 to 10 cm | 10 to 20 cm | 20 to 30 cm | Total | Share from 0 to 10 cm | Profiles |
|---|---|---|---|---|---|---|
| POLARIS | 1.487 | 1.479 | 0.983 | 3.949 | 38% | 320 |
| gSSURGO | 0.867 | 0.920 | 0.625 | 2.413 | 36% | 175 |
| SOLUS100 + ROSETTA 3 | 1.100 | 0.633 | 0.160 | 1.892 | 58% | 255 |
| ROSETTA 3 | 0.761 | 0.476 | 0.130 | 1.367 | 56% | 314 |
| CoGTF <sup>a</sup> | 0.197 | 0.108 | −0.009 | 0.295 | 67% | 312 |
| Schaap et al. | 0.057 | 0.136 | 0.041 | 0.234 | 25% | 158 |

<sup>a</sup> In-domain benchmark.

**Table 5.** Accuracy, dispersion and discrimination for *D*<sub>1</sub>, the
water-table depth releasing 1 cm of water, across eligible profiles, after the
parameter screen. Accuracy is reported on a like-for-like saturation reference,
with each product clamped to its own water content at 3.5 cm suction, which is
where the measurements begin; the value on the product's own saturation reference
is given in parentheses. The dispersion, correlation, slope, efficiency and span
columns are computed on the products' own saturation reference; both references
were computed for every statistic. Intervals are 95% bootstrap over profiles,
2,000 replicates. SD, standard deviation; IQR, interquartile range; dbNSE,
debiased Nash-Sutcliffe efficiency against a constant prediction of the
population mean.

| Product | *n* | Median error (cm) | SD ratio | SD ratio, 5% trimmed | IQR ratio | Spearman ρ (95% CI) | Slope | dbNSE | p99 − p1 (cm) |
|---|---|---|---|---|---|---|---|---|---|
| Measured | 579 | reference | reference | reference | reference | reference | reference | reference | 41.6 |
| POLARIS | 574 | −13.8 (−16.6) | 0.19 | 0.13 | 0.11 | 0.03 (−0.06, 0.11) | 0.00 | −0.03 | 9.7 |
| gSSURGO | 290 | −7.1 (−9.0) | 1.05 | 0.37 | 0.24 | **−0.29 (−0.40, −0.17)** | −0.14 | **−1.38** | 82.9 |
| ROSETTA 3 | 555 | **−2.5** (−2.5) | 0.09 | **0.07** | 0.06 | 0.06 (−0.02, 0.14) | 0.00 | **−0.00** | **3.7** |
| SOLUS100 + ROSETTA 3 | 459 | −3.4 (−3.4) | 0.13 | 0.10 | 0.10 | 0.00 (−0.09, 0.10) | −0.00 | −0.02 | 5.5 |
| Schaap et al. | 229 | +4.4 (+3.8) | 0.53 | 0.51 | 0.53 | −0.02 (−0.16, 0.11) | 0.01 | −0.27 | 20.4 |
| CoGTF <sup>a</sup> | 554 | +0.7 (+0.5) | 0.78 | 0.72 | 0.68 | **0.72 (0.67, 0.77)** | 0.54 | **+0.51** | 34.4 |

Bold marks the two rank correlations distinguishable from zero, the ROSETTA 3
combination of best-but-one accuracy with worst dispersion, and the debiased
Nash-Sutcliffe values. A dbNSE of zero means the product is worth exactly as much
as predicting the population mean at every site. gSSURGO's untrimmed SD ratio so
greatly exceeds its trimmed and IQR ratios because its distribution has a
compressed body and heavy tails. Parameters were screened before integration
against physical bounds (α between 10<sup>-4</sup> and 0.5 cm<sup>-1</sup>,
*n* > 1, θ<sub>s</sub> > θ<sub>r</sub> and within a possible porosity), which
removes divergent gSSURGO fits and the Schaap et al. nodata sentinels described
in Section 2.5; per-product counts are in Supplementary Table S1.
<sup>a</sup> In-domain benchmark, not a product under test.

---
