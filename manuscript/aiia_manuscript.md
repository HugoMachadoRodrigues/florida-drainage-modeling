# Evaluation of six soil hydraulic property products against measured water-release depth in Florida sandy soils

H. R. Machado<sup>a</sup>, G. Golmohammadi<sup>a,\*</sup>

<sup>a</sup> Range Cattle Research and Education Center, Institute of Food and
Agricultural Sciences, University of Florida, Ona, FL 33865, USA

\* Corresponding author. E-mail address: g.golmohammadi@ufl.edu (G. Golmohammadi)

---

## Abstract

Machine-learning models now supply the soil hydraulic parameters used for
irrigation scheduling, drainage design and hydrological decision support over
whole countries. They are accepted almost exclusively on aggregate error, a
criterion a model minimises by predicting the conditional mean. We asked whether
products that pass that criterion retain the between-field information a map
exists to supply. Six published products, five of them machine-learning models,
were evaluated against a Florida archive of 6,008 measured water-retention
curves, on the 4,077 layers containing at least 85% sand. Each parameter set was
propagated under hydrostatic equilibrium through a layered drained-volume
relation to *D*<sub>1</sub>, the water-table depth releasing 1 cm of water, on
579 profiles in which at least 70% of layers met that threshold. Retention errors
were systematic and product-specific, reversing sign with pressure head in four
of the six. Every product placed horizons designated Bh drier than the paired
eluvial E horizon of the same profile, in 68 to 89% of profiles. At the profile
scale the neural network ROSETTA 3 reproduced the observed median
*D*<sub>1</sub> to 2.5 cm, yet on the same 555 profiles its 1st to 99th
percentile span was 4.2 cm against 42.0 cm measured, its trimmed
standard-deviation ratio 0.08 and its rank correlation 0.06 (95% CI −0.02 to
0.14). At this target no external product's rank correlation exceeded
0.06 and the non-learned survey product was weakly inverse at −0.29, and none beat a constant prediction
of the population mean (debiased Nash-Sutcliffe efficiency −1.22 to −0.00). By
the Murphy and Gupta decompositions that efficiency is 2α*r* − α², so the largest
value any affine rescaling could attain is 0 to 0.0015 for the five products
under test, and two already sit at that ceiling.
Across 19 population definitions the compression tracked the covariate set and
not the sampling. Evaluated instead on the drained volume at 30 to 120 cm, rank
correlations rise to 0.51 for three products under a component-clustered
simultaneous band, but partialling out measured texture collapses them to 0.01:
the target becomes texture-resolvable with depth while the products deliver only
the textural component. Out-of-fold affine recalibration lifts no external
product above zero at *D*<sub>1</sub>, and lifts ROSETTA 3 only to 0.23 at
*V*(120). A product returning nearly the same depth for every
field cannot indicate where to place drains. Accuracy, dispersion and discrimination
are separable, and a robust dispersion ratio, a rank correlation and an
efficiency against a constant should accompany every reported error statistic.

**Keywords:** machine learning evaluation; digital soil mapping; pedotransfer
functions; functional evaluation; variance shrinkage; agricultural decision
support

---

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

1. **Accuracy**, whether the central tendency of the prediction matches that of
   the observations.
2. **Dispersion**, whether the spread of the predictions matches the observed
   spread.
3. **Discrimination**, whether the ordering of the predictions matches the
   observed ordering.

A map exists to state that this location differs from that one. A product
occupying a narrow band can reproduce a regional average while carrying no
information about which field drains early and which drains late.

Florida sandy soils provide a demanding test. Water tables in the flatwoods are
shallow and seasonally dynamic (Bliss and Comerford, 2002; Hernandez et al.,
2003), so the operationally decisive quantity is not how much water a profile
holds but the water-table depth at which it releases water. Many of these soils
carry a Bh horizon in which illuvial organic matter and aluminium bridge the sand
grains, altering the pore-size distribution in a way that particle size and bulk
density do not record (Bockheim, 2011; Lipiec et al., 2018; Rabenhorst and Hill,
1993). Those are the principal covariates of every product tested. The state also
holds an unusually deep laboratory archive (Carlisle et al., 1988, 1989; Sodek et
al., 1990), harmonised in the Global Soil Hydraulic Properties database (Gupta et
al., 2022a).

This study evaluates six published products against that archive, propagates each
to an agronomically decisive derived quantity, and reports accuracy, dispersion
and discrimination separately. The aim is not to rank the products. It is to
determine whether the criterion under which such products are normally accepted
is sufficient to establish that they are useful.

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
is required because *D*<sub>1</sub> integrates over the whole profile, so a
single loamy layer within the drained column would govern the result.

### 2.2. Products evaluated and their learners

Six products were queried at the coordinate and depth interval of every measured
horizon and converted to canonical units (Table 1). They fall into three groups
by how the prediction is produced.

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

**Not learned.** gSSURGO (Soil Survey Staff, n.d.) supplies expert-delineated map
unit components. It provides no van Genuchten parameters, and its curve was
solved here from satiated water content together with water contents at 33 and
1500 kPa. No measurement constrains that curve between saturation and 336 cm,
which is the interval that determines *D*<sub>1</sub>. It serves as a non-learned
comparison rather than as a competitor.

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
product against the measurements at the same horizons. Because that leaves open
whether differences among products reflect their populations, all cross-product
comparisons are repeated on the 78 profiles for which every product supplies a
complete parameter set after screening (Supplementary Table S6).

### 2.3. Propagation to an agronomic target

