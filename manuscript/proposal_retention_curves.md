# Proposed paper

**Do published soil hydraulic products get Florida sand right?**

H. R. Machado, for G. Golmohammadi — 28 July 2026

> **Nothing has been run yet.** We have the data and the products in hand. This
> is the plan, not results.

## The idea

Several groups publish maps and equations that estimate soil water retention.
Models use them instead of measurements, which are slow and expensive.

These estimates are almost always checked by asking one question: **is the water
content about right, on average?**

We want to ask two questions that nobody checks.

- **Where along the curve does the water come out?** A product can get the total
  amount right and still put the release at the wrong suction.
- **Can the product tell one soil from another?** A map exists to say this site
  differs from that one. If it gives nearly the same value everywhere, it fails
  at its purpose — and an average error will not reveal it.

## Why Florida sand

- Water tables are shallow. What matters is how far the table must drop before
  the soil gives water up.
- Many of these soils carry a Bh horizon, where organic matter and aluminium
  bridge the sand grains. It retains water differently from the E horizon
  directly above it.
- Texture and bulk density are what most products are built from. Neither
  carries any information about that Bh horizon.

## What we have

- Laboratory retention curves for Florida soils, through the Global Soil
  Hydraulic Properties database.
- Layers with at least 85% sand as the working population. Stricter thresholds
  as a check.
- Six products: **POLARIS, gSSURGO, ROSETTA 3, SOLUS100 with ROSETTA 3, Schaap
  et al., CoGTF.**
- CoGTF is reported on its own. The Florida measurements are inside its training
  data, so it is a reference point, not a competitor.

## What we would do

1. Compare each product against the measurements, at every measured pressure
   head.
2. Break that comparison down by horizon type.
3. Compare Bh against the E horizon directly above it, **in the same profile**.
   Same site, same campaign, same laboratory — so what is left is the horizon.
4. Describe where the release sits on the curve using the measured points
   themselves, not fitted parameters.
5. For each profile, compute how far the water table must drop to release 1 cm
   of water. Do it from the measurements and from each product, and compare.

## What we expect to find

- Each product is wrong in its own particular way near saturation. Not randomly.
- Products place Bh drier than the E horizon above it.
- Whether that makes the *error* larger is a separate question. It depends on
  which way the product already leans — too dry compounds it, too wet does not.
  We report both.
- Some products get the regional average roughly right while failing to
  distinguish individual profiles.

## Why it matters

- Drainage design, irrigation scheduling and runoff models all draw on these
  products.
- A product that is right on average but cannot tell one site from the next will
  pass a conventional accuracy check and still be useless for deciding anything
  about a particular field.
- The paper delivers an evaluation that tests for this directly, which the
  standard checks do not.
