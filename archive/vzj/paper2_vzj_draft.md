# Soil hydraulic products misplace the release depth of Florida spodic horizons

**H. R. Machado¹\*, G. Golmohammadi¹**

¹ Range Cattle Research and Education Center, Department of Soil, Water, and
Ecosystem Sciences, University of Florida/IFAS, 3401 Experiment Station Rd,
Ona, FL 33865, USA

\* Correspondence: *[address]*

*Prepared for* Vadose Zone Journal, *Original Article. Element order follows the*
*ACSESS Style Manual ch. 1 and the current VZJ article requirements; the*
*style template is Schaap et al. (2024,* VZJ *23(6):e20377), which is also one*
*of the six products evaluated here.*

---

## Core Ideas

- Six soil hydraulic products reproduce saturated water content in Florida
  spodic horizons.
- The air-entry scale is misplaced by up to a factor of four in the same
  horizons.
- Error in the drainable porosity profile is largely displacement along the
  depth axis.
- Measured water tables must fall twice as far as predicted to release one
  centimetre.
- Integrating over depth hides the displacement, so integral evaluations miss
  it.

## Abstract

Estimated soil hydraulic properties are now published as continuous maps, and
their evaluations report agreement in water content at fixed pressure heads. That
framing cannot separate an estimate that holds the right amount of water from one
that releases it at the wrong depth, and the second failure is the one that
matters where a water table occupies the rooting zone. We compared six products
against 589 laboratory van Genuchten curves from spodic horizons in 294
Florida profiles, 89% of them mapped to Spodosol series. Saturated water content was reproduced to within
0.036 cm³ cm⁻³ by every product. The air-entry scale was not: a measured median
of 44.9 cm against 11.6 cm and 13.8 cm for the two poorest. Parameters were
propagated to the layered hydrostatic drained-volume relation and to the
drainable porosity profile, and the squared error was partitioned orthogonally
into amplitude, depth displacement and irreducible shape by refitting with both a
vertical and a horizontal scale factor. Depth displacement accounted for 0.23 to
0.49 of the error in drainable porosity and irreducible shape for 0.08 to 0.24.
Expressed operationally, the water table must fall a median 30.9 cm to release
1 cm of water; the poorest product predicts 14.7 cm, and predicts a similar depth
across the whole measured range. Integration over depth largely hides the
displacement: on cumulative drained volume, amplitude accounts for 0.69 to 0.88.
Evaluations conducted on integral quantities or on water content at fixed heads
cannot detect this failure.

## Plain Language Summary

Computer maps now estimate how much water soils hold and how easily water drains
from them, across whole countries. These maps are usually judged on whether they
get the amount of water right. In Florida's flatwoods a dark, organic-rich layer sits part-way
down the soil, sometimes hard enough to be called cemented, and the water table
often rises into the top 30 cm. What matters there is not only how much water the soil holds but how far
the water table has to drop before the soil starts giving water up. We compared
six published maps against 589 laboratory measurements from these cemented
layers. All six got the total amount of water about right. Most got the depth
wrong. Measurements say the water table must fall about 31 cm to release 1 cm of
water; one widely used map says 15 cm, and says roughly the same thing for every
soil we tested. The error is mostly a shift along the depth axis rather than a
wrong amount, and it disappears if only cumulative totals are checked — which is
how these maps are normally checked.

## Abbreviations

**CCC**, concordance correlation coefficient; **CoGTF**, covariate-based
geotransfer function; **gSSURGO**, Gridded Soil Survey Geographic database;
**GSHP**, Global Soil Hydraulic Properties database; **IQR**, interquartile
range; **POLARIS**, Probabilistic Remapping of SSURGO; **PTF**, pedotransfer
function; **SOLUS100**, Soil Landscapes of the United States, 100 m;
**VG**, van Genuchten.

---

## 1 Introduction

Soil water retention is required by every model that routes water through the
unsaturated zone, and it is expensive to measure. Pedotransfer functions (PTFs)
predict it from properties that are cheap and widely mapped — particle-size
distribution, bulk density, organic carbon (Vereecken et al., 2010; Van Looy et
al., 2017; Weber et al., 2024). The last decade has moved PTFs from point
predictors to continuous products. POLARIS supplies van Genuchten (VG)
parameters over the contiguous United States at 30 m (Chaney et al., 2019);
ROSETTA and its recalibration ROSETTA3 supply them from texture and bulk density
(Schaap et al., 2001; Zhang & Schaap, 2017); SOLUS100 supplies property maps to
which a PTF can be applied (Nauman et al., 2024); CoGTF derives VG parameters
globally from environmental covariates (Gupta et al., 2022b); and Schaap et al.
(2024) map them for the contiguous United States at 100 m and seven depths.

How such products are evaluated has moved less. Performance is usually summarised
by goodness-of-fit statistics on individual parameters, or on water content at a
few fixed pressure heads. Weber et al. (2024) name this as a limitation of the
field: performance is judged by "a limited number of general goodness-of-fit
metrics (e.g. R², RMSE) of individual soil parameters", which leaves performance
"opaque". The alternative has a long history under the name **functional
evaluation** — judging a PTF by the behaviour of the quantity it is used to
compute rather than by the fit of its parameters (Vereecken et al., 1992; Nemes
et al., 2003; Romano & Nasta, 2016). Recent work shows why it still matters.
Lehmann et al. (2020) found that ROSETTA3 parameters pass conventional fit
statistics while a derived integral quantity — the characteristic length of
stage-1 evaporation, which depends directly on 1/α — is physically unrealistic
over roughly 30% of global land, and responded by constraining α during fitting.
Zakizadeh Abkenar and Rasoulzadeh (2019) reached the parallel conclusion for
drainage: a PTF "might be accurate enough for estimating soil hydraulic
properties, but was not able to simulate the soil profile drainage process".

