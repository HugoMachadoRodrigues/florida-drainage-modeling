# Paper 2, in one page

The paper that is already sitting on the disk. It needs no drainage model, no
monitoring well, no site population, and no answer to the Ke question, which is
why it comes before everything else in this repository.

---

## Title, working

**Published soil hydraulic products misplace the depth at which a cemented spodic
horizon begins to release water**

## The correction that produced this title

The first version of this document claimed the product error was a **shape**
error. **That was wrong, and a reviewer would have caught it immediately.**

In soil physics, "scale" means scaling of the **pressure-head axis**: that is
α, while n, m and λ are the shape parameters, and θs and θr are the scale
parameters on the water-content axis (Haverkamp et al. 2005, *SSSAJ* 69;
Lassabatère et al. 2006, *SSSAJ* 70). An α wrong by four times is a **horizontal
relocation** of the drainable porosity profile, and a projection that fits only a
vertical factor scores that relocation as "shape" **by construction**.

The evidence was already inside the first table and went unread: the "shape"
fraction tracked the α error (POLARIS 0.64 with α 3.9× too high) and not the n
error (Schaap 0.28 with α correct and a comparable n error).

Refitting over the two-parameter family V_p(d) ≈ c·V_m(d/λ) settles it. Because
each residual is orthogonal to the fitted subspace, the squared norms add.

## The question, in one sentence

When a pedotransfer function fails on a cemented horizon, does it get the amount
of water wrong, the **depth** at which that water is released wrong, or the form
of the release wrong?

## What is already computed and on disk

**The three-way partition of squared error in the drainable porosity profile
Sy(d) = dV/dd**, over stratified spodic profiles, λ searched on 0.05–20 with no
solution at a grid edge:

| product | n | λ median (IQR) | amplitude | **depth displacement** | irreducible shape |
|---|---|---|---|---|---|
| POLARIS | 292 | 0.27 (0.27–0.46) | 0.23 | **0.49** | 0.15 |
| SOLUS + ROSETTA | 228 | 0.80 (0.59–1.05) | 0.32 | **0.38** | 0.14 |
| ROSETTA 3 | 277 | 0.84 (0.69–1.05) | 0.29 | **0.37** | 0.16 |
| CoGTF | 282 | 1.05 (0.27–1.28) | 0.32 | **0.35** | 0.17 |
| gSSURGO | 150 | 0.27 (0.27–0.85) | 0.42 | **0.34** | 0.15 |
| Schaap et al. | 110 | 0.94 (0.27–1.82) | **0.87** | 0.10 | 0.03 |

**Irreducible shape is 14–17% of the squared error, and 3% for Schaap.** The
shape claim does not survive. What survives is larger and easier to explain:
**depth displacement is 34–49% for five of six products**, and it is the single
largest component for POLARIS.

λ below 1 means the product's Sy profile is **compressed toward the surface**.
At λ ≈ 0.27, POLARIS and gSSURGO need roughly a quarter of the true depth to
release the same drained volume.

**The parameter comparison says the same thing in units a soil scientist reads
directly.** Medians on 589 measured spodic horizons:

| | measured | POLARIS | gSSURGO | ROSETTA 3 | SOLUS+R | CoGTF | Schaap |
|---|---|---|---|---|---|---|---|
| **air entry 1/α, cm** | **44.9** | **11.6** | **13.8** | 32.3 | 28.0 | 47.2 | 46.3 |
| n | 1.800 | 1.560 | 1.479 | 2.691 | 3.780 | 2.415 | 1.603 |
| θs | 0.400 | 0.428 | 0.390 | 0.366 | 0.407 | 0.395 | 0.407 |

**The measured horizon begins to release water at 45 cm. POLARIS says 12 cm and
gSSURGO says 14 cm.** In Florida flatwoods the seasonal high water table sits at
0–30 cm below surface (NRCS Forage Suitability Group G156BC141FL), so the error
is a first-order misplacement inside precisely the depth band that governs
grazing, trafficability and drainage design.

**On V(d) the error is almost pure amplitude**: 0.81 to 0.99 of the squared
error, with irreducible shape at 0.00–0.01. Integrating over depth destroys the
displacement signal. That is why the paper must report Sy(d), and it is also the
reason the sensitivity literature has not seen this.

