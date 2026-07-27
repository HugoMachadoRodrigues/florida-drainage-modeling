# Required inputs

Everything a single simulation needs, with where it comes from and whether we
have it. This is the checklist the study is blocked on.

Status key: **have** obtained and verified · **derivable** obtainable from data
in hand, code not yet written · **missing** not obtained, route identified ·
**open** route not yet identified.

---

## 1. Soil, per layer

| input | unit | source | status |
|---|---|---|---|
| water retention curve, θ against suction | cm³ cm⁻³ against cm | measured sets, or one of seven products | **have** |
| wilting point | cm³ cm⁻³ | same | **have** |
| saturated hydraulic conductivity by layer | cm h⁻¹ | same | **have** |
| layer boundaries | cm | same | **have** |
| drained volume against water-table depth | cm against cm | derived from the retention curve | **have**, validated to 6 × 10⁻⁵ cm |
| upward flux against water-table depth | cm d⁻¹ against cm | derived, Millington-Quirk or equivalent | **derivable** |
| Green-Ampt parameters against water-table depth | — | derived | **derivable** |
| **depth to the impermeable layer** | cm | see note below | **open** |

**The impermeable layer is a modelling decision, not a lookup.** In Florida
flatwoods there are two candidates: the cemented spodic horizon itself, at
40–120 cm, or the confining unit beneath the surficial aquifer, tens of metres
down. They are not interchangeable and the choice will move the answer. This is
the single conceptual gap that has no data route, only a decision to be argued
and documented.

## 2. Drainage system

| input | unit | source | status |
|---|---|---|---|
| drain spacing | cm | derived from NHD ditch length per unit area | **derivable**, see caveat |
| drain depth | cm | not in any GIS layer | **missing** |
| effective radius | cm | convention, or from ditch dimensions | **missing** |
| ditch bottom width | cm | not in any GIS layer | **missing** |
| ditch side slope | ratio | not in any GIS layer | **missing** |
| drainage coefficient | cm d⁻¹ | design value or from observed peak drainage | **derivable** |
| maximum surface storage | cm | land use and microtopography | **missing** |
| drainage mode | 1, 2 or 3 | site knowledge | **missing** |

**Spacing caveat:** the NHD-derived figures are upper bounds because the smallest
field laterals are probably unmapped. They discriminate strongly between drained
and undrained landscape (487 m to 7,757 m across four test areas) but require
confirmation against imagery or local knowledge before any site is simulated.

## 3. Water table control

| input | unit | source | status |
|---|---|---|---|
| weir schedule, twelve (day, depth) pairs | cm | district as-builts, operator practice | **missing** |
| `INWEIR` flag | 1 or 2 | follows from the above | **missing** |

Established to matter: raising the weir from 150 cm to 30 cm for four months
changed annual drainage by 9.2% and the water table by up to 90.86 cm. The
schedule lives in the crop file, not the drainage file. AHED names the water
control districts that would hold the drawings.

## 4. Weather

| input | format | source | status |
|---|---|---|---|
| rainfall, hourly or daily | `.RAI` | Daymet v4 | **have**, converter not written |
| temperature, daily max and min | `.TEM` | Daymet v4 | **have**, converter not written |
| potential evapotranspiration | `.PET` | computed by Thornthwaite from temperature | **derivable** |
| solar radiation | `.RAD` | optional, Daymet or NASA POWER | **derivable** |

## 5. Crop

| input | source | status |
|---|---|---|
| rooting depth schedule | crop file | **missing for Florida pasture** |
| excess and deficit water stress thresholds | crop file | **missing for Florida pasture** |
| yield parameters | crop file | **missing for Florida pasture** |
| trafficability and working periods | crop file | **missing for Florida pasture** |

**Every crop file shipped with DRAINMOD is corn, soybean, wheat, cotton or bean.**
Florida flatwoods is bahiagrass pasture under grazing. None of the distributed
parameter sets applies, and a pasture crop file will have to be built from the
literature or from an existing Florida DRAINMOD application. This gap was
identified late and is not yet costed.

## 6. Watershed configuration, for SWATDRAIN

| input | source | status |
|---|---|---|
| catchment delineation | DEM, 3DEP | **derivable** |
| soil composition within each catchment | gSSURGO by polygon | **derivable** |
| land use | CDL or CLC equivalent | **derivable** |
| subbasin and HRU definition | SWAT convention | **derivable** |
| SWATDRAIN executable or source | see [`04-swatdrain.md`](04-swatdrain.md) | **open** |

---

## Validation targets

| target | n | status |
|---|---|---|
| water table, surficial aquifer wells | 68 wells, ≥10 yr, median 34 yr | **have** |
| catchment outflow, stream gauges | 121 gauges, ≥10 yr, still active | **have** |
| measured drainable porosity for the spodic horizon | 589 layers | **have** |

---

## Summary

Soil hydraulics and validation data are in hand and are the strength of the
project. The drainage system description is the weak point: **spacing is
derivable, everything else about the ditch and its control is missing**, and the
route to it runs through named water control districts rather than through any
dataset.

Two gaps have no data route at all and need a decision or new work: the
**impermeable layer depth**, and a **crop file for Florida pasture**.
