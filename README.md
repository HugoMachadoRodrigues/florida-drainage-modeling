# Does the choice of soil hydraulic data change what a drainage model predicts in Florida?

Working repository for a study of how the source of soil hydraulic properties
propagates into watershed drainage predictions across Florida's soil orders,
using SWATDRAIN.

This repository is documentation and provenance. It holds what was established,
how it was established, what remains open, and the exact inputs a simulation
requires. The modelling code lives in companion packages, listed below.

---

## The question

Every field and watershed hydrologic model needs soil hydraulic properties, and
there are now many places to get them. They disagree with each other. Two things
have not been established:

1. whether the disagreement is large enough to change what the model predicts, and
2. whether it matters more in some Florida soils than in others.

Florida is a good place to ask, because it is not one thing. Flatwoods Spodosols
perch water above a cemented spodic horizon and drain slowly. Ridge Entisols
drain almost freely. Histosols behave differently again. Of the 121 gauged
catchments with active long records, eight soil orders are represented.

## Why it is worth asking

A companion study (`hydroPed`, Paper 1) benchmarked seven published soil
hydraulic products against 6,041 measured Florida soil layers, 589 of them
spodic. In the spodic horizon **every product failed**, with Lin's concordance
at or below 0.06 for drainable porosity. The failure was traced past the
coordinate, past the base map, and past the pedotransfer form, to the physics:
cementation is not a texture property, so a texture-driven model has no term
capable of expressing it.

DRAINMOD's reference report states the connection plainly:

> The slope of the drainage volume-water table depth relationship is the
> drainable porosity.

That relationship is DRAINMOD's central soil input, and SWATDRAIN inherits it.
So the parameter seven products cannot predict in Florida flatwoods is the
parameter the model depends on most.

## Approach

Two stages, field scale first.

**Stage one, field scale, statewide.** Every monitored well in Florida becomes a
DRAINMOD site: 68 wells spanning the panhandle to the Atlantic, four soil orders,
a median 34-year daily water-table record each, and drain spacing derived from
NHD at each location. Nine soil data sources gives 612 simulations. This is a
complete study and depends on nothing that is not already in hand. See
[`docs/08-field-scale-design.md`](docs/08-field-scale-design.md).

**Stage two, watershed scale, using SWATDRAIN** (Golmohammadi et al., 2016),
which embeds DRAINMOD's drainage equations inside SWAT. Field-scale DRAINMOD
alone cannot be applied to a 25 mi² catchment without an approximation that
SWATDRAIN exists to avoid.

The design is factorial: the same catchments, the same weather, the same
drainage configuration, changing only the source of the soil hydraulic input,
repeated across soil orders. The variance in predicted water table and drainage
volume is then decomposed into how much comes from the data source, how much
from the soil, and how much from the two together.

Two independent validation targets: 68 monitored surficial-aquifer wells for
water table, and 121 gauged catchments for outflow. Stage one uses the wells;
stage two adds the gauges.

## What is in here

| document | contents |
|---|---|
| [`docs/01-question-and-design.md`](docs/01-question-and-design.md) | the question, the design, why watershed scale |
| [`docs/02-data-inventory.md`](docs/02-data-inventory.md) | every dataset with counts, source and access route |
| [`docs/03-drainmod-file-spec.md`](docs/03-drainmod-file-spec.md) | file formats, command line, and undocumented behaviour |
| [`docs/04-swatdrain.md`](docs/04-swatdrain.md) | what SWATDRAIN is, what it needs, what is unresolved about obtaining it |
| [`docs/05-required-inputs.md`](docs/05-required-inputs.md) | every input a simulation needs, with its status |
| [`docs/06-open-gaps.md`](docs/06-open-gaps.md) | what is missing, ranked, with the route to closing each |
| [`docs/07-verification-log.md`](docs/07-verification-log.md) | what was tested, how, and what was wrong along the way |
| [`docs/08-field-scale-design.md`](docs/08-field-scale-design.md) | **the study to run first**: field scale, all 68 monitored wells, statewide |
| [`docs/09-gap-resolutions.md`](docs/09-gap-resolutions.md) | how the three open gaps were closed, with verified citations and two refuted claims |
| [`REFERENCES.md`](REFERENCES.md) | citations, each with a verification status |

Data inventories are in [`data/`](data/), verification scripts in
[`scripts/`](scripts/).

## Companion repositories

| repository | role |
|---|---|
| `hydroPed` | Paper 1. The seven-product benchmark against measured Florida soil hydraulic data. Frozen at `paper1-v1.0`. |
| `hzPTF` | Tests whether pedological horizon designation improves water-retention prediction, on the 155,794 hydraulic horizons in OpenLandMap-soildb. |
| `drainmodR` | Writes DRAINMOD and SWATDRAIN soil and project inputs from measured retention curves. |

## Licensing note

DRAINMOD is licensed software of NC State University and is neither redistributed
nor reverse engineered here. No file from any DRAINMOD installation is committed
to this repository. See `drainmodR/LEGAL.md` for the full position.

## Status

Specification complete. Data inventory complete. Field-scale design complete.
**All three data gaps that blocked it are now resolved** — see
[`docs/09-gap-resolutions.md`](docs/09-gap-resolutions.md). What remains is code
and delineation, which is effort rather than uncertainty.