**This sits inside an established framework rather than inventing one.** BEST
(Lassabatère et al. 2006, 435 citations) is built on the premise that **shape
parameters are texture-dependent and therefore predictable by pedotransfer, while
scale parameters are structure-dependent and must be measured in the field.** The
result above is that premise holding, and biting: the products derive everything
from texture, and they fail on precisely the component BEST says texture cannot
supply. Cementation is structure. Haverkamp et al. (2005) independently found θs
"a robust fitting parameter regardless of parameterization", which is the other
half of the table.

**The closest published relative, which must be cited in the Introduction.**
Lehmann, Bickel, Wei & Or (2020), *WRR* 56, e2019WR025963: ROSETTA3 parameters
pass conventional fit statistics while a derived integral quantity, the stage-1
evaporation length, which is essentially 1/α: is unphysical over roughly 30% of
global land, and they respond by constraining α during fitting. **This paper is
that argument with drainage in place of evaporation and a cemented taxonomic
subset in place of the globe.** Say so explicitly or a reviewer will.

**The method is not new and must not be presented as new.** The projection is a
regression-through-the-origin sum-of-squares split; the two-parameter version is
the diagnostic form of relaxed Miller–Miller scaling (Miller & Miller 1956;
Warrick et al. 1977), with Kosugi & Hopmans (1998) supplying the theory that
similar-media scaling succeeds only when shape is identical, so the post-scaling
residual *is* the shape mismatch. Lead instead with **Lin's concordance
decomposition ρc = r · Cb**, since Paper 1 already reports Lin's ≤ 0.06 and
decomposing it is free and standard vocabulary.

**The community's own gap statement, for the first paragraph.** Weber et al.
(2024), *HESS* 28:3391–3433: pedotransfer performance is judged by "a limited
number of general goodness-of-fit metrics (e.g. R², RMSE) of individual soil
parameters", which leaves performance "opaque".

Code: [`../scripts/shape_vs_magnitude.R`](../scripts/shape_vs_magnitude.R).
Data: `archive/superseded-run/shape_vs_magnitude.csv`, `archive/superseded-run/shape_three_way.csv`.

## What is missing to be a manuscript

1. **One figure that carries the argument.** The measured Sy(d) profile against
   two product profiles for a representative Bh, with the 0–30 cm water-table band
   shaded. Someone should see the displacement without reading a number.
2. **A bootstrap null for the partition.** The three shares are medians over
   profiles with no uncertainty attached. Resample profiles to get intervals, and
   confirm the displacement share is separable from amplitude.
3. **Terminology, defined in the second paragraph.** State the Haverkamp /
   Lassabatère convention explicitly, note that Weber et al. (2024) call α and n
   jointly "the van Genuchten shape parameters", and then use *amplitude*,
   *depth displacement* and *irreducible shape* as defined on Sy(d) rather than on
   the parameters. Half the reviewers use each convention.
4. **The reference's own limits, stated.** These are laboratory curves on cores.
   `ksat_method` is `unknown` for all 6,008 Florida records, and the Florida block
   is 39.6% of global GSHP, so anything trained on it is being tested partly on
   its own training data. All of it is already documented in
   [`02-data-inventory.md`](02-data-inventory.md) and has to appear in the paper.
5. **One boundary check.** Fatichi et al. (2020, *Nat. Commun.*) concluded that
   soil structure's effect on retention is "relatively minor". These horizons are
   opposite-sign structure: loss of coarse pores by cementation, not macropore
   gain, and that has to be said, or the paper reads as accidentally
   contradicting a *Nature Communications* result.

## What it explicitly does not need

DRAINMOD. SWATDRAIN. The 68 wells, which
[`10-geometry-screen.md`](10-geometry-screen.md) showed cannot validate a field
drainage study. A drain spacing. A crop file for bahiagrass. An answer to the
laboratory-versus-mapped Ksat fork. Any of the three things still blocking the
drainage paper.

## Where it goes

**Vadose Zone Journal.** It runs a standing Soil Hydraulic Properties focus topic
and published Schaap et al. (2024), one of the six products evaluated here,
with property-level validation and no simulation. So a benchmark without a model
is unambiguously in scope, which is the question that decided whether this paper
can be written before the drainage work.

## And then the next one

The drainage paper becomes Paper 3, and its question narrows to something that
follows directly from this one: **does a depth
displacement of the drainable porosity profile, invisible in the integral, and
placing the onset of drainage at 12 cm instead of 45 cm: move a simulated water
table?** That is
already pre-registered in [`12-preregistration.md`](12-preregistration.md),
including the outcome, a flat response, that would close the question with a
negative. It can wait for the sites and the auger without blocking anything.
