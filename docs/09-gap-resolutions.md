# Resolution of the three open gaps

Each of the three gaps that blocked the field-scale design is resolved below,
with the source, the numbers, and the verification status. Two claims that a
literature search produced were **refuted on checking** and are recorded here as
warnings rather than deleted.

Verification key: **verified**: an independent agent retrieved the primary
source and confirmed the wording and numbers · **partly**: source and numbers
correct, some detail of location or framing wrong · **refuted**: do not use.

---

## The finding that reframes the whole study

**Amatya, D.M., Sun, G., Skaggs, R.W., & Trettin, C.C. (2003).** Testing of
DRAINMOD for forested watersheds with non-pattern drainage. ASAE Paper No.
032046. DOI [10.13031/2013.13761](https://doi.org/10.13031/2013.13761).
*verified, the full PDF was retrieved and Table 1 checked value by value.*

DRAINMOD applied to pine flatwoods at Bradford Forest, 9 km west of Starke,
Bradford County. And on page 7, verbatim:

> A uniform hydraulic conductivity was assumed throughout the profile.

**A published DRAINMOD application to Florida flatwoods, with the model's author
as a coauthor, assumed uniform conductivity through a Spodosol profile.** That is
a documented instance of exactly the assumption Paper 1 measured and found
untenable: in 91% of profiles the Bh horizon is wetter than its own paired E, by
a median of +0.072 cm³ cm⁻³ at 30 to 60 cm. In the exact soil, by the people best
placed to know better. It is not
a criticism of that paper, which was about non-pattern drainage in forests and
had no reason to resolve the Bh horizon. It is the cleanest possible motivation
for this study.

One caveat to state whenever it is cited: the page-1 header reads *"This is not a
peer-reviewed article."* There is no refereed DRAINMOD application anywhere in
Florida.

### What we have that they did not use, and the claim not to make

**Do not claim the data did not exist.** It did. The Florida measured set is the
University of Florida's own soil characterization data, collected over decades.
It reached us through GSHP (Gupta et al., 2022, *Scientific Data* **9**:444),
published in 2022, but the measurements long predate that compilation and
predate Amatya et al. (2003). What GSHP did was assemble and harmonise it, not
create it.

The honest framing, which is a stronger paper than a novelty claim:

> The data existed, scattered, for decades. Nobody had measured what the uniform
> approximation costs.

What we can actually put behind a layered profile, verified by querying the set:

| | count |
|---|---|
| Florida layers with a complete van Genuchten curve (θr, θs, α, n) | **6,008** |
| of those, with laboratory Ksat on the same layer | 5,969 |
| spodic layers with **both** curve and Ksat | **589 of 589** |
| profiles with three or more measured layers | 967 |
| **profiles carrying a spodic layer *and* at least one other measured layer** | **294** |

That last row is the one that matters. Amatya et al. assumed one conductivity
over 0–200 cm because they had no layer-resolved measurement at their site. We
have 294 Florida profiles where the spodic horizon and the horizons around it
were each measured. That is what makes a stratified run possible, and it is
availability rather than existence that changed.

**One caveat that must travel with this set.** The Florida block is close to two
fifths of the entire global GSHP database, and every layer of it carries
`is_training_block` in the stored file. Any globally trained product evaluated
here is being tested substantially on its own training data, so agreement
measures memorisation as much as skill. Paper 1 answers this by reporting CoGTF,
which was trained on these records, apart from the five products under test.

That cuts both ways, and the second way is the useful one: **if a product saw
these profiles during training and still cannot order one site against another,
the failure is not a data gap. It is that the covariates the product is given do
not carry between-site information at this target.**

Provenance is thin in one respect worth stating: the `method` field is
`unknown` for all 6,008 Florida records. The laboratory procedure behind each
retention curve is not recoverable from the compilation.

### And Amatya hands us a complete starting parameter set

Table 1, Bradford column, verbatim and verified:

| parameter | value |
|---|---|
| soils | Surrency loamy sand, Mascotte fine sand |
| drainage ditch depth | 30 cm |
| ditch spacing | 500 m |
| average surface storage | 15 cm |
| **depth to restrictive layer** | **2.0 m** |
| saturation water content | 0.36 |
| wilting point | 0.10 |
| effective rooting depth | 40 cm, constant |
| saturated conductivity | 3.6 cm h⁻¹, one layer, 0–200 cm |
| drainage coefficient | 25 cm day⁻¹ |
| PET | Thornthwaite, monthly factors for West Palm Beach (Smajstrla et al., 1984) |

Two things to carry forward carefully. The **30 cm ditch depth is a forested
non-pattern system**, not an agricultural one; use Circular 1412 for pasture and
cropland. And the **2.0 m restrictive layer** is stated in the narrative as
*"estimated as 2 m based on data from Mansell et al. (2000)"*, an estimate, not
a measurement, which is worth saying when it is adopted.

Not reported anywhere in that paper: effective drain radius, Kirkham depth, weir
settings (no controlled drainage was simulated), drainable porosity, or any
rooting-depth schedule. Retention curves came from Guo (1989), an unpublished UF
MS thesis.

### One paper worth an interlibrary loan

**Rogers (1985)** is the only other genuine Florida DRAINMOD evaluation, against
ten years of measured drain outflow and water table, and it is paywalled. Its
abstract says the model *was modified to improve the prediction of drain
outflow*. If a decade-old Florida calibration exists with reported parameters,
that paper has it. Worth requesting through UF interlibrary loan before any
simulation is configured.

**Two further Florida precedents, both verified exactly:**

- **Rogers, J.S. (1985).** Water management model evaluation for shallow sandy
  soils. *Transactions of the ASAE* **28**(3), 785–790. DOI
  [10.13031/2013.32338](https://doi.org/10.13031/2013.32338). Ten years of
  measured drain outflow and water-table elevation on Florida sandy soils.
- **Campbell, K.L., Capece, J.C., & Tremwel, T.K. (1995).** Surface/subsurface
  hydrology and phosphorus transport in the Kissimmee River Basin, Florida.
  *Ecological Engineering* **5**(2–3), 301–330. DOI
  [10.1016/0925-8574(95)00029-1](https://doi.org/10.1016/0925-8574(95)00029-1).
  **FHANTM is DRAINMOD plus phosphorus transport and overland flow routing, built
  for the flat sandy high-water-table Spodosol pastures of the Kissimmee basin.**
  That is our exact system, and it is the precedent that the thing can be done.
  Its abstract describes field instrumentation and monitoring wells at *"four
  experimental pasture sites in the Kissimmee River Basin."*

  The FHANTM lineage continues in **Tremwel, T.K. (1992)**, PhD dissertation,
  University of Florida, and **Gornak, S.I., & Zhang, J. (1997)**, *Applied
  Engineering in Agriculture*, who calibrated FHANTM operationally for SFWMD on a
  closed dairy in the Lake Okeechobee watershed converted to Pangola hayfield,
  using 1990–1994 observed data and projecting 35 years against a 0.35 mg L⁻¹
  phosphorus limit. **That is a DRAINMOD-lineage model, calibrated on Florida
  flatwoods grazing land, for a phosphorus objective**: which is the same
  landscape, the same soils and the same policy driver as the present study.

---

## Gap 1, drain depth and ditch geometry: **closed**

**Boman, B.J., & Tucker, D.P.H. (2002, reviewed 2018).** Drainage systems for
flatwoods citrus in Florida. UF/IFAS Extension Circular 1412, EDIS document
CH165. *verified against the primary PDF, verbatim.*

| element | value |
|---|---|
| lateral ditch depth | **≥ 5 ft (1.52 m)** |
| lateral ditch bottom width | 4 ft (1.22 m) |
| side slopes | 2:1 (H:V) |
| lateral spacing | ≤ 1,320 ft (402 m) centre to centre |
| water furrow depth | 2–3 ft (0.61–0.91 m) |
| water furrow spacing | 48–55 ft (14.6–16.8 m) |
| tile drain depth | 46 in min to 58 in max (1.17–1.47 m) |
| tile spacing | 32–178 ft, **by soil series** |
| surface removal design | ≥ 4 in/day, drawdown 4–6 in/day |

Table 1 gives depth and spacing **per soil series**, and the list includes the
series that matter here: Immokalee, Myakka, EauGallie, Ona, Wabasso. Adapted from
Ford, H.W., Beville, C.B., & Carlisle, V.W. (1985), whose reference resolves
correctly.

**Regulatory ceiling, for context:** SWFWMD's agricultural exemption caps *new*
field ditches at 24 in, V-shaped, slope ≤ 0.5%. *partly verified: document real
and quotes exact; treat as a permitting limit on new construction, not a
description of existing systems.*

**What the national standards do not give.** NRCS conservation practice
standards 607 and 608 contain **no numeric depth criteria** and explicitly defer
depth, spacing, side slopes and cross-section to the state drainage guide.
*partly verified: quote exact.* The Florida state supplement could not be
retrieved; eFOTG rejects programmatic access.

**One physical constraint worth carrying into the geometry:** NEH Part 650
Chapter 14 notes that silts and sands with a high water table in the side slopes
slough under the hydrostatic gradient, and recommends side slopes **no steeper
than 3.5:1** in saturated conditions. *verified verbatim.* Circular 1412's 2:1 is
a citrus-grove design value, not a stable-slope value for a saturated flatwoods
ditch.

**Note a real inconsistency in the source.** Circular 1412 states 14–15 ft top
width with a 4 ft bottom, 2:1 slopes and ≥5 ft depth. Those are not compatible:
4 + 2×(2×5) = 24 ft. The stated top width corresponds to roughly a 2.5–2.75 ft
depth. Use depth and bottom width, and derive top width, rather than reproducing
all four numbers.

**And a citation hygiene note from the verifier:** every page reference to
Circular 1412 in the original search ran one page low against the 14-page EDIS
PDF. Lateral Ditches is p. 6, Table 1 is pp. 13–14.

### LiDAR as the site-specific route

Florida's 3DEP is **QL1: ~10 points/m², 0.35 m nominal pulse spacing, delivered
as 0.76 m cells**, flown in the November–January dry season, tested vertical
accuracy 19.6 cm at 95%. The published minimum for representing a ditch network
is 2 points/m²; Florida has five times that.

Coverage at our sites, queried directly: **1 m DEM at 62 of 68 wells (91%),
lidar point cloud at 66 of 68 (97%)**.

Detection is reliable. In the Delmarva Peninsula, a low-relief agricultural
landscape closely analogous to the flatwoods, a U-Net on lidar-derived
topography gave precision 0.88 and recall 0.89.

**Depth is not reliable, and this must be stated.** Two independent problems:

1. **3DEP does not hydro-flatten agricultural ditches.** The thresholds are
   0.8 ha of waterbody surface and 30 m of stream width. A ditch's water surface
   is carried into the DEM as measured, so the DEM records **depth to water
   surface, not depth to bottom**.
2. Direct validation inside ditches against 706 GNSS points found a **positive
   bias of +0.415 m and RMSE 0.464 m** in DTM ditch-bottom elevation.

**Therefore:** use Circular 1412 by soil series as the primary source for drain
depth, and LiDAR to classify each site's drainage intensity and to flag sites
where the geometry departs from the design values. Do not read depth off the DEM
as though it were surveyed.

---

## Gap 2, a crop file for Florida pasture: **closed by construction**

**No published DRAINMOD crop file exists for bahiagrass, or for any Florida
pasture, or for grazed pasture anywhere.** *verified, the negative result held
up under independent checking of the NCSU DRAINMOD publication list and the
DRAINMOD, DRAINMOD-NII, DRAINMOD-DSSAT, DRAINMOD-FOREST and DRAINMOD-GRASS
literatures.*

The file will be built. It will not be invented, because there is enough
Florida-specific agronomy to defend every line, and there are precedents for
running the model on perennial grass.

### Precedents that the thing is legitimate

- **Tian, S., Youssef, M.A., Chescheir, G.M., Skaggs, R.W., Cacho, J., &
  Nettles, J. (2016).** Development and preliminary evaluation of an integrated
  field scale model for perennial bioenergy grass ecosystems in lowland areas.
  *Environmental Modelling & Software* **84**, 226–239.
  DOI [10.1016/j.envsoft.2016.06.029](https://doi.org/10.1016/j.envsoft.2016.06.029)
. *verified against Crossref, OpenAlex, OSTI 1396566 and DOE final report
  OSTI 1437923.*
  This is DRAINMOD-GRASS: DRAINMOD-FOREST with the tree growth module replaced
  by a process-based perennial grass module. **The name appears only inside the
  paper, never in the title**, which is why a title search returns nothing and
  why one verification pass wrongly reported the model as non-existent. An
  earlier version of this document cited it as "Tian, S., Youssef, M.A.,
  Sun, G., et al.": Sun is not an author.
  Validated at **one site only**: three 0.8 ha switchgrass plots, Lenoir County
  NC, 2009–2013, on Pantego and Rains fine-loamy Ultisols. Daily water-table
  NSE 0.86. **Never Florida, never bahiagrass, never grazed pasture**, and the
  code is not distributed: it is absent from NCSU's model roster, which does
  not list FOREST or DSSAT either. See [`11-positioning.md`](11-positioning.md).
- **Bechtold, I., Köhne, S., Youssef, M.A., Lennartz, B., & Skaggs, R.W. (2007).**
  DRAINMOD-N II on a subsurface-drained grassland in northern Germany. Paywalled;
  parameters not retrieved.
- **Negm, L.M., Youssef, M.A., Chescheir, G.M., Skaggs, R.W., et al. (2019).**
  DRAINMOD-NII on a drained grass field in the eastern North Carolina Coastal
  Plain under controlled drainage, drain depth 1.0 m, spacing 12.5 m.
- **Kunz, R.P., et al. (2015).** DRAINMOD 6.1 on sugarcane at Pongola, South
  Africa, using a **single constant effective root zone depth of 60 cm** for a
  perennial C4 grass. The closest published precedent for how to set rooting
  depth for a perennial grass in this model.

### Parameters to build from

**Rooting depth.** Boeri, P.A. (2018/2019), UF PhD dissertation, Table 4-2(a).
*partly verified, the six root-length-density values were confirmed verbatim
against the PDF.* Argentine bahiagrass in 120 cm columns, root length density in
cm cm⁻³ for 1–30 / 30–60 / 60–90 cm: well-watered **5.00 / 1.81 / 0.03**;
dry-down **1.37 / 0.48 / 0.10**. Root depth development approximately
0.6–1.4 cm day⁻¹.

Pensacola bahiagrass reached 60 cm after 90–120 days, with RLD ≥ 1.5 cm cm⁻³ at
30–35 cm (Miller & McCarty 2001, as reported in Boeri's literature review, cite
it that way, not directly).

**Excess water stress.** UF/IFAS Extension Okeechobee County (2024): established
bahiagrass survives complete submersion for **7 to 10 days**, against 5 for
bermudagrass, 10–14 for limpograss, 3–5 for forage legumes. *verified verbatim
against the live page.*

USDA-NRCS Florida Forage Suitability Group **G156BC141FL** ("Sandy soils on flats
on mesic and hydric lowlands", MLRA 156B/141): seasonal high water table sits
**0–1 ft (0–30 cm)** below surface in wet periods, and ponding *"usually lasts
less than 14 days with minimum to no negative impacts."*

**Growing season shape.** The same NRCS document gives monthly dry-matter
production fractions for Pensacola bahiagrass, February through October:
0.01, 0.03, 0.14, 0.14, 0.17, 0.19, 0.17, 0.14, 0.03, zero November to January,
about 87% between April and September. That is the rooting-depth schedule's
shape, directly.

**Evapotranspiration.** Jia, X., Dukes, M.D., & Jacobs, J.M. (2009). Bahiagrass
crop coefficients from eddy correlation measurements in central Florida.
*Irrigation Science* **28**, 5–15. Kc peaks at 0.99 in May, bottoms at 0.71 in
December and January.

**What has no pasture equivalent.** DRAINMOD's SEW-30 excess-water criterion and
its trafficability parameters are published only for row crops: SEW limiting
depth 30 cm for soybean, 35 cm for corn, target 100 cm-days on a five-year
recurrence. **No grass or pasture SEW threshold was found anywhere.** Setting one
is a judgement this study will have to make and document.

### Two claims refuted on checking

**Do not cite Sigua et al. (2012) for a flooding yield penalty.** The citation
is correct: Sigua, G.C., Williams, M.M., Chase Jr., C.C., Albano, J., &
Kongchum, M. (2012), *Agricultural Sciences* **3**(4), 491–500, doi
10.4236/as.2012.34058, but the paper concludes close to the opposite of what
was claimed. Bahiagrass dry matter yield was **not** significantly affected by
flooding (F = 2.04, not significant), and the flooding × nitrogen interaction was
also not significant. Only nitrogen mattered. A search summary read a descriptive
trend as a result.

**Runion, not Prior.** The 10-year bahiagrass pasture root study is
**Runion, G.B., Prior, S.A., & Torbert, H.A.**: first authorship was inverted in
the search, and no journal was given.

Both were caught by an independent verification pass. Neither would have survived
review, and the first would have been a substantive misrepresentation.

---

## Gap 3, depth to the impermeable layer: **decided, with the data that forced the decision**

Statewide surfaces exist. They do not agree with each other, and that
disagreement settles the question.

**What is available:**

| product | resolution | access |
|---|---|---|
| USGS DS926 `fig20_thickness_surficial_raster` | 1 km, statewide | DOI [10.5066/P13X4YHL](https://doi.org/10.5066/P13X4YHL), ScienceBase item 68376dcfd4be0253791827eb, Rasters.zip 44 MB |
| FGS/FDEP `IAS_TOP`, estimated top of the Intermediate Aquifer System | 390 m, statewide | ArcGIS ImageServer `exportImage`, one call, 2.8 MB GeoTIFF |
| SFWMD Lower West Coast Hydrogeologic Unit Rasters 2022 | 1,000 ft (305 m), regional | ArcGIS item f667a528a1d945cf95b2b15e2586e47b |

**And they disagree completely.** Over 165,313 overlapping cells in the SFWMD
Lower West Coast, USGS DS926 surficial thickness has a median of 96 ft against
SFWMD's water-table unit at 25 ft, a bias of +72 ft and a **correlation of
r = 0.00**. Only when SFWMD's water-table, Tamiami confining and lower Tamiami
units are summed does the agreement become reasonable (median 93 vs 96 ft,
r = 0.62).

The two products mean different things by "base of the surficial aquifer", and
neither means what DRAINMOD means by "impermeable layer".

**Decision: use a restrictive layer at 2.0 m, following Amatya et al. (2003),
and carry the deep confining unit as a sensitivity case.**

The reasoning, to be stated in the paper rather than assumed:

1. DRAINMOD's impermeable boundary is where lateral flow to the drain effectively
   stops. In a flatwoods profile that is a restrictive horizon, not a regional
   confining unit tens of metres down.
2. The only published DRAINMOD application in Florida flatwoods used 2.0 m, and
   using the same value makes this study directly comparable to it.
3. The statewide products cannot settle it, because they disagree with each other
   at r = 0.00 on the quantity in question.
4. **Both will be run.** The choice moves the answer, so it becomes a reported
   sensitivity rather than a hidden assumption. This is also, conveniently, a
   second axis on which soil data source and soil type may interact.

---

## What this leaves

Nothing that blocks the field-scale study. The remaining work is code and
delineation, both of which are effort rather than uncertainty:

- writers for `.SIN`, `.MIS`, `.WDV`, `.GEN`, `.CIN`, `.PRJ`, `.RAI`, `.TEM`
- the drained-volume function moved from a script into the package
- catchment soil composition, if the gauged catchments are used in stage two