A second, older distinction bears directly on this. The VG parameters do not play
equivalent roles, and the literature is not unanimous about which is which. In
the framework of Haverkamp et al. (2005), Leij et al. (2005) and the BEST
characterisation method (Lassabatère et al., 2006), θ<sub>s</sub> and
θ<sub>r</sub> are **scale** parameters on the water-content axis, α is a
**scale** parameter on the pressure-head axis, and *n*, *m* and λ are the
**shape** parameters. Other primary sources call α a shape parameter, including
the ROSETTA documentation and Table 1 of Weber et al. (2024). We adopt the
Haverkamp–Lassabatère assignment throughout and state the reason explicitly: in
the profile quantities examined below, α maps onto the **depth** axis, so an
error in α relocates a profile rather than resizing it, and no vertical rescaling
can absorb that. Readers who prefer the other convention should read our
"displacement" component as an α-driven error and our "irreducible shape" as an
*n*-driven residual.

The distinction carries a prediction. BEST is built on the premise that shape
parameters are texture-dependent and therefore accessible to a PTF, whereas scale
parameters are structure-dependent and must be obtained by field measurement.
Haverkamp et al. (2005), fitting 1121 curves from UNSODA and GRIZZLY,
independently found θ<sub>s</sub> to be "a robust fitting parameter regardless of
parameterization". If those premises hold, a texture-driven product should
recover the water-content scale and miss the head-axis scale.

Where a water table sits inside the rooting zone, that relocation is the
consequence that matters. Spodosols are the most extensive soils in Florida,
covering roughly 3.4 million ha (Mylavarapu et al., n.d.). In the flatwoods they
carry a spodic (Bh) horizon in which illuvial organic matter and aluminium have
bridged the framework sand grains; where the cementation is strong enough the
horizon is termed ortstein, defined in the Keys to Soil Taxonomy as at least
25 mm thick and at least 50% cemented (Soil Survey Staff, 2022). Bockheim (2011)
reports that soils with ortstein cover 2.2 million ha in the United States, 87%
of it in Michigan and Florida, and that well-developed ortstein averages 41 cm
thick with a bulk density of 1.60 g cm⁻³ and a massive, very firm to extremely
firm consistence, cemented by aluminium–organic complexes and short-range-order
compounds. Rabenhorst and Hill (1993) showed for Atlantic Coastal Plain spodic
horizons that measured strength tracks monomorphic coatings of fine material
bridging the sand grains, and Lipiec et al. (2018) showed that the pore-size
distribution of ortstein, not its texture, governs its water release.

**The hydraulic consequence is not simply that the horizon is impermeable, and
the literature is explicit about it.** Lambert and Hole (1971), in the earliest
measurement of ortstein hydraulic properties, found water retention up to 40%
greater than the rest of the profile, and the horizon *more* permeable than the
overlying material when wet and *less* permeable as it dried. That is the
behaviour of a medium whose coarse pores have been occluded: elevated retention
and a displaced air-entry point, not a uniform barrier. Watts (1977) measured
conductivity of spodic horizons in southeast Florida, and Acharya and Mylavarapu
(2011) related horizon-scale physical properties to water management in northeast
Florida.

Above the Bh a water table perches. Bliss and Comerford (2002) recorded six years
of shallow water-table observations in Florida flatwoods, and Hernandez et al.
(2003) showed that in these shallow water-table landscapes runoff generation is
controlled by the water table's position rather than by rainfall intensity alone.
The USDA-NRCS forage suitability group for these soils places the seasonal high
water table 0 to 30 cm below the surface in wet periods. In that band the
governing property is not the total water held but the **drainable porosity**,
*S*<sub>y</sub>, the water released per unit fall of the water table (Johnson,
1967; Lv et al., 2021). Drainable porosity is not a constant: it depends on the
water-table depth, because the unsaturated profile above a shallow water table is
never fully drained (Duke, 1972; Nachabe, 2002), and in a layered profile it
depends on which layers the water table has passed through (Xiao et al., 2022).
Its integral, the drained-volume-versus-water-table-depth relation, is the soil
input that field-scale drainage models take (Skaggs, 1980).

Cementation is a structural property. No argument of sand, silt, clay and bulk
density can express it — which is the mechanism by which the omission of soil
structure from PTF-parameterised models becomes consequential (Fatichi et al.,
2020). We therefore ask a functional-evaluation question at the property level,
without a simulation:

1. Do published products reproduce the VG parameters of measured spodic horizons,
   and which parameters do they miss?
2. Propagated to the layered drained-volume relation, is the resulting error an
   error of amount, of depth, or of form?
3. Does the answer survive integration over depth — that is, would a conventional
   integral evaluation detect it?

## 2 Materials and Methods

### 2.1 Measured soil hydraulic data

Measured VG parameters were taken from the Florida block of the Global Soil
Hydraulic Properties database (GSHP; Gupta et al., 2022a), which compiles
laboratory water-retention measurements with curves fitted per sample. The
Florida records originate in the University of Florida soil characterization
programme (Carlisle et al., 1988, 1989; Sodek et al., 1990); GSHP assembled and
harmonised them, and the measurements substantially predate that compilation.
The curves are laboratory determinations: GSHP carries separate laboratory and
field conductivity fields, and all Florida values are in the former.

Spodic horizons were identified from USDA horizon designations by the *h* suffix
on a master B horizon. Of the Florida block, **589 spodic horizons in 294
profiles** carried a complete VG parameter set (α, *n*, θ<sub>r</sub>,
θ<sub>s</sub>) together with at least one further measured horizon in the same
profile, which is the minimum for a layered relation. These span the peninsula
and panhandle (−87.02° to −80.09° E, 26.00° to 30.66° N). The spodic horizon
begins at a median 76 cm (IQR 53–119 cm) and is a median 16 cm thick. Texture is
uniform and sandy: median 92.5% sand (IQR 89.9–94.9), 3.8% silt, 3.3% clay.
Neither organic carbon nor bulk density is reported for any of the 589 horizons.

