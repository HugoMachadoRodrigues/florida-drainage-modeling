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

**Stage one, field scale — the site population is being rebuilt.** The original
plan made every monitored USGS well a DRAINMOD site: 68 wells, nine soil data
sources, 612 simulations. Two screens killed it. Only 7 of the 68 sit inside a
parallel-drained block, and only 2 of those are in farmed ground, neither a
Spodosol. A USGS surficial-aquifer well is sited to monitor supply where people
live, not to observe a drained field, so no better filter recovers the set. See
[`docs/10-geometry-screen.md`](docs/10-geometry-screen.md); the superseded design
is [`docs/08`](docs/08-field-scale-design.md). The replacement has to be sites
instrumented to observe drainage, with the drain geometry known — UF/IFAS centres,
the water control districts named in AHED, NRCS demonstration sites.

**Stage two, watershed scale, using SWATDRAIN** (Golmohammadi et al., 2016),
which embeds DRAINMOD's drainage equations inside SWAT and — verified against
the McGill thesis — genuinely ingests a van Genuchten retention curve rather
than SWAT's bucket properties. But it has no public code, no user outside the
developing group, and every test site is Ontario loam to clay loam, so applying
it to warm sandy Spodosols confounds any observed spread with model
misspecification. See [`docs/11-positioning.md`](docs/11-positioning.md). It
belongs in the introduction, not in the primary experiment.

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
| [`docs/10-geometry-screen.md`](docs/10-geometry-screen.md) | **read this before anything else**: the two screens that invalidated the 68-well site population, and the conductivity problem they exposed |
| [`docs/11-positioning.md`](docs/11-positioning.md) | what SWATDRAIN and DRAINMOD-GRASS actually do, the frozen soil core of the DRAINMOD family, and what the prior art says once read in full rather than cited from abstracts |
| [`docs/12-preregistration.md`](docs/12-preregistration.md) | the two design decisions, settled: perturb curve **shape** not magnitude, and the spread-to-error ratio that decides whether there is a paper — with the outcome that would kill it written down in advance |
| [`docs/13-paper2-skeleton.md`](docs/13-paper2-skeleton.md) | the one-page skeleton the manuscript was built from |
| [`docs/14-frozen-results.md`](docs/14-frozen-results.md) | **the contract.** Every number the manuscript may assert, with its script, population, sampling unit, interval, and the sentence it licenses — plus the sentence it forbids, and fourteen claims withdrawn along the way with what killed each |
| [`REFERENCES.md`](REFERENCES.md) | citations, each with a verification status |

### Directories

| directory | contents | on the remote? |
|---|---|---|
| [`scripts/`](scripts/) | every analysis, each one runnable on its own | yes |
| [`data/`](data/) | derived per-profile and per-layer results | yes |
| [`figures/`](figures/) | the five manuscript figures, PDF and 300 dpi PNG | yes |
| [`manuscript/`](manuscript/) | the VZJ draft, supplemental material, and the Word build | yes |
| [`archive/`](archive/) | the deposit archive with its SHA-256 manifest | yes |
| [`drainmod/`](drainmod/) | the simulation arm — see its own [README](drainmod/README.md) | probes only |
| `literature/` | publisher PDFs, kept locally and cited in `REFERENCES.md` | no |

`drainmod/` and `literature/` are largely gitignored on purpose: licensed
software and publisher PDFs are not redistributed through this repository. Only
material we wrote ourselves is pushed.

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

Specification complete. Data inventory complete. The three data gaps of
[`docs/09`](docs/09-gap-resolutions.md) are resolved.

The property-level paper is drafted: `manuscript/paper2_vzj_v2.md`, with five
figures, five tables, four supplemental tables and a Word build for submission.
Its results are frozen in [`docs/14`](docs/14-frozen-results.md), which is the
authority — if a number in the manuscript and a number in `docs/14` disagree,
`docs/14` is right and the manuscript is wrong.

Outstanding before submission: correspondence address, the AI tool name and
version in Section 2.7, acknowledgments and funding, the deposit DOI, and
reading the two papers logged at the end of `REFERENCES.md`.

**The site population is not.** [`docs/10`](docs/10-geometry-screen.md) shows the
68-well field-scale design does not survive contact with the drainage geometry or
the land cover, and that the measured and mapped conductivities disagree by a
factor of thirty on the parameter that governs lateral drainage. Both have to be
settled before any DRAINMOD input writer is worth building.
