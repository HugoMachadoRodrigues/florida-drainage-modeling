# Positioning: SWATDRAIN, DRAINMOD-GRASS, and the prior art that says this does not matter

What the neighbouring models actually do, where the gap is, and what the prior
art actually says once read rather than cited from an abstract.

Everything below was verified against primary sources in July 2026. Anything
that could not be reached is marked. Several paywalls (ScienceDirect, Wiley,
Springer) returned 403, so a number of full texts are still unread and are
listed as such.

---

## 1. SWATDRAIN

**Golmohammadi, G., Prasher, S.O., Madani, A., Rudra, R.P., & Youssef, M.A.
(2016).** *Biosystems Engineering* **141**, 31–47.

**Cite the thesis, not the paper, for anything internal.** The 2014 McGill PhD
is openly available (DOI `10.82308/26419`), is far more detailed than any
journal version, and all three journal versions are paywalled. The thesis and
the published abstract **disagree on tile-flow NSE and PBIAS**, so name the
source for any performance figure.

### What it is

DRAINMOD inserted as an **alternative branch** of SWAT's subsurface hydrology
module, not a replacement. A new Fortran subroutine `DrainM.f`, selected by two
flags:

| flag | 0 | 1 | 2 |
|---|---|---|---|
| `ITDRN` (tile drainage) | original SWAT | Moriasi Hooghoudt/Kirkham | full DRAINMOD |
| `IWTDN` (water table depth) | original SWAT | Moriasi | full DRAINMOD |

SWAT keeps infiltration and surface runoff, PET, channel routing, lateral flow,
and the shallow and deep aquifers. DRAINMOD takes over, **for tile-drained HRUs
only**, the tile flux, water table depth, actual ET, profile soil water, and
freeze/thaw. SWAT's computed infiltration is handed to DRAINMOD as its
"precipitation" through `PCPINFL`, and DRAINMOD's surface depression storage is
set very large to stop it generating its own runoff.

### It does read a retention curve

This corrects an assumption made earlier in this project. SWAT's `.sol` is a
capacity model — `SOL_AWC`, `SOL_K`, `SOL_BD`, `SOL_Z` — with no retention
curve, so the natural guess is that a curve cannot reach SWATDRAIN's drainage
term. **That guess is wrong.** Thesis §4.3.1.1, verbatim:

> In addition to soil input files in the SWAT model (.SOL file), SWATDRAIN
> requires two input files which are used as soil input files in the DRAINMOD
> model (.SIN and .MIS files). For each soil type in the watershed, these two
> input files are prepared using Rosetta or SoilPrep Programs.

And §4.3.1.2.5: the water table depth is converted through **van Genuchten** to
a moisture content per layer, and that overwrites `SOL_ST`, SWAT's stored-water
state variable. The curve is not decorative — it sets the state variable.
§4.4: "the soil water content follows the soil retention curve, unlike the
standard SWAT, which usually underestimates the soil water content."

Only `IWTDN = 2` does this. At `IWTDN = 1` the water-table factor is derived
from porosity minus field-capacity water content; at `0` the profile fills to
field capacity. **That contrast is itself a usable experimental factor.**

### What it never asks

Where the curve comes from. The sole documented path is **Rosetta** — a
texture-driven pedotransfer function with no term capable of expressing
cementation. And the developers treat the resulting relation as adjustable.
Thesis Ch. 5, verbatim:

> Water table depth calibration in SWATDRAIN was carried out by varying the
> amounts of drainage volume–water table depth curve layer by layer.

**The object this project claims is source-sensitive is the object the field
treats as a free parameter.** That is simultaneously the strongest argument for
the study and the sharpest attack on it. See §5.

### Why it will not carry the argument

- No public code. GitHub, Zenodo and `swat.tamu.edu` all negative.
- No independent user in ~25 citations; every application is
  Golmohammadi / Rudra / Prasher.
- Every test site is Ontario, loam to clay loam, drains at 1 m depth and
  15–20 m spacing. Developer framing is a guideline "for cold humid regions".