The soil series at these locations, taken from the gSSURGO map-unit component at
the coordinate, were resolved for 585 of the 589 horizons; 67 series occur and
the taxonomic class of each was read from its USDA-NRCS Official Series
Description (Supplemental Table S1). By great group the horizons are **Alaquods 393,
Alorthods 130, Quartzipsamments 40, Psammaquents 12, Endoaqualfs 7, Argiaquolls
2 and Haplosaprists 1**, so **523 of 589 (88.8%) sit in Spodosol series** and the
rest in spodic-intergrade Entisols and in wetter Alfisols, Mollisols and
Histosols that carry an *h* horizon without qualifying as Spodosols. The
commonest series are Leon (49 horizons, Sandy, siliceous, thermic Aeric
Alaquods), Immokalee (34, hyperthermic Arenic Alaquods), Smyrna (29,
hyperthermic Aeric Alaquods), Chaires (28, thermic Alfic Alaquods), Myakka (26,
hyperthermic Aeric Alaquods) and Pomona (26, hyperthermic Ultic Alaquods).

**How much of this material is actually cemented, and how we know.** Not one of
the 589 horizons carries an *m* suffix in its own designation: they are Bh, Bh1
to Bh5, or combination designations such as Bw/Bh. Cementation is therefore not
documented at the horizon level anywhere in the set, and the material is
described throughout as **spodic horizons**, not as cemented spodic horizons.
Thirty of the 589 carry a combination designation, meaning the sample spans a
horizon boundary.

What is documented is at the series level. **Eight of the 67 series carry the
`ortstein` family modifier** — Ankona,
Jonathan, Lawnwood, Nettles, Pendarvis, Pepper, Salerno and Waveland — which
accounts for 48 horizons, 8.1% of the set. That modifier is applied when the
spodic horizon is at least 25 mm thick and at least 50% cemented (Soil Survey
Staff, 2022). For those 48 horizons cementation is documented, subject to the
caveat below that the series is the map's and not the pedon's; for the remaining
541 it is neither documented nor excluded, since the modifier attaches to the
series as a whole. Results are reported for the full set and separately for the
ortstein-bearing subset.

Two caveats attach to this. The series is the soil map's opinion at the
coordinate, not the sampled pedon's own classification, and the two can disagree.
And one dataset entry is recorded as "Electra variant", for which no Official
Series Description exists; the class of ELECTRA is reported for it, but a variant
is by definition outside the series range and its own placement may differ.

**Two properties of this reference set must be carried through the
interpretation.** First, the laboratory procedure behind each curve is not
recoverable: the method field is unpopulated for all Florida records. Second,
following the precedent of Schaap et al. (2024), who state that their own
verification "is potentially biased because Ramcharan et al. (2017) assimilated
NCSS data into their SG+ maps", the same circularity applies here and more
strongly: **all 589 spodic horizons belong to the GSHP training block, which is
39.6% of that database.** Any product trained on GSHP is therefore evaluated
partly against its own training data, and agreement measures memorisation as well
as skill. That biases the comparison in favour of those products, so a failure
observed under it is conservative; but it prevents any claim about relative
ranking.

### 2.2 Estimated soil hydraulic products

Six products were evaluated (Table 1). Each was queried at the coordinate and
depth interval of every measured horizon and converted to canonical units (α in
cm⁻¹, *n* dimensionless, water contents in cm³ cm⁻³).

**POLARIS** (Chaney et al., 2019), 30 m, which stores log₁₀-transformed VG
parameters. **gSSURGO** (Soil Survey Staff, n.d.) via Soil Data Access, which
supplies no VG parameters and was fitted to its water contents at 33 and
1500 kPa together with satiated water content. **ROSETTA 3** (Zhang & Schaap,
2017) applied to measured sand, silt and clay. **SOLUS100 + ROSETTA 3**, the same
PTF applied to SOLUS100 texture and bulk density (Nauman et al., 2024).
**CoGTF** (Gupta et al., 2022b), 1 km. **Schaap et al. (2024)**, 100 m and seven
depths, the R3H3 member of ROSETTA3 applied to the SoilGrids+ property maps of
Ramcharan et al. (2018).

**The ROSETTA 3 hierarchical member differs between the two arms that use it, and
it matters.** ROSETTA selects a model from the inputs supplied: H2 from sand,
silt and clay; H3 adds bulk density; H4 and H5 add water contents at 33 and
1500 kPa. Re-querying the interface and recording the returned model code
(archived as `rosetta3_model_codes.csv`) shows that the **standalone ROSETTA 3
arm ran as R3H2 on 582 of the 586 spodic horizons with texture**, because bulk
density is absent from the measured records; the remaining four returned no
estimate. The **SOLUS100 + ROSETTA 3 arm ran as R3H3 on 588 of 588**, because
SOLUS100 supplies bulk density. Schaap et al. (2024) state R3H3 for theirs. The
re-query reproduced the archived parameters exactly, to the last digit, for both
arms over 5,912 and 5,866 layers respectively.

So the standalone ROSETTA arm is the weakest member of the hierarchy, and not by
choice: it is what a legacy characterization archive without bulk density
affords. That is the common case for such archives, and it should be read as part
of the result rather than as a defect of the comparison.

One limitation remains on the product side. The number of profiles for which a
product supplies a complete parameter set for every layer varies from 292 to 110
(Table 1); comparisons are therefore made per product against the measurements at
the same horizons, never across products at different horizons.

### 2.3 Drained volume and drainable porosity

For a profile of layers with parameters (α<sub>j</sub>, *n*<sub>j</sub>,
θ<sub>r,j</sub>, θ<sub>s,j</sub>) and a water table at depth *d*, the water
content above the water table under hydrostatic equilibrium is θ(*y*) evaluated
at suction *h* = *d* − *y*, using the parameters of the layer containing depth
*y*. The drained volume is

$$V(d)=\int_{0}^{d}\left[\theta_{s}(y)-\theta\!\left(y,\;h=d-y\right)\right]\mathrm{d}y ,$$

