# Pre-registration: the two design decisions, settled before any model runs

> **AMENDED after review.** Decision 1 originally specified a *shape*
> perturbation of the retention curve. Refitting over a two-parameter family
> showed the product error is **not** predominantly shape: irreducible shape is
> only 14–17% of the squared error in Sy(d), while **depth displacement is 34–49%**
> and amplitude 23–42%. The perturbation to run is therefore a **displacement of
> the drainable porosity profile along the depth axis**, parameterised by λ, with
> the amplitude factor c as a separate arm. See
> [`13-paper2-skeleton.md`](13-paper2-skeleton.md) for the corrected numbers and
> the terminology, which also had to be fixed: in soil physics α is a *scale*
> parameter on the head axis, not a shape parameter.

Two things had to be decided before writing code or text: **what to perturb**, and
**what number decides whether there is a paper**. Both are settled here, with the
evidence that forced each choice, and with the result that would kill the study
written down in advance.

The third open item: whether the measured 23 cm/day laboratory Ksat or the mapped
793 cm/day is the anomaly ([`11-positioning.md`](11-positioning.md) §6): is a
field measurement, not a design decision, and is not settled here.

Script: [`../scripts/shape_vs_magnitude.R`](../scripts/shape_vs_magnitude.R).
Output: `archive/superseded-run/shape_vs_magnitude.csv`.

---

## Decision 1: perturb curve SHAPE, and the evidence that says shape is the
## right target

### Why the question exists

Diab et al. (2025, *J. Hydrol.* 663:134138) perturbed the soil water
characteristic by −30% to +30% in volumetric water content **at all pressure
heads** and found it the least influential of ten DRAINMOD-urban parameters
(S_T ≤ 0.023 on every output; daily drainage NSE moved only 0.76–0.79). That is a
*multiplicative* perturbation: it rescales the drained-volume relation and leaves
its shape untouched.

Workman & Skaggs (1994, *Trans. ASAE* 37(1):95–102) had already objected to
exactly that design, about the two sensitivity studies preceding theirs:

> In both studies, the sensitivity to the K(h) relationship was investigated by
> altering the magnitude of the K(h) values while maintaining the original shape
> of the relationship. **Thus, the sensitivity to the shape of the K(h)
> relationship was not studied.**

They then studied shape and found it mattered, most strongly at tensions between
0 and 1.5 m, the wet end.

So the design question is empirical: **is the real product-versus-measured error
in DRAINMOD's soil input a magnitude error or a shape error?** If magnitude,
Diab's null applies and there is no paper.

### The measurement

For each of the stratified spodic profiles, a spodic layer plus at least one
other measured layer, with complete van Genuchten curves, the layered
drained-volume relation was computed under hydrostatic equilibrium,

```
V(d) = ∫₀ᵈ [θs(y) − θ(y, h = d − y)] dy
```

from the measured curves and from each product's curves, at 1 cm steps to 150 cm.
Each product relation was then projected onto the measured one:

```
c         = ⟨V_p, V_m⟩ / ⟨V_m, V_m⟩       best single scale factor
magnitude = |c − 1|                        the part pure rescaling explains
shape     = ‖V_p − c·V_m‖ / ‖V_m‖          the part no rescaling can remove
```

A ±30% multiplicative perturbation is, on this decomposition, exactly
magnitude = 0.30 and shape = 0.

The same decomposition was applied to **Sy(d) = dV/dd**, the drainable porosity
profile, the quantity Paper 1 measured, and the quantity DRAINMOD is most
sensitive to for drain flow, and separately to Sy restricted to the depth band
of the spodic horizon.

### The result

Medians over profiles. `n` is the number of profiles where that product supplies
a complete curve for every layer.

| product | n | V(d) scale | V magn | V shape | Sy scale | Sy magn | **Sy shape** | Sy band shape |
|---|---|---|---|---|---|---|---|---|
| CoGTF | 282 | 0.944 | 0.098 | 0.042 | 0.935 | 0.107 | **0.146** | 0.084 |
| POLARIS | 292 | 1.345 | 0.350 | 0.160 | 1.126 | 0.166 | **0.361** | 0.174 |
| ROSETTA 3 | 277 | 1.118 | 0.166 | 0.070 | 1.041 | 0.139 | **0.227** | 0.131 |
| gSSURGO | 150 | 0.970 | 0.204 | 0.080 | 0.881 | 0.200 | **0.217** | 0.118 |
| Schaap et al. | 110 | 0.629 | 0.379 | 0.038 | 0.623 | 0.377 | **0.141** | 0.088 |
| SOLUS + ROSETTA | 228 | 1.314 | 0.320 | 0.099 | 1.184 | 0.202 | **0.310** | 0.173 |

