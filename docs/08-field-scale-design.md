# Field-scale design, statewide

> **SUPERSEDED. Do not build from this document.**
> The site population it rests on does not work. Two screens in
> [`10-geometry-screen.md`](10-geometry-screen.md) established that (a) the
> `spacing_m` column used throughout below is drainage density inverted, not a
> drain spacing, and the corrected median is 164 m rather than 1,369 m;
> (b) the median well is 446 m from the nearest mapped ditch, so only 7 of 68
> sit inside a parallel-drained block; and (c) 42 of 68 wells have a
> majority-developed land-cover window, leaving **2 wells** that are both inside
> a drained block and in farmed ground, neither of them a Spodosol.
> The "3 km box" below is also wrong: the window was ~32 km2, about 5.7 km on a
> side. Kept for the record of what was designed and why it failed.

The study to run first. Field-scale DRAINMOD at every monitored well in Florida,
validated against the water table each well actually recorded, comparing nine
sources of soil hydraulic data.

This is a complete study on its own. It does not depend on SWATDRAIN, and it
de-risks the watershed version by settling the soil question first.

---

## The unit of analysis is the well

Not a site chosen for convenience, and not one basin. **Every well in Florida
that monitors the surficial aquifer, is shallower than 15 m, and has more than
ten years of daily record.** Sixty-eight of them, from a starting population of
971.

| | |
|---|---|
| sites | **68** |
| longitude | −87.23 to −80.06, panhandle to Atlantic |
| latitude | 26.06 to 30.40 |
| record length | median **34 years**, range 11 to 76 |
| median well depth | 20 ft |

Soil order at the well: **Spodosols 24, Alfisols 22, Entisols 19, Mollisols 1,
no data 2.**

The choice is deliberate. The well is where the observation is, so making it the
simulation unit means every run has something to be judged against. Roughly
840,000 well-days of observed water table stand behind the comparison.

## Drainage intensity comes from the data, not from an assumption

Drain spacing was derived at each well from NHD ditch length within a 3 km box,
which is the parallel-drain spacing DRAINMOD asks for. **Sixty-seven of the 68
wells have mapped ditches.**

| percentile | spacing |
|---|---|
| minimum | 192 m |
| 10% | 329 m |
| 25% | 642 m |
| **median** | **1,369 m** |
| 75% | 2,324 m |
| 90% | 9,949 m |
| maximum | 303,106 m |

Median spacing and ditch density by soil order:

| order | median spacing | ditch km in a 3 km box |
|---|---|---|
| **Spodosols** | **667 m** | **48.1** |
| Alfisols | 901 m | 35.5 |
| Mollisols | 1,332 m | 23.8 |
| **Entisols** | **2,141 m** | **14.8** |

**The gradient was not imposed and it is physically coherent.** Poorly drained
flatwoods Spodosols carry the densest ditch networks; well-drained sandy ridge
Entisols carry the sparsest. That the derivation reproduces a pattern known from
pedology, without being told about it, is the strongest available evidence that
the NHD route works.

By a 2,000 m threshold, 45 sites read as drained and 23 as sparse. But the
spacing is better used as a **continuous covariate** than as a binary: an
undrained site is simply one where the equation is given a very wide spacing, and
DRAINMOD handles that without a special case.

Inventory: [`../data/florida_field_sites.csv`](../data/florida_field_sites.csv).

## Treatments

Nine sources of soil hydraulic properties at each site.

| source | kind |
|---|---|
| Florida characterization set | measured |
| OpenLandMap-soildb | measured |
| gSSURGO | mapped |
| POLARIS | estimated, 30 m |
| SOLUS100 with ROSETTA 3 | estimated, 100 m |
| ROSETTA 3 | pedotransfer |
| CoGTF | estimated, 1 km |
| HiHydroSoil v2.0 | estimated, 250 m |
| Schaap et al. (2024) | estimated, 100 m CONUS |

**68 sites × 9 sources = 612 simulations.** Absurd through a graphical interface,
one file write through `drainmodR::write_batch_list()`.

Everything else is held constant per site: Daymet weather at that coordinate, the
derived spacing, the drainage geometry, the crop, the simulation period.

## Analysis

**Primary comparison.** Observed against simulated daily water-table depth, per
site, per source. Nash-Sutcliffe, percent bias, RMSE, and the concordance
correlation used throughout this project in preference to R², because a model
that predicts near the mean minimises squared error precisely by carrying no
information.

**Distributional comparison, which matters more for management.** Does the source
reproduce the number of days the water table sits above a given depth? For
grazing and trafficability that quantity is the decision variable, and a model
can get the mean right while getting it wrong.

**Variance decomposition.** How much of the spread in predicted water table comes
from the data source, how much from the soil, and how much from the interaction.
The interaction term is the study's actual question.

**Stratification.** By soil order, and by drainage intensity as a continuous
covariate.

**Sensitivity.** Latin-hypercube one-factor-at-a-time over the drainage and soil
parameters, in the style of Timalsina et al. (2023).

## What this design settles that a single site cannot

A one-site study answers whether the sources disagree there. This answers
**where** they disagree, across four soil orders, a 3.5-degree latitude span, and
a drainage gradient spanning three orders of magnitude. The interaction between
soil type and data source is only estimable with sites spread across both.

## What still blocks it

The same three gaps as the watershed version, minus everything watershed-specific:

1. **Drain depth**, one number per site, not in any GIS layer. Routes: 1 m LiDAR
   from 3DEP; the water control districts named in AHED; NRCS design guides as a
   documented fallback.
2. **A crop file for Florida pasture.** Every parameter file shipped with
   DRAINMOD is corn, soybean, wheat, cotton or bean.
3. **Depth to the impermeable layer**, a modelling decision between the spodic
   horizon and the confining unit beneath the surficial aquifer, with no dataset
   to settle it. Test both.

Catchment delineation, HRU definition, land use, channel routing and access to
SWATDRAIN all drop away. That is the point of doing this first.
