# Estimated soil hydraulic properties misplace the depth at which cemented spodic horizons release water

**H. R. Machado¹\*, G. Golmohammadi¹**

¹ Range Cattle Research and Education Center, Department of Soil, Water, and
Ecosystem Sciences, University of Florida/IFAS, 3401 Experiment Station Rd,
Ona, FL 33865, USA

\* Correspondence: *[address]*

*Prepared for* Vadose Zone Journal. *Structure follows Schaap et al. (2024,*
*VZJ* 23(6):e20377).

---

## Abstract

Estimated soil hydraulic properties are now available for whole continents, and
their published evaluations report agreement in water content at fixed pressure
heads. That framing cannot distinguish an estimate that holds the right amount of
water from one that releases it at the wrong depth, and the second failure mode
is the one that matters where a water table sits inside the rooting zone. We
compared six published products — POLARIS, gSSURGO, ROSETTA 3, SOLUS100 with
ROSETTA 3, CoGTF, and the 100-m contiguous-United States maps of Schaap et al.
(2024) — against 589 laboratory-measured van Genuchten curves from cemented
spodic (Bh) horizons in 294 Florida Spodosol profiles. Saturated water content
was reproduced to within 0.036 cm³ cm⁻³ by every product. The air-entry scale
1/α was not: a measured median of 44.9 cm against 11.6 cm for POLARIS and 13.8 cm
for gSSURGO. We propagated the parameters through the layered hydrostatic
drained-volume relation *V*(*d*) and the drainable porosity profile
*S*<sub>y</sub>(*d*) = d*V*/d*d*, and partitioned the squared error orthogonally
into amplitude, depth displacement and irreducible shape by fitting
*V*<sub>p</sub>(*d*) ≈ *c* *V*<sub>m</sub>(*d*/λ). Depth displacement accounted
for 0.23 to 0.49 of the error in *S*<sub>y</sub>(*d*) and irreducible shape for
0.08 to 0.24. Expressed operationally, the water table must fall a median 30.9 cm
to release 1 cm of water; POLARIS predicts 14.7 cm and gSSURGO 22.5 cm. In
*V*(*d*) the displacement is largely hidden, because integration over depth
smooths it: amplitude then accounts for 0.69 to 0.88 of the error. Evaluations
conducted on integral quantities or on water content at fixed heads will
therefore not detect this failure, and the products' concordance shortfall is a
precision rather than an accuracy failure, with every product under-dispersed
relative to the measurements.

**Keywords:** soil water retention; pedotransfer functions; Spodosol; spodic
horizon; drainable porosity; specific yield

## Plain Language Summary

Computer maps now estimate how much water soils hold and how easily water drains
out of them, across whole countries. These maps are usually judged by whether
they get the *amount* of water right. In Florida's flatwoods, a hard, dark,
cemented layer sits part-way down the soil profile, and the water table often
rises into the top 30 cm of soil. What matters there is not only how much water
the soil holds but *how far the water table has to drop* before the soil starts
giving water up. We compared six published maps against 589 laboratory
measurements from these cemented layers. All six got the total amount of water
about right. Most of them got the depth wrong. Measurements say the water table
must fall about 31 cm to release 1 cm of water; one widely used map says 15 cm.
The error is largely a shift along the depth axis rather than a wrong amount, and
it disappears if you only look at cumulative totals — which is how these maps are
normally checked.

## Core Ideas

- Six soil hydraulic products reproduce saturated water content in cemented
  spodic horizons.
- The air-entry scale is misplaced by up to a factor of four in the same
  horizons.
- Error in the drainable porosity profile is largely a displacement along the
  depth axis.
- The water table must fall twice as far as POLARIS predicts to release 1 cm of
  water.
- Integrating over depth hides the displacement, so integral evaluations cannot
  detect it.

## Abbreviations

**CCC**, Lin's concordance correlation coefficient; **CoGTF**, covariate-based
geotransfer function; **GSHP**, Global Soil Hydraulic Properties database;
**IQR**, interquartile range; **NCSS**, National Cooperative Soil Survey;
**PTF**, pedotransfer function; **SOLUS100**, Soil Landscapes of the United
States 100-m; **VG**, van Genuchten.

---

## 1 INTRODUCTION

Soil water retention and hydraulic conductivity are required by every model that
routes water through the unsaturated zone, and they are expensive to measure.
Pedotransfer functions (PTFs) fill the gap by predicting hydraulic parameters
from properties that are cheap and widely mapped — particle-size distribution,
bulk density, organic carbon (Van Looy et al., 2017; Weber et al., 2024). The
last decade has moved PTFs from point predictors to continuous products: POLARIS
supplies van Genuchten (VG) parameters over the contiguous United States at 30 m
(Chaney et al., 2019); ROSETTA 3 supplies them from texture and bulk density
(Zhang & Schaap, 2017); SOLUS100 supplies the property maps that a PTF can be
applied to; CoGTF derives them globally from remote-sensing covariates (Gupta et
al., 2022b); and Schaap et al. (2024) map them for the contiguous United States
at 100 m and seven depths.

How these products are evaluated has not moved with them. Performance is almost
always summarised by goodness-of-fit statistics on individual parameters, or on
water content at a few fixed pressure heads. Weber et al. (2024) name this as a
limitation of the field: performance is judged by "a limited number of general
goodness-of-fit metrics (e.g. R², RMSE) of individual soil parameters", which
leaves performance "opaque". The concern is not abstract. Lehmann et al. (2020)
showed that ROSETTA 3 parameters pass conventional fit statistics while a derived
integral quantity — the characteristic length of stage-1 evaporation, which
depends directly on 1/α — is physically unrealistic over roughly 30% of global
land, and they responded by constraining α during fitting. Zakizadeh Abkenar and
Rasoulzadeh (2019) reached a parallel conclusion for drainage: a PTF "might be
accurate enough for estimating soil hydraulic properties, but was not able to
simulate the soil profile drainage process". Accuracy on a parameter and
usefulness in a function are different questions.