Fraction of the error that rescaling cannot remove, on Sy(d):

| product | shape / (shape + magnitude) | profiles above 0.5 |
|---|---|---|
| POLARIS | **0.64** | 216 of 292 |
| ROSETTA 3 | **0.61** | 190 of 277 |
| CoGTF | **0.60** | 178 of 282 |
| SOLUS + ROSETTA | **0.59** | 153 of 228 |
| gSSURGO | **0.54** | 84 of 150 |
| Schaap et al. | 0.28 | 28 of 110 |

### What this establishes, and what it does not

**Establishes: on drainable porosity, shape is the majority of the error for five
of six products.** Between 54% and 64% of what the products get wrong about Sy(d)
survives the best possible rescaling. A magnitude-only perturbation cannot reach
it. Schaap et al. is the exception at 0.28, and its error is dominated by a scale
factor of 0.623: it underestimates the whole relation by 38%.

The parameter comparison shows why. On the 589 measured spodic layers, medians:

| | measured | POLARIS | gSSURGO | ROSETTA | SOLUS+R | CoGTF | Schaap |
|---|---|---|---|---|---|---|---|
| α, cm⁻¹ | **0.0223** | 0.0863 | 0.0726 | 0.0310 | 0.0357 | 0.0212 | 0.0216 |
| air-entry 1/α, cm | **44.9** | 11.6 | 13.8 | 32.3 | 28.0 | 47.2 | 46.3 |
| n | **1.800** | 1.560 | 1.479 | 2.691 | 3.780 | 2.415 | 1.603 |
| θs | **0.400** | 0.428 | 0.390 | 0.366 | 0.407 | 0.395 | 0.407 |

**θs, the magnitude anchor, is close to right in every product.** What is wrong
is α, by up to a factor of four, and n, by up to a factor of two. Those are the
two parameters that set *where the curve drops and how steeply*. The products get
the amount of water right and the shape of its release wrong.

**Does not establish that the shape error is large in absolute terms.** Only
POLARIS (0.361) and SOLUS+ROSETTA (0.310) exceed the 0.30 that Diab perturbed as
magnitude. CoGTF (0.146), Schaap (0.141), gSSURGO (0.217) and ROSETTA (0.227) do
not. **The claim is about which component the error occupies, not about it being
bigger.** Stating it otherwise would be an overclaim and a reviewer would catch it.

**Does not survive integration.** On V(d) the shape errors collapse to 0.04–0.16
and magnitude dominates. Integrating Sy over depth smooths the shape error away.
This matters, because DRAINMOD ingests V(d), not Sy(d), and the model's response
depends on the *slope* of V at the current water table. **Whether a shape error
that is visible in the slope but small in the integral moves a simulated water
table is precisely the open question, and it could go either way.**

**And the shape error is in the layer-to-layer contrast, not inside the spodic
layer.** Restricted to the spodic band, shape errors fall to 0.084–0.174, below
their whole-profile values. Within a single layer there is one curve and a scale
factor absorbs most of the mismatch; the residual structure lives in the
*transition* between the Bh and the horizons around it. That is the cementation
signal, and it determines the perturbation design below.

### The design that follows

**Real arms.** Six products against measured, on the stratified spodic profiles.
These are not synthetic perturbations: they are the shape errors the products
actually make, and their sizes are tabulated above.

**Synthetic ladder, to locate the detection floor.** Perturb **only the spodic
layer's α and n**, holding θs and θr and holding every other layer at measured.
This perturbs the layer-to-layer contrast, which is where the product shape error
was just shown to live. Graded so that the resulting `Sy_shape` spans 0 to 0.50,
bracketing the observed product range (0.141 to 0.361). Reported as simulated
response against `Sy_shape`, so the product arms can be read off the same axis.