- **It does not displace SWAT's shallow-aquifer routine.** Thesis Table 6.4
  carries `Latflow` and `Gflow` as live terms beside `Tflow`, so `ALPHA_BF`,
  `GW_DELAY` and `RCHRG_DP` can absorb a soil-driven difference without it
  reaching streamflow.
- Two averaging steps stand between a profile and the output: soil map unit →
  representative profile → HRU → area-weighted watershed. Noa-Yarasca et al.
  (2025) measured what that does — SSURGO-versus-POLARIS agreement was "very
  good" in 88.9% of sub-basin comparisons and **collapsed to 42.9% and 33.3% at
  field scale**.

Cite it in the introduction as the reason a retention curve reaches a watershed
drainage term at all, which is real and is something standard SWAT cannot do.
Do not make it the primary experiment.

*Unread: the journal full text (ScienceDirect 403); the field-level contents of
`.SIN` versus `.MIS`; which SWAT base version it forks.*

## 2. DRAINMOD-GRASS

**Tian, S., Youssef, M.A., Chescheir, G.M., Skaggs, R.W., Cacho, J., &
Nettles, J. (2016).** *Environmental Modelling & Software* **84**, 226–239.

**The model name appears only inside the paper, never in the title.** A title
search returns nothing, and one verification pass in this project's own research
consequently reported the model as non-existent. It exists: confirmed against
Crossref, OpenAlex, OSTI 1396566, and DOE final technical report OSTI 1437923,
which states that "the tree growth module in DRAINMOD-FOREST was replaced" by a
grass growth module. An earlier version of
[`09-gap-resolutions.md`](09-gap-resolutions.md) listed Sun as an author; he is
not one.

### What it is

DRAINMOD-FOREST with the tree growth module swapped for a process-based
perennial grass module: GPP from maximum quantum use efficiency and intercepted
radiation under temperature, water and nitrogen constraints; respiration
subtracted to give NPP; NPP allocated to leaf, stem, root and a **non-structural
carbohydrate pool** that funds leaf emergence the following season, which is how
perennial regrowth from reserves is represented. Litter and root turnover feed
the DRAINMOD-N II soil carbon and nitrogen pools; LAI feeds Penman-Monteith
canopy conductance.

It answers biomass yield, net N mineralisation and N export questions that plain
DRAINMOD cannot, because plain DRAINMOD carries vegetation only as a prescribed
rooting depth and a stress-day-index yield routine.

### What it leaves untouched

**The hydrology is unmodified DRAINMOD.** Green-Ampt infiltration,
Hooghoudt and Kirkham drainage, and the drained-volume-versus-water-table
relation derived from the soil water characteristic under a hydrostatic
assumption. The layer inputs are the same: effective lateral Ksat, drainable
porosity, saturated and wilting-point water contents.

### Why it is not a tool this project can pick up

- **One validation, ever.** Three replicated 0.8 ha switchgrass plots, Lenoir
  County NC, 2009–2013, on Pantego and Rains fine-loamy Ultisols. Daily
  water-table NSE 0.86, soil moisture 0.7, soil temperature 0.9.
- **Never Florida, never bahiagrass, never grazed pasture anywhere.** Grazing is
  not simulated and is not mentioned in any reachable source. Of 14 citing
  works, none re-parameterises the model.
- **No published parameter set except switchgrass** ('Alamo' ecotype) at that
  one site.
- **The code is not distributed.** NCSU's model roster lists FLD&STRM, DRAINLOB,
  DRAINMOD-S, DRAINWAT, DRAINMOD-N, DRAINMOD-NII, DRAINMOD-DUFLOW, WATGIS,
  DRAINMOD-GIS and DRAINMOD-W — and neither GRASS nor FOREST nor DSSAT.
- The input burden is the full DRAINMOD-N II carbon and nitrogen set plus soil
  temperature plus roughly a dozen grass physiology parameters.

It is a citation for *why a dynamic grass module would matter*, not an engine.

*Unread: the paper body (ScienceDirect 403 on three routes), so the crop
parameter table, the harvest implementation, and whether the GRASS build reads a
standard `.SIN` are inferred from the DOE report and the DRAINMOD-FOREST paper.*

## 3. The family has a frozen soil core