For a profile of layers with parameters (α<sub>j</sub>, *n*<sub>j</sub>,
θ<sub>r,j</sub>, θ<sub>s,j</sub>) and a water table at depth *d*, the water
content at height *y* above the datum under hydrostatic equilibrium is θ
evaluated at suction *h* = *d* − *y*, using the parameters of the layer
containing *y*. The drained volume is

$$V(d)=\int_{0}^{d}\left[\theta_{s}(y)-\theta\!\left(y,\;h=d-y\right)\right]\mathrm{d}y$$

This is the hydrostatic, drained-to-equilibrium definition used by field-scale
drainage models (Skaggs, 1980) and treated analytically for layered profiles by
Xiao et al. (2022). Because suction above a hydrostatic water table equals height
above it, an error in the retention curve appears directly as an error in depth.
It was evaluated on a 1 cm grid to 150 cm, with water contents following the
Mualem constraint *m* = 1 − 1/*n* (Mualem, 1976; van Genuchten, 1980).

The evaluated target is

$$D_{1}=\min\{d:\;V(d)\ge 1\ \mathrm{cm}\}$$

the water-table depth at which the profile has released 1 cm of water. It
converts a retention error into a consequence expressed in centimetres of
water-table position, which is the quantity a drainage designer, an irrigation
scheduler and a runoff model each require. The relation is an equilibrium
construct and therefore an upper bound on what a falling water table releases in
finite time (Duke, 1972; Nachabe, 2002). Because the identical construct is
applied to measurements and predictions, the comparison is unaffected.

Two properties of *D*<sub>1</sub> must be carried through the interpretation. It
is a near-surface statistic: with a median value of 31.7 cm, the integral is
governed by the wettest part of the curve in the upper profile, and the layered
propagation is faithful but does not make the result a statement about the whole
retention curve. And the measurements begin at 3.5 cm suction, so the measured
drained volume is referenced to the water content at that head while each product
integrates from its own θ<sub>s</sub> at zero suction. Each product is therefore
computed twice, once on its own reference and once clamped to its own water
content at 3.5 cm. The two differ by 2.8 cm of median *D*<sub>1</sub> for POLARIS
and 2.2 cm for gSSURGO, and by less than 0.1 cm for the ROSETTA-based arms,
because the size of the difference is set by how much a product drains between 0
and 3.5 cm suction. Accuracy is reported on the clamped reference, with the
alternative in parentheses.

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

### 2.5. Evaluation of accuracy, dispersion and discrimination

**Parameter screening.** Before any integration, each product's parameters were
screened against physical bounds: α between 10<sup>-4</sup> and 0.5
cm<sup>-1</sup>, *n* > 1, θ<sub>s</sub> > θ<sub>r</sub>, and θ<sub>s</sub> within
a possible porosity. The bounds were set on physical grounds rather than tuned to
the outcome. The screen removes 70 divergent gSSURGO fits, reaching
α = 4.09 × 10<sup>10</sup> cm<sup>-1</sup>, and 1,154 Schaap et al. nodata
sentinels, which carry *n* exactly 1 and which the accompanying status field
reports as valid. An inadmissible parameter set does not produce a large error in
*D*<sub>1</sub>; it produces an arbitrary one. Counts are in Supplementary
Table S1.

For each product the following are computed across profiles.

**Accuracy.** The difference between median predicted and median observed
*D*<sub>1</sub> on that product's own profiles.

**Dispersion.** The ratios of predicted to observed standard deviation and
interquartile range. Because a standard deviation is a second moment and can be
carried by a few extreme values, each ratio is also reported after discarding the
extreme 5% at each end.

**Discrimination.** Spearman rank correlation and the ordinary least squares
slope of predicted on observed. The correlation addresses whether a product
orders the profiles correctly, which is independent of whether it spreads them
correctly.

**Utility against a constant.** Debiased Nash-Sutcliffe efficiency, computed
after removing each product's mean offset, so that it answers one question: does
the product carry more information than predicting the population mean at every
site? Zero means it does not.

Intervals are 2,000 bootstrap resamples. For quantities reported at a single
target the resampling unit is the profile. For the family of targets in Section
3.6 it is the **mapped soil component**, because many profiles share one, and the
band is **simultaneous**: the deviation at each target is standardised by its own
bootstrap standard error, the maximum over targets is taken within each
replicate, and the 95th percentile of that maximum supplies a common multiplier.
The band then covers the whole curve with 95% probability rather than each point
separately. The 579 profiles fall in 153 components, with a median of 2 profiles
each and the largest holding 3.3% of the sample; the resulting multipliers are
2.32 to 2.44 against the 1.96 a pointwise normal interval would use.

**Recalibration, tested rather than argued.** The ceiling above is derived under
affine recalibration with non-negative slope, and a reader may object that the
restriction is a property of the parameterisation rather than of the repairs
available to a user. We therefore also fit the recalibration empirically and
without that restriction: ten folds formed by mapped component, so no component
appears in both training and test, a free-slope affine model of observation on
prediction fitted on the training folds, and the pooled out-of-fold predictions
scored. This is the strongest repair a user could apply, and it concedes the
objection in advance.

**The three criteria are linked, and the link sets a ceiling.** This is not a new
result and we use it as a diagnostic rather than claim it. Murphy (1988)
decomposed mean-square-error skill scores into terms in the correlation, the
conditional bias and the unconditional bias, and Gupta et al. (2009) gave the
corresponding decomposition of the Nash-Sutcliffe criterion into correlation,
variability and bias components, later recast by Kling et al. (2012) as the
efficiency that carries their names. Specialising the Gupta et al. decomposition
to a prediction from which the mean offset has been removed leaves

$$\mathrm{NSE}_{\mathrm{db}} = 2\alpha r - \alpha^{2},
\qquad \alpha = s_{p}/s_{o},$$

where *r* is the Pearson correlation. Dispersion and discrimination therefore
determine utility jointly, and neither is free to vary once the other is fixed.
Differentiating gives a maximum at α = *r* of value *r*², which is Murphy's
result that the squared correlation bounds the skill attainable once conditional
bias is removed. The class of recalibrations considered here is affine with
non-negative slope, so α cannot be negative, and for *r* < 0 the maximum over
admissible α is instead at α = 0 with value 0. Under that restriction the
attainable ceiling is

$$\mathrm{NSE}_{\mathrm{db}}^{\max} = r^{2}\ \text{if } r \ge 0,
\qquad 0\ \text{if } r < 0 .$$

No choice of dispersion within that class rescues a product whose correlation
with the observations is zero or negative: where *r* < 0 the best available
prediction is the population mean itself, emitting no variation at all. The
algebra is not ours. What we add is its application: the ceiling has not to our
knowledge been reported per product for gridded soil hydraulic surfaces, and it
separates a product that recalibration could repair from one it could not.

The same algebra supplies a calibration reference. For the population-optimal
squared-error predictor *f*\*(*X*) = E[*Y*|*X*], the tower property gives
Cov(*f*\*, *Y*) = Var(*f*\*), so *r* = *s*<sub>*f*\*</sub>/*s*<sub>*Y*</sub> = α.
A conditional-mean predictor satisfies α = *r*. That is a calibration condition
rather than a guarantee for a fitted model evaluated out of sample, so α − *r* is
reported as a diagnostic: a positive value means the product emits dispersion its
covariates do not justify. Here *r* and α are Pearson-scale quantities; the
Spearman coefficient reported under discrimination is the ordering statistic and
the two are never substituted for one another.

**The role of the in-domain benchmark.** A near-zero correlation would follow
trivially if observed *D*<sub>1</sub> were dominated by measurement noise, since
that would attenuate every association. Two lines of evidence exclude this. The
reliability of observed *D*<sub>1</sub>, estimated directly by resampling
measured-minus-fitted residuals through the same integrator, is 0.89, so
disattenuation moves the external correlations by less than 0.01. And CoGTF
reaches a rank correlation of 0.72 on the same observations through the same
integrator, which bounds what is attainable on this population. Because its
Florida layers lie inside its training data, that bound establishes only that an
ordered prediction is possible here. It does not validate CoGTF.

### 2.6. Software and reproducibility

All computation is in R (R Core Team, 2025). Every derived quantity, the script
producing it, and a record of the population, filters, sampling unit and interval
attaching to each reported number are deposited with the article.

## 3. Results

### 3.1. Errors in near-saturated retention are systematic and product-specific

Fig. 2 shows the median difference between each product and the measurements at
the ten standardised heads over the 4,077 layers at 85% sand or more. The
measurements fall steeply between 30 and 60 cm, from a median water content of
0.339 to 0.187 cm<sup>3</sup> cm<sup>-3</sup>, which is the interval a shallow
water table traverses.

No product is uniformly biased and the pattern differs by product. POLARIS and
gSSURGO are too dry through the steep interval, by 0.088 and 0.080
cm<sup>3</sup> cm<sup>-3</sup> at 30 cm, and too wet beyond it, by 0.033 and
0.044 at 100 cm, so their sign reverses near 60 cm. That combination is
characteristic of a curve whose air-entry region is placed at too low a suction
and whose slope is too shallow: the product drains water the soil still holds,
then retains water the soil has released. ROSETTA 3 and SOLUS100 with ROSETTA 3
are too dry throughout, most severely at 30 to 45 cm. Schaap et al. are too wet
throughout, most at 80 to 100 cm. The two arms sharing the ROSETTA 3 network
differ from each other by up to 0.032 cm<sup>3</sup> cm<sup>-3</sup>, which is
the effect of substituting machine-learned particle size fractions and bulk
density for measured ones.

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
(Fig. 3). The displacement is common to all six, including the in-domain
benchmark, and is in the same direction in every case. This is what a covariate
set blind to illuvial organic matter and aluminium would be expected to produce
at the one horizon where the omission is visible.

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

Within each product, signed net horizon error predicts the sign of the
*D*<sub>1</sub> error across profiles, with Spearman correlations of 0.50 to 0.68
for the five external products, all *p* < 10<sup>-4</sup>. Mean absolute horizon
error is a much weaker predictor of the absolute *D*<sub>1</sub> error, at 0.07
to 0.33.

Attributing each product's excess release to depth bands at each profile's own
observed *D*<sub>1</sub> (Table 2) locates the discrepancy. At the depth where
the measurements have released 1.0 cm, POLARIS has already released 3.9 cm more,
gSSURGO 2.4, SOLUS100 with ROSETTA 3 1.9 and ROSETTA 3 1.4, while Schaap et al.
and CoGTF are close to the measurements. Two constraints apply. The values are
the contribution of the 0 to 30 cm interval, and a residual remains wherever
*D*<sub>1</sub> exceeds 30 cm. The 320 profiles used are by construction those
with later observed release, so the table describes them and is not transferred
to the 259 excluded.

A whole-profile mean absolute error over a fixed depth therefore misrepresents
the size of the problem, because it averages over intervals that had not yet
contributed anything before the operational threshold was reached.

### 3.4. Accuracy is achieved; dispersion and discrimination are not

Fig. 1 places accuracy against discrimination, and the two are unrelated. The
median error spans 18 cm across the six products while the rank correlation does
not move from zero for any of the five under test. Table 3 gives the four
criteria in full.

**On accuracy**, ROSETTA 3 reproduces the observed median *D*<sub>1</sub> to
within 2.5 cm on its 555 paired profiles, CoGTF to 0.7 cm and SOLUS100 with
ROSETTA 3 to 3.4 cm. POLARIS is 13.8 cm too shallow and gSSURGO 7.1 cm. By the
criterion under which such products are normally accepted, two of them pass.

**On dispersion**, none does. Trimmed standard-deviation ratios are 0.08 for
ROSETTA 3, 0.10 for SOLUS100 with ROSETTA 3, 0.12 for POLARIS, 0.27 for gSSURGO
and 0.55 for Schaap et al. On the 555 profiles where the measurement and ROSETTA
3 are both defined, the paired 1st to 99th percentile spans are 42.0 cm measured
against 4.2 cm predicted, so 98% of those profiles receive a predicted release
depth inside a 4.2 cm window. ROSETTA 3 returns 43 distinct values of
*D*<sub>1</sub> across those profiles, with 41% receiving one of five values,
whereas the measurements take 283 distinct values with 5% in the five commonest.
We report this discretisation as observed and do not attribute it to a mechanism.

gSSURGO shows why a standard deviation alone misleads. Its untrimmed ratio of
1.00 would suggest it reproduces the observed variability exactly. Its
interquartile ratio is 0.19 and its trimmed ratio 0.27, and its percentile span
is 77.5 cm against 41.0 cm measured on the same profiles. It has a compressed body and heavy
tails, not a reproduced distribution.

**On discrimination**, no external product carries usable information (Fig. 4).
Spearman rank correlations are 0.03 for POLARIS (95% CI −0.06 to 0.11), 0.06 for
ROSETTA 3 (−0.02 to 0.14), 0.00 for SOLUS100 with ROSETTA 3 (−0.09 to 0.10) and
−0.02 for Schaap et al. (−0.16 to 0.11). gSSURGO is −0.29 (−0.40 to −0.17), a
weak but statistically detectable inverse association. Fitted slopes are 0.01 or
smaller in absolute value for the four, and −0.14 for gSSURGO.

**On whether the product beats a constant**, none does. Debiased Nash-Sutcliffe
efficiency is −0.00 for ROSETTA 3, −0.02 for SOLUS100 with ROSETTA 3, −0.03 for
POLARIS, −0.31 for Schaap et al. and −1.22 for gSSURGO. Zero means the product is
worth exactly as much as predicting the population mean at every site. ROSETTA 3
sits at zero to two decimal places. This is the most direct statement the data
support and it depends on no dispersion ratio.

The identity of Section 2.5 reproduces every efficiency in Table 3 to within
1.6 × 10<sup>-15</sup>, so the three criteria can be read jointly rather than
separately. The attainable ceiling is 0.0015 for ROSETTA 3, 0.0004 for
POLARIS, 0.0002 for Schaap et al., and zero for SOLUS100 with ROSETTA 3 and for
gSSURGO, whose Pearson correlations are negative. Within the class of affine
recalibrations with non-negative slope, rescaling the spread of any of these
products could not raise its efficiency above those values.

Two products already sit at their ceiling. ROSETTA 3 achieves −0.002 against a
ceiling of 0.0015, and the benchmark achieves 0.510 against 0.512. Their
dispersion ratios are close to their correlations, at 0.096 against 0.039 and
0.759 against 0.716, which is the calibration condition a conditional-mean
predictor satisfies. ROSETTA 3 is therefore not miscalibrated: its narrow output
is the correct response to covariates that carry almost no information about the
target, and the problem is the ceiling, not the calibration.

The remaining products fall below their own ceilings because they emit dispersion
their correlations do not justify. The excess α − *r* is 0.55 for Schaap et al.,
1.00 for gSSURGO, 0.18 for POLARIS and 0.14 for SOLUS100 with ROSETTA 3, and
their efficiencies are correspondingly worse, from −0.02 to −1.22. Wider output
is not better output when the additional variation is uncorrelated with the
target.

The in-domain benchmark reaches a rank correlation of 0.72 (0.67 to 0.77) with a
trimmed dispersion ratio of 0.70 and an efficiency of +0.51 on the same
observations. The target admits an ordered, well-dispersed prediction.

All quantities in Table 3 are on the like-for-like saturation reference, with the
measurement and every product referenced to 3.5 cm suction. The values on each
product's own reference are in Supplementary Table S4; no conclusion differs
between them.

### 3.5. The result is not produced by the population restriction

The evaluated population is defined by texture, and particle size fractions are
the only input the three texture-driven arms receive. A reader may reasonably ask
whether the compression is manufactured by evaluating a texture-only predictor
inside a nearly constant texture class. Three tests separate the explanations,
reported in full in Supplementary Tables S3 to S5.

First, a sweep across 19 filter settings (Fig. 5). CoGTF, which predicts from
environmental covariates rather than particle size, holds a trimmed dispersion
ratio between 0.71 and 0.74 at every setting including no filter at all, while
ROSETTA 3 falls from 0.35 with no filter to 0.05 at the strictest. The
mechanism is conceded: a texture-only prediction does narrow as the textural
range narrows. What the sweep establishes is that this is a property of the
covariate set, since a product not driven by texture is unaffected by the same
restriction.

Second, relaxing the filter buys spread but not skill. On all 992 profiles
ROSETTA 3's trimmed dispersion ratio rises from 0.07 to 0.35 and its predicted
span from 3.7 to 43.0 cm, while its root-mean-square error rises from 9.6 to
12.8 cm and its efficiency against a constant falls from −0.00 to −0.08.

Third, the pooled rank correlation that de-restriction appears to recover is a
between-stratum artefact. Observed median *D*<sub>1</sub> is 31.7 cm inside the
eligible stratum and 37.5 cm outside it (Wilcoxon *p* = 1.1 × 10<sup>-15</sup>),
so pooling two populations differing in both predictor and outcome manufactures
association. ROSETTA 3's pooled Spearman of 0.20 falls to 0.08 on demeaning
within stratum, to 0.01 within sand decile, and to −0.07 on partialling out
profile sand. CoGTF holds 0.72, 0.71, 0.73 and 0.72 under the identical
operations. Within each stratum taken separately, ROSETTA 3 gives 0.06 and 0.05.

### 3.6. The result is a property of the target as much as of the products

*D*<sub>1</sub> is one level set of *V*(*d*), so reporting only *D*<sub>1</sub>
discards the relation and keeps a single crossing. We therefore repeated the
evaluation on the drained volume itself at water-table depths of 30, 60, 90 and
120 cm, which spans the range over which drains are set, using the same profiles,
the same screen and the same reference (Fig. 6, Supplementary Table S7).

The rank correlations rise with depth for three of the six products. For ROSETTA
3 the Spearman coefficient is 0.06 at *D*<sub>1</sub>, 0.03 at *V*(30), 0.33 at
*V*(60), 0.41 at *V*(90) and 0.51 at *V*(120); for SOLUS100 with ROSETTA 3 it
rises from 0.00 to 0.31, and for gSSURGO from −0.29 to 0.21. Under a
component-clustered simultaneous band the rise separates *D*<sub>1</sub> from
*V*(120) for those three only. For POLARIS, Schaap et al. and the benchmark the
bands overlap, so no change with target is established for them. Two further
qualifications attach immediately. Part of the
rise is the target's own variance growing, from a standard deviation of 0.95 cm
at *V*(30) to 6.12 cm at *V*(120), which is why the standard deviation and
root-mean-square error are reported beside every correlation. And the cumulative
targets inherit their skill entirely from the deep increments: over
non-overlapping intervals ROSETTA 3 gives 0.03 for 0 to 30 cm, 0.37 for 30 to 60,
0.37 for 60 to 90 and 0.55 for 90 to 120 cm. In the upper 30 cm, where
trafficability and seedling survival are decided, there is no skill at any target.

The interpretation is settled by a control rather than asserted. Partialling out
depth-weighted measured sand and clay over 0 to 120 cm, together with maximum
measured depth, collapses the Pearson correlation of ROSETTA 3 at *V*(120) from
0.498 to 0.008, and of SOLUS100 with ROSETTA 3 from 0.302 to −0.010. The
in-domain benchmark is essentially unaffected, moving from 0.739 to 0.709. At the
same time the ceiling set by measured texture alone rises from *r* = 0.160 at
*D*<sub>1</sub> to *r* = 0.514 at *V*(120).

The products therefore do not improve with depth. The target becomes resolvable
from texture with depth, and each texture-driven product delivers that textural
component and nothing else at every target: ROSETTA 3 captures 24% of the
texture ceiling at *D*<sub>1</sub> and 97% of it at *V*(120).

Cross-validated recalibration confirms this without relying on the algebra of
Section 2.5. Fitting a free-slope affine recalibration out of fold, at
*D*<sub>1</sub> no external product reaches zero: the best is ROSETTA 3 at
−0.006, and the benchmark reaches +0.502. gSSURGO illustrates the gap between
what recalibration can attain in principle and what it attains honestly, at
+0.012 in sample against −0.420 out of fold. At *V*(120) the picture changes, and
we report it rather than suppress it: a recalibrated ROSETTA 3 reaches +0.233 and
SOLUS100 with ROSETTA 3 +0.071, so at that target a user could extract usable
skill from these products by fitting a local correction. The texture control
identifies what that skill is. It is the measured-texture component, which is
also available from a particle-size measurement at the site. The claim of this
paper is not that these products fail at one arbitrary threshold. It is that
their between-site information is the textural information their covariates
already contain, which is why the benchmark, predicting from environmental
covariates, is the only product whose skill survives the control at any target.

## 4. Discussion

### 4.1. What separates the products is the covariate set, not the learner

The compression is not a consequence of machine learning as such, and the data
exclude that explanation directly. CoGTF is also a squared-error tree ensemble,
and it holds a trimmed dispersion ratio of 0.72 and a rank correlation of 0.72 on
the identical profiles at every one of the 19 population definitions tested. If
squared-error training or ensemble averaging were sufficient to produce the
collapse, it would appear there too.

A second argument holds the learner exactly fixed. Three of the six arms are the
same ROSETTA 3 network and differ only in what is fed to it: measured particle
size fractions, SOLUS100 predictions of particle size and bulk density, or the
SoilGrids+ maps of Ramcharan et al. (2018). Their retention biases differ by up
to 0.032 cm<sup>3</sup> cm<sup>-3</sup> and their trimmed dispersion ratios by a
factor of seven, from 0.07 to 0.51. One network, three covariate sets, three
outcomes. This comparison is immune to the objection that the in-domain benchmark
is evaluated in sample, because no benchmark enters it.

The soil physics explains why the covariates are weak here. Measured bulk density
is finite in 0 of 6,008 records, so the standalone ROSETTA arm ran in its
particle-size-only configuration. Section 3.2 shows that every product,
including the benchmark, misplaces the Bh horizon in the same direction, which is
what a covariate set blind to illuvial organic matter and aluminium would
produce. A prediction cannot carry more between-site information than its inputs
contain.

The identity also addresses a natural objection, that the products are merely
poorly calibrated and could be repaired by rescaling. At *D*<sub>1</sub> they
could not. The ceiling for the five products under test lies between 0 and
0.0015, and two of them already sit at it. Because that ceiling is derived under
non-negative slope, we also tested the repair empirically with a free slope and
out of fold, and no external product reached zero. The argument therefore does
not rest on the restriction. A product whose covariates carry no information about the
target cannot be rescaled into one that does, and the two products emitting the
widest output are the furthest below their own ceilings precisely because that
output is uncorrelated with the target.

The consequence for evaluation practice is the point of the paper. A mean or
root-mean-square error criterion does not penalise a collapsed prediction; it
rewards it. ROSETTA 3 is the clean demonstration: a median error of 2.5 cm on a
quantity whose measured values span 42.0 cm on the same profiles would be
reported as a good result in any conventional validation, while its rank
correlation with those measurements is 0.06 and its efficiency against a constant
is −0.00.

### 4.2. Consequences for agricultural decision support

The three criteria correspond to three different uses.

A product accurate in the regional mean supports a regional statement, such as a
water balance aggregated over a county. A product that also reproduces dispersion
supports a distributional statement, such as the fraction of a region expected to
drain within a given depth. Only a product that preserves ordering supports a
site-specific decision.

That third use is what these products are usually consulted for. Drain spacing
and depth are chosen for a field, not for a region. An irrigation scheduler
decides which block to water first. A trafficability assessment ranks parcels
after rain. Each requires knowing that this site differs from that one, and for
the products evaluated here that information is absent: they return effectively
the same release depth for every field in the population. A conventional
validation would not have revealed it, because the statistic reported is the one
a collapsed prediction optimises.

The practical recommendation is not to abandon these products. It is to use them
for the statements their evaluated properties support, and to treat a
site-specific allocation derived from them as no better informed than one derived
from the regional mean.

### 4.3. A minimal addition to the evaluation protocol

Three statistics, none costly, would have exposed the failure in every case
reported here, and all can be computed from the same held-out set already used
for the error statistic.

1. **A dispersion ratio computed with robust statistics**, either after trimming
   the extreme 5% at each end or as a ratio of interquartile ranges. The
   untrimmed ratio alone is not sufficient: gSSURGO's is 1.05 while its trimmed
   ratio is 0.37.
2. **A rank correlation** between predicted and observed values, which answers
   directly whether the product can order sites.
3. **An efficiency against a constant prediction of the mean**, which answers
   whether the product carries any information at all.

These are diagnostics and not objectives. Optimising a model to raise a
dispersion ratio, by rescaling or by conditional simulation of a compressed
surface, will lower its efficiency, and a product tuned to any one of the three
would misrepresent the other two. The percentile span is the least stable of the
quantities reported here and should accompany rather than replace them.

### 4.4. Limitations

**The reference is laboratory retention, not field behaviour.** Determinations on
small or repacked cores are known to misstate near-saturated behaviour in
structured field soils (Fatichi et al., 2020; Lehmann et al., 2020). The
comparison is internally consistent, since the identical construct is applied to
products and measurements, but *D*<sub>1</sub> as computed is an equilibrium
quantity and describes the drying branch only; hysteresis and the wetting branch
are outside its scope.

**No field validation was performed and none is claimed.** Whether the
displacement reported here moves an observed water table requires sites with
known drain spacing and depth. The state monitoring network was screened and 2 of
68 candidate wells met the geometric and land-cover criteria, none on a Spodosol.

**The Bh contrast carries a depth confound.** The Bh horizon lies below its
paired E by construction, so horizon identity and depth are not separable in this
design, and sampling disturbance may differ systematically between a loose
eluvial horizon and a coherent illuvial one.

**The reference is largely unresolvable by soil class.** The intraclass
correlation of observed *D*<sub>1</sub> by mapped soil series is 0.16, while the
same labels resolve profile sand content at 0.59. Only 13% of the within-series
variance is measurement error, so the variation is real pedon-to-pedon behaviour,
but a series label does not capture it and map unit impurity contributes. This
does not weaken the comparison: stripping within-series variation from both sides
leaves a between-series dispersion ratio of 0.13 for ROSETTA 3.

**Two products carry extraction defects that had to be screened.** Both are
described in Section 2.5 and quantified in Supplementary Table S1. The gSSURGO
result should be read as a property of a curve solved from three anchors, none of
which lies in the interval that determines *D*<sub>1</sub>.

**The 1 cm threshold is a convention.** It is the order of a single drainage
event in these soils, but no agronomic criterion fixes it, and Section 3.6 shows
that conclusions stated for *D*<sub>1</sub> alone do not transfer unchanged to
other targets. Every claim in this paper is therefore either stated for
*D*<sub>1</sub> explicitly or reported across the target family.

**The evaluation covers six products and one physiographic setting.** Whether
these learners discriminate better for other soil properties or at coarser
aggregation is untested. What is established is that aggregate
accuracy did not imply discrimination here, which is sufficient to show that the
two must be evaluated separately.

## 5. Conclusions

Six published soil hydraulic products, five of them machine-learning models, were
evaluated against 6,008 measured Florida water-retention curves and propagated to
the water-table depth releasing 1 cm of water on 579 sandy profiles.

Errors in near-saturated retention were systematic and specific to each product,
robust to the textural threshold and to the class boundary. Every product placed
the Bh horizon drier than the E horizon immediately above it, in 68 to 89% of
profiles, which became a larger absolute error only in the products already
biased dry.

At the profile scale the criteria separated. Two products reproduced the observed
median release depth to within 3.4 cm. None preserved the observed dispersion,
with trimmed standard-deviation ratios from 0.07 to 0.51; none preserved the
ordering among profiles, with rank correlations from −0.29 to 0.06; and none beat
a constant prediction of the population mean, with efficiencies from −1.22 to
−0.00. Because the debiased efficiency is 2α*r* − α² in the dispersion ratio α
and the correlation *r* (Murphy, 1988; Gupta et al., 2009), the largest
efficiency any affine rescaling could attain lies between 0 and 0.0015, and two
of them already sit at that ceiling.

The result is a property of the target as much as of the products. Evaluated on
the drained volume at 30 to 120 cm rather than at a single crossing, rank
correlations rise to 0.51 for ROSETTA 3, but partialling out measured texture
collapses that correlation to 0.01 while leaving the in-domain benchmark at 0.71.
The target becomes texture-resolvable with depth; the products deliver the
textural component and nothing beyond it at any target, and none has skill in the
upper 30 cm. Out-of-fold recalibration lifts no external product above zero at
*D*<sub>1</sub>, so the conclusion at that target does not depend on the algebraic
ceiling; at *V*(120) a recalibrated ROSETTA 3 reaches 0.23, which the texture
control identifies as the particle-size component.

The failure is a property of the covariate set and not of the learner. Three arms
share one neural network and differ only in what is fed to it, and their
dispersion ratios differ by a factor of seven. An in-domain benchmark predicting
from environmental covariates held a dispersion ratio of 0.71 to 0.74 and a rank
correlation of 0.72 across all 19 population definitions tested.

Accuracy, dispersion and discrimination are separable properties of a learned
spatial product. The products evaluated here possess the first and lack the other
two, and the evaluation practice that accepted them could not have detected the
difference. Where such products inform site-specific agricultural decisions, a
robust dispersion ratio, a rank correlation and an efficiency against a constant
should be reported alongside any error statistic.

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
analysis, Table S6 the profiles common to all six products, Table S7 the target family with its texture control
and simultaneous band, and Table S8 the cross-validated recalibration. Product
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

Gupta, H.V., Kling, H., Yilmaz, K.K., Martinez, G.F., 2009. Decomposition of the
mean squared error and NSE performance criteria: implications for improving
hydrological modelling. J. Hydrol. 377, 80–91.

Hernandez, T., Nachabe, M., Ross, M., Obeysekera, J., 2003. Modeling runoff from
variable source areas in humid, shallow water table environments. J. Am. Water
Resour. Assoc. 39, 75–85.

Lehmann, P., Bickel, S., Wei, Z., Or, D., 2020. Physical constraints for improved
soil hydraulic parameter estimation by pedotransfer functions. Water Resour. Res.
56, e2019WR025963.

Kling, H., Fuchs, M., Paulin, M., 2012. Runoff conditions in the upper Danube
basin under an ensemble of climate change scenarios. J. Hydrol. 424–425,
264–277.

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

## Highlights

- Six soil hydraulic products tested against 6,008 measured Florida retention curves.
- A neural network reproduced the regional median release depth to 2.5 cm.
- The same product placed 98% of profiles within 4.2 cm, against 42.0 cm measured.
- None beat a constant prediction: debiased Nash-Sutcliffe from -1.22 to -0.00.
- Three arms share one network; their dispersion ratios differ sevenfold.

---

## Figure captions

**Fig. 1.** Accuracy against discrimination for *D*<sub>1</sub>, the water-table
depth releasing 1 cm of water, over the eligible profiles. Symbols are the median
error on the like-for-like saturation reference and the Spearman rank correlation
with the observations; bars are 95% bootstrap intervals over profiles. Accuracy
spans 18 cm across the six products while discrimination does not move from zero
for any of the five under test. Only the in-domain benchmark lies outside the
shaded region, in which a product returns effectively the same depth for every
field.

**Fig. 2.** Water retention and prediction bias over the 4,077 measured layers
containing at least 85% sand. (a) Median measured water content against matric
suction on a logarithmic abscissa, heavy black with open symbols, with the median
prediction of each product. (b) Median difference, prediction minus measurement,
at each of the ten standardised heads. The shaded band marks 3.5 to 60 cm, the
interval traversed by a shallow water table. Positive values indicate the
prediction is too wet. POLARIS and gSSURGO reverse sign near 60 cm, which is
characteristic of a curve whose air-entry region is placed at too low a suction.

**Fig. 3.** Within-profile comparison of the spodic Bh horizon against the
eluvial E horizon directly above it. Each arrow runs from the median bias at E to
the median bias at Bh for the same product, and the percentage is the share of
paired profiles in which the arrow points down. Every arrow points down. For the
four products biased dry the displacement compounds into a larger absolute error;
for Schaap et al. and CoGTF, biased wet, the same displacement moves the estimate
toward the measurement, which is why direction and magnitude must be reported
separately.

**Fig. 4.** Predicted against observed *D*<sub>1</sub>, one panel per product,
over all eligible profiles for which that product supplies complete parameters
after screening. Axes are equal, the solid line is 1:1 and the dashed line is the
ordinary least squares fit. Marginal densities show the observed distribution
along the abscissa in grey and the predicted distribution along the ordinate in
the product colour. The asymmetry between them is the compression of predicted
variance. CoGTF is framed separately as an in-domain benchmark.

**Fig. 5.** Trimmed dispersion ratio against the sand threshold defining the
evaluated population, across the filter sweep. A texture-driven prediction
narrows as the textural range narrows, which is the mechanism the sweep concedes.
What it establishes is that this is a property of the covariate set: the
benchmark predicting from environmental covariates is unaffected by the same
restriction, holding 0.71 to 0.74 at every setting including no filter at all.

**Fig. 6.** Rank correlation with the observations for the drained volume taken
at four water-table depths, (a) as computed and (b) after partialling out
depth-weighted measured sand and clay over 0 to 120 cm together with maximum
measured depth. The shaded band is where a correlation cannot order sites. In (a)
the texture-driven products rise with depth; in (b) they return to the band,
while the in-domain benchmark is unaffected. The products do not improve with
depth. The target becomes resolvable from texture with depth, and each
texture-driven product carries that component and nothing else.

**Graphical abstract.** Distribution of *D*<sub>1</sub> across the profiles where
the measurement and the ROSETTA 3 neural network are both defined. The measured
distribution spans 42.0 cm between the 1st and 99th percentiles; the predicted
distribution spans 3.7 cm. The median error is 2.5 cm, the rank correlation 0.06
and the efficiency against a constant prediction of the mean −0.00, so
conventional accuracy metrics are satisfied while no site-level information is
carried. Both distributions are on the like-for-like saturation reference.

---

## Tables

**Table 1.** The six evaluated products, the learner producing each, its inputs,
native resolution, and the number of eligible profiles for which it supplies a
complete parameter set for every layer before screening.

| Product | Learner | Inputs | Resolution | Profiles |
|---|---|---|---|---|
| POLARIS | Random forest (DSMART-HPC) | environmental covariates, SSURGO | 30 m | 578 |
| ROSETTA 3 | Neural network, 1,000 bootstrap replicas | measured sand, silt, clay (R3H2) | point | 555 |
| CoGTF <sup>a</sup> | Random forest | environmental covariates, global | 1 km | 554 |
| SOLUS100 + ROSETTA 3 | Tree ensemble feeding a neural network | covariates to particle size and bulk density, then R3H3 | 100 m | 459 |
| gSSURGO | Not learned | expert-delineated map unit components | polygon | 310 |
| Schaap et al. (2024) | Neural network on machine-learned maps | SoilGrids+ property maps (R3H3) | 100 m, 7 depths | 229 |

<sup>a</sup> In-domain benchmark, not a product under test: the Florida
observations lie inside its training data. Counts after screening are in
Supplementary Table S1 and in Table 3.

**Table 2.** Excess water released (cm) by each product at each profile's own
observed *D*<sub>1</sub>, attributed to the depth band it came from. Means over
the 320 eligible profiles whose observed *D*<sub>1</sub> reaches 30 cm, so the
bands sum to the total exactly. This is the contribution of the 0 to 30 cm
interval, not a decomposition of the whole profile.

| Product | 0 to 10 cm | 10 to 20 cm | 20 to 30 cm | Total | Profiles |
|---|---|---|---|---|---|
| POLARIS | 1.487 | 1.479 | 0.983 | 3.949 | 320 |
| gSSURGO | 0.867 | 0.920 | 0.625 | 2.413 | 175 |
| SOLUS100 + ROSETTA 3 | 1.100 | 0.633 | 0.160 | 1.892 | 255 |
| ROSETTA 3 | 0.761 | 0.476 | 0.130 | 1.367 | 314 |
| CoGTF <sup>a</sup> | 0.197 | 0.108 | −0.009 | 0.295 | 312 |
| Schaap et al. | 0.057 | 0.136 | 0.041 | 0.234 | 158 |

<sup>a</sup> In-domain benchmark.

**Table 3.** The four evaluation criteria for *D*<sub>1</sub> across eligible
profiles, after parameter screening. **Every column is computed on the
like-for-like saturation reference**, with the measurement and each product
referenced to 3.5 cm suction; the corresponding values on each product's own
reference are in Supplementary Table S4. Intervals are 95% bootstrap over
profiles, 2,000 replicates. dbNSE, debiased
Nash-Sutcliffe efficiency against a constant prediction of the population mean;
zero means the product is worth exactly as much as that constant.

| Product | *n* | Accuracy: median error (cm) | Dispersion: trimmed SD ratio | Discrimination: Spearman ρ (95% CI) | dbNSE | Ceiling |
|---|---|---|---|---|---|---|
| POLARIS | 574 | −13.8 | 0.12 | 0.03 (−0.05, 0.11) | −0.03 | 0.0004 |
| gSSURGO | 290 | −7.1 | 0.27 | **−0.29 (−0.40, −0.18)** | **−1.22** | 0 |
| ROSETTA 3 | 555 | **−2.5** | **0.08** | 0.06 (−0.02, 0.14) | **−0.00** | **0.0015** |
| SOLUS100 + ROSETTA 3 | 459 | −3.4 | 0.10 | 0.00 (−0.09, 0.10) | −0.02 | 0 |
| Schaap et al. | 229 | +4.4 | 0.55 | −0.02 (−0.16, 0.11) | −0.31 | 0.0002 |
| CoGTF <sup>a</sup> | 554 | +0.7 | 0.70 | **0.72 (0.67, 0.77)** | **+0.51** | **0.5123** |

Measured *D*<sub>1</sub> has a median of 31.7 cm and a 1st to 99th percentile
span of 41.6 cm over the 579 eligible profiles. Bold marks the two rank
correlations distinguishable from zero, the ROSETTA 3 combination of
best-but-one accuracy with worst dispersion, and the efficiencies. The ceiling is the largest debiased efficiency attainable by an affine rescaling
of the product's dispersion with non-negative slope, equal to *r*² where the
Pearson correlation *r* is non-negative and to zero where it is negative, in
which case it is attained by predicting the population mean everywhere (Murphy,
1988). ROSETTA 3 and CoGTF already sit at their ceilings, within 0.003 and 0.002;
the other four fall below theirs because they emit dispersion their correlations
do not justify. Untrimmed
standard-deviation and interquartile ratios are in Supplementary Table S4.
<sup>a</sup> In-domain benchmark, not a product under test.
