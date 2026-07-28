# Positioning: SWATDRAIN, DRAINMOD-GRASS, and the prior art that says this does not matter

What the neighbouring models actually do, where the gap is, and the three
published papers whose conclusion is the opposite of this project's premise.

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

**One open item.** *DRAINMOD-urban* (J. Hydrol. 2025, PII S0022169425014763),
for engineered bioretention media, is the one place someone plausibly *had* to
revisit the hydraulic representation. ScienceDirect 403; authors and content
unverified. If it did, it is prior art for this framing. **Chase it through UF
library access before drafting.**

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

## 5. The prior art that says this does not matter

**The standing published answer is that the soil data source barely matters, and
it was published by the people likely to referee this.**

| paper | design | conclusion |
|---|---|---|
| **Askar, Ghane, Youssef, Shedekar, King & Bhattarai (2024)**, *JNRAE* 2(2):39–52 | DRAINMOD on **uncalibrated** SSURGO + ROSETTA3, 3 sites, 15 site-years | monthly NSE 0.65–0.86 uncalibrated vs 0.76–0.87 calibrated, **p > 0.05**; "an acceptable approach" |
| **Borin, Morari, Bonaiti, Paasch & Skaggs (2000)**, *AWM* 42:259–272 | DRAINMOD, three levels of soil input detail, 5 years of measured water table and outflow, Veneto | texture + porosity of the top 30 cm sufficed |
| **Salazar, Wesström & Joel (2008)**, *AWM* 95(10):1135–1143 | DRAINMOD with ROSETTA Ksat vs laboratory Ksat | ROSETTA performs as well as measured **in coarse-textured soils** |

This project is not filling a gap. **It is attempting to falsify three papers,
two of them with Skaggs as coauthor and one from Youssef's group, and the third
lands squarely on this project's textural class.** That is publishable, but only
if written as a falsification with a stated envelope.

Three things must therefore change from the design in
[`01-question-and-design.md`](01-question-and-design.md):

1. **The claim.** Not "sources disagree" — that is foregone and has a published
   null attached. It is: *the null holds because every validation soil in it was
   texturally well-behaved, and it fails where the pedotransfer function has no
   term for the controlling process.* Spodic cementation is a **structural**
   failure, not a precision failure. Mechanisms survive review; magnitudes alone
   do not.
2. **The reported quantity.** Between-source spread **as a ratio to
   model-versus-observation error** against measured water table depth. No paper
   above does this. If the ratio exceeds 1 the source choice dominates model
   error and the finding is decision-relevant. If it does not, there is no paper
   — and that has to be known before writing, not after.
3. **The response variable.** Qasemipour et al. (2026, *SERRA*) is the warning:
   identical NSE and PBIAS across four soil databases while **prediction
   uncertainty diverged sharply at low and high flows**. Fit statistics will not
   detect this. Use a management threshold — days the water table sits within
   *n* cm of the surface, duration of saturation above the spodic — and
   pre-register it.

### The unread paper that could reposition everything

**Workman, S.R., & Skaggs, R.W. (1994).** Sensitivity of water management models
to approaches for determining soil hydraulic properties. *Transactions of the
ASAE* **37**(1), 95–102.

Skaggs asked a version of this question thirty years ago and **nobody on this
project has read it**. Whether this work is an extension or a correction depends
on what is in it. UF library access; a research afternoon, not a research
problem. Same category: the Borin 2000 full text, and DRAINMOD-urban.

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
One couples a field model to a watershed; the other couples it to a plant. The
gap between them is real.

But it is narrow, and it is not the gap written into
[`01-question-and-design.md`](01-question-and-design.md). It is not that soil
data sources disagree — that is foregone, and Askar 2024, Borin 2000 and
Salazar 2008 have already published the null. It is that **the null was
established on texturally well-behaved soils, and a texture-and-bulk-density
pedotransfer function has no term that can express spodic cementation, so the
failure there is mechanistic rather than a matter of precision.**

That distinction is the whole paper. Everything else — which model, which sites,
watershed or field scale — follows from it.
