# Accurate but not discriminating: machine-learning soil hydraulic products reproduce the regional mean of water-release depth without preserving differences among fields

H. R. Machado<sup>a</sup>, G. Golmohammadi<sup>a,\*</sup>

<sup>a</sup> Range Cattle Research and Education Center, Institute of Food and
Agricultural Sciences, University of Florida, Ona, FL 33865, USA

\* Corresponding author. E-mail address: g.golmohammadi@ufl.edu (G. Golmohammadi)

---

## Abstract

Machine-learning models now supply the soil hydraulic parameters used by
irrigation schedulers, drainage designs and hydrologic decision support across
entire countries. They are validated almost exclusively on aggregate error of the
predicted variable, a criterion that a model minimises by predicting the
conditional mean. We asked whether products that pass that criterion retain the
between-field information a spatial product exists to provide. Six published
products were evaluated against 6,008 laboratory water-retention curves from
1,003 Florida soil profiles: two artificial neural network ensembles (ROSETTA 3;
Schaap et al., 2024), three tree ensembles (POLARIS; SOLUS100 with ROSETTA 3;
CoGTF), and one non-learned survey product (gSSURGO). Each parameter set was
propagated through a layered hydrostatic relation to *D*<sub>1</sub>, the
water-table depth releasing 1 cm of water, on 579 profiles in which at least 70%
of measured layers contained 85% sand or more. Accuracy, dispersion and
discrimination were evaluated separately. Errors in near-saturated retention were
systematic and specific to each learner, reversing sign with pressure head in
four products. Every product placed spodic Bh horizons drier than the paired
eluvial E horizon of the same profile, in 68 to 89% of profiles. At the profile
scale the results diverged sharply by criterion. The neural network ROSETTA 3
reproduced the observed median *D*<sub>1</sub> to 2.5 cm, yet on the same paired
profiles its predictions spanned 3.7 cm between the 1st and 99th percentiles
against 42.0 cm measured, its trimmed standard-deviation ratio was 0.07, and its
rank correlation with the observations was 0.06 (95% CI −0.02 to 0.14). No
external product exceeded a rank correlation of 0.06, gSSURGO was weakly inverse
at −0.29 (−0.40 to −0.17), and none beat a constant prediction of the population
mean (debiased Nash-Sutcliffe −1.38 to −0.00). A filter sweep across 19 population
definitions shows the compression tracks the products' texture-only inputs and not
the sampling: an in-domain benchmark predicting from environmental covariates held
a dispersion ratio of 0.71 to 0.74 and a rank correlation of 0.72 at every
setting. Aggregate accuracy, reproduction of dispersion, and preservation of
ordering are separable properties of a learned spatial product, and the products
tested here possess only the first. We recommend that
evaluations of machine-learning agricultural data products report a robust
dispersion ratio and a rank correlation alongside any error statistic.

**Keywords:** machine learning evaluation; digital soil mapping; pedotransfer
functions; neural network ensembles; random forest; variance shrinkage;
agricultural decision support

---

## 1. Introduction

Machine learning has become the default method for producing continuous soil
property surfaces at national and global scale. Artificial neural networks map
texture to water-retention parameters (Schaap et al., 2001; Zhang and Schaap,
2017); random forests disaggregate legacy soil surveys onto 30 m grids (Chaney et
al., 2019); tree ensembles predict soil properties from environmental covariates
across continents (Gupta et al., 2022b; Nauman et al., 2024). The outputs feed
irrigation scheduling, drainage design, trafficability assessment and
catchment-scale water balance, often as the only available description of the
subsurface (Van Looy et al., 2017; Vereecken et al., 2010; Weber et al., 2024).

These products are validated in a consistent way. A held-out or independent set
of measurements is assembled, the product is queried at those locations, and an
aggregate error statistic is reported: root-mean-square error, mean error,
coefficient of determination, or agreement of fitted parameters. Functional
evaluation, in which the parameters are propagated through the model that will
consume them and the outputs are compared, was proposed three decades ago
(Vereecken et al., 1992) and has been applied periodically (Nemes et al., 2003;
Romano and Nasta, 2016; Zakizadeh Abkenar and Rasoulzadeh, 2019), but it remains
uncommon.

Aggregate error has a property that matters here. Squared-error training returns
an estimate of the conditional mean of the target given the covariates. When the
covariates carry little information about the target, the conditional mean
collapses toward the unconditional mean, and the fitted model approaches a
constant. Ensemble methods intensify this. Averaging over bootstrap replicas of a
neural network, or over the trees of a random forest, reduces the variance of the
prediction by construction. The predicted distribution is therefore narrower than
the target distribution, and the shortfall grows as the covariates become less
informative. Crucially, a prediction that has collapsed toward the mean is not
penalised by mean or root-mean-square error. It is rewarded by them, because the
constant that minimises squared error is exactly the mean.

The consequence for a spatial product is severe and is not detected by the
standard validation. A map exists to state that this location differs from that
one. If its predictions occupy a narrow band, it can reproduce the regional
average while carrying no information about which field within the region drains
early and which drains late. Three properties are therefore separable, and only
the first is routinely reported:

1. **Accuracy**, whether the central tendency of the prediction matches the
   central tendency of the observations.
2. **Dispersion**, whether the spread of the predictions matches the spread of
   the observations.
3. **Discrimination**, whether the ordering of the predictions matches the
   ordering of the observations.