**Negative control, and it is a real gate.** A uniform ±30% multiplicative
perturbation of θ at all heads in all layers: Diab's perturbation exactly. **This
must reproduce a null.** If it produces a response comparable to the shape ladder,
then DRAINMOD does not distinguish shape from magnitude, the entire framing
collapses, and that must be reported rather than worked around.

**Positive control.** Lateral Ksat, which Workman & Skaggs found dominant at
tensions 0–1.5 m and which DRAINMOD's own developers calibrate first. If the
shape ladder produces no response and Ksat does, the model is working and the
retention curve genuinely does not matter.

---

## Decision 2: the number that decides whether there is a paper

Between-source spread means nothing on its own. It is reported **as a ratio to
the model's own error against observation**, which no paper in
[`REFERENCES.md`](../REFERENCES.md) does: Silwimba et al. (2025) explicitly
declines to, and Baroni et al. (2017) does not either.

### Definition

Per site *i*, over the simulation period, with *S* soil sources:

- **σ_source**: on each day *t*, the standard deviation across sources of
  simulated water-table depth; then the root mean square of that over days.
- **ε**: the RMSE of the across-source **mean** simulated series against the
  observed series.
- **R = σ_source / ε.**

R is dimensionless and directly interpretable. **R ≥ 1** means changing the soil
data source moves the prediction at least as much as the model misses reality, so
the choice is decision-relevant. **R < 1** means the source choice sits below the
model's own error floor.

### Second response variable, which is the management one

Days per year the water table is within **30 cm** of the surface. Threshold fixed
now and not to be revisited: it is the NRCS Forage Suitability Group
G156BC141FL wet-period range for Florida flatwoods (0–1 ft), and grazing
trafficability is decided in that band.

- **Δ_source**: range across sources of the predicted days-per-year.
- **β**: absolute bias of the across-source mean against observed days-per-year.
- **R_days = Δ_source / β.**

Qasemipour et al. (2026, *SERRA*) is the reason two variables are needed: they
found identical NSE and PBIAS across four soil databases while prediction
uncertainty diverged sharply at the extremes. A fit statistic will not detect
this on its own.

### The decision rule, fixed in advance

| outcome | what is written |
|---|---|
| R ≥ 1 **or** R_days ≥ 1 | the soil data source dominates model error in the spodic horizon; the primary result |
| both < 1, shape ladder responds | the source choice is real but below the model's error floor: reported as a bounded negative, with the ladder showing what shape error *would* be needed |
| both < 1, shape ladder flat, Ksat control responds | **DRAINMOD is insensitive to retention-curve shape in this system.** Diab's null extends to Spodosols. Published as a negative, and it closes the question rather than leaving it open |

The third row is a real possible outcome and it is not a failure. It would mean
Paper 1's finding is true about the soil and irrelevant to the model, which is
worth knowing and is currently unknown.

### Also to be reported, not as a control but as a finding

**What calibration must invent to rescue each source.** SWATDRAIN's own
calibration procedure varies "the amounts of drainage volume–water table depth
curve layer by layer" (thesis Ch. 5). Askar et al. (2020) absorb unmodelled
macropore flow by "increasing the soil matrix hydraulic conductivity during the
model calibration." So the object under study is treated as a free parameter by
the field.

Therefore: run the uncalibrated arm as primary, then calibrate each source arm to
the observed water table and report **the drainable porosity that calibration
assigns to the spodic horizon, against the measured distribution over the
stratified spodic profiles.** If recovering the observed water table from a
product's inputs requires a spodic drainable porosity outside the measured range,
that indicts standing practice using the field's own workflow, and it is a
stronger result than a spread statistic.

---

## What is not decided here

- **The Ke fork.** Whether 23 cm/day or 793 cm/day is the anomaly needs an
  auger-hole or piezometer measurement of *lateral* Ks at a real site. Until then
  the measured arm may simulate an undrained field for reasons that have nothing
  to do with the retention curve. See [`11-positioning.md`](11-positioning.md) §6.
- **The sites.** [`10-geometry-screen.md`](10-geometry-screen.md) established that
  the USGS well network cannot validate this: 2 of 68 wells sit in a drained block
  in farmed ground, neither a Spodosol. The replacement population is not chosen.
- **Whether any of this needs SWATDRAIN.** On present evidence it does not, and
  [`11-positioning.md`](11-positioning.md) §1 says why.