There is a second, older distinction in soil physics that bears directly on
this. The VG parameters do not play equivalent roles. In the framework of
Haverkamp et al. (2005) and of the BEST characterisation method (Lassabatère et
al., 2006), θ<sub>s</sub> and θ<sub>r</sub> are **scale** parameters on the
water-content axis, α is a **scale** parameter on the pressure-head axis, and
*n* (with *m* and λ) are the **shape** parameters. The distinction carries a
prediction: BEST is built on the premise that shape parameters are
texture-dependent and therefore accessible to a PTF, whereas scale parameters are
structure-dependent and must be obtained from a field measurement. Haverkamp et
al. (2005), fitting 1121 curves from UNSODA and GRIZZLY, independently found
θ<sub>s</sub> to be "a robust fitting parameter regardless of parameterization".
If those premises hold, a texture-driven product should recover shape and miss
scale — and the scale it misses on the head axis relocates the curve rather than
resizing it.

Where a water table sits inside the rooting zone, that relocation is the
consequence that matters. Florida flatwoods Spodosols carry a cemented spodic
(Bh) horizon in which illuvial organic matter and aluminium have bridged the sand
grains, and a water table perches above it. The USDA-NRCS forage suitability
group for these soils places the seasonal high water table 0 to 30 cm below the
surface in wet periods. In that band the quantity that governs trafficability,
root aeration and drainage design is not the total water held but the **drainable
porosity**, *S*<sub>y</sub>(*d*) — the water released per unit fall of the water
table, which is the slope of the drainage-volume relation that field-scale
drainage models ingest (Skaggs, 1980). Cementation is a structural property. No
term in a function of sand, silt, clay and bulk density can express it.

This is also the point at which the drainage-modelling literature has repeatedly
found soil input detail not to matter, and it is worth being precise about the
conditions under which it did not. Workman and Skaggs (1994) drove measured and
estimated θ(*h*) and *K*(*h*) through DRAINMOD and PREFLO and concluded that "the
ability to simulate soil-water storage and movement ... was more a function of
input data accuracy than the model"; deviations in annual evapotranspiration and
drainage reached about ±100 mm on ±450 mm baselines for a clay loam and a sandy
clay loam, but were small for their sand, where "the high saturated hydraulic
conductivity ... [meant] most of the rainfall was predicted to infiltrate for all
data sets". Borin et al. (2000) ran DRAINMOD with three levels of soil input
detail against five years of water-table and outflow records and found the
minimal input sufficient — while stating that "the soil profile was quite
homogeneous in the first layers", that their conclusion holds "at least in soils
where the profile is homogeneous", and that "if the model has to be used for
soils with heterogeneous profile, a better description ... could be suggested".
Salazar et al. (2008) found ROSETTA conductivity equivalent to measured "in
coarse-textured soils". Diab et al. (2025) perturbed the soil water
characteristic by ±30% in water content **at all pressure heads** and found it
the least influential of ten DRAINMOD-urban parameters. That perturbation is
purely multiplicative; Workman and Skaggs had already objected to the design,
noting of the two studies preceding theirs that sensitivity "was investigated by
altering the magnitude of the *K*(*h*) values while maintaining the original
shape of the relationship. Thus, the sensitivity to the shape ... was not
studied."

A cemented spodic horizon is simultaneously coarse-textured, which is where these
nulls were established, and vertically heterogeneous with a low-conductivity
layer inside it, which is the case their authors set aside. This paper asks a
property-level question in that setting, without a simulation:

1. Do published products reproduce the VG parameters of measured spodic horizons,
   and which parameters do they miss?
2. When the parameters are propagated to the layered drained-volume relation, is
   the resulting error an error of amount, of depth, or of form?
3. Does the answer survive integration over depth — that is, would a conventional
   integral evaluation detect it?

## 2 MATERIALS AND METHODS

### 2.1 Measured soil hydraulic data

Measured VG parameters were taken from the Florida block of the Global Soil
Hydraulic Properties database (GSHP; Gupta et al., 2022a), which compiles
laboratory-determined water retention measurements with curves fitted per sample.
The Florida records originate in University of Florida soil characterization
work carried out over several decades; GSHP assembled and harmonised them, and
the measurements substantially predate that compilation. Retention curves are
laboratory determinations: GSHP carries `ksat_lab` and `ksat_field` as separate
fields, and all Florida conductivity values are in the former.

Spodic horizons were identified from USDA horizon designations by the presence of
the *h* suffix on a master B horizon. Of the Florida block, **589 spodic horizons
in 294 profiles** carried a complete VG parameter set (α, *n*, θ<sub>r</sub>,
θ<sub>s</sub>) together with at least one further measured horizon in the same
profile, which is the minimum for a layered relation. These span the peninsula
and panhandle (−87.02° to −80.09° E, 26.00° to 30.66° N). The spodic horizon
begins at a median 76 cm (IQR 53–119 cm) and is a median 16 cm thick. Texture is
uniform and sandy: median 92.5% sand (IQR 89.9–94.9), 3.8% silt, 3.3% clay.
Neither organic carbon nor bulk density is reported for any of the 589 horizons.

**Two properties of this reference set must be carried through the
interpretation.** First, the laboratory procedure behind each curve is not
recoverable: the `method` field is `unknown` for all Florida records. Second, and
following the precedent of Schaap et al. (2024), who state that their own
verification "is potentially biased because Ramcharan et al. (2017) assimilated
NCSS data into their SG+ maps", the same circularity applies here and more
strongly: **all 589 spodic horizons are flagged as belonging to the GSHP training
block, which is 39.6% of that database.** Any product trained on GSHP is
therefore being evaluated partly against its own training data, and agreement
measures memorisation as well as skill. The direction of that bias is
conservative for the conclusions below, which are about failure.

### 2.2 Estimated soil hydraulic products

Six products were evaluated (Table 1). Each was queried at the coordinate and
depth interval of every measured horizon and returned to canonical units (α in
cm⁻¹, *n* dimensionless, water contents in cm³ cm⁻³).