Florida sandy soils provide a demanding and well-instrumented test. Water tables
in the flatwoods are shallow and seasonally dynamic (Bliss and Comerford, 2002;
Hernandez et al., 2003), so the operationally decisive quantity is not how much
water the profile holds but the water-table depth at which it releases water.
Many of these soils carry a spodic Bh horizon in which illuvial organic matter
and aluminium bridge the sand grains, altering the pore-size distribution in a
way that texture and bulk density do not record (Bockheim, 2011; Lipiec et al.,
2018; Rabenhorst and Hill, 1993). Texture and bulk density are the principal
covariates of every product tested here. The state also holds an unusually deep
laboratory archive (Carlisle et al., 1988, 1989; Sodek et al., 1990), now
harmonised in the Global Soil Hydraulic Properties database (Gupta et al.,
2022a).

This study evaluates six published products against that archive, propagates each
to an agronomically decisive derived quantity, and reports accuracy, dispersion
and discrimination separately. Our aim is not to rank the products. It is to
determine whether the criterion by which such products are normally accepted is
sufficient to establish that they are useful.

## 2. Materials and methods

### 2.1. Reference measurements and evaluated population

Measured water-retention data were taken from the Florida block of the Global
Soil Hydraulic Properties database (GSHP; Gupta et al., 2022a), which harmonises
laboratory determinations at standardised pressure heads and supplies van
Genuchten parameters fitted per sample. The Florida records originate in the
University of Florida soil characterization programme (Carlisle et al., 1988,
1989; Sodek et al., 1990) and substantially predate that compilation. All are
laboratory determinations; the laboratory procedure behind each individual curve
is not recoverable, because the method field is unpopulated for every Florida
record.

All analyses use the measured water contents at ten standardised heads from 4 to
345 cm, interpolated linearly in log *h*. Fitted van Genuchten parameters are
used only where a continuous curve is required, and the result computed from the
raw points is reported alongside as a sensitivity analysis.

The Florida block contains **6,008 layers with a complete measured curve in 1,003
profiles**, of which 992 have at least two measured layers. Sand content has a
median of 92.2% (interquartile range 80.2 to 96.2). Layer-scale results are
reported for the **4,077 layers containing at least 85% sand**, and profile-scale
results for the **579 profiles in which at least 70% of measured layers meet that
threshold**, referred to below as the eligible population (Fig. 1). Sensitivity
to both thresholds is reported in Section 3.1.

### 2.2. Products evaluated and their learners

Six products were queried at the coordinate and depth interval of every measured
horizon and converted to canonical units (Table 1). They fall into three groups
by the manner in which the prediction is produced.

**Artificial neural network ensembles.** ROSETTA 3 (Zhang and Schaap, 2017) is a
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
its reported water contents at 33 and 1500 kPa together with satiated water
content. It serves as a control for the learned products.

Three points constrain the interpretation and are stated in advance.

First, **ROSETTA 3 appears in three of the six arms**, so agreement among ROSETTA
3, SOLUS100 with ROSETTA 3, and Schaap et al. (2024) is not corroboration by
independent evidence.

Second, **the hierarchical member differs between the two arms that call ROSETTA
directly**. ROSETTA selects a model from the inputs supplied: H2 from texture
alone, H3 with bulk density added. Re-querying the interface and recording the
returned model code shows that the standalone arm ran as R3H2, because bulk
density is absent from the measured records, whereas the SOLUS100 arm ran as
R3H3. The standalone arm is therefore the weakest member of the hierarchy, and
not by choice. It is what a legacy characterization archive without bulk density
affords, which is the common case.

Third, **the Florida observations lie inside the CoGTF training block.** CoGTF is
consequently not treated as a product under test. It is reported separately
throughout and used for one defined purpose given in Section 2.5.

Coverage differs among products, from 578 of 579 eligible profiles for POLARIS to
229 for Schaap et al. (Table 1). Every comparison is therefore paired within
product against the measurements at the same horizons, and no statistic is
computed across products at different horizons. Because that leaves open whether
differences among products reflect their populations, all cross-product
comparisons are repeated on the 84 profiles for which every product supplies
complete parameters (Supplementary Table S6). That subset is never the primary
analysis, as it discards most of the data.

### 2.3. Propagation to an agronomic target

For a profile of layers with parameters (α<sub>j</sub>, *n*<sub>j</sub>,
θ<sub>r,j</sub>, θ<sub>s,j</sub>) and a water table at depth *d*, the water
content at height *y* above the datum under hydrostatic equilibrium is θ
evaluated at suction *h* = *d* − *y*, using the parameters of the layer
containing *y*. The drained volume is

$$V(d)=\int_{0}^{d}\left[\theta_{s}(y)-\theta\!\left(y,\;h=d-y\right)\right]\mathrm{d}y$$

