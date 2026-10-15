# Data inventory

Every dataset the study draws on, with counts as measured rather than as
advertised, the access route, and what is known to be wrong with it. Counts were
obtained by querying the source, not by reading its documentation.

---

## Soil hydraulic properties, measured

### Florida characterization set (GSHP Florida block)

**1,003 profiles, 6,008 layers, 589 of them spodic.** Water retention curves and
saturated hydraulic conductivity, from soil cores. Every major Florida soil order
represented. This is the reference against which the products were benchmarked in
Paper 1, and it is held here as
[`../data/raw_curves_florida.rds`](../data/raw_curves_florida.rds).

Completeness, measured rather than assumed. Every row below is a query against
that file, not a figure carried over from anywhere:

| | count |
|---|---|
| layers with a complete van Genuchten curve | 6,008 (100%) |
| with laboratory Ksat on the same layer | 5,969 (99%) |
| spodic layers with both | **589 of 589** |
| profiles with three or more measured layers | 967 |
| **profiles with a spodic layer and at least one other measured layer** | **294** |
| layers with organic carbon | 0 |
| layers with bulk density | 0 |

The 294 stratified spodic profiles are what allow a layered DRAINMOD run instead
of the uniform-conductivity assumption used in the only published Florida
application. Organic carbon and bulk density are absent outright, not merely
sparse, which constrains any pedotransfer work on this set: a product needing
either has to supply it from a map.

**Where the source file is.** The 68 MB release this extract was cut from,
`WRC_dataset_surya_et_al_2021_final.csv`, md5 `b4589bab3de3645e54bf82ea043a828b`,
is pinned by that checksum in `analysis/00_acquire_products.R`. Until 14 October
2026 it existed on this machine only inside the R user cache of the package that
performed the harmonisation,
`~/Library/Caches/org.R-project.R/R/hydroPed/`, which no file in this repository
points at and which a cache cleanup would remove without warning. A copy now sits
in `data-raw/source/`, beside the SOLUS100 layer table and the OpenLandMap Ksat
release, verified against the same checksum. `data-raw/` is gitignored, so that
copy is local: the repository still carries only the harmonised extract, which is
what every number rests on.

**Provenance and its limits.** The measurements are the University of Florida's
own characterization data, reaching us through GSHP (Gupta et al., 2022,
*Scientific Data* **9**:444). The data predates that compilation by decades: GSHP
assembled and harmonised it, it did not create it. **Do not describe this set as
newly available.** The `method` field is `unknown` for all 6,008 Florida records,
so the laboratory procedure behind each curve is not recoverable.

**Training contamination, which must appear in any results table.** This Florida
block is close to two fifths of the entire global GSHP database, and every layer
in it carries `is_training_block` in the stored file. A globally trained product
evaluated here is being tested largely on its own training data, and agreement
measures memorisation as much as skill. Paper 1 handles this by reporting CoGTF,
whose training data contain these records, apart from the five products under
test. The corollary is the useful part: a product that saw these profiles in
training and still cannot order sites is not failing for want of data.

### OpenLandMap-soildb

**155,794 hydraulic horizon records worldwide, 6,943 of them in Florida.**
Hengl & Gupta (2025), Zenodo concept DOI `10.5281/zenodo.4748499`, version 1.1
published 24 April 2026 as record 19731002. CC BY-SA 4.0.

Measured by querying the release:

| | count |
|---|---|
| hydraulic horizon records | 155,794 |
| with coordinates | 155,794 (100%) |
| wilting point, 1500 kPa | 142,081 |
| field capacity, 33 kPa | 86,859 |
| **two or more suctions, curve fittable** | **83,756** |
| both field capacity and wilting point | 81,934 |
| **carrying a horizon designation** | **128,922 (82.8%)** |
| saturated conductivity, lab or field | 27,310 |

**Traps found in this dataset:**

- **5.2% of rows are `source_db == "SIMULATED"`** (8,133 records). Synthetic data
  distributed inside the compilation. Excluding them leaves 75,623 curve-fittable
  horizons. A model trained on them is partly fitted to another model's output.
