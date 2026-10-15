# Geometry and drainage-flux screen

Two cheap checks run before any DRAINMOD writer was built, because either one
could have invalidated the field-scale design. Both changed it. Neither killed
it, but the study that survives is not the study that was written down.

Scripts: [`../scripts/well_geometry.R`](../scripts/well_geometry.R),
[`../scripts/hooghoudt_screen.R`](../scripts/hooghoudt_screen.R),
[`../scripts/land_cover.R`](../scripts/land_cover.R).
Outputs: `archive/field-scale/florida_well_geometry.csv`, `archive/field-scale/florida_well_landcover.csv`.

---

## 1. The old spacing column was not a drain spacing

`archive/field-scale/florida_field_sites.csv` carried `spacing_m`, computed as

```
spacing = box_area / total_NHD_line_length
```

over a fixed window. Two things about that.

**The identity is right.** For a set of parallel drains at spacing `S`, the area
served is `A = S × L_total`, so `S = A / L_total`. On a synthetic field of seven
parallel lines at a true 200 m spacing, the formula returns 246 m. It is not a
category error.

**The inventory is wrong.** The window is ~32 km², a box roughly 5.7 km on a
side, not the "3 km box" recorded in
[`08-field-scale-design.md`](../archive/field-scale/08-field-scale-design.md), and it contains
regional canals and natural streams as well as field ditches, while the smallest
laterals are unmapped. Feeding the correct identity an inventory that is not the
drains gives a number that is not the spacing.

The result was a median of 1,369 m, with 40 of 68 wells above 1,000 m. Hooghoudt
flux scales as 1/S², so had that column been written into the `.GEN` files, the
drainage term would have been inert in all 612 runs and nothing would have
errored.

## 2. Measuring spacing instead of density

`scripts/well_geometry.R` measures the quantity DRAINMOD actually wants:

1. Fetch NHD canal and ditch features (FCode 33600, 33601, 33603) around the
   well; project to EPSG:5070.
2. Clip to a window, break every line into straight segments, take each
   segment's bearing.
3. Find the **length-weighted dominant orientation** by the doubled-angle vector
   mean, because orientation is modulo 180° and a plain circular mean of
   bearings cancels a line against its own reverse.
4. Keep segments within 30° of that direction, project their midpoints onto the
   perpendicular, cluster positions within 30 m into distinct lines, discard
   clusters carrying under 100 m of line as stubs.
5. Spacing is the median gap between adjacent lines.

Also recorded per well: distance to the nearest ditch, distance to any NHD
flowline, the fraction of ditch length sharing the dominant direction
(`frac_parallel`), and the circular concentration `Rbar`.

**Validation against known answers**, on synthetic fields of parallel lines:

| true spacing | orientation | measured | n lines | frac_parallel |
|---|---|---|---|---|
| 200 m | N–S | **200.0** | 7 | 1.00 |
| 200 m | 30° | **200.0** | 7 | 1.00 |
| 400 m | 137° | **400.0** | 5 | 1.00 |
| 800 m | 0° | **800.0** | 3 | 1.00 |
| perpendicular grid, 300 m |, | NA |, | 0.00 |
| twelve random orientations |, | NA |, | 0.42 |

Exact recovery where parallel drains exist, and a refusal to report a spacing
where they do not. `Rbar` is reported but **not used as a gate**: any sinuous
natural stream in the window depresses it, and it is largely redundant with
`frac_parallel`.

## 3. The spacing is four to five times tighter than recorded

Re-derived at all 68 wells, 2 km window:

| | 0% | 10% | 25% | **50%** | 75% | 90% | 100% | n |
|---|---|---|---|---|---|---|---|---|
| **re-derived spacing, m** | 73 | 96 | 113 | **164** | 274 | 563 | 1,586 | 53 |
| old `spacing_m`, m | 192 | 329 | 642 | **1,369** | 2,324 | 9,949 | 303,106 | 67 |
| distance to nearest ditch, m | 8 | 29 | 83 | **446** | 891 | 1,590 | 3,558 | 68 |

Median ratio of new to old: **0.215**. Median spacing by soil order: Alfisols
148 m, Entisols 164 m, Spodosols 189 m, Mollisols 600 m. Thirty-three of 68 sit
in landscapes with ditches under 200 m apart.