This is the hydrostatic, drained-to-equilibrium definition used by field-scale
drainage models (Skaggs, 1980) and treated analytically for layered profiles by
Xiao et al. (2022). It was evaluated on a 1 cm grid to 150 cm, with water
contents following the Mualem constraint *m* = 1 − 1/*n* (Mualem, 1976; van
Genuchten, 1980). Depths outside the measured layers extend the nearest layer,
which is a stated convention rather than an interpolation.

The evaluated target is

$$D_{1}=\min\{d:\;V(d)\ge 1\ \mathrm{cm}\}$$

the water-table depth at which the profile has released 1 cm of water. It is the
quantity a drainage designer, an irrigation scheduler and a runoff model each
require, and it converts a retention error into an operational consequence
expressed in centimetres of water-table position. The relation is an equilibrium
construct and therefore an upper bound on what a falling water table releases in
finite time (Duke, 1972; Nachabe, 2002). Because the identical construct is
applied to measurements and predictions, the comparison is unaffected.

### 2.4. Horizon-scale error and its pedological stratification

Horizon-scale error is the bias in measured water content averaged over the 30,
45 and 60 cm heads, the interval a shallow water table traverses. Horizons are
stratified by USDA designation.

The spodic comparison is made within profiles, against the eluvial E horizon
immediately above, which controls for site, parent material, climate and
laboratory batch without a statistical model. Two distinct quantities are
reported and are not interchangeable: whether the product places Bh **drier**
than its own E, which is directional, and whether the Bh **absolute error is
larger**, which is a magnitude. Because 6,008 layers come from 1,003 profiles,
all intervals derive from bootstrap resampling of profiles, never of layers.

### 2.5. Evaluation of accuracy, dispersion and discrimination

For each product the following are computed across profiles.

**Parameter screening.** Before any integration, each product's parameters are
screened against physical bounds: α between 10<sup>-4</sup> and 0.5 cm<sup>-1</sup>,
*n* > 1, θ<sub>s</sub> > θ<sub>r</sub>, and θ<sub>s</sub> within a possible
porosity. The bounds are stated rather than tuned and span every published sandy
value with margin. The screen removes 33 gSSURGO layers whose fits diverged, with
α up to 4.1 × 10<sup>10</sup> cm<sup>-1</sup>, and 1,154 Schaap et al. nodata
sentinels, which carry *n* exactly 1 and are reported as valid by the accompanying
status field. Counts removed are given per product in
Supplementary Table S1.

**Saturation reference.** The measurements begin at 3.5 cm suction, so the measured
drained volume is referenced to the water content at that head. Each product is
computed twice: once referenced to its own θ<sub>s</sub> at zero suction, which is
the definition of the drained-volume relation, and once clamped to its own water
content at 3.5 cm, which is the like-for-like comparison. The two differ by 2.8 cm
of median *D*<sub>1</sub> for POLARIS and 1.9 cm for gSSURGO, and by less than
0.1 cm for the ROSETTA-based arms, because the size of the difference is set by how
much a product drains between 0 and 3.5 cm suction. Both are reported.

**Accuracy.** The difference between the median predicted and median observed
*D*<sub>1</sub> on that product's own profiles, on the clamped reference.

**Dispersion.** The ratio of predicted to observed standard deviation and the
ratio of interquartile ranges. Because a standard deviation is a second moment
and can be carried by a few extreme values, each dispersion ratio is reported
both untrimmed and after discarding the extreme 5% at each end, and the number of
distinct values each product emits is counted.

**Discrimination.** Pearson and Spearman correlations, the ordinary least squares
and Theil-Sen slopes of predicted on observed, and Lin's concordance coefficient
decomposed as ρ<sub>c</sub> = *r* · *C*<sub>b</sub> (Lin, 1989). The correlation
addresses whether a product orders the profiles correctly, which is independent of
whether it spreads them correctly.

**Utility against a constant.** Debiased Nash-Sutcliffe efficiency, computed after
removing each product's mean offset, so that it answers one question only: does the
product carry more information than predicting the population mean at every site?
Zero means it does not.

Intervals are 2,000 bootstrap resamples of profiles.

**The role of the in-domain benchmark.** A near-zero correlation would follow
trivially if observed *D*<sub>1</sub> were dominated by measurement noise, since
that would attenuate every association. CoGTF is evaluated on the same
observations, so its correlation bounds how much recoverable between-site
structure they contain. Because its Florida layers lie inside its training block,
this establishes that the target carries learnable signal. It does not establish
that attenuation is absent, since in-sample skill may reflect direct learning of
these observations, overfitting, or covariates correlated with the training data.
The inference drawn is correspondingly limited: measurement noise alone is
unlikely to explain the external products' results.

### 2.6. Software and reproducibility

All computation is in R (R Core Team, 2025). Every derived quantity, the script
that produces it, and a record of the population, filters, sampling unit and
interval attaching to each reported number are deposited with the article. No generative
artificial intelligence was used to create or alter any image, datum or result.

## 3. Results

### 3.1. Errors in near-saturated retention are systematic and specific to each learner

Table 2 and Fig. 2 give the median difference between each product and the
measurements at ten standardised pressure heads over the 4,077 layers at 85% sand
or more. The measurements fall steeply between 30 and 60 cm, from a median water
content of 0.339 to 0.187 cm<sup>3</sup> cm<sup>-3</sup>, which is the interval a
shallow water table traverses.

No product is uniformly biased and the pattern differs by product. POLARIS and
gSSURGO are too dry through the steep interval, by 0.088 and 0.082
cm<sup>3</sup> cm<sup>-3</sup> at 30 cm, and too wet beyond it, by 0.033 and
0.042 at 100 cm, so their sign reverses near 60 cm. ROSETTA 3 and SOLUS100 with
ROSETTA 3 are too dry throughout, most severely at 30 to 45 cm. Schaap et al. are
too wet throughout, most at 80 to 100 cm. The two arms that share the ROSETTA 3
network differ from each other by up to 0.032 cm<sup>3</sup> cm<sup>-3</sup>,
which is the effect of substituting machine-learned texture and bulk density for
measured texture.

These patterns are not artefacts of the population definition. Raising the
threshold to 92% sand with 6% clay or less, restricting to the USDA sand class,
restricting to loamy sand, and excluding the 242 compound horizon designations
each leave the sign, the ordering of products and the location of the peak bias
unchanged (Supplementary Table S2).

### 3.2. Every product places the spodic horizon drier than the horizon above it

Stratified by horizon designation (Table 3, Fig. 3a), the signed bias at 30 to 60
cm is most negative in the Bh stratum for all six products. Absolute bias is
largest in Bh for only four of the six: for Schaap et al. the Bh stratum has the
smallest absolute bias in its row, at +0.013 against +0.065 in E, and for CoGTF
the third largest. These are not the same statement.

Within profiles (Fig. 3b), every product places Bh drier than its own E in a
large majority of profiles: 87% of 279 profiles for POLARIS, 83% of 150 for
gSSURGO, 68% of 279 for ROSETTA 3, 81% of 278 for SOLUS100 with ROSETTA 3, 69% of
275 for Schaap et al., and 89% of 269 for CoGTF. The displacement is common to
all six, including the in-domain benchmark, and is in the same direction in every
case.

Whether that displacement becomes a larger error depends on the sign of the
product's own bias. For the four products already too dry at the E horizon, from
−0.015 to −0.096 cm<sup>3</sup> cm<sup>-3</sup>, the extra dryness at Bh
compounds and the Bh error is larger in 65 to 80% of profiles. For Schaap et al.
and CoGTF, which are too wet at the E horizon at +0.073 and +0.039, the same
dryness moves the estimate toward the measurement, and the Bh error is larger in
only 41% (95% CI 35 to 46) and 47% (41 to 53) of profiles.

Adjusting for a non-parametric index of where release occurs along the curve,
computed from the measured points, attenuates the Bh coefficient by 33% for
CoGTF, 47% for SOLUS100 with ROSETTA 3, 58% for Schaap et al., 61% for POLARIS,
63% for gSSURGO and 87% for ROSETTA 3. The adjusted coefficient still excludes
zero in five of the six.

### 3.3. Horizon error reaches the profile scale through its sign, not its magnitude

Within each product, the signed net horizon error predicts the sign of the
*D*<sub>1</sub> error across profiles, with Spearman correlations of 0.57
(POLARIS), 0.68 (gSSURGO), 0.57 (ROSETTA 3), 0.53 (SOLUS100 with ROSETTA 3) and
0.50 (Schaap et al.), all *p* < 10<sup>-4</sup>. The mean absolute horizon error
is a much weaker predictor of the absolute *D*<sub>1</sub> error, at 0.07 to
0.33.

Attributing each product's excess release to depth bands at each profile's own
observed *D*<sub>1</sub> (Table 4) locates the discrepancy. At the depth where
the measurements have released 1.0 cm, POLARIS has already released 3.9 cm more,
gSSURGO 2.4, SOLUS100 with ROSETTA 3 1.9 and ROSETTA 3 1.4, while Schaap et al.
and CoGTF are close to the measurements at 0.23 and 0.30 cm. Two constraints
apply. The values are the contribution of the 0 to 30 cm interval, and a residual
remains wherever *D*<sub>1</sub> exceeds 30 cm. The 320 profiles used are by
construction those with later observed release, so the table describes them and
is not transferred to the 259 excluded.

A whole-profile mean absolute error over a fixed depth therefore misrepresents
the size of the problem, because it averages over intervals that had not yet
contributed anything before the operational threshold was reached.

### 3.4. Accuracy is achieved; dispersion and discrimination are not

Fig. 5 and Table 5 place four criteria side by side, and they separate sharply.

**On accuracy**, ROSETTA 3 reproduces the observed median *D*<sub>1</sub> to within
2.5 cm on its 555 paired profiles, CoGTF to 0.7 cm and SOLUS100 with ROSETTA 3 to
3.4 cm. POLARIS is 13.8 cm too shallow and gSSURGO 7.1 cm. By the criterion under
which such products are normally accepted, ROSETTA 3 and SOLUS100 with ROSETTA 3
pass.

**On dispersion**, they do not. Trimmed standard-deviation ratios are 0.07 for
ROSETTA 3, 0.10 for SOLUS100 with ROSETTA 3, 0.13 for POLARIS, 0.37 for gSSURGO
and 0.51 for Schaap et al. Measured *D*<sub>1</sub> spans 41.6 cm between the 1st
and 99th percentiles across the 579 eligible profiles. On the 555 profiles where
the measurement and ROSETTA 3 are both defined the paired spans are **42.0 cm
measured against 3.7 cm predicted**, a ratio of 0.089. ROSETTA 3 emits 43 distinct
values of *D*<sub>1</sub> across those profiles, with 41% of profiles receiving one
of just five values, whereas the measurements take 283 distinct values with 5% in
the five commonest. We report this discretisation as observed and do not attribute
it to a mechanism.

gSSURGO is the exception that proves the value of robust statistics. Its untrimmed
ratio of 1.05 would suggest it alone reproduces the observed variability. Its
interquartile ratio is 0.24 and its trimmed ratio 0.37, and its 1st to 99th
percentile span is 82.9 cm against 41.0 cm measured on the same profiles. It does
not reproduce the distribution; it has a compressed body and heavy tails.

**On discrimination**, no external product carries usable information (Fig. 4).
Spearman rank correlations with observed *D*<sub>1</sub> are 0.03 for POLARIS
(95% CI −0.06 to 0.11), 0.06 for ROSETTA 3 (−0.02 to 0.14), 0.00 for SOLUS100 with
ROSETTA 3 (−0.09 to 0.10) and −0.02 for Schaap et al. (−0.16 to 0.11): four
products with no detectable association. gSSURGO is −0.29 (−0.40 to −0.17), a weak
but statistically detectable inverse association. Fitted slopes are 0.00 for the
four and −0.14 for gSSURGO.

**On whether the product beats a constant**, none does. Debiased Nash-Sutcliffe
efficiency against a constant prediction of the population mean is −0.00 for
ROSETTA 3, −0.02 for SOLUS100 with ROSETTA 3, −0.03 for POLARIS, −0.27 for Schaap
et al. and −1.38 for gSSURGO. A value of zero means the product is worth exactly
as much as predicting the population mean at every site; below zero it is worth
less. ROSETTA 3 sits at zero to two decimal places. This is the most direct
statement the data support, and it does not depend on any dispersion ratio.

The in-domain benchmark reaches a Spearman correlation of 0.72 (0.67 to 0.77) on
the same observations through the identical integrator, with a slope of 0.54, a
trimmed dispersion ratio of 0.72 and a debiased Nash-Sutcliffe efficiency of
+0.51. The target therefore admits an ordered, well-dispersed prediction. This
bounds what is attainable on this population; it does not validate CoGTF, whose
Florida layers lie inside its training data.

### 3.5. The result is not produced by the population restriction

The evaluated population is defined by texture, and texture is the only input the
three texture-driven arms receive. A reader may reasonably ask whether the
compression is manufactured by evaluating a texture-only predictor inside a nearly
constant texture class. Profile-median sand in the eligible population has a
standard deviation of 2.9 percentage points, against 15.6 points across all 992
profiles with at least two measured layers. Three tests separate the two
explanations, and all are reported in full in Supplementary Tables S3 to S5.

First, a filter sweep across 19 settings (Fig. 6). If restriction compressed
predictions mechanically, every product would compress together. CoGTF, which
predicts from environmental covariates rather than texture, holds a trimmed
dispersion ratio between 0.71 and 0.74 at every setting including no filter at
all, while ROSETTA 3 falls monotonically from 0.35 with no filter to 0.05 at the
strictest. The compression tracks the covariate set, not the sampling.

Second, relaxing the filter buys spread but not skill. On all 992 profiles ROSETTA
3's trimmed dispersion ratio rises from 0.07 to 0.35 and its predicted span from
3.7 to 43.0 cm, while its root-mean-square error rises from 9.6 to 12.8 cm and its
debiased Nash-Sutcliffe efficiency falls from −0.00 to −0.08. The wider
distribution is not better placed.

Third, the pooled rank correlation that de-restriction appears to recover is a
between-stratum artefact. Observed median *D*<sub>1</sub> is 31.7 cm inside the
eligible stratum and 37.5 cm outside it (Wilcoxon *p* = 1.1 × 10<sup>-15</sup>),
so pooling two populations that differ in both predictor and outcome manufactures
association. ROSETTA 3's pooled Spearman of 0.20 falls to 0.08 on demeaning within
stratum, to 0.01 on demeaning within sand decile, and to −0.07 on partialling out
profile sand. CoGTF holds 0.72, 0.71, 0.73 and 0.72 under the identical
operations.

## 4. Discussion

### 4.1. Why aggregate error conceals the failure

The pattern reported here is the expected consequence of a weak covariate set, not
of machine learning as such. A learner fitted under squared error estimates the
conditional mean of the target given its covariates. Where the covariates are
weakly informative, that conditional mean approaches the unconditional mean and
the fitted surface approaches a constant.

Squared-error training and ensembling alone do not account for the result, and the
data rule that explanation out. CoGTF is also a squared-error tree ensemble, and
it holds a trimmed dispersion ratio of 0.72 and a rank correlation of 0.72 on the
identical profiles through the identical integrator, at every one of the 19
population definitions tested. What separates it from the texture-driven arms is
not the learner but what the learner is given. Bulk density is absent from all
6,008 measured records, so ROSETTA 3 ran in its texture-only configuration on
5,883 of 5,951 layers, and profile-median sand in this population has a standard
deviation of 2.9 percentage points. A prediction can carry no more between-site
information than its inputs contain.

A mean or root-mean-square error criterion does not penalise this. The constant
that minimises squared error is the mean, so a model that has collapsed toward the
mean scores well on precisely the statistic used to accept it. ROSETTA 3 is the
clean demonstration. Its median error of 2.5 cm on a quantity whose measured
values span 42.0 cm on the same profiles would be reported as a good result in any
conventional validation, while its rank correlation with those measurements is
0.06 and its debiased Nash-Sutcliffe efficiency against a constant is −0.00.

The soil physics explains why the covariates are weak here. Texture and bulk
density are the principal inputs to every learned product tested, and neither
records the illuvial organic matter and aluminium that distinguish a Bh horizon
from the E horizon above it. Section 3.2 shows that every product, including the
in-domain benchmark, misplaces that horizon in the same direction. A covariate set
blind to the feature that differentiates these profiles cannot produce a
prediction that differentiates them.

### 4.2. Consequences for agricultural decision support

The three criteria correspond to three different uses, and only the third is what
a spatial product is usually built for.

A product accurate in the regional mean supports a regional statement, such as a
water balance aggregated over a county. A product that also reproduces dispersion
supports a distributional statement, such as the fraction of a region expected to
drain within a given depth. Only a product that preserves ordering supports a
site-specific decision: whether this field needs drains at 90 cm and the
neighbouring field at 120 cm, whether this block should be irrigated first, or
which parcel carries the greater trafficability risk after rain.

For that third use, the products evaluated here would return essentially the same
answer for every field in the region, and a conventional validation would not have
revealed it. Where such a product is used to allocate drainage or irrigation
capital across sites, the allocation it supports is close to arbitrary with
respect to the property it claims to represent.

### 4.3. A minimal addition to the evaluation protocol

Two statistics, neither of them costly, would have exposed the failure in every
case reported here.

1. **A dispersion ratio computed with robust statistics.** The ratio of predicted
   to observed standard deviation after trimming the extreme 5% at each end, or
   the ratio of interquartile ranges. Reporting the untrimmed ratio alone is not
   sufficient: gSSURGO's untrimmed ratio of 1.07 is carried by six profiles of
   310, and its trimmed ratio is 0.48.
2. **A rank correlation between predicted and observed values**, which is
   insensitive to the monotone transformations and calibration offsets that a
   mean-error statistic already handles, and which directly answers whether the
   product can order sites.

Neither statistic requires additional data. Both can be computed from the same
held-out set already used for the error statistic. We suggest they accompany any
reported error metric for a machine-learning agricultural data product intended
for spatial use.

### 4.4. Limitations

**The reference is laboratory retention, not field behaviour.** Determinations on
small or repacked cores are known to misstate the near-saturated behaviour of
structured field soils (Fatichi et al., 2020; Lehmann et al., 2020). The
comparison is internally consistent, since the identical construct is applied to
products and measurements, but the reference carries this limitation and
*D*<sub>1</sub> as computed is an equilibrium quantity rather than a prediction of
a particular drainage event.

**No field validation was performed and none is claimed.** Whether the
displacement reported here moves a simulated or observed water table in a drained
field requires sites with known drain spacing and depth. We screened the state
monitoring network and 2 of 68 candidate wells met the geometric and land-cover
criteria, none of them on a Spodosol.

**The evaluation is of six products on one target in one physiographic setting.**
Whether these learners discriminate better for other soil properties, other
targets, or at coarser aggregation is not tested. What is established is that
aggregate accuracy did not imply discrimination here, which is sufficient to show
that the two must be evaluated separately.

**Three products share a pedotransfer core**, so the number of independent lines
of evidence is smaller than the number of products.

**Two products carry data defects that had to be screened before integration.**
gSSURGO supplies no van Genuchten parameters; its curve was solved from satiated
water content and water contents at 33 and 1500 kPa, so the entire 0 to 150 cm
head window that determines *D*<sub>1</sub> is extrapolated from pressures at
least five times outside it. That is the correct reading of its inverse rank
correlation. Thirty-three of its layers additionally carried divergent fits with
α above 1 cm<sup>-1</sup>, and 3,071 layers returned no satiated water content at
all. In the Schaap et al. extraction, 1,160 rows are nodata sentinels carrying
*n* exactly 1 and, in 647 cases, θ<sub>s</sub> = 0, while the accompanying status
field reports them as valid; that field is therefore not a usability filter. Both
are removed by the physical screen described in Section 2.5, and the *D*<sub>1</sub>
path was already protected, which is why Schaap et al. covers 229 of 579 profiles.

***D*<sub>1</sub> is a near-surface statistic.** Its sensitivity to a change of
0.01 cm<sup>3</sup> cm<sup>-3</sup> in measured water content is −2.5 cm at 3.5 cm
suction, +1.6 cm at 20 cm, +0.8 cm at 30 cm, and zero at 60 cm and deeper. The
layered propagation is faithful but the answer is governed by the wettest part of
the curve in the upper profile. Products are evaluated at the same heads, so the
comparison is fair, but the result should not be read as a statement about the
whole retention curve.

**The reference itself is mostly unresolvable by soil class.** The intraclass
correlation of observed *D*<sub>1</sub> by mapped soil series is 0.16, while the
same labels resolve profile sand content at 0.61. A single series, Leon, spans
46.2 cm across 19 profiles. Only 13% of the within-series variance is measurement
error, so the variation is real pedon-to-pedon behaviour, but it is not variation
that any survey-resolution product can be expected to reproduce from class
membership alone. Stripping within-series variation from both sides leaves a
between-series dispersion ratio of 0.13 for ROSETTA 3, so the compression finding
survives the objection rather than depending on it.

**Cementation is not documented in this material.** No measured horizon carries an
*m* suffix. Eight soil series present carry the ortstein family modifier, applied
when a spodic horizon is at least 25 mm thick and at least 50% cemented (Soil
Survey Staff, 2022), accounting for 43 of the 559 spodic layers, or 7.7%. A
contrast on so few observations is underpowered, and no mechanism involving
cementation is asserted.

## 5. Conclusions

Six published soil hydraulic products, five of them machine-learning models, were
evaluated against 6,008 measured Florida water-retention curves and propagated to
the water-table depth releasing 1 cm of water on 579 sandy profiles.

Errors in near-saturated retention were systematic and specific to each product,
robust to the textural threshold, the class boundary, the treatment of compound
horizons and the interpolation method. Every product placed the spodic horizon
drier than the eluvial horizon immediately above it, in 68 to 89% of profiles,
which became a larger absolute error only in the products already biased dry.

At the profile scale the evaluation criteria separated. Two products reproduced
the observed median release depth to within 3.5 cm. None of the five external
products preserved the observed dispersion, with trimmed standard-deviation ratios
from 0.07 to 0.51; none preserved the ordering among profiles, with rank
correlations from −0.29 to 0.06; and none beat a constant prediction of the
population mean, with debiased Nash-Sutcliffe efficiencies from −1.38 to −0.00. A
neural network product placed 98% of profiles within a 3.7 cm range of release
depth where the same profiles span 42.0 cm measured, while reproducing the
regional median to 2.5 cm.

The failure is a property of the covariate set and not of the learner, the
reference, the population or the metric. An in-domain benchmark predicting from
environmental covariates held a dispersion ratio of 0.71 to 0.74 and a rank
correlation of 0.72 across all 19 population definitions tested, including no
textural filter at all, while the texture-driven arms collapsed monotonically as
the textural range narrowed. Bulk density was unavailable for every measured
record, so the pedotransfer arms ran on texture alone.

Accuracy, dispersion and discrimination are separable properties of a learned
spatial product. The products evaluated here possess the first and lack the other
two, and the evaluation practice that accepted them could not have detected the
difference. Where such products inform site-specific agricultural decisions, we
recommend that a robust dispersion ratio, a rank correlation and an efficiency
against a constant prediction be reported alongside any error statistic.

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
unrestricted 992-profile run, and Table S5 the stratum-demeaning and partialling
analysis. Product extractions
rely on POLARIS, gSSURGO via Soil Data Access, the ROSETTA 3 interface, SOLUS100,
CoGTF and the maps of Schaap et al. (2024); the access route for each is
documented in the code.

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

- Five machine-learning soil hydraulic products evaluated on 6,008 measured curves.
- A neural network reproduced the regional median release depth to 2.5 cm.
- The same product placed 98% of profiles within 3.7 cm, against 42.0 cm measured.
- None beat a constant prediction: debiased Nash-Sutcliffe from -1.38 to -0.00.
- A 19-setting filter sweep shows the failure is the covariates, not the sampling.

---

## Figure captions

**Fig. 1.** Evaluation design. Measured retention curves and each product's
predicted parameters follow an identical path: propagation through a layered
hydrostatic relation to *D*<sub>1</sub>, the water-table depth releasing 1 cm of
water, then evaluation on three separable properties. Products are grouped by the
learner that produced them. gSSURGO, an expert-delineated survey product, serves
as the non-learned control.

**Fig. 2.** Water retention and prediction bias over the 4,077 measured layers
containing at least 85% sand. (a) Median measured water content against matric
suction on a logarithmic abscissa, heavy black with open symbols, and the median
prediction of each product. (b) Median difference, prediction minus measurement,
at each of the ten standardised pressure heads. The shaded band marks 30 to 60
cm, the interval traversed by a shallow water table. Positive values indicate the
prediction is too wet. CoGTF is an in-domain benchmark, not a product under test.

**Fig. 3.** Horizon specificity of the prediction error. (a) Bias at 30 to 60 cm
suction by USDA horizon designation, over layers containing at least 85% sand.
Symbols are medians and bars are 95% intervals from 600 bootstrap resamples of
profiles, not of layers. The spodic (Bh) stratum is shaded. (b) Within-profile
comparison of the spodic horizon against the eluvial (E) horizon directly above
it, in the same profile: the percentage of profiles in which Bh is placed drier
than its own E, and the percentage in which the Bh absolute error is larger. The
two diverge for the products whose overall bias is wet, where extra dryness at Bh
moves the prediction toward the measurement.

**Fig. 4.** Predicted against observed *D*<sub>1</sub>, one panel per product,
over all eligible profiles for which that product supplies complete parameters.
Axes are equal, the solid line is 1:1 and the dashed line is the ordinary least
squares fit. Marginal densities show the observed distribution along the abscissa
in grey and the predicted distribution along the ordinate in the product colour;
the asymmetry between them is the compression of predicted variance. Annotations
give the Pearson correlation with its 95% bootstrap interval over profiles, the
fitted slope, the ratio of standard deviations, and the number of profiles. CoGTF
is framed separately as an in-domain benchmark on the outcome variable.

**Fig. 5.** The four evaluation criteria, side by side. (1) Accuracy, the
difference between median predicted and median observed *D*<sub>1</sub> on the
like-for-like saturation reference, which is what a conventional validation
reports. (2) Dispersion, the ratio of predicted to observed standard deviation,
shown untrimmed in pale and after discarding the extreme 5% at each end in solid;
1.0 would reproduce the observed spread. (3) Discrimination, the Spearman rank
correlation with 95% bootstrap intervals over profiles; zero indicates no
information about which site is which. (4) Debiased Nash-Sutcliffe efficiency
against a constant prediction of the population mean; the shaded region is where a
product is worth no more than that constant. ROSETTA 3 is second best on the first
criterion and worst on the second, and sits at zero on the fourth.

**Fig. 6.** Trimmed dispersion ratio against the textural threshold defining the
evaluated population, across 19 filter settings. If restricting the population to
a narrow texture class compressed predictions mechanically, every product would
fall together. The in-domain benchmark, which predicts from environmental
covariates rather than texture, holds 0.71 to 0.74 at every setting including no
filter at all, while the texture-driven arms collapse monotonically as the
retained textural range narrows. The compression therefore tracks the products'
covariate set, not the sampling.

**Graphical abstract.** Distribution of *D*<sub>1</sub> across the 555 Florida
sandy profiles where the measurement and the ROSETTA 3 neural network are both
defined. The measured distribution spans 42.0 cm between the 1st and 99th
percentiles; the predicted distribution spans 3.7 cm. The median error is 2.5 cm,
the rank correlation is 0.06, and the debiased Nash-Sutcliffe efficiency against a
constant prediction of the mean is −0.00, so conventional accuracy metrics are
satisfied while no site-level information is carried.

---

## Tables

**Table 1.** The six evaluated products, the learner that produces each, its
inputs, native resolution, and the number of eligible profiles for which it
supplies a complete parameter set for every layer.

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
over the 4,077 measured layers containing at least 85% sand. Positive values
indicate the prediction is too wet.

| Head (cm) | 4 | 20 | 30 | 45 | 60 | 80 | 100 | 150 | 200 | 345 |
|---|---|---|---|---|---|---|---|---|---|---|
| Measured θ | 0.387 | 0.361 | 0.339 | 0.261 | 0.187 | 0.137 | 0.113 | 0.090 | 0.080 | 0.068 |
| POLARIS | +0.021 | -0.073 | -0.088 | -0.046 | 0.000 | +0.027 | +0.033 | +0.032 | +0.027 | +0.018 |
| gSSURGO | -0.025 | -0.067 | -0.082 | -0.036 | +0.012 | +0.035 | +0.042 | +0.037 | +0.030 | +0.016 |
| ROSETTA 3 | -0.023 | -0.041 | -0.083 | -0.081 | -0.055 | -0.037 | -0.027 | -0.020 | -0.017 | -0.011 |
| SOLUS100 + ROSETTA 3 | -0.017 | -0.041 | -0.106 | -0.113 | -0.082 | -0.055 | -0.042 | -0.029 | -0.023 | -0.014 |
| Schaap et al. | +0.021 | +0.022 | +0.023 | +0.067 | +0.103 | +0.120 | +0.118 | +0.098 | +0.084 | +0.061 |
| CoGTF <sup>a</sup> | +0.012 | +0.010 | +0.005 | +0.021 | +0.034 | +0.036 | +0.031 | +0.017 | +0.011 | +0.007 |

<sup>a</sup> In-domain benchmark, not a product under test.

**Table 3.** Mean of the median biases at 30, 45 and 60 cm suction
(cm<sup>3</sup> cm<sup>-3</sup>) by USDA horizon designation, over layers
containing at least 85% sand. Negative values indicate the prediction is too dry.

| Product | A (898) | E (1,089) | Bh (559) | other B (1,282) | Bt (87) | C (145) |
|---|---|---|---|---|---|---|
| POLARIS | -0.068 | -0.030 | **-0.093** | -0.024 | -0.050 | -0.038 |
| gSSURGO | -0.055 | -0.018 | **-0.088** | -0.010 | -0.028 | -0.064 |
| ROSETTA 3 | -0.098 | -0.070 | **-0.104** | -0.049 | -0.030 | -0.084 |
| SOLUS100 + ROSETTA 3 | -0.127 | -0.091 | **-0.158** | -0.076 | -0.046 | -0.078 |
| Schaap et al. | +0.037 | +0.065 | **+0.013** | +0.085 | +0.051 | +0.031 |
| CoGTF <sup>a</sup> | +0.011 | +0.032 | **-0.017** | +0.029 | +0.002 | +0.027 |

Number of layers per stratum in parentheses. Bold marks the driest, that is most
negative, bias in each row, which falls in the Bh stratum for all six products.
This is not the same as the largest absolute bias, which falls in Bh for only
four: for Schaap et al. the Bh stratum has the smallest absolute bias in its row,
and for CoGTF the third largest. <sup>a</sup> In-domain benchmark.

**Table 4.** Excess water released (cm) by each product at each profile's own
observed *D*<sub>1</sub>, attributed to the depth band it came from. Means over
eligible profiles whose observed *D*<sub>1</sub> reaches 30 cm, so the bands sum
to the total exactly. This is the contribution of the 0 to 30 cm interval, not a
decomposition of the whole profile.

| Product | 0 to 10 cm | 10 to 20 cm | 20 to 30 cm | Total | Share from 0 to 10 cm | Profiles |
|---|---|---|---|---|---|---|
| POLARIS | 1.487 | 1.479 | 0.983 | 3.949 | 38% | 320 |
| gSSURGO | 0.867 | 0.920 | 0.625 | 2.413 | 36% | 175 |
| SOLUS100 + ROSETTA 3 | 1.100 | 0.633 | 0.160 | 1.892 | 58% | 255 |
| ROSETTA 3 | 0.761 | 0.476 | 0.130 | 1.367 | 56% | 314 |
| CoGTF <sup>a</sup> | 0.197 | 0.108 | -0.009 | 0.295 | 67% | 312 |
| Schaap et al. | 0.057 | 0.136 | 0.041 | 0.234 | 25% | 158 |

<sup>a</sup> In-domain benchmark.

**Table 5.** Accuracy, dispersion and discrimination for *D*<sub>1</sub>, the
water-table depth releasing 1 cm of water, across eligible profiles. Accuracy is
reported on a like-for-like saturation reference, with each product clamped to its
own water content at 3.5 cm suction, which is where the measurements begin; the
value on the products' own saturation reference is given in parentheses. Intervals
are 95% bootstrap over profiles, 2,000 replicates. SD, standard deviation; IQR,
interquartile range; dbNSE, debiased Nash-Sutcliffe efficiency against a constant
prediction of the population mean.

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
removes 33 divergent gSSURGO fits and the Schaap et al. nodata sentinels described
in Section 2.2. <sup>a</sup> In-domain benchmark, not a product under test.