**POLARIS** (Chaney et al., 2019), 30 m, log₁₀-transformed VG parameters with
α in cm⁻¹. **gSSURGO** via Soil Data Access, which supplies no VG parameters and
was fitted to its water contents at 33 and 1500 kPa together with satiated water
content. **ROSETTA 3** (Zhang & Schaap, 2017) through the handbook60.org API
v3, applied to measured sand, silt and clay. **SOLUS100 + ROSETTA 3**, the same
PTF applied to SOLUS100 texture and bulk density maps. **CoGTF** (Gupta et al.,
2022b), 1 km, which stores log₁₀(*n*). **Schaap et al. (2024)**, 100 m and seven
depths, the R3H3 member of ROSETTA 3 applied to the SoilGrids+ property maps of
Ramcharan et al. (2018).

Two limitations of the product side are stated here rather than in the
discussion. The ROSETTA 3 API returns a model code indicating which input
combination was used, and this was not retained in the archived extraction, so we
cannot report the distribution of R3H1–R3H5 members; following Schaap et al.
(2024), who name R3H3 explicitly, this should be recorded in any repetition.
And the number of horizons for which a product supplies a complete parameter set
varies (Table 1): 292 profiles for POLARIS down to 110 for Schaap et al.
Comparisons are therefore made per product against the measurements at the same
horizons, never across products at different horizons.

### 2.3 Drained volume and drainable porosity

For a profile of layers with parameters (α<sub>j</sub>, *n*<sub>j</sub>,
θ<sub>r,j</sub>, θ<sub>s,j</sub>) and a water table at depth *d*, the water
content above the water table under hydrostatic equilibrium is θ(*y*) evaluated
at suction *h* = *d* − *y*, using the parameters of the layer containing depth
*y*. The drained volume is

$$V(d)=\int_{0}^{d}\left[\theta_{s}(y)-\theta\!\left(y,\;h=d-y\right)\right]\mathrm{d}y ,$$

which is the relation DRAINMOD and its derivatives take as a soil input, and
whose slope is the drainable porosity (Skaggs, 1980),

$$S_{y}(d)=\frac{\mathrm{d}V}{\mathrm{d}d}.$$