**This corrects the design in its favour.** A 164 m ditch spacing is a real
drained flatwoods field. The premise that these are drained landscapes survives.

## 4. The siting is the problem, not the spacing

The same run produced the number that does the damage: **the median well is
446 m from the nearest mapped ditch. Thirty-one are more than 500 m away and
fifteen are more than 1 km away.**

A well can sit 900 m from any ditch in a landscape whose ditches are 164 m
apart, because the ditched block is nearby but the well is not in it. DRAINMOD
reports the water table at the **midpoint between parallel drains**. A well
further than S/2 from any drain is not in that cross-section, and no soil
parameterisation repairs the mismatch.

Admissibility, applied in order:

| filter | wells surviving |
|---|---|
| all wells | 68 |
| a parallel spacing is measurable at all | 53 |
| ≥50% of ditch length shares one direction | 41 |
| **well within S/2 of a ditch** | 10 |
| spacing within 30–600 m | **7** |

Sensitivity to the two thresholds I chose, which is doing real work here:

| `frac_parallel` ≥ | within 0.25 S | 0.5 S | 1 S | 2 S | any distance |
|---|---|---|---|---|---|
| 0.4 | 6 | 8 | 15 | 27 | 45 |
| 0.5 | 5 | **7** | 12 | 23 | 37 |
| 0.6 | 3 | 5 | 7 | 13 | 22 |
| 0.7 | 3 | 4 | 5 | 7 | 8 |

Under any physically defensible combination the answer is **between 3 and 15
wells**. Only the most permissive corner, a minority-parallel network and no
distance requirement at all: returns anything near 68.

The seven-well set at the `frac_parallel ≥ 0.5`, `d ≤ S/2` rule: spacings 86 to
552 m, median distance to a ditch 54 m, median record 35.5 years, 294 well-years
in total, and **three Spodosols, two Alfisols, two Entisols**.

**The 68-well statewide field-scale design does not exist.** What exists is a
handful of wells that genuinely sit inside a parallel-drained block, and a much
larger set that monitors the surficial aquifer somewhere in a landscape that
happens to contain ditches.

## 5. Hooghoudt: the spacing is survivable, the conductivity is not

`scripts/hooghoudt_screen.R` evaluates

```
q = (8 Ke de m + 4 Ke m²) / S²
```

with Hooghoudt's equivalent depth by Moody's approximation, at drain depth
100 cm, impermeable layer 200 cm, and the water table **at the surface**: the
maximum, so every number is an upper bound.

`Ke` is the effective **lateral** conductivity, so it is the thickness-weighted
arithmetic mean over the profile (the harmonic mean is the vertical case),
computed per profile from the measured Florida layers.

Maximum flux, mm/day:

| spacing | Ke = 20 (measured) | Ke = 454 (POLARIS) | Ke = 793 (gSSURGO) |
|---|---|---|---|
| 50 m | 0.92 | 21.1 | 36.9 |
| 100 m | 0.23 | 5.36 | 9.36 |
| **164 m** (re-derived median) | **0.087** | **2.01** | **3.50** |
| 400 m | 0.015 | 0.34 | 0.59 |
| **1,369 m** (old median) | **0.0013** | 0.029 | **0.051** |

Spacing that would deliver a 10 mm/day drainage coefficient:

| Ke, cm/day | impermeable at 200 cm | at 600 cm |
|---|---|---|
| 20, measured Florida layers | **15 m** | 19 m |
| 27, measured spodic profiles | 17 m | 24 m |
| 454, POLARIS median | 73 m | 128 m |
| 793, gSSURGO median | 97 m | 173 m |

**The killer moved.** With the corrected spacing the drainage term is alive
under mapped conductivities and dead under the measured ones. It is now the
conductivity, not the geometry, that decides whether DRAINMOD is simulating a
drained field.

### The measured conductivity is not credible as a lateral Ke

The measured A and E horizons are **93% and 97% sand** with θs 0.44 and 0.38,
and their median laboratory Ksat is **23 cm/day: 0.96 cm/hour**. A fine sand of
that texture does not conduct at 1 cm/hour. For the same layers gSSURGO gives a
median 793 cm/day and POLARIS 454 cm/day, thirty and twenty times higher.

