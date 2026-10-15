# Open gaps

> **Superseded for gaps 2, 3 and 4 by
> [`09-gap-resolutions.md`](09-gap-resolutions.md), which closes them.** This
> document is kept for the record of what was open and why.

Ranked by how much they block the study. Each carries the route to closing it,
so that none of them is a shrug.

---

## 1. SWATDRAIN itself

**Blocks:** the entire watershed half.

No public code release located. The development paper, two applications, and a
McGill thesis exist; nothing since 2017.

**Route:** ask the developer, who is the supervising researcher. One conversation.
Fallbacks in [`04-swatdrain.md`](../archive/field-scale/04-swatdrain.md).

**Meanwhile:** everything in sections 1 to 5 of
[`05-required-inputs.md`](../archive/field-scale/05-required-inputs.md) is needed regardless of which
watershed model consumes it, and the field-scale comparison against the 68 wells
is a complete study on its own.

## 2. A crop file for Florida pasture

**Blocks:** any simulation of a flatwoods ranch, which is most of the study area.

Every crop parameter file distributed with DRAINMOD is corn, soybean, wheat,
cotton or bean. Florida flatwoods is bahiagrass under grazing. Rooting depth
schedule, excess and deficit water stress thresholds, yield parameters and
trafficability periods all differ.

**Route:** build one from the Florida extension and grazing-lands literature, or
obtain one from an existing Florida DRAINMOD application. Ask at RCREC first.

**Cost:** not yet estimated. This gap was identified late.

## 3. Drain depth, ditch geometry and weir schedules

**Blocks:** site-specific realism. Spacing alone is not a drainage system.

Not in NHD, not in AHED, not in WMS: all three were checked. AHED carries
ownership, which names the water control districts that would hold as-built
drawings: SFWMD, Lake Worth Drainage District, North St. Lucie River WCD, Central
Broward WCD, Acme Improvement District, Fort Pierce Farms WCD, South Indian River
WCD, Devils Garden WCD.

**Routes:** the named districts for as-builts; 1 m LiDAR from 3DEP for ditch
depth, which covers the flatwoods; the `AHED Structures` layer, identified but not
yet inspected for crest elevations; and typical design values from NRCS drainage
guides as a documented fallback.

**Note:** the weir schedule matters and cannot be assumed. Raising the weir from
150 cm to 30 cm for four months changed annual drainage by 9.2%.

## 4. Depth to the impermeable layer

**Blocks:** nothing mechanically, but it will move every answer.

This is a modelling decision, not a lookup. In Florida flatwoods there are two
defensible candidates: the cemented spodic horizon at 40–120 cm, or the confining
unit beneath the surficial aquifer, tens of metres down. They are not
interchangeable.

**Route:** argue it explicitly, test both as a sensitivity, and document the
choice. There is no dataset that settles it.

## 5. Catchment delineation and soil composition

**Blocks:** the stratification by soil order, which is currently based on the
soil at the gauge outlet rather than within the catchment.

**Route:** delineate from 3DEP, intersect with gSSURGO by polygon, compute
composition. Straightforward work, not an unknown.

**Risk:** a catchment labelled Spodosol at its outlet may be mostly something
else. Until this is done, the eight-order table is an indication, not a design.

## 6. Confirming the derived drain spacings

**Blocks:** confidence in the one drainage parameter we do have.

NHD-derived spacings run 487 m to 7,757 m across four test landscapes and
discriminate sixteen-fold between drained and undrained. But they are upper
bounds, because the smallest field laterals are probably unmapped.

**Route:** compare against high-resolution imagery on a few sites, and against
local knowledge. If NHD systematically misses laterals, a correction factor by
land use may be derivable.

## 7. Verified code

**Blocks:** everything, eventually.

The validated drained-volume computation exists as a script, not yet as a package
function. Writers for `.SIN`, `.MIS`, `.WDV`, `.GEN`, `.CIN`, `.PRJ`, `.RAI` and
`.TEM` are unwritten. The `.GEN` is fixed-format Fortran with abutting fields and
is the hardest.

**Route:** `drainmodR`, which currently holds only the batch-list reader and
writer.
