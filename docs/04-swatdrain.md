# SWATDRAIN

The chosen modelling route, and what is unresolved about it.

---

## What it is

SWATDRAIN embeds DRAINMOD's subsurface drainage routines inside SWAT, so that a
watershed model gains a field-scale representation of shallow water tables and
drainage. Developed by Golmohammadi, Prasher, Madani, Rudra and Youssef and
published in *Biosystems Engineering* 141:31–47 (2016).

The drainage core is Hooghoudt's steady-state equation with the equivalent-depth
correction for convergence near the drain,

```
q = 4 Ke m (2 de + m) / L²
```

where `q` is lateral drainage flux, `Ke` the effective lateral conductivity, `m`
the water-table height above the drain at the midpoint, `de` the equivalent depth
to the impermeable layer, and `L` the drain spacing. Kirkham's equation handles
the ponded-surface case.

## Why this route rather than DRAINMOD alone

DRAINMOD simulates a field between two parallel drains. The 121 gauged catchments
run from 3 to over 500 square miles. Applying a field-scale parallel-drain model
to a catchment of that size requires an approximation that SWATDRAIN exists
precisely to avoid: it keeps the field-scale drainage physics where it belongs
and routes the result through a watershed structure.

It is also the model the supervising researcher developed, which makes any
improvement to its soil inputs a direct contribution rather than an adjacent one.

## What it needs beyond DRAINMOD

Everything in [`05-required-inputs.md`](05-required-inputs.md), plus the standard
SWAT configuration:

- catchment and subbasin delineation from a DEM
- hydrologic response units, from the intersection of soil, land use and slope
- land use, and management operations
- the SWAT weather generator or observed series
- channel geometry and routing parameters

The soil hydraulic inputs enter per HRU rather than per field, which means the
question this study asks — does the source of soil hydraulic data change the
prediction — becomes a question about **how soil variability aggregates within
an HRU**, not only about the point value. That is a genuine complication and it
should be stated in the paper rather than glossed.

## The unresolved part: obtaining it

**No public repository or distribution point has been located.** A search found
the development paper, an application to controlled drainage
(*Arabian Journal of Geosciences*, 2016) and a climate-change application
(*Climate* 5(2):39, 2017), but no code release, and nothing published on the
model since 2017.

The realistic routes, in order:

1. **Directly from the developer.** She is the supervising researcher. This is
   the obvious route and it costs one conversation.
2. **From the McGill thesis** that documents its development, if code was
   deposited with it.
3. **Reimplementation of the drainage core.** Hooghoudt and Kirkham are published
   equations, a few hundred lines, and could be coupled to SWAT+ through
   `SWATrunR` or `SWATplusR`. This is a fallback, not a plan, and it would change
   the paper from an application into a model-development exercise.

Until route 1 is settled, the SWATDRAIN half of this study is **blocked**, and
the work that can proceed meanwhile is everything in
[`05-required-inputs.md`](05-required-inputs.md) sections 1 through 5, which is
required regardless of which watershed model consumes it.

## What is not blocked

The soil input chain is model-independent. A retention curve becomes a drained
volume relation, a conductivity profile and a Green-Ampt parameterisation the
same way whether DRAINMOD or SWATDRAIN consumes it. That work, and the
comparison of the seven sources at field scale against the 68 monitored wells,
can be completed and published without SWATDRAIN.

That suggests a sequencing worth considering: **field scale first, against the
wells; watershed scale second, once SWATDRAIN is in hand.** The first is a
complete paper on its own, and it de-risks the second.