- **Two units coexist in one table and differ by a factor of 100.** The retention
  columns (`w3cld`, `w15l2`) are volumetric **percent**; `wrd_ws13` is already a
  **fraction**. That both retention columns are volumetric was established
  empirically: the median ratio `wrd_ws13 / (w3cld - w15l2)` is 0.0102, a clean
  1/100, which a gravimetric `w15l2` would not produce.
- **311 horizons have field capacity at or below wilting point.** Physically
  impossible; set to `NA` rather than clamped.
- **`hzn_desgn` contains the literal string `"NA"` 5,513 times**, beside 14,216
  true `NA`.
- **Letter case is preserved unevenly by source**: 56% of USDA_NCSS records carry
  lower case, 23% of AfSPDB, and 0% of Florida_ksat_data, SWIG and ETH_literature.
  Horizon parsing must be positional, not case-based.
- **`ss` (slickensides) must be matched before `s` (illuvial sesquioxides).** It
  occurs 1,255 times. Greedy single-character matching turns every vertic horizon
  into a spodic one.

**Geographic skew, which constrains any claim of global scope:** of 75,623
curve-fittable horizons, 52,676 are non-Florida North America. Africa contributes
8,680, Florida 6,481, Asia and Oceania 3,474, Europe 2,507, South America 1,805.
Outside North America the *diagnostic* horizons total roughly 1,200.

**Florida-specific spodic count is 18.** Not a typo: soildb holds 18
curve-fittable spodic horizons in Florida against 1,385 elsewhere in North
America. Florida is therefore an out-of-region validation target, not a training
set, and the 589 measured Florida spodic layers in the characterization set above
are 33 times denser than the compendium.

### SoilKsatDB

**13,267 saturated hydraulic conductivity measurements from 1,910 sites.**
Gupta et al. (2021), *ESSD* 13:1593-1612. Roughly half the records come from
Florida (`Florida_ksat_data`, 6,532 of 13,258 in the soildb Ksat table).

---

## Soil hydraulic properties, estimated

Seven products extracted against the measured Florida set. Paper 1 as submitted
evaluates six of them, dropping HiHydroSoil, and its outcome is the release depth
D1 rather than the column below.

**The concordance column is superseded and must not be attributed to Paper 1.**
It comes from an earlier spodic drainable-porosity analysis that the submitted
paper replaced, and the cementation reading once attached to it is in the
withdrawn list of [`14-frozen-results.md`](14-frozen-results.md): zero of the 589
spodic layers carries an `m` suffix. The column is kept here only as a ranking of
which products were furthest off in the spodic horizon, which is what Paper 2
needs when it chooses inputs.

| product | resolution | spodic concordance |
|---|---|---|
| gSSURGO | polygon, via Soil Data Access | −0.007 |
| POLARIS | 30 m | 0.019 |
| SOLUS100 + ROSETTA 3 | 100 m | 0.040 |
| ROSETTA 3 | pedotransfer | 0.171 |
| CoGTF | 1 km | 0.460 (in-sample) |
| HiHydroSoil v2.0 | 250 m | 0.035 |
| Schaap et al. (2024), VZJ 23(6):e20377 | 100 m CONUS, 7 depths | 0.034 |

None exceeds 0.06 on an out-of-sample basis. The CoGTF figure is in-sample and
not comparable.

---

## Hydrology

### Stream gauges

**626 Florida surface-water stations with daily records. 121 have ten or more
years of daily discharge and are still reporting.** Queried from USGS NWIS,
July 2026. Full inventory in [`../archive/field-scale/florida_streamgages.csv`](../archive/field-scale/florida_streamgages.csv).

| drainage area | count |
|---|---|
| under 500 mi² | 106 |
| under 200 mi² | 87 |
| under 100 mi² | 67 |
| under 50 mi² | 50 |
| under 25 mi² | 34 |
| under 10 mi² | 21 |

**Dominant soil order at the gauge location**, from Soil Data Access:

| order | catchments |
|---|---|
| Alfisols | 39 |
| Mollisols | 20 |
| Spodosols | 20 |
| Entisols | 15 |
| Inceptisols | 6 |
| Histosols | 4 |
| Ultisols | 4 |
| Vertisols | 2 |
| no data | 11 |