Audited: DRAINMOD base (Skaggs 1978/1980), -S, -N, -N II, -FOREST, -DSSAT, -P,
-GIS, -DUFLOW, -W, DRAINLOB, DRAINWAT, SWATDRAIN, and the macropore and cold-
conditions modifications.

**Every addition is plant, nitrogen, carbon, phosphorus, salt, sediment, or
spatial and routing structure layered on a soil water core that is still
Skaggs (1978).** No variant revisited the drained-volume relation, the soil
water characteristic representation, or the pedotransfer route into them.

Two variants reach the core and neither is a counterexample:

- **Askar et al. (2020)**, macropore flow, *Agric. Water Manage.* 242. Closest
  any variant comes, and it explicitly does not: macropore flux is
  Hagen-Poiseuille, water enters only from the ponded surface, routes straight
  to the drains with **zero matrix interaction**, and only the surface water
  balance equation changed. The new parameters are geometric, not hydraulic.
- **Luo, Skaggs & Chescheir (2000)**, cold conditions, *Trans. ASAE*
  43(6):1569–1582. This one genuinely does modify hydraulic conductivity and
  infiltration — but as a **state-dependent multiplier on an already-supplied
  Ksat**, driven by ice content. It does not change how properties are
  represented, parameterised or obtained, and has no more ability to express
  cementation than the 1978 core.

### DRAINMOD-urban: resolved, and it cuts both ways