whose slope is the drainable porosity,

$$S_{y}(d)=\frac{\mathrm{d}V}{\mathrm{d}d}.$$

This is the hydrostatic, drained-to-equilibrium definition used by field-scale
drainage models (Skaggs, 1980) and the layered case treated analytically by
Xiao et al. (2022). Both quantities were evaluated on a 1-cm grid to 150 cm.
Depths outside the measured layers extend the nearest layer, which is a stated
convention rather than an interpolation. Water contents use the Mualem constraint
*m* = 1 − 1/*n* (Mualem, 1976; van Genuchten, 1980). The relation is an
equilibrium construct and therefore an upper bound on what a falling water table
releases in finite time (Duke, 1972; Nachabe, 2002); because the same construct
is applied to measurements and products alike, the comparison is unaffected.

### 2.4 Orthogonal decomposition of the error

Let *V*<sub>m</sub> and *V*<sub>p</sub> be the measured and product relations on
the same depth grid. Fitting a single amplitude factor by projection,
*c* = ⟨*V*<sub>p</sub>, *V*<sub>m</sub>⟩ / ⟨*V*<sub>m</sub>, *V*<sub>m</sub>⟩,
gives a residual orthogonal to *V*<sub>m</sub> and hence the exact identity

$$\lVert V_{p}-V_{m}\rVert^{2}=\lVert V_{p}-cV_{m}\rVert^{2}+(c-1)^{2}\lVert V_{m}\rVert^{2},$$

so squared amplitude and squared residual add. Because an error in α scales the
pressure-head axis, it appears in these profile quantities as a relocation along
the depth axis, which no amplitude factor can absorb. We therefore refit over the
two-parameter family

$$V_{p}(d)\;\approx\;c\,V_{m}\!\left(d/\lambda\right),$$

with λ searched over 0.05 to 20 on a 241-point logarithmic grid and *c* solved
analytically at each λ, and partition the squared error three ways: **amplitude**,
(*c* − 1)², removable by vertical rescaling; **depth displacement**, the part of
the amplitude-only residual that the horizontal factor removes; and
**irreducible shape**, what neither removes. A λ below unity means the product
releases the same volume at a shallower water table.

This is the diagnostic form of relaxed similar-media scaling (Miller & Miller,
1956; Warrick et al., 1977), with Kosugi and Hopmans (1998) supplying the basis
for reading the post-scaling residual as a shape mismatch, since scaling succeeds
only when shape is common. It is not proposed as a new metric, and the known
limitations of similar-media theory applied to natural soils (Sadeghi et al.,
2016) apply here: a single horizontal factor is a strong restriction, and a
depth-dependent warp would fit better and mean less.

Shares are computed per profile, where they sum to unity by construction, and
then averaged, with 95% intervals from 2000 bootstrap resamples of profiles.

### 2.5 Release depth

To express the result without reference to a decomposition, we report
*d*(*V* = *V*₀), the water-table depth at which the profile has released
*V*₀ ∈ {1, 2, 5} cm of water, obtained by inverting *V*(*d*). Products were
compared with measurements by paired Wilcoxon signed-rank tests on the same
profiles.

### 2.6 Agreement statistics

Following the observation of Schaap et al. (2024) that a mean error "can be
deceptive if systematic errors are correlated with soil variables and trend from
positive to negative", we do not rely on a bias statistic alone. We report the
concordance correlation coefficient (CCC) for *S*<sub>y</sub> at the spodic
horizon midpoint depth, decomposed as ρ<sub>c</sub> = *r* · *C*<sub>b</sub>,
where *r* is the Pearson correlation (precision) and *C*<sub>b</sub> the bias
correction (accuracy), with *C*<sub>b</sub> = 2/(*v* + 1/*v* + *u*²), scale shift
*v* = *s*₁/*s*₂ and location shift *u* = (*m*₁ − *m*₂)/√(*s*₁*s*₂) (Lin, 1989).
This separates a product that is offset from one that is under-dispersed, which a
single agreement number cannot.

All computation is in R (R Core Team, 2025).

## 3 Results and Discussion

### 3.1 Saturated water content is reproduced; the air-entry scale is not

Table 2 gives medians and interquartile ranges for the four VG parameters over
the measured spodic horizons and each product at the same horizons.

θ<sub>s</sub> is close to correct in all six. The measured median is
0.401 cm³ cm⁻³ (IQR 0.369–0.438) and the products span 0.364 to 0.428, within
0.036 cm³ cm⁻³. Departures are statistically detectable on 584 paired horizons
but small; the largest, POLARIS at 0.428, is a 7% overestimate. This reproduces
at the horizon scale what Haverkamp et al. (2005) found across two international
databases, and it is the expected behaviour of a scale parameter on the
water-content axis, which is bounded by porosity and therefore constrained by
texture and bulk density.

The air-entry scale is a different matter. Measured 1/α has a median of 44.9 cm
(IQR 32.6–66.3). POLARIS gives 11.6 cm (11.0–11.9) and gSSURGO 13.8 cm
(7.5–21.3) — factors of 3.9 and 3.3. ROSETTA 3 gives 32.2 cm and SOLUS100 +
ROSETTA 3 gives 28.0 cm, both about a third too shallow. Only CoGTF (47.2 cm) and
Schaap et al. (49.2 cm) fall inside the measured interquartile range.

Figure 1b shows two features beyond the medians. First, POLARIS's interquartile
range spans 0.9 cm against 33.7 cm in the measurements: the product is nearly
constant where the soil is not. Second, gSSURGO's spread is wide but centred low,
which is the behaviour of a class-assigned representative value rather than a
prediction.

The shape parameter *n* is missed in both directions — 1.48 (gSSURGO) and 1.56
(POLARIS) against a measured 1.80, but 2.70 (ROSETTA 3) and 3.78 (SOLUS100 +
ROSETTA 3) — with no product inside the measured interquartile range except
Schaap et al. (1.73). This is not the clean pattern the shape-versus-scale
premise would predict, and we return to it in Section 3.7.

Figure 1a shows the consequence at the median parameter set: the products'
curves release water over a lower and narrower suction range than the
measurements, and the divergence is largest between about 20 and 200 cm of
suction — the range a perched water table occupies. The direction agrees with the
one direct measurement of ortstein retention we could find: Lambert and Hole
(1971) reported retention up to 40% greater than the rest of the profile,
consistent with occluded coarse porosity and a displaced air-entry point.

### 3.2 Propagated to the profile, the products drain too shallow

Figure 2 shows *S*<sub>y</sub>(*d*) and *V*(*d*) for a representative profile
(A/E/Eg/Bh1/Bh2/Bw/Eg/Btg1/Btg2/Cg, spodic 46–61 cm), with the 0–30 cm seasonal
high water-table band shaded.

The divergence is concentrated in that band. At a water-table depth of 20 cm the
measured drainable porosity is 0.050 cm³ cm⁻³ and POLARIS gives 0.165 cm³ cm⁻³,
a factor of 3.3. In cumulative terms, at 30 cm the measured profile has released
1.02 cm of water and POLARIS 3.72 cm. Read as a drainage design reads it, the
water table must fall to 30 cm for the measured profile to release 1 cm, and
POLARIS puts that at 15 cm. CoGTF and Schaap et al., the two products whose 1/α
fell inside the measured range, track the measured curve closely; POLARIS is the
extreme.

### 3.3 The error is a displacement along the depth axis

Figure 3 and Table 3 give the three-way partition for *S*<sub>y</sub>(*d*). Depth
displacement is the largest component for POLARIS at 0.49 (95% CI 0.47–0.52) and
is 0.36 to 0.41 for ROSETTA 3, SOLUS100 + ROSETTA 3, CoGTF and gSSURGO.
Amplitude accounts for 0.30 to 0.42 in those five and irreducible shape for 0.19
to 0.24. Schaap et al. is the exception, at 0.69 amplitude and 0.23 displacement.

The fitted λ names the direction. POLARIS and gSSURGO give a median λ of 0.27:
the product reproduces the measured relation only if the depth axis is compressed
by a factor near four, which is the 1/α result restated in profile space.
ROSETTA 3 (0.84), SOLUS100 + ROSETTA 3 (0.80), Schaap et al. (0.94) and CoGTF
(1.05) sit nearer unity. That the fitted λ recovers the independently measured
1/α ratio for the two worst products is evidence that the two-parameter family is
capturing the intended feature rather than fitting noise.

### 3.4 The result in operational units

Table 4 gives the depth the water table must fall to release 1, 2 and 5 cm of
water. Measured medians are 30.9, 41.0 and 59.1 cm. POLARIS gives 14.7, 21.1 and
35.6 cm; gSSURGO 22.5, 31.7 and 51.9 cm; ROSETTA 3 29.3, 36.2 and 50.4 cm;
SOLUS100 + ROSETTA 3 28.2, 34.1 and 46.4 cm; Schaap et al. 35.1, 46.6 and
70.6 cm. All differ from the measurements at *p* < 0.001 by paired Wilcoxon test,
except CoGTF, which is indistinguishable at 1 and 2 cm (32.4 and 41.8 cm) and
differs slightly at 5 cm.

Figure 4 makes a further point the medians conceal. Plotted against the measured
value profile by profile, POLARIS forms a nearly horizontal band: it predicts
about 15 cm whether the measured value is 15 cm or 60 cm. The products are not
merely offset; they do not follow the soil.

### 3.5 The concordance shortfall is a precision failure

Table 5 and Figure 5 give the CCC for *S*<sub>y</sub> at the spodic midpoint and
its decomposition. Concordance ranges from 0.21 (POLARIS) to 0.63 (CoGTF). The
decomposition is more informative than the total: precision *r* is 0.37 to 0.69
and is the binding constraint in every case, while accuracy *C*<sub>b</sub> is
0.58 to 0.92. The scale shift *v* exceeds unity for all six products, from 1.40
(CoGTF) to 2.82 (POLARIS): **the measurements are between 1.4 and 2.8 times more
variable than any product's predictions.** Systematic under-dispersion, not bias,
is the dominant defect. A mean error would have suggested the opposite for
products whose location shift *u* changes sign (gSSURGO +0.41, ROSETTA 3 −0.40),
which is the deception Schaap et al. (2024) warn about.

CoGTF's comparatively strong performance carries the caveat that it is trained on
GSHP, of which the Florida block is 39.6%, so its evaluation here is
substantially in-sample.

### 3.6 Integration over depth hides the displacement

The same partition applied to *V*(*d*) rather than *S*<sub>y</sub>(*d*) gives
amplitude 0.69 to 0.88, displacement 0.11 to 0.28, and irreducible shape 0.01 to
0.03 (Table 3). Integrating the drainable porosity profile smooths the
displacement into a change of amount.

This is the methodological finding, and it explains why the failure has not been
reported. An evaluation conducted on cumulative drained volume, on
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

Confirmed: θ<sub>s</sub>, a scale parameter bounded by porosity, is recovered;
α, the scale parameter on the head axis and the one carrying the structural
signature of cementation, is not, and it is the dominant error component once
propagated. Illuvial organic matter and aluminium bridging the sand grains occlude the coarse
pore fraction that would otherwise drain at low suction (Rabenhorst & Hill, 1993;
Lipiec et al., 2018), and no argument of sand, silt, clay and bulk density can
express that. The mechanism does not require full cementation — it is what makes
a Bh a Bh — but it is strongest where cementation is present, which is why the
ortstein-bearing subset is reported separately.

Complicated: *n* is also missed, in inconsistent directions across products, so
shape is not simply predictable here. Two explanations are available from these
data and neither can be resolved without new measurements. Products that apply
ROSETTA 3 to a texture map inherit whatever *n* that PTF assigns to a near-uniform
fine sand, and a cemented fine sand and a loose one are texturally
indistinguishable. Separately, α and *n* are correlated in VG fitting and
individually weakly identified, so a parameter-by-parameter comparison is not
conclusive on its own — which is why the substantive result here is reported on
the propagated curve rather than on the parameters.

This soil is also opposite in sign to the structural effect that Fatichi et al.
(2020) concluded was relatively minor for retention at continental scale. Theirs
is macropore gain from aggregation and biological activity; this is coarse-pore
loss by cementation. The two need not behave alike, and the present result is not
evidence against theirs.

### 3.8 Limitations

**The reference is laboratory determinations of unrecorded method** on cores from
a cemented horizon, a material difficult to sample without disturbance. The
measured 1/α of 44.9 cm implies an air-entry suction consistent with substantial
loss of coarse porosity, which is the direction Lambert and Hole (1971) and
Lipiec et al. (2018) report, but a systematic sampling artefact in the same
direction cannot be excluded from these data alone. Field determination of
retention in Bh horizons, by tension infiltrometry or by inverse estimation from
monitored water-table recession, is the test we cannot perform here and the
highest-value next measurement.

**All 589 horizons are inside the GSHP training block**, so products trained on
GSHP are evaluated partly on their own training data. This biases the comparison
in favour of those products and prevents any claim about relative ranking.

**Bulk density and organic carbon are absent** from the measured records, so we
cannot test whether products that use them fail for want of them.

**Sample sizes differ by product** (Table 1), and every comparison is paired
within product.

**Cementation is documented for 8.1% of the set, not all of it.** No horizon
carries an *m* suffix, so the evidence is the `ortstein` family modifier at the
series level and nothing at the horizon level. The paper therefore claims a
result about spodic horizons, of which an ortstein-bearing minority is
identifiable, and not about cemented horizons as a class.

**The soil series is the map's, not the pedon's.** Taxonomic class comes from the
gSSURGO component at the coordinate rather than from the sampled pedon's own
classification, so the composition reported in Section 2.1 is indicative.

**The λ family is one choice among several**, and similar-media theory has known
limitations for natural soils (Sadeghi et al., 2016).

**Nothing here is a simulation.** Whether a displacement of this size changes a
predicted water table in a drainage or land-surface model is a separate question.

## 4 Conclusions

Six published soil hydraulic products were evaluated against 589 laboratory
measured van Genuchten curves from spodic horizons in 294 Florida
profiles, 89% of them mapped to Spodosol series, at the property level and
without simulation.

- **Saturated water content is reproduced** to within 0.036 cm³ cm⁻³ by every
  product.
- **The air-entry scale is not.** Measured 1/α has a median of 44.9 cm against
  11.6 cm for POLARIS and 13.8 cm for gSSURGO. Only CoGTF and Schaap et al.
  (2024) fall inside the measured interquartile range.
- **Propagated to the drainable porosity profile, the error is largely a
  displacement along the depth axis**, 0.23 to 0.49 of the squared error, with
  irreducible shape 0.08 to 0.24. The fitted horizontal factor is 0.27 for
  POLARIS and gSSURGO, recovering the independently measured 1/α ratio.
- **In operational terms the water table must fall a median 30.9 cm to release
  1 cm of water; POLARIS predicts 14.7 cm** and predicts a similar depth across
  the whole measured range.
- **Integration over depth hides it.** On cumulative drained volume, amplitude
  accounts for 0.69 to 0.88 of the error and displacement falls to 0.11 to 0.28.
- **The concordance shortfall is a precision failure.** Every product is
  under-dispersed relative to the measurements, by factors of 1.4 to 2.8.
- **Recommendation.** Where a water table occupies the rooting zone, evaluate an
  estimated retention curve on the differentiated quantity that governs
  water-table movement, and report the depth at which release begins, not only
  the amount released.
- **Recommendation.** Where the controlling process is structural rather than
  textural, a texture-driven estimate should be expected to place that depth
  wrongly. Constraining the head-axis scale during PTF fitting, as Lehmann et al.
  (2020) did for evaporation, is the obvious remedy to test.
- **Open question.** Whether this displacement propagates to a decision-relevant
  difference in a simulated water table is unresolved, and the honest answer may
  be that it does not.

---

## Supplemental Material Statement

Supplemental material accompanies this manuscript. **Supplemental Table S1** gives the USDA
soil series at each sampled coordinate with its taxonomic class read verbatim
from the Official Series Description. A code-and-data archive containing the R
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
assisted with programming, giving the tool name and version, the date of use,
its role, and the authors' role in directing and reviewing it. Add one sentence
there naming the tool and version once that is settled.]*

## Data Availability Statement

The measured soil hydraulic data are the Florida block of GSHP (Gupta et al.,
2022a), publicly archived by those authors and not redistributed here. All
analysis code and every derived quantity — the layered drained volume and
drainable porosity profiles on a 1 cm grid for each profile and product, the
three-way error partition with its bootstrap intervals, the fitted horizontal
scale factors, the release depths, the concordance decomposition, the ROSETTA 3
model member per layer, and the series taxonomy table — are deposited as a
code-and-data archive with a top-level `README.md` and a SHA-256 manifest, at
*[repository and version DOI, to be inserted on deposit]*. Product extractions
rely on POLARIS, gSSURGO via Soil Data Access, the ROSETTA 3 interface,
SOLUS100, CoGTF and the maps of Schaap et al. (2024); the access route for each
is documented in the code.

## Author Contributions

**H. R. Machado:** Conceptualization; data curation; formal analysis;
investigation; methodology; software; visualization; writing—original draft;
writing—review and editing. **G. Golmohammadi:** Conceptualization; funding
acquisition; project administration; resources; supervision; writing—review and
editing.

## Acknowledgments

*[To be completed. ACSESS has no separate Funding section: grant support belongs
here, and the section is formally optional. Schaap et al. (2024) itemise support
per author, which is the better form when coauthors sit on different awards.
Funder names should follow the Crossref Open Funder Registry rather than a local
abbreviation, because that is what is deposited with the article; include award
numbers in the prose as well as in the submission form.]*

## Conflict of Interest Statement

The authors declare no conflict of interest.

---

## References

Acharya, S., & Mylavarapu, R. S. (2011). Selected soil physical properties and
implications on water management system in northeast Florida. *Soil Science*,
176(1), 1–8. https://doi.org/10.1097/ss.0b013e31820317c1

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

Haverkamp, R., Leij, F. J., Fuentes, C., Sciortino, A., & Ross, P. J. (2005).
Soil water retention: I. Introduction of a shape index. *Soil Science Society of
America Journal*, 69(6), 1881–1890. https://doi.org/10.2136/sssaj2004.0225

Hernandez, T., Nachabe, M., Ross, M., & Obeysekera, J. (2003). Modeling runoff
from variable source areas in humid, shallow water table environments. *Journal
of the American Water Resources Association*, 39(1), 75–85.
https://doi.org/10.1111/j.1752-1688.2003.tb01562.x

Johnson, A. I. (1967). *Specific yield — Compilation of specific yields for
various materials* (U.S. Geological Survey Water Supply Paper 1662-D). U.S.
Government Printing Office. https://doi.org/10.3133/wsp1662d

Kosugi, K., & Hopmans, J. W. (1998). Scaling water retention curves for soils
with lognormal pore-size distribution. *Soil Science Society of America
Journal*, 62(6), 1496–1505.
https://doi.org/10.2136/sssaj1998.03615995006200060004x

Lambert, J. L., & Hole, F. D. (1971). Hydraulic properties of an ortstein
horizon. *Soil Science Society of America Journal*, 35(5), 785–787.
https://doi.org/10.2136/sssaj1971.03615995003500050042x

Lassabatère, L., Angulo-Jaramillo, R., Soria Ugalde, J. M., Cuenca, R., Braud,
I., & Haverkamp, R. (2006). Beerkan estimation of soil transfer parameters
through infiltration experiments — BEST. *Soil Science Society of America
Journal*, 70(2), 521–532. https://doi.org/10.2136/sssaj2005.0026

Lehmann, P., Bickel, S., Wei, Z., & Or, D. (2020). Physical constraints for
improved soil hydraulic parameter estimation by pedotransfer functions. *Water
Resources Research*, 56(4), e2019WR025963.
https://doi.org/10.1029/2019WR025963

Leij, F. J., Haverkamp, R., Fuentes, C., Zatarain, F., & Ross, P. J. (2005).
Soil water retention: II. Derivation and application of shape index. *Soil
Science Society of America Journal*, 69(6), 1891–1901.
https://doi.org/10.2136/sssaj2004.0226

Lin, L. I.-K. (1989). A concordance correlation coefficient to evaluate
reproducibility. *Biometrics*, 45(1), 255–268.

Lipiec, J., Świeboda, R., Chodorowski, J., Turski, M., & Hajnos, M. (2018). Pore
size distribution and stability of ortstein and overlying horizons in podzolic
soils under forest. *Geoderma*, 310, 138–142.
https://doi.org/10.1016/j.geoderma.2017.09.021

Lv, M., Xu, Z., Yang, Z.-L., & Lu, H. (2021). A comprehensive review of specific
yield in land surface and groundwater studies. *Journal of Advances in Modeling
Earth Systems*, 13, e2020MS002270. https://doi.org/10.1029/2020MS002270

Miller, E. E., & Miller, R. D. (1956). Physical theory for capillary flow
phenomena. *Journal of Applied Physics*, 27(4), 324–332.
https://doi.org/10.1063/1.1722370

Mualem, Y. (1976). A new model for predicting the hydraulic conductivity of
unsaturated porous media. *Water Resources Research*, 12(3), 513–522.
https://doi.org/10.1029/WR012i003p00513

Mylavarapu, R., Harris, W., & Hochmuth, G. (n.d.). *Agricultural soils of
Florida* (EDIS publication SL441/SS655). University of Florida/IFAS.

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

Sadeghi, M., Ghahraman, B., Warrick, A. W., Tuller, M., & Jones, S. B. (2016). A
critical evaluation of the Miller and Miller similar media theory for
application to natural soils. *Water Resources Research*, 52(5), 3829–3846.
https://doi.org/10.1002/2015WR017929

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

Warrick, A. W., Mullen, G. J., & Nielsen, D. R. (1977). Scaling field-measured
soil hydraulic properties using a similar media concept. *Water Resources
Research*, 13(2), 355–362. https://doi.org/10.1029/WR013i002p00355

Watts, F. C. (1977). Hydraulic conductivity measurements of spodic horizons in
southeast Florida. *Soil Survey Horizons*, 18(4), 18–20.
https://doi.org/10.2136/sh1977.4.0018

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

**Figure 1.** (a) Water retention curves at the median van Genuchten (VG)
parameter set of the 584 measured spodic horizons and of each estimated product
at the same horizons. The dotted vertical line and filled symbol mark the
measured air-entry scale, 1/α = 44.9 cm. (b) Distribution of 1/α over the same
horizons; boxes give the interquartile range and median, whiskers 1.5 times the
interquartile range, outliers omitted; the dotted horizontal line is the measured
median. Note the logarithmic ordinate. Products are POLARIS (Probabilistic
Remapping of SSURGO), gSSURGO (Gridded Soil Survey Geographic database),
ROSETTA 3, SOLUS100 (Soil Landscapes of the United States, 100 m) with
ROSETTA 3, CoGTF (covariate-based geotransfer function) and Schaap et al. (2024).

**Figure 2.** (a) Drainable porosity *S*<sub>y</sub>(*d*) and (b) drained volume
*V*(*d*) against water-table depth for a representative profile
(A/E/Eg/Bh1/Bh2/Bw/Eg/Btg1/Btg2/Cg). The grey band is the seasonal high
water-table range for these soils, 0–30 cm; the dashed rectangle is the spodic
horizon, 46–61 cm. In (b) the vertical dotted line and double-headed arrow mark
the water-table depth at which 1 cm of water has been released, measured against
POLARIS. Profiles were computed to 150 cm and are truncated at 100 cm for
legibility.

**Figure 3.** Orthogonal three-way partition of squared error in drainable
porosity *S*<sub>y</sub>(*d*), as shares of the total. Shares are computed per
profile, where they sum to unity, and averaged over profiles. Horizontal bars
give the 95% bootstrap interval on the depth-displacement share.

**Figure 4.** Predicted against measured water-table depth at which (a) 1 cm,
(b) 2 cm and (c) 5 cm of water has been released. Small symbols are individual
profiles; large symbols are per-product medians; the line is 1:1. POLARIS forms a
nearly horizontal band, predicting a similar depth across the whole measured
range.

**Figure 5.** Predicted against measured drainable porosity *S*<sub>y</sub> at
the spodic horizon midpoint depth, by product; the line is 1:1. Inset statistics
are the concordance correlation coefficient ρ<sub>c</sub>, its precision
component *r*, its accuracy component *C*<sub>b</sub>, and the scale shift *v*.
A value of *v* greater than unity indicates that the measurements are more
variable than the predictions, that is, systematic under-dispersion.

---

## Tables

Abbreviations are spelled out at first mention in each table as the ACSESS Style
Manual requires. Units follow the row descriptor in parentheses; SI throughout.

**Table 1.** The six estimated soil hydraulic products, their native resolution,
what they supply, and the number of stratified spodic profiles for which each
supplies a complete van Genuchten parameter set for every layer.

| Product | Resolution | van Genuchten parameters | Profiles |
|---|---|---|---|
| POLARIS (Probabilistic Remapping of SSURGO) | 30 m | all four, stored as log₁₀ | 292 |
| CoGTF (covariate-based geotransfer function) | 1 km | all four | 282 |
| ROSETTA 3 (R3H2, texture only) | point pedotransfer function | all four | 277 |
| SOLUS100 (Soil Landscapes of the United States, 100 m) + ROSETTA 3 (R3H3) | 100 m | all four | 228 |
| gSSURGO (Gridded Soil Survey Geographic database) | map unit | none supplied; fitted from θ(33 kPa), θ(1500 kPa), θ<sub>sat</sub> | 150 |
| Schaap et al. (2024) | 100 m, seven depths | all four, R3H3 member on SoilGrids+ | 110 |

**Table 2.** van Genuchten parameters of measured spodic horizons and of each
estimated product at the same horizons. Median (interquartile range).
Significance from paired Wilcoxon signed-rank tests against the measurements:
\*\*\* *p* < 0.001, \*\* *p* < 0.01, \* *p* < 0.05, ns not significant.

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
total, for drainable porosity *S*<sub>y</sub>(*d*) and for drained volume
*V*(*d*). Shares are computed per profile, where they sum to unity, and then
averaged; 95% bootstrap intervals over profiles in parentheses. λ is the fitted
horizontal scale factor, median over profiles; a value below unity means the
product releases the same volume at a shallower water table.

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

**Table 4.** Water-table depth (cm below the surface) at which the profile has
released 1, 2 and 5 cm of water. Median with 95% bootstrap interval.
Significance from paired Wilcoxon signed-rank tests against the measurements at
the same profiles; ns not significant.

| Source | *d*(*V* = 1 cm) | *d*(*V* = 2 cm) | *d*(*V* = 5 cm) |
|---|---|---|---|
| **Measured** | **30.9** | **41.0** | **59.1** |
| POLARIS | 14.7 (14.7–14.8)\*\*\* | 21.1 (21.0–21.2)\*\*\* | 35.6 (35.4–35.8)\*\*\* |
| gSSURGO | 22.5 (21.5–22.9)\*\*\* | 31.7 (31.5–32.2)\*\*\* | 51.9 (51.3–52.3)\*\*\* |
| ROSETTA 3 | 29.3 (29.2–29.3)\*\*\* | 36.2 (36.1–36.4)\*\*\* | 50.4 (50.2–50.8)\*\*\* |
| SOLUS100 + ROSETTA 3 | 28.2 (28.0–28.3)\*\*\* | 34.1 (33.9–34.4)\*\*\* | 46.4 (46.1–46.8)\*\*\* |
| CoGTF | 32.4 (31.5–33.1) ns | 41.8 (41.0–42.8) ns | 60.4 (59.4–61.9)\* |
| Schaap et al. (2024) | 35.1 (34.0–35.9)\*\*\* | 46.6 (45.0–48.1)\*\*\* | 70.6 (67.7–73.7)\*\*\* |

**Table 5.** Concordance correlation coefficient (CCC) for drainable porosity at
the spodic horizon midpoint depth, decomposed as ρ<sub>c</sub> = *r* ·
*C*<sub>b</sub>, where *r* is precision and *C*<sub>b</sub> accuracy, with scale
shift *v* and location shift *u*. A value of *v* greater than unity indicates
that the measurements are more variable than the predictions.

| Product | *n* | ρ<sub>c</sub> | *r* | *C*<sub>b</sub> | *v* | *u* |
|---|---|---|---|---|---|---|
| CoGTF | 282 | 0.629 | 0.686 | 0.917 | 1.399 | 0.257 |
| ROSETTA 3 | 277 | 0.484 | 0.629 | 0.770 | 1.922 | −0.395 |
| gSSURGO | 150 | 0.335 | 0.415 | 0.808 | 1.725 | 0.414 |
| Schaap et al. (2024) | 110 | 0.313 | 0.466 | 0.670 | 1.528 | 0.895 |
| SOLUS100 + ROSETTA 3 | 228 | 0.275 | 0.419 | 0.656 | 1.846 | −0.813 |
| POLARIS | 292 | 0.214 | 0.370 | 0.579 | 2.816 | −0.531 |