**Caveat that must be resolved before use:** this is the soil at the outlet
point, not the composition of the catchment. Catchment delineation and soil
composition within each is outstanding work, not an established result.

**One trap worth recording.** Hickory Creek near Ona (02295755, 3.75 mi²) looks
attractive because the Range Cattle REC is there. Its daily discharge record runs
1982-02-12 to 1984-09-29, **2.6 years, ending 42 years ago**. The other Ona gauge
(Oak Creek, 02295850) ran 2.2 years to 1983. Neither is usable.

### Groundwater wells

**971 Florida groundwater sites with daily-value records. 68 survive filtering**
to the surficial aquifer (`S100SURFCL`), wells shallower than 15 m, and records
longer than ten years. Median depth 20 ft, median record 34 years, longest 76.

Dominant soil order at those 68: **Spodosols 24, Alfisols 22, Entisols 19,
Mollisols 1, no data 2.**

**Filter trap:** selecting on `aqfr_type_cd == "U"` (unconfined) returns 117
Florida wells of which **82 tap the Biscayne aquifer**: unconfined, yes, and
highly transmissive karst limestone in Miami-Dade, not flatwoods sand. The
national aquifer code is the correct filter.

### Drainage network

**Mapped, statewide, and spacing is derivable.** The National Hydrography Dataset
carries canals and ditches as features (FCode 33600, 33601, 33603). A single
15 × 17 km box near Myakka City holds 807 such features.

Drain spacing follows from ditch length per unit area, which is the parallel-drain
spacing DRAINMOD asks for. Measured over four contrasting landscapes:

| landscape | ditch km | area km² | derived spacing |
|---|---|---|---|
| Okeechobee north, intensive ranching | 504.3 | 246 | **487 m** |
| Myakka City, flatwoods pasture | 318.4 | 246 | **772 m** |
| Ona / Hardee, flatwoods | 209.9 | 246 | **1,170 m** |
| Lake Wales Ridge, sandy, barely drained | 31.5 | 245 | **7,757 m** |

A sixteen-fold discrimination between drained and undrained landscape, from
public data. **These are upper bounds**, since the smallest field laterals are
probably not mapped, and they require field or imagery confirmation before use.

**Two district layers were tested and are not substitutes:**

| | Myakka City | Okeechobee N | Ona/Hardee | Lake Wales |
|---|---|---|---|---|
| AHED (SFWMD) | 0.0 | 584.7 | 0.0 | 66.5 |
| WMS, canal class | 0.0 | 0.0 | 0.0 | 1.6 |
| NHD high resolution | 318.4 | 504.3 | 209.9 | 31.5 |

**AHED is SFWMD only** and stops before Myakka City and Ona, though where it
covers it is denser than NHD and it is derived from NHD in any case. It adds
hierarchy (`HYDRO_ORDE`: 7,325 km primary, 1,868 secondary, **2,929 local**) and,
more usefully, **ownership**: SFWMD 8,698 km, Lake Worth Drainage District 772,
North St. Lucie River WCD 355, Central Broward WCD 140, Acme Improvement
District 139, Fort Pierce Farms WCD 128, South Indian River WCD 99, Devils Garden
WCD 80. Those named districts are who would hold as-built drawings.

**WMS Flowing Waters is a regulatory reporting layer**, not a drainage inventory.
Its canal class returns zero kilometres in three of the four boxes.

**No layer carries ditch depth or cross-section.** NHD, AHED and WMS were all
checked. AHED's attributes are primary/secondary status, name, ownership and flow
direction. The remaining routes are 1 m LiDAR, which covers the flatwoods through
3DEP, and the district as-builts.

### Water control structures

SFWMD's DBHYDRO holds roughly 17,000 stations across sixteen counties, including
culverts and pump structures, which is what actually drains improved pasture. The
`AHED Structures` layer was identified but not yet inspected for crest or invert
elevations.

### Weather

Daymet v4, 1 km daily, 1980 onward, free and anonymous, single-pixel API.

**Two documented weaknesses that matter here.** Daymet smooths convective
extremes, and Florida summer rainfall is convective, so event rainfall is biased
low. And its calendar is 365 days: **31 December does not exist in leap years**,
which shifts every subsequent date by one if joined naively.