This is not a units error and not an assumption made here. GSHP carries
`ksat_lab` and `ksat_field` as separate columns, and for Florida **all 5,969
values sit in `ksat_lab` and none in `ksat_field`**. The compilation itself
records these as laboratory determinations. `ksat_method` is `unknown` for all
6,008 Florida records, so the specific procedure is unrecoverable.

Small-core laboratory Ksat is a different quantity from the field-effective
lateral conductivity Hooghoudt requires, and underestimates it in structured
sands. **This is a treatment-defining problem, not a nuisance:** the study's
"measured" arm and its "mapped" arms disagree by a factor of thirty on the one
parameter that governs lateral drainage, and under the measured arm no spacing
that exists anywhere on the Florida landscape produces a working drainage
system.

It is also the most interesting thing found. If the choice of soil data source
determines whether the model represents a drained field or a swamp, that is a
larger result than a variance decomposition, but it has to be posed as a
question about **what kind of measurement a drainage model needs**, not as a
ranking of products.

## 6. The wells are not in fields

USDA CDL 2024 at each well, on a 3 × 3 grid at 150 m, a single pixel is
unreliable because the well pad and its access track are themselves mapped.

Dominant class across the window, all 68 wells:

| | wells |
|---|---|
| **developed** | **42** |
| wetland | 12 |
| pasture/grass | 9 |
| forest | 3 |
| shrubland | 2 |

**Eight of 68 have a majority-agricultural window.** Forty-five have wetland or
open water somewhere in the window.

This is not a road-verge artifact. CDL's "developed" includes Open Space, which
is lawn and verge, so the class was checked at the well itself: **31 of the 68
centre pixels are Developed Low, Medium or High Intensity**: genuinely built-up
land, and among the 42 developed-window wells the median agricultural fraction
is **zero**.

The explanation is mundane and should have been anticipated. A USGS
surficial-aquifer monitoring well is sited to monitor supply and saltwater
intrusion, which means it is sited where people are, on land the agency can
access. It is not sited to observe a drained agricultural field.

### The intersection

| filter | wells |
|---|---|
| inside a parallel-drained block (§4) | 7 |
| **and majority-agricultural window** | **2** |

| site | order | years | spacing | to ditch | centre |
|---|---|---|---|---|---|
| 264046081022802 | Entisols | 15.4 | 174 m | 171 m | Grass/Pasture |
| 270913080284901 | Alfisols | 33.5 | 110 m | 74 m | Grass/Pasture |

**Two wells, and no Spodosol among them.** The soil order the entire project is
about does not survive the intersection: all three admissible Spodosol and
Alfisol candidates sit in developed or wetland windows.

Widening the land-cover rule to "any agricultural pixel in the window" does not
help, the answer is still 2. The geometry filter and the land-cover filter are
not independent; they are two views of the same fact, which is that these wells
are not in farmed, drained ground.

## 7. What this changes

1. **`spacing_m` in `florida_field_sites.csv` must not be used.** Superseded by
   `archive/field-scale/florida_well_geometry.csv`.
2. **The USGS well network cannot validate a field-scale drainage study.** Not
   at 68 sites, not at 7, and not with a Spodosol in the set. This is a property
   of why the network exists, so no better filter recovers it. The screen cost
   an afternoon; discovering it after six months of writers would have cost the
   project.
3. **Find a site population that was instrumented to observe drained fields.**
   RCREC and the other UF/IFAS centres, the water control districts named in
   AHED, NRCS demonstration sites. Ask for water-table records *with* the drain
   geometry, because the geometry is the part public data cannot supply.
4. **The Ke question must be settled before any `.SIN` is written.** Options:
   field Ksat where it exists, calibrate Ke per site, or make the
   laboratory-versus-field contrast an explicit treatment. Doing nothing means
   the measured arm silently simulates an undrained field.
5. **`docs/08` needs correcting** on the "3 km box", on the 68-site claim, and
   on the drain-spacing table derived from the old column.

### What survives

Everything that does not depend on the wells. The soil hydraulic data, the
seven-product benchmark, the drained-volume relation, the DRAINMOD file
specification, and the finding in §5, which needs no well at all, because it is
a statement about two measurements of the same soil, not about a simulation.