**Diab, G., Brown, R.A., Hunt, W.F., & Hathaway, J.M. (2025).** Drainmod-urban
for bioretention hydrology: a comprehensive sensitivity analysis. *Journal of
Hydrology* **663**, 134138. DOI
[10.1016/j.jhydrol.2025.134138](https://doi.org/10.1016/j.jhydrol.2025.134138).
NSF grant 1553475. *Full text read.*

This was flagged as the one variant that plausibly *had* to revisit the soil
hydraulic representation. **It did not.** DM-Urban (Lisenbee et al., 2020) uses
the soil water characteristic curve exactly as DRAINMOD does — to derive
Green-Ampt infiltration parameters and to compute the volume drained at each
water table level. Underdrain flow is still Hooghoudt and Kirkham. **The
frozen-core claim in this section survives.**

But the paper matters twice over, once in each direction.

#### It states this project's argument better than this project has

Verbatim, §2.2, on why DM-Urban derives drained volume from the SWCC:

> This is an improvement over other models, where volume of water drained from
> the media is estimated as the difference between water content at saturation
> and field capacity which can yield a large error. For instance, Brown et al.
> (2013) compared this approach to volume of water drained estimate using the
> SWCC and found that the percent error in drained volume estimates ranged
> between **−6017 %** to −14 % at shallow water table depth where capillary rise
> occurs to −14 % at a higher water table depth below the soil surface.

Two things follow.

**The shortcut fails worst in exactly the Florida flatwoods regime.** The −6017%
error is *at shallow water table depth where capillary rise occurs*. NRCS Forage
Suitability Group G156BC141FL puts the seasonal high water table at 0–30 cm below
surface in wet periods. That is the regime, not an edge case.

**And SWATDRAIN's middle branch uses precisely that shortcut.** At `IWTDN = 1`
the water-table factor is porosity minus field-capacity water content — the
approach Brown et al. (2013) measured as wrong by up to three orders of magnitude
at a shallow water table. So the `IWTDN` = 0 / 1 / 2 contrast is not a
bookkeeping detail; it is the difference between the shortcut and the curve, and
somebody has already quantified what that difference costs.

#### It is also the strongest adverse result against this project's premise

Sobol variance-based sensitivity analysis, 10 parameters, N = 1024 (22,528 model
runs), on a bioretention cell in Nashville NC. The SWCC was perturbed by −30% to
+30% in volumetric water content **at all pressure heads**. It came out **the
least influential of all ten parameters, on every output**:

| output | SWCC S₁ | SWCC S_T | output range under ±30% |
|---|---|---|---|
| drainage volume, daily | 0.002 | 0.002 | annual ratio 0.60–0.63 |
| overflow volume, daily | −0.003 | 0.009 | 0.07–0.08 |
| drainage peak flow, 5-min | 0.002 | 0.004 | 0.53–0.60 cm/5min |
| drainage NSE, daily | 0.003 | 0.018 | **0.76–0.79** |
| drainage NSE, 5-min | 0.013 | 0.023 | 0.42–0.45 |

The paper says it plainly: "conductivities of soil layers and the SWCC fell below
the threshold for parameters fixing (S_T < 0.01)" and "the SWCC could be fixed
during calibration to any value within the specified range." Figure 9 places the
SWCC in the lowest sensitivity category for all four outputs.

**Scaling the entire retention curve by ±30% moved daily drainage NSE by 0.03.**
That is a rigorous, current, variance-based result and it is the fourth paper in
the "the soil data does not matter" line, after Borin 2000, Salazar 2008 and
Askar 2024. It must be cited and answered, not omitted.

#### The three answers, and they are specific

**1. The perturbation cannot test what this project claims.** Scaling θ by ±30%
at every pressure head is a *multiplicative* change: it scales the drained-volume
relation but **preserves its shape**. Paper 1's finding is not that drainable
porosity is 30% off — it is a concordance of ≤ 0.06, near-zero correlation, and
it is localised to the narrow depth band where the Bh sits. A uniform scaling
cannot produce that, so this analysis has not tested it. **Any Paper 3 design
must perturb curve shape in a depth band, not curve magnitude everywhere, and
must say why.**

**2. The system is engineered to make storage irrelevant.** Sixty centimetres of
bioretention media (Ksat 4.5–5.5 cm/hr) over sand (15) over gravel (200), with an
underdrain, and a **drainage coefficient calibrated to 500 cm/day — deliberately
set large "to avoid restricting the drainage rate"**. When the outlet is
unrestricted, storage properties cannot control the output; water leaves as fast
as it arrives. What dominated instead was seepage geometry (thickness of the
restricting layer, S_T = 0.847 for daily drainage NSE) and ponding depth. A
Florida flatwoods pasture has no underdrain, no gravel layer and no engineered
media: the perched water table on the Bh *is* the hydrology, and the restrictive
layer is the thing being parameterised rather than a calibration nuisance.

**3. The regime is different, by the paper's own citation.** See the −6017%
figure above — it is largest exactly where this project works and smallest where
that cell works.

**What this does not excuse.** These are answers, not a dismissal. A reviewer can
reasonably say that the burden is now on this project to demonstrate a shape
perturbation that matters where a magnitude perturbation did not, in a system
where the drainage outlet is restrictive. That demonstration is the paper.

## 4. The gap

> Both models elaborate what sits *on top of* the soil hydraulic core — a
> watershed and a routing scheme in one case, a plant and a carbon-nitrogen
> cycle in the other — while neither interrogates where the soil hydraulic
> numbers come from, and neither has been run on a soil where the pedotransfer
> route is structurally wrong rather than merely imprecise.

Supporting evidence, by weight:

- The frozen-core audit above.
- **The soil-source literature is small.** Salazar et al. (2008) enumerates the
  prior art as of that date: Workman & Skaggs 1994, Borin et al. 2000,
  Öztekin 2002, Singh et al. 2006, Yang 2008. Add Askar et al. 2024. **Not one
  examined a cemented horizon, a Spodosol, a gridded product, or drainable
  porosity as the failing quantity.**
- **The failing quantity is the sensitive one.** DRAINMOD's developers calibrate
  lateral Ksat and the volume-drained relation first because the predictions are
  most sensitive to them, and the sensitivity literature ranks drainable
  porosity slightly *above* conductivity for drainflow rate. That is exactly
  where Paper 1 found every product failing in the spodic horizon (CCC ≤ 0.06).
- **Nobody ratios between-source spread against model-versus-observation error.**
  Silwimba et al. (2025, *GMD* 18:7707) explicitly declines to; Baroni et al.
  (2017, *HESS* 21:2301) does not either; Rossiter et al. (2022, *SOIL* 8:559)
  compared SoilGrids, POLARIS and gNATSGO on **topsoil pH only**, chosen as a
  best case, and does not treat hydraulic properties.
- **Nobody has carried a known property-level failure through to model output.**
  Gupta et al. (2021, *ESSD* 13:1593) report random-forest PTF concordance of
  **CCC 0.72 against laboratory Ksat and CCC 0.10 against field Ksat**.
  Lab-trained hydraulic products have essentially no skill against field
  behaviour. That is established, by others, at the property level. The
  drainage-model consequence is unclaimed.

## 5. The prior art, read in full — and it does not say what it looked like

**This section previously claimed the project was "attempting to falsify three
papers, two of them with Skaggs as coauthor". That was wrong, and reading the two
papers is what corrected it.** They are not adverse. Each declares a boundary
condition, in the authors' own words, and a Florida flatwoods Spodosol falls
outside every one of them.

### Workman & Skaggs (1994) is this project's thesis, written by Skaggs

**Workman, S.R. & Skaggs, R.W. (1994).** Sensitivity of water management models
to approaches for determining soil hydraulic properties. *Transactions of the
ASAE* **37**(1), 95–102. *Full text read.*

Measured versus estimated θ(h) and K(h) driven through DRAINMOD and PREFLO. Six
input data sets — measured θ(h) or θ(h) predicted from texture (Baumer), crossed
with measured K(h), K(h) from Millington-Quirk on measured θ(h), and K(h) from
texture — on three soils: Aycock clay loam (30% clay, 45% sand), Coxville sandy
clay loam (32% clay, 63% sand), and Upland sand (3.4% clay, 88.8% sand). Three
years of Aurora NC weather, 1,180 mm mean rainfall. Drain depth 1,000 mm,
spacing 15/25/35 m, 500 mm from drain to restrictive layer, Ksat 7.2/16.3/77.5
mm/hr.

The abstract's last sentence is the sentence this project has been trying to
write:

> **The ability to simulate soil-water storage and movement with PREFLO or
> DRAINMOD was more a function of input data accuracy than the model.**

**So the framing is extension, not correction.** Skaggs established in 1994 that
input data accuracy dominates model choice in DRAINMOD. This project asks where
that accuracy fails structurally, and it can cite Skaggs for the premise.

**And it already made the shape-versus-magnitude distinction.** From the
introduction, on the two prior sensitivity studies:

> In both studies, the sensitivity to the K(h) relationship was investigated by
> altering the magnitude of the K(h) values while maintaining the original shape
> of the relationship. **Thus, the sensitivity to the shape of the K(h)
> relationship was not studied.**

They then studied shape, and found it matters. Summary: "Both models were
sensitive to intermediate values (or shape) of the K(h) relationship in the
prediction of ET. Errors in simulated ET caused subsequent errors in simulated
D." Abstract: "The models were most sensitive to differences in the K(h) data at
tensions between 0 and 1.5 m."

That closes a thirty-one-year arc. **Workman & Skaggs warned in 1994 that a
magnitude-only perturbation does not test shape sensitivity, and Diab et al.
(2025) then perturbed the SWCC by ±30% at all heads — a magnitude-only
perturbation — and reported it insensitive.** The criticism of the 2025 result in
§3 is not this project's invention; it is Skaggs's, from 1994.

**The adverse half, and its boundary.** Deviations in annual ET and drainage
reached roughly ±100 mm on baselines of 457 mm (Aycock) and 437 mm (Coxville) —
over 20%. But for the Upland **sand**, "the estimation procedures seemed to
provide data in close agreement to the measured values... with the one exception
being saturated water content", and deviations were small. The stated reason:
"Because of the high saturated hydraulic conductivity of the Upland soil, most of
the rainfall was predicted to infiltrate for all data sets." **The sand where
estimation worked was a free-draining sand at 186 cm/day.**

### Borin et al. (2000) carves out this project's case by name

**Borin, M., Morari, F., Bonaiti, G., Paasch, M., & Skaggs, R.W. (2000).**
*Agricultural Water Management* **42**(3), 259–272. *Full text read.*

DRAINMOD 5.0, Padova, a **fulvi-calcaric Cambisol**, loamy in the upper 80 cm,
silt rising to 68–75% at 2–2.4 m. Lateral Ksat 4.2 cm/hr **by the auger-hole
method** — a field measurement, not a core. Drains at **8 m spacing**, 0.85 m
depth. **No calibration attempted.** Three hypotheses: H1, texture and porosity
of the top 30 cm only; H2, the same estimation applied to five layers to 200 cm;
H3, measured retention curves and Ksat.

The conclusion carries its own boundary condition, verbatim:

> It should be pointed out, however, that **the soil profile was quite
> homogeneous in the first layers** and that the average water table depth was
> 111 cm. In this case, the good agreement in the low portion (<100 cm tension)
> of the estimated and measured water retention curves allowed a relatively
> accurate description of the relationships between drainage volumes and water
> table depth.

And, twice more:

> ...a quick and easy survey of the main physical properties of the top soil could
> be sufficient for mapping a territory in relation to its suitability to
> drainage, using the DRAINMOD model, **at least in soils where the profile is
> homogeneous.**

> As a consequence, the authors believe that, **if the model has to be used for
> soils with heterogeneous profile, a better description, as in H2, could be
> suggested.**

**Borin et al., with Skaggs as coauthor, recommend exactly what this project
proposes, for exactly the profile type this project targets.** A flatwoods
Spodosol with a cemented Bh at 40–120 cm is the canonical heterogeneous profile.

**The mechanism behind their null is the mechanism this project attacks.** From
§3.1: "the disagreement between measured and estimated data is greatest for
tensions between 100 and 1000 cm, with a maximum for 300 cm. In the portion of
the curve at less than 100 cm of tension, differences are not remarkable." The
null holds **because the pedotransfer function happened to get the wet end
right**, and the wet end is what governs drainable porosity under a shallow water
table. Paper 1 found that in the spodic horizon it does not: Lin's concordance
≤ 0.06 for drainable porosity. Same mechanism, opposite outcome.

**Two more things worth taking from it.**

Their H3 derived drainable porosity from the **rain-to-rise ratio**,
μ = P/ΔH, citing Kabat (1988) — the same quantity `hydroPed`'s `syrecover()`
computes. That is a published precedent for using the water-table-fluctuation
estimate as a DRAINMOD input, and it should be cited as such.

And the paper's own numbers are weaker than its abstract. Water table depth:
R² 0.68/0.69/0.68, efficiency index 0.55/0.51/**0.64** — measured data (H3)
clearly *did* improve the water table, which is this project's response variable.
Drainage volume: monthly R² only 0.43/0.46/**0.32**, efficiency index
0.39/0.42/**0.10**. "Even very limited input data gave good predictions" is
generous; for drainage volume none of the three fitted well, and H3 fitted worst.

### The pattern across all four nulls

| paper | soil / system | why it drains freely | boundary the authors state |
|---|---|---|---|
| Workman & Skaggs 1994 | Upland sand, 88.8% sand | Ksat 186 cm/day, everything infiltrates | estimates agreed *for this soil*; the two finer soils deviated >20% |
| Borin et al. 2000 | homogeneous loamy Cambisol | no restrictive layer in the profile | "at least in soils where the profile is homogeneous" |
| Salazar et al. 2008 | coarse-textured | high conductivity | "in coarse-textured soils" |
| Diab et al. 2025 | engineered bioretention media | underdrain, DC calibrated to 500 cm/day "to avoid restricting the drainage rate" | perturbed magnitude, not shape |

**Every published null was obtained in a profile that drains freely, and every
one of them declares its own envelope.** A Florida flatwoods Spodosol is
simultaneously **coarse-textured**, which is where the nulls say pedotransfer
functions work, and **vertically heterogeneous with a low-conductivity layer
inside it**, which is where the same authors say they do not. That cell is
unoccupied.

### What must still change from the original design

1. **The claim is mechanistic, not comparative.** Not "sources disagree". It is:
   *the null holds where the profile drains freely and the pedotransfer function
   gets the wet end of the retention curve right; it fails where a cemented
   horizon controls the water table and the function has no term for cementation.*
   Cite Workman & Skaggs for the premise and Borin for the carve-out.
2. **Perturb shape in a depth band, not magnitude everywhere.** This is now
   doubly required: it is what Diab et al. (2025) did not do, and it is what
   Workman & Skaggs (1994) said had to be done.
3. **Report between-source spread as a ratio to model-versus-observation error**
   against measured water table depth. No paper in this set does it. If the ratio
   does not exceed 1, there is no paper — and that has to be known before
   writing.
4. **Use a management threshold as the response variable.** Qasemipour et al.
   (2026, *SERRA*) found identical NSE and PBIAS across four soil databases while
   prediction uncertainty diverged sharply at the extremes. Fit statistics will
   not detect this. Pre-register the threshold.
5. **Water table depth, not drainage volume, is the defensible target.** Borin's
   own indices say so: measured inputs improved the water table (e.i. 0.64 vs
   0.55) while drainage volume fitted poorly under every hypothesis.

## 6. The measured-versus-mapped conductivity claim needs relabelling

[`10-geometry-screen.md`](10-geometry-screen.md) records a factor of thirty
between the measured Florida laboratory Ksat (23 cm/day in 93–97% sand) and
gSSURGO (793) and POLARIS (454). Two corrections to how that is stated.

**It is not the laboratory-versus-field artifact.** Gupta et al. (2021), *ESSD*
13:1593, Table 5, geometric means:

| texture | laboratory | field | ratio |
|---|---|---|---|
| **sand** | **157.7** | **276.6** | **1.75×** |
| loamy sand | 46.6 | 120.2 | 2.6× |
| clay | ~8 | ~110 | ~14× |

The lab-to-field gap is a structure and biopore effect, so it is **largest in
clay and smallest in sand**. The textbook value for this textural class is under
2×. A 30× discrepancy in sand is therefore not that artifact — which is a real
defence, and it can be given in one table.

**It is measured versus MAPPED, not laboratory versus field.** gSSURGO's Ksat is
a representative value assigned by particle-size class, not a measurement of
anything; POLARIS is ROSETTA output.

**And both ends are anomalous.** The measured 23 cm/day sits about **7× below**
the global laboratory geometric mean for sand; gSSURGO's 793 sits about **5×
above** it and **2.9× above** the global *field* mean. A reviewer will attack the
low side first, and the cheap explanations — core compaction, entrapped air,
fines migration during the test, sample orientation, method or unit error — are
all cheaper than four products being simultaneously wrong by 30×.

**Decide in writing which half of the 30× is being claimed, and defend the halves
separately.** The check that settles it is an independent field method at the
same site. The auger-hole or piezometer method delivers **lateral** Ks, which is
the quantity Hooghoudt needs, at the right support scale. If field lateral Ks
lands near 200–300 cm/day, the measured value is the artifact and this leg dies.
Find that out first.

The fallback that survives even if the core value is biased is **inverse
validation**: whatever conductivity and drainable porosity reproduce the observed
water-table dynamics *is* the effective field value at model support scale. That
defends the **sign** of the model error rather than the point value of a core,
and it has a precedent — Mallants et al. (1998), where every core-derived
description underestimated outflow and only scaled properties matched.

**Lead with drainable porosity, not Ksat.** The Ksat leg is one contested number
in a textural class where the products are arguably defensible. The spodic
drainable-porosity result is a concordance statistic over many samples measured
by a different method, so no single coring artifact explains both; it is the
quantity DRAINMOD is most sensitive to for drain flow; and it is where the
pedotransfer failure is mechanistic. Ksat is the supporting leg.

## 7. The collaborator is not working on SWATDRAIN

Verified from UF/IFAS and RCREC pages, the RCREC publications list, Semantic
Scholar author record 3408246, a December 2024 seminar PDF, a regional
groundwater report, and a May 2025 extension article.

Golmohammadi is Assistant Professor of Watershed Hydrology and Biogeochemistry
in Soil, Water, and Ecosystem Sciences, stationed at RCREC Ona since January
2022, on a 60% research / 40% extension appointment.

**No SWATDRAIN, DRAINMOD, or tile-drainage paper since 2020.** The last is
*Assessment of impacts of climate change on tile discharge and nitrogen yield
using the DRAINMOD model* (*Hydrology*, 2020/2021). *This is an absence-of-
evidence finding across the publications page and Semantic Scholar, not a
statement about intent.*

The active programme is three lines:

1. **MODFLOW + MT3D groundwater flow and nitrate transport** on cattle-ranch
   landscapes, with own instrumentation at RCREC Ona, the DeLuca Preserve and
   Buck Island Ranch. Seven BMP scenarios already run through the calibrated
   model and ranked by multi-criteria decision analysis. The named model inputs
   are about five fields, **one of which is horizontal hydraulic conductivity**.
   *The source of those conductivity values is not stated on any document
   reached — this is the single most load-bearing unknown for positioning.*
2. **Groundwater vulnerability**, improving the DRASTIC index with land use,
   nitrate and interpretable AI, targeted at the surficial aquifer system.
   DRASTIC takes the same property twice: **A** (aquifer media) and **C**
   (hydraulic conductivity), plus **S** (soil media).
3. **AI/ML hydrologic forecasting**, which dominates the 2023–2026 output.

Funding confirmed: Florida Cattle Enhancement Board, "Mitigation strategies for
groundwater quality improvement in grazing lands of Florida", $56,707.

### Two consequences for how this work is pitched

**A methodological one.** The demonstrated method of choice since 2022 is
data-driven. A pitch framed as "process physics beats pedotransfer functions"
runs against that grain; one framed as *quantified input uncertainty that the
MODFLOW and DRASTIC-AI layers both inherit, with a measured Florida benchmark to
correct it* sits inside it. **This is a reading of the published record, not a
statement anyone has made about what they want.**

**A practical one.** The December 2024 seminar carries a slide titled "Goose Pond
Experiment, Ona" plotting **cumulative drainage alongside soil moisture at 15,
30, 45 and 60 cm**. That is the drainage-plus-profile-water signal drainable
porosity and Ksat control, at the depth band where the Bh horizon sits in
flatwoods Spodosols, measured in house — and it would sidestep the well problem
in [`10-geometry-screen.md`](10-geometry-screen.md) entirely. **No publication or
data release from it was found, and the slide does not mention horizons or
Spodosols. This is a question to ask, not a fact to build on.**

---

## Summary

Neither neighbour competes with this work, because **neither is about the soil**.
One couples a field model to a watershed; the other couples it to a plant. No
variant in the family ever revisited how soil hydraulic properties are
represented or obtained.

And the prior art, read in full rather than from abstracts, is **not adverse**.
Skaggs wrote the premise in 1994 — "the ability to simulate soil-water storage and
movement with PREFLO or DRAINMOD was more a function of input data accuracy than
the model" — and warned in the same paper that perturbing magnitude while holding
shape does not test shape. Borin et al. (2000), with Skaggs, then bounded their
own null to "soils where the profile is homogeneous" and recommended better soil
description for heterogeneous profiles. Salazar et al. (2008) bounded theirs to
coarse-textured soils. Diab et al. (2025) perturbed the retention curve's
magnitude, not its shape, in a cell with a deliberately unrestricted underdrain.

**Every published null was obtained where the profile drains freely.** A Florida
flatwoods Spodosol is coarse-textured — where the nulls say pedotransfer
functions work — and vertically heterogeneous with a low-conductivity cemented
layer inside it, where the same authors say they do not. That cell is unoccupied,
and the authors of the nulls point at it.

So the claim is not that soil data sources disagree. It is that **the wet end of
the retention curve is what governs drainable porosity under a shallow water
table, a texture-and-bulk-density function has no term for cementation, and in
the one horizon where that matters every published product returns a concordance
at or below 0.06.** Whether that propagates to a decision-relevant difference in
simulated water table is the experiment, and the honest answer might be no.

Three things now have to happen before anything is written: perturb curve shape
in a depth band rather than magnitude everywhere; report between-source spread as
a ratio to model-versus-observation error; and settle the measured-versus-mapped
conductivity fork in §6 with an independent field method. The first two are
design decisions. The third is an afternoon with an auger.