Both were evaluated on a 1-cm grid to 150 cm. Depths outside the measured layers
extend the nearest layer, which is a stated convention rather than an
interpolation. Water contents use the Mualem constraint *m* = 1 − 1/*n*
(Mualem, 1976; van Genuchten, 1980).

### 2.4 Orthogonal decomposition of the error

Let *V*<sub>m</sub> and *V*<sub>p</sub> be the measured and product relations on
the same depth grid. Fitting a single amplitude factor by projection,
*c* = ⟨*V*<sub>p</sub>, *V*<sub>m</sub>⟩ / ⟨*V*<sub>m</sub>, *V*<sub>m</sub>⟩,
gives a residual orthogonal to *V*<sub>m</sub> and hence the exact identity

$$\lVert V_{p}-V_{m}\rVert^{2}=\lVert V_{p}-cV_{m}\rVert^{2}+(c-1)^{2}\lVert V_{m}\rVert^{2},$$

so squared amplitude and residual add. A ±30% multiplicative perturbation of θ at
all heads, as in Diab et al. (2025), is exactly (*c* − 1)² = 0.09 with zero
residual.

Because an error in α is a scaling of the pressure-head axis, it appears in
*V*(*d*) and *S*<sub>y</sub>(*d*) as a relocation along the depth axis, which no
amplitude factor can absorb. We therefore refit over the two-parameter family

$$V_{p}(d)\;\approx\;c\,V_{m}\!\left(d/\lambda\right),$$

with λ searched over 0.05 to 20 on a 241-point logarithmic grid and *c* solved
analytically at each λ, and partition the squared error three ways:

- **amplitude**, (*c* − 1)², removable by vertical rescaling;
- **depth displacement**, the part of the amplitude-only residual that the
  horizontal factor λ removes;
- **irreducible shape**, what neither removes.

λ < 1 means the product releases the same volume at a shallower water table.
This is the diagnostic form of relaxed similar-media scaling (Miller & Miller,
1956; Warrick et al., 1977); Kosugi and Hopmans (1998) supply the theoretical
basis for reading the post-scaling residual as a shape mismatch, since scaling
succeeds only when shape is common. The partition is not proposed as a new
metric.

Shares are computed per profile, where they sum to unity by construction, and
then averaged, with 95% intervals from 2000 bootstrap resamples of profiles.

### 2.5 Release depth

To express the result without reference to a decomposition, we report
*d*(*V* = *V*₀), the water-table depth at which the profile has released
*V*₀ ∈ {1, 2, 5} cm of water, obtained by inverting *V*(*d*). Products were
compared with measurements by paired Wilcoxon signed-rank tests on the same
profiles.

### 2.6 Agreement statistics

Following the recommendation of Schaap et al. (2024) that a mean error "can be
deceptive if systematic errors are correlated with soil variables and trend from
positive to negative", we do not rely on a bias statistic alone. We report Lin's
concordance correlation coefficient for *S*<sub>y</sub> at the spodic horizon
midpoint depth, decomposed as ρ<sub>c</sub> = *r* · *C*<sub>b</sub>, where *r* is
the Pearson correlation (precision) and *C*<sub>b</sub> the bias correction
(accuracy), with *C*<sub>b</sub> = 2/(*v* + 1/*v* + *u*²), scale shift
*v* = *s*₁/*s*₂ and location shift *u* = (*m*₁ − *m*₂)/√(*s*₁*s*₂). This
separates a product that is offset from one that is under-dispersed, which a
single agreement number cannot.

All computation is in R. Code and derived data are cited under Data Availability.

## 3 RESULTS AND DISCUSSION

### 3.1 Saturated water content is reproduced; the air-entry scale is not

Table 2 gives medians and interquartile ranges for the four VG parameters over
the measured spodic horizons and each product at the same horizons.

θ<sub>s</sub> is close to correct in all six. The measured median is
0.401 cm³ cm⁻³ (IQR 0.369–0.438) and the products span 0.364 to 0.428, that is
within 0.036 cm³ cm⁻³. The departures are statistically detectable on 584 paired
horizons but small: the largest, POLARIS at 0.428, is a 7% overestimate. This
reproduces at the horizon scale what Haverkamp et al. (2005) found across two
international databases, and it is the expected behaviour of a scale parameter on
the water-content axis, which is bounded by porosity and therefore constrained by
texture and bulk density.

The air-entry scale is a different matter. Measured 1/α has a median of 44.9 cm
(IQR 32.6–66.3). POLARIS gives 11.6 cm (11.0–11.9) and gSSURGO 13.8 cm
(7.5–21.3) — factors of 3.9 and 3.3. ROSETTA 3 gives 32.2 cm and SOLUS100 +
ROSETTA 3 gives 28.0 cm, both about a third too shallow. Only CoGTF (47.2 cm) and
Schaap et al. (49.2 cm) fall inside the measured interquartile range.
Figure 1b shows the distributions; two features are worth noting beyond the
medians. First, POLARIS's interquartile range spans 0.9 cm, against 33.7 cm in
the measurements: the product is nearly constant where the soil is not. Second,
gSSURGO's spread is wide but centred low, which is the behaviour of a
class-assigned representative value rather than a prediction.

The shape parameter *n* is missed in both directions — 1.48 (gSSURGO) and 1.56
(POLARIS) against a measured 1.80, but 2.70 (ROSETTA 3) and 3.78 (SOLUS100 +
ROSETTA 3) — with no product inside the measured interquartile range except
Schaap et al. (1.73). This is not the clean pattern BEST would predict, and we
return to it in Section 3.7.

Figure 1a shows the consequence at the median parameter set: the products' curves
release water over a lower and narrower suction range than the measurements, and
the divergence is largest between about 20 and 200 cm of suction — the range a
perched water table occupies.

### 3.2 Propagated to the profile, the products drain too shallow

Figure 2 shows *S*<sub>y</sub>(*d*) and *V*(*d*) for a representative profile
(A/E/Eg/Bh1/Bh2/Bw/Eg/Btg1/Btg2/Cg, spodic 46–61 cm), with the 0–30 cm seasonal
high water-table band shaded.

The divergence is concentrated exactly in that band. At a water-table depth of
20 cm the measured drainable porosity is 0.050 cm³ cm⁻³ and POLARIS gives
0.165 cm³ cm⁻³, a factor of 3.3. In cumulative terms, at 30 cm the measured
profile has released 1.02 cm of water and POLARIS 3.72 cm. Read the other way,
which is the way a drainage design reads it, the water table must fall to 30 cm
for the measured profile to release 1 cm, and POLARIS puts that at 15 cm.

Two products bracket the rest. CoGTF and Schaap et al., the two whose 1/α fell
inside the measured range, track the measured curve closely; POLARIS is the
extreme.

### 3.3 The error is a displacement along the depth axis

Figure 3 and Table 3 give the three-way partition for *S*<sub>y</sub>(*d*).
Depth displacement is the largest component for POLARIS at 0.49 (95% CI
0.47–0.52) and is between 0.36 and 0.41 for ROSETTA 3, SOLUS100 + ROSETTA 3 and
CoGTF, and 0.38 for gSSURGO. Amplitude accounts for 0.30 to 0.42 in those five,
and irreducible shape for 0.19 to 0.24. Schaap et al. is the exception, with
0.69 amplitude and 0.23 displacement.

The fitted λ names the direction. POLARIS and gSSURGO give a median λ of 0.27:
the product reproduces the measured relation only if the depth axis is compressed
by a factor near four, which is another way of stating the 1/α result. ROSETTA 3
(0.84), SOLUS100 + ROSETTA 3 (0.80), Schaap et al. (0.94) and CoGTF (1.05) sit
nearer unity.

The practical reading is that a perturbation experiment which rescales the
retention curve — the design of Diab et al. (2025), whose ±30% is amplitude 0.09
and displacement 0 on this partition — cannot reach between a quarter and a half
of the error the products actually make. That criticism is not new: it is Workman
and Skaggs's (1994) objection, restated with the components measured.

### 3.4 The result in operational units

Table 4 gives the depth the water table must fall to release 1, 2 and 5 cm of
water. Measured medians are 30.9, 41.0 and 59.1 cm. POLARIS gives 14.7, 21.1 and
35.6 cm; gSSURGO 22.5, 31.7 and 51.9 cm; ROSETTA 3 29.3, 36.2 and 50.4 cm;
SOLUS100 + ROSETTA 3 28.2, 34.1 and 46.4 cm; Schaap et al. 35.1, 46.6 and
70.6 cm. All differ from the measurements at *p* < 0.001 by paired Wilcoxon test,
except CoGTF, which is indistinguishable at 1 and 2 cm (32.4 and 41.8 cm) and
differs slightly at 5 cm.

Figure 4 makes a further point that the medians conceal. Plotted against the
measured value profile by profile, POLARIS forms a nearly horizontal band: it
predicts about 15 cm whether the measured value is 15 cm or 60 cm. The products
are not merely offset; they do not follow the soil.

### 3.5 The concordance shortfall is a precision failure

Table 5 and Figure 5 give Lin's concordance for *S*<sub>y</sub> at the spodic
midpoint and its decomposition. Concordance ranges from 0.21 (POLARIS) to 0.63
(CoGTF). The decomposition is more informative than the total. Precision *r* is
0.37 to 0.69 and is the binding constraint in every case; accuracy
*C*<sub>b</sub> is 0.58 to 0.92. And the scale shift *v* exceeds unity for all
six products, from 1.40 (CoGTF) to 2.82 (POLARIS): **the measurements are
between 1.4 and 2.8 times more variable than any product's predictions.**
Systematic under-dispersion, not bias, is the dominant defect. A mean error would
have shown the opposite for products whose location shift *u* changes sign
(gSSURGO +0.41, ROSETTA 3 −0.40), which is precisely the deception Schaap et al.
(2024) warn about.

CoGTF's comparatively strong performance requires the caveat that it is trained
on GSHP, of which the Florida block is 39.6%, so its evaluation here is
substantially in-sample.

### 3.6 Integration over depth hides the displacement

The same partition applied to *V*(*d*) rather than *S*<sub>y</sub>(*d*) gives
amplitude 0.69 to 0.88, displacement 0.11 to 0.28, and irreducible shape 0.01 to
0.03 (Table 3). Integrating the drainable porosity profile smooths the
displacement into a change of amount.

This is the methodological finding of the paper, and it explains why the failure
has not been reported. An evaluation conducted on cumulative drained volume, on
plant-available water, or on water content at 33 and 1500 kPa is an evaluation of
an integral, and will return "amount is slightly wrong" for an error that is in
fact "depth is badly wrong". Lehmann et al. (2020) reached the same structural
conclusion for evaporation by examining a derived length rather than a fitted
parameter. The remedy is not a better fit statistic but a differentiated
quantity: report the slope, not only the integral.

### 3.7 Where the shape-versus-scale expectation held, and where it did not

The BEST premise (Lassabatère et al., 2006) — shape texture-dependent and
predictable, scale structure-dependent and requiring measurement — is confirmed
in its most consequential part and complicated in another.

Confirmed: θ<sub>s</sub>, a scale parameter that is bounded by porosity, is
recovered; α, the scale parameter on the head axis and the one that carries the
structural signature of cementation, is not, and it is the dominant error
component once propagated. Cementation of sand grains by illuvial organic matter
and sesquioxides removes the coarse pore fraction that would otherwise drain at
low suction, and no argument of sand, silt, clay and bulk density can express
that.

Complicated: *n* is also missed, and in inconsistent directions across products
(1.48 to 3.78 against a measured 1.80), so shape is not simply "predictable
here". Two candidate explanations are available from the data and neither can be
resolved without new measurements. Products that apply ROSETTA 3 to a texture map
inherit whatever *n* that PTF assigns to a near-uniform fine sand, and a
cemented fine sand and a loose one are texturally indistinguishable. Separately,
α and *n* are strongly correlated in VG fitting and individually weakly
identified, so a comparison parameter by parameter is not conclusive on its own —
which is the reason the substantive result here is reported on the propagated
curve rather than on the parameters.

It is also worth noting that this soil is opposite in sign to the structural
effect that Fatichi et al. (2020) concluded was "relatively minor" for retention
at continental scale. Theirs is macropore gain from aggregation and biological
activity; this is coarse-pore loss by cementation. The two need not behave alike,
and the present result is not evidence against theirs.

### 3.8 Limitations

**The reference is laboratory determinations of unrecorded method** on cores from
a cemented horizon, a material that is difficult to sample without disturbance.
The measured 1/α of 44.9 cm implies an air-entry suction consistent with a
substantial loss of coarse porosity, which is the expected direction for
cementation, but a systematic sampling artefact in the same direction cannot be
excluded from these data alone. Field determination of retention in Bh horizons,
by tension infiltrometry or by inverse estimation from monitored water-table
recession, is the test we cannot perform here and the highest-value next
measurement.

**All 589 horizons are inside the GSHP training block.** Products trained on GSHP
are evaluated partly on their own training data. This biases the comparison in
favour of those products, so a failure observed under it is conservative; but it
prevents any claim about relative ranking among products.

**Bulk density and organic carbon are absent** from the measured records, so we
cannot test whether products that use them fail for want of them.

**Sample sizes differ by product** (Table 1), from 292 to 110 profiles, because
products differ in coverage and completeness. Every comparison is paired within
product.

**The λ family is one choice among several.** A single horizontal factor is the
relaxed similar-media form; a depth-dependent warp would fit better and mean
less. That the fitted λ reproduces the independently measured 1/α ratio for
POLARIS and gSSURGO (0.27 against a ratio of 1/3.9) is evidence the family is
capturing the intended feature, not fitting noise.

**Nothing here is a simulation.** Whether a displacement of this size changes a
predicted water table in a drainage or land-surface model is a separate question,
posed with a pre-registered design and an explicit null in the companion work.

## 4 SUMMARY AND CONCLUSIONS

Six published soil hydraulic products were evaluated against 589 laboratory
measured van Genuchten curves from cemented spodic horizons in 294 Florida
Spodosol profiles, at the property level and without simulation.

1. **Saturated water content is reproduced** to within 0.036 cm³ cm⁻³ by every
   product.
2. **The air-entry scale is not.** Measured 1/α has a median of 44.9 cm against
   11.6 cm for POLARIS and 13.8 cm for gSSURGO. Only CoGTF and Schaap et al.
   (2024) fall inside the measured interquartile range.
3. **Propagated to the drainable porosity profile, the error is largely a
   displacement along the depth axis**, 0.23 to 0.49 of the squared error, with
   irreducible shape 0.08 to 0.24. The fitted horizontal factor is 0.27 for
   POLARIS and gSSURGO.
4. **In operational terms the water table must fall a median 30.9 cm to release
   1 cm of water; POLARIS predicts 14.7 cm.** Plotted profile by profile, the
   products do not track the soil: POLARIS predicts about 15 cm across the whole
   measured range.
5. **Integration over depth hides it.** On cumulative drained volume, amplitude
   accounts for 0.69 to 0.88 of the error and displacement falls to 0.11 to 0.28.
   Evaluations conducted on integral quantities cannot detect this failure.
6. **The concordance shortfall is a precision failure.** Every product is
   under-dispersed relative to the measurements, by factors of 1.4 to 2.8.

The practical recommendation is narrow and testable: where a water table occupies
the rooting zone, evaluate an estimated retention curve on the **differentiated**
quantity that governs water-table movement, and report the depth at which release
begins, not only the amount released. Where the controlling process is structural
rather than textural, a texture-driven estimate should be expected to place that
depth wrongly, and it does.

---

## Author Contributions

**H. R. Machado:** Conceptualization; data curation; formal analysis;
investigation; methodology; software; visualization; writing—original draft;
writing—review and editing. **G. Golmohammadi:** Conceptualization; funding
acquisition; project administration; resources; supervision; writing—review and
editing.

## Acknowledgments

*[To be completed. Follow the per-author funding attribution used by Schaap et
al. (2024) rather than a lumped statement. Florida Cattle Enhancement Board
support to be acknowledged where applicable.]*

## Conflict of Interest

The authors declare no conflict of interest.

## Data Availability Statement

All analysis code is in R and is available at *[repository URL]*. The measured
soil hydraulic data are the Florida block of GSHP (Gupta et al., 2022a) and are
publicly archived by those authors. Derived quantities — the layered drained
volume and drainable porosity profiles, the error partition, and the release
depths, for every profile and product — are archived at *[DOI]*. Product
extractions rely on POLARIS, gSSURGO via Soil Data Access, the handbook60.org
ROSETTA 3 API, SOLUS100, CoGTF and the maps of Schaap et al. (2024); the access
routes are documented in the code.

---

## Tables

**Table 1.** The six estimated soil hydraulic products, their native resolution,
what they supply, and the number of stratified spodic profiles for which each
supplies a complete parameter set for every layer.

| Product | Resolution | VG parameters | Profiles |
|---|---|---|---|
| POLARIS (Chaney et al., 2019) | 30 m | all four, log₁₀(α), log₁₀(*n*) | 292 |
| CoGTF (Gupta et al., 2022b) | 1 km | all four, log₁₀(*n*) | 282 |
| ROSETTA 3 (Zhang & Schaap, 2017) | point PTF | all four | 277 |
| SOLUS100 + ROSETTA 3 | 100 m | all four | 228 |
| gSSURGO (Soil Data Access) | map unit | none; fitted from θ(33), θ(1500), θ<sub>sat</sub> | 150 |
| Schaap et al. (2024) | 100 m, 7 depths | all four, R3H3 on SoilGrids+ | 110 |

**Table 2.** van Genuchten parameters of measured spodic horizons and of each
product at the same horizons. Median (interquartile range). Significance from
paired Wilcoxon signed-rank tests against the measurements: \*\*\* *p* < 0.001,
\*\* *p* < 0.01, \* *p* < 0.05, ns not significant.

| Source | α (cm⁻¹) | 1/α (cm) | *n* (–) | θ<sub>s</sub> (cm³ cm⁻³) |
|---|---|---|---|---|
| **Measured** (*n* = 584) | 0.0223 (0.0151–0.0307) | **44.9 (32.6–66.3)** | 1.800 (1.456–2.528) | 0.401 (0.369–0.438) |
| POLARIS | 0.0862 (0.0837–0.0906)\*\*\* | **11.6 (11.0–11.9)** | 1.560 (1.536–1.578)\*\*\* | 0.428 (0.419–0.438)\*\*\* |
| gSSURGO | 0.0726 (0.0469–0.1342)\*\*\* | **13.8 (7.5–21.3)** | 1.479 (1.382–1.586)\*\*\* | 0.390 (0.380–0.390)\*\*\* |
| ROSETTA 3 | 0.0310 (0.0291–0.0328)\*\*\* | 32.2 (30.5–34.4) | 2.697 (2.313–3.126)\*\*\* | 0.366 (0.364–0.368)\*\*\* |
| SOLUS100 + ROSETTA 3 | 0.0358 (0.0333–0.0377)\*\*\* | 28.0 (26.5–30.0) | 3.781 (3.183–4.436)\*\*\* | 0.364 (0.355–0.375)\*\*\* |
| CoGTF | 0.0212 (0.0170–0.0256)\*\*\* | 47.2 (39.1–58.9) | 2.418 (2.170–2.710)\*\*\* | 0.395 (0.375–0.414)\*\*\* |
| Schaap et al. (2024) | 0.0203 (0.0172–0.0244)\* | 49.2 (41.0–58.2) | 1.727 (1.568–1.976)\*\*\* | 0.409 (0.394–0.423)\*\* |

**Table 3.** Orthogonal three-way partition of squared error, as shares of the
total. Shares are computed per profile, where they sum to unity, and then
averaged; 95% bootstrap intervals over profiles in parentheses. λ is the fitted
horizontal factor, median over profiles; λ < 1 means the product releases the
same volume at a shallower water table.

*Drainable porosity, S*<sub>y</sub>(*d*)

| Product | Amplitude | Depth displacement | Irreducible shape | λ |
|---|---|---|---|---|
| POLARIS | 0.30 (0.27–0.33) | **0.49 (0.47–0.52)** | 0.21 (0.19–0.23) | 0.27 |
| gSSURGO | 0.42 (0.37–0.48) | 0.38 (0.34–0.42) | 0.19 (0.17–0.22) | 0.27 |
| ROSETTA 3 | 0.34 (0.31–0.38) | 0.41 (0.38–0.45) | 0.24 (0.22–0.27) | 0.84 |
| SOLUS100 + ROSETTA 3 | 0.36 (0.33–0.40) | 0.41 (0.38–0.45) | 0.22 (0.19–0.25) | 0.80 |
| CoGTF | 0.39 (0.36–0.43) | 0.36 (0.33–0.40) | 0.24 (0.21–0.27) | 1.05 |
| Schaap et al. (2024) | 0.69 (0.63–0.75) | 0.23 (0.18–0.28) | 0.08 (0.05–0.10) | 0.94 |

*Drained volume, V*(*d*)

| Product | Amplitude | Depth displacement | Irreducible shape |
|---|---|---|---|
| POLARIS | **0.71 (0.68–0.74)** | 0.28 (0.25–0.31) | 0.01 (0.00–0.01) |
| gSSURGO | 0.73 (0.69–0.78) | 0.26 (0.22–0.30) | 0.01 (0.00–0.01) |
| ROSETTA 3 | 0.73 (0.69–0.76) | 0.24 (0.21–0.28) | 0.03 (0.02–0.04) |
| SOLUS100 + ROSETTA 3 | 0.77 (0.74–0.81) | 0.20 (0.17–0.23) | 0.03 (0.02–0.04) |
| CoGTF | 0.69 (0.65–0.73) | 0.27 (0.24–0.31) | 0.03 (0.02–0.04) |
| Schaap et al. (2024) | 0.88 (0.84–0.92) | 0.11 (0.08–0.15) | 0.01 (0.00–0.01) |

**Table 4.** Water-table depth (cm below surface) at which the profile has
released 1, 2 and 5 cm of water. Median with 95% bootstrap interval.
Significance from paired Wilcoxon signed-rank tests against the measurements at
the same profiles.

| Source | *d*(*V* = 1 cm) | *d*(*V* = 2 cm) | *d*(*V* = 5 cm) |
|---|---|---|---|
| **Measured** | **30.9** | **41.0** | **59.1** |
| POLARIS | 14.7 (14.7–14.8)\*\*\* | 21.1 (21.0–21.2)\*\*\* | 35.6 (35.4–35.8)\*\*\* |
| gSSURGO | 22.5 (21.5–22.9)\*\*\* | 31.7 (31.5–32.2)\*\*\* | 51.9 (51.3–52.3)\*\*\* |
| ROSETTA 3 | 29.3 (29.2–29.3)\*\*\* | 36.2 (36.1–36.4)\*\*\* | 50.4 (50.2–50.8)\*\*\* |
| SOLUS100 + ROSETTA 3 | 28.2 (28.0–28.3)\*\*\* | 34.1 (33.9–34.4)\*\*\* | 46.4 (46.1–46.8)\*\*\* |
| CoGTF | 32.4 (31.5–33.1) ns | 41.8 (41.0–42.8) ns | 60.4 (59.4–61.9)\* |
| Schaap et al. (2024) | 35.1 (34.0–35.9)\*\*\* | 46.6 (45.0–48.1)\*\*\* | 70.6 (67.7–73.7)\*\*\* |

**Table 5.** Lin's concordance for drainable porosity at the spodic horizon
midpoint, decomposed. *r* is precision, *C*<sub>b</sub> accuracy, *v* the scale
shift and *u* the location shift. *v* > 1 indicates the product is
under-dispersed relative to the measurements.

| Product | *n* | ρ<sub>c</sub> | *r* | *C*<sub>b</sub> | *v* | *u* |
|---|---|---|---|---|---|---|
| CoGTF | 282 | 0.629 | 0.686 | 0.917 | 1.399 | 0.257 |
| ROSETTA 3 | 277 | 0.484 | 0.629 | 0.770 | 1.922 | −0.395 |
| gSSURGO | 150 | 0.335 | 0.415 | 0.808 | 1.725 | 0.414 |
| Schaap et al. (2024) | 110 | 0.313 | 0.466 | 0.670 | 1.528 | 0.895 |
| SOLUS100 + ROSETTA 3 | 228 | 0.275 | 0.419 | 0.656 | 1.846 | −0.813 |
| POLARIS | 292 | 0.214 | 0.370 | 0.579 | 2.816 | −0.531 |

---

## Figure captions

**Figure 1.** (a) Water retention curves at the median van Genuchten parameter
set of the 584 measured spodic horizons and of each product at the same horizons.
The dotted vertical line and filled symbol mark the measured air-entry scale
1/α = 44.9 cm. (b) Distribution of 1/α over the same horizons; boxes give the
interquartile range and the median, whiskers 1.5 × IQR, outliers omitted; the
dotted horizontal line is the measured median. Note the logarithmic ordinate.

**Figure 2.** (a) Drainable porosity *S*<sub>y</sub>(*d*) and (b) drained volume
*V*(*d*) against water-table depth, for a representative profile
(A/E/Eg/Bh1/Bh2/Bw/Eg/Btg1/Btg2/Cg). The grey band is the seasonal high
water-table range for these soils, 0–30 cm; the dashed rectangle is the spodic
horizon, 46–61 cm. In (b) the vertical dotted line and double-headed arrow mark
the water-table depth at which 1 cm of water has been released, measured against
POLARIS. Profiles were computed to 150 cm and are truncated at 100 cm for
legibility.

**Figure 3.** Orthogonal three-way partition of squared error in
*S*<sub>y</sub>(*d*), as shares of the total. Shares are computed per profile,
where they sum to unity, and averaged over profiles. Horizontal bars give the
95% bootstrap interval on the depth-displacement share.

**Figure 4.** Predicted against measured water-table depth at which (a) 1 cm,
(b) 2 cm and (c) 5 cm of water has been released. Small symbols are individual
profiles; large symbols are per-product medians. The line is 1:1. POLARIS forms
a nearly horizontal band, predicting a similar depth across the whole measured
range.

**Figure 5.** Predicted against measured drainable porosity at the spodic horizon
midpoint depth, by product. The line is 1:1. Inset statistics are Lin's
concordance ρ<sub>c</sub>, its precision component *r*, its accuracy component
*C*<sub>b</sub>, and the scale shift *v*; *v* > 1 in every panel indicates
systematic under-dispersion.

---

## References

*Verification status is recorded in the project reference file. Entries marked*
*† were not verified against a publisher record during drafting and must be*
*checked before submission.*

Askar, M. H., Ghane, E., Youssef, M. A., Shedekar, V. S., King, K. W., &
Bhattarai, R. (2024). Feasibility of predicting subsurface drainage discharge
with DRAINMOD parameterized by uncalibrated SSURGO soil properties and ROSETTA3.
*Journal of Natural Resources and Agricultural Ecosystems*, 2(2), 39–52.
https://doi.org/10.13031/jnrae.15735

Borin, M., Morari, F., Bonaiti, G., Paasch, M., & Skaggs, R. W. (2000). Analysis
of DRAINMOD performances with different detail of soil input data in the Veneto
region of Italy. *Agricultural Water Management*, 42(3), 259–272.

Chaney, N. W., Minasny, B., Herman, J. D., Nauman, T. W., Brungard, C. W.,
Morgan, C. L. S., McBratney, A. B., Wood, E. F., & Yimam, Y. (2019). POLARIS
soil properties: 30-m probabilistic maps of soil properties over the contiguous
United States. *Water Resources Research*, 55(4), 2916–2938. †

Diab, G., Brown, R. A., Hunt, W. F., & Hathaway, J. M. (2025). Drainmod-urban
for bioretention hydrology: A comprehensive sensitivity analysis. *Journal of
Hydrology*, 663, 134138. https://doi.org/10.1016/j.jhydrol.2025.134138

Fatichi, S., Or, D., Walko, R., Vereecken, H., Young, M. H., Ghezzehei, T. A.,
Hengl, T., Kollet, S., Agam, N., & Avissar, R. (2020). Soil structure is an
important omission in Earth System Models. *Nature Communications*, 11, 522. †

Gupta, S., Papritz, A., Lehmann, P., Hengl, T., Bonetti, S., & Or, D. (2022a).
Global soil hydraulic properties dataset based on legacy site observations and
robust parameterization. *Scientific Data*, 9, 444.
https://doi.org/10.1038/s41597-022-01481-5

Gupta, S., Papritz, A., Lehmann, P., Hengl, T., Bonetti, S., & Or, D. (2022b).
Global mapping of soil water characteristics parameters — fusing curated data
with machine learning and environmental covariates. *Remote Sensing*, 14(8),
1947. https://doi.org/10.3390/rs14081947

Gupta, S., Hengl, T., Lehmann, P., Bonetti, S., & Or, D. (2021). SoilKsatDB:
Global database of soil saturated hydraulic conductivity measurements for
geoscience applications. *Earth System Science Data*, 13(4), 1593–1612.
https://doi.org/10.5194/essd-13-1593-2021

Haverkamp, R., Leij, F. J., Fuentes, C., Sciortino, A., & Ross, P. J. (2005).
Soil water retention: I. Introduction of a shape index. *Soil Science Society of
America Journal*, 69(6), 1881–1890. https://doi.org/10.2136/sssaj2004.0225

Kosugi, K., & Hopmans, J. W. (1998). Scaling water retention curves for soils
with lognormal pore-size distribution. *Soil Science Society of America
Journal*, 62(6), 1496–1505. †

Lassabatère, L., Angulo-Jaramillo, R., Soria Ugalde, J. M., Cuenca, R., Braud,
I., & Haverkamp, R. (2006). Beerkan estimation of soil transfer parameters
through infiltration experiments — BEST. *Soil Science Society of America
Journal*, 70(2), 521–532. https://doi.org/10.2136/sssaj2005.0026

Lehmann, P., Bickel, S., Wei, Z., & Or, D. (2020). Physical constraints for
improved soil hydraulic parameter estimation by pedotransfer functions. *Water
Resources Research*, 56(4), e2019WR025963.

Lin, L. I.-K. (1989). A concordance correlation coefficient to evaluate
reproducibility. *Biometrics*, 45(1), 255–268. †

Miller, E. E., & Miller, R. D. (1956). Physical theory for capillary flow
phenomena. *Journal of Applied Physics*, 27(4), 324–332. †

Mualem, Y. (1976). A new model for predicting the hydraulic conductivity of
unsaturated porous media. *Water Resources Research*, 12(3), 513–522.

Ramcharan, A., Hengl, T., Nauman, T., Brungard, C., Waltman, S., Wills, S., &
Thompson, J. (2018). Soil property and class maps of the conterminous United
States at 100-meter spatial resolution. *Soil Science Society of America
Journal*, 82(1), 186–201. †

Salazar, O., Wesström, I., & Joel, A. (2008). Evaluation of DRAINMOD using
saturated hydraulic conductivity estimated by a pedotransfer function model.
*Agricultural Water Management*, 95(10), 1135–1143.

Schaap, M. G., Zhang, Y., & Rasmussen, C. (2024). Soil hydraulic property maps
for the contiguous United States at 100-m resolution and seven depths: Code
design and preliminary results. *Vadose Zone Journal*, 23(6), e20377.
https://doi.org/10.1002/vzj2.20377

Skaggs, R. W. (1980). *DRAINMOD reference report: Methods for design and
evaluation of drainage-water management systems for soils with high water
tables*. USDA-SCS South National Technical Center, Fort Worth, TX.

van Genuchten, M. Th. (1980). A closed-form equation for predicting the
hydraulic conductivity of unsaturated soils. *Soil Science Society of America
Journal*, 44(5), 892–898.

Van Looy, K., Bouma, J., Herbst, M., Koestel, J., Minasny, B., Mishra, U.,
Montzka, C., Nemes, A., Pachepsky, Y. A., Padarian, J., Schaap, M. G., Tóth, B.,
Verhoef, A., Vanderborght, J., van der Ploeg, M. J., Weihermüller, L.,
Zacharias, S., Zhang, Y., & Vereecken, H. (2017). Pedotransfer functions in Earth
system science: Challenges and perspectives. *Reviews of Geophysics*, 55(4),
1199–1256. †

Warrick, A. W., Mullen, G. J., & Nielsen, D. R. (1977). Scaling field-measured
soil hydraulic properties using a similar media concept. *Water Resources
Research*, 13(2), 355–362. †

Weber, T. K. D., Weihermüller, L., Nemes, A., Bechtold, M., Degré, A., Diamantopoulos,
E., Fatichi, S., Filipović, V., Gupta, S., Hohenbrink, T. L., Hirmas, D. R.,
Jackisch, C., de Jong van Lier, Q., Koestel, J., Lehmann, P., Marthews, T. R.,
Minasny, B., Pagel, H., van der Ploeg, M., ... Vereecken, H. (2024).
Hydro-pedotransfer functions: A roadmap for future development. *Hydrology and
Earth System Sciences*, 28(14), 3391–3433.
https://doi.org/10.5194/hess-28-3391-2024

Workman, S. R., & Skaggs, R. W. (1994). Sensitivity of water management models
to approaches for determining soil hydraulic properties. *Transactions of the
ASAE*, 37(1), 95–102.

Zakizadeh Abkenar, F., & Rasoulzadeh, A. (2019). Functional evaluation of
pedotransfer functions for simulation of soil profile drainage. *Irrigation and
Drainage*, 68(3), 573–584. https://doi.org/10.1002/ird.2328

Zhang, Y., & Schaap, M. G. (2017). Weighted recalibration of the Rosetta
pedotransfer model with improved estimates of hydraulic parameter distributions
and summary statistics (Rosetta3). *Journal of Hydrology*, 547, 39–53. †
