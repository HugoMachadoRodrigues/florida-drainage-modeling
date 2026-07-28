# Do published soil hydraulic products reproduce near-saturated water release in Florida spodic horizons?

**Hugo Rodrigues Machado — for Golmar Golmohammadi**

**The question.** Products can reproduce how *much* water a soil releases while
misplacing the *pressure-head interval over which the release happens*. Those are
different failures, and conventional checks — water content at a few fixed
suctions, or a cumulative storage error — cannot separate them. We have the data
to test this in a material where it should matter most.

**The data.** 589 laboratory water-retention curves from spodic (Bh) horizons in
294 Florida profiles, 67 soil series, reaching us through GSHP but originally
from UF's own characterization programme. Six published products queried at the
same coordinate and depth interval:

| Product | What it is | Resolution | *n* profiles |
|---|---|---|---|
| POLARIS | machine-learned remap of SSURGO | 30 m | 292 |
| CoGTF | global, from environmental covariates | 1 km | 282 |
| ROSETTA 3 | pedotransfer function on our own texture (R3H2) | point | 277 |
| SOLUS100 + ROSETTA 3 | same PTF on mapped texture and bulk density (R3H3) | 100 m | 228 |
| gSSURGO | survey map units; no curve supplied, fitted from θ(33), θ(1500) | polygon | 150 |
| Schaap et al. 2024 | ROSETTA3 on SoilGrids+ | 100 m, 7 depths | 110 |

They differ in three ways that matter: the **input** (our measured texture, a
mapped texture, or remote covariates), the **PTF member** (R3H2 uses texture
only, R3H3 adds bulk density), and whether a van Genuchten curve is **supplied or
fitted**. *n* differs because coverage and completeness differ, so every
comparison is paired within product.

**What we find.** Saturated water content is reproduced by all six, within
0.036 cm³ cm⁻³. The air-entry scale 1/α is not: measured median 44.9 cm against
11.6 cm (POLARIS) and 13.8 cm (gSSURGO). Propagating the parameters to the
layered hydrostatic drained-volume relation *V*(*d*), where *d* is water-table
depth, and to its slope *S*<sub>y</sub>(*d*) = d*V*/d*d*, the error decomposes as
**23–49% displacement of the drainage transition, 30–42% amplitude, 19–24%
irreducible shape**. Because suction above a hydrostatic water table equals
height above it, an error in α *is* a displacement in *d* — which is why the
result reads as a depth.

Stated as one number: **D₁ = the water-table depth at which *V*(*d*) first
reaches 1 cm.** Measured median 30.9 cm; POLARIS 14.7 cm, gSSURGO 22.5 cm
(paired Wilcoxon, *p* < 0.001). And the products compress the between-soil
signal: measured *S*<sub>y</sub> is 1.4 to 2.8 times more variable than any
product's prediction, and POLARIS's interquartile range for 1/α spans 0.9 cm
against 33.7 cm in the measurements.

**Why this material.** Illuvial organic matter and aluminium bridging the sand
grains reduce the coarse pore fraction that drains at low suction, and texture
and bulk density carry no term for it. Eight of the 67 series carry the
*ortstein* family modifier, so cementation is documented for part of the set —
**48 horizons, 8.1%**. It is not documented for the rest: no horizon in the
dataset carries an "m" suffix, so we will describe the material as spodic
horizons including ortstein-bearing series, and stratify by that, rather than
call all 589 cemented.

**The literature, in one paragraph.** Workman and Skaggs (1994) concluded that
simulating soil-water storage "was more a function of input data accuracy than
the model", and noted that earlier sensitivity work varied only the *magnitude*
of the hydraulic functions with *shape* held fixed. Since then the DRAINMOD
family has grown upward — nitrogen, forest, grass, phosphorus, routing — and your
SWATDRAIN is the one member that carries a real retention curve into a watershed,
which standard SWAT cannot do. When the curve was finally tested directly, Diab
et al. (2025) perturbed water content by ±30% at every pressure head and found it
the least influential of ten parameters; that is a magnitude change with shape
held fixed, so it could not detect a displacement. None of this needs a
simulation to state, and the paper will not run one.

**Where it goes.** *Vadose Zone Journal*, which publishes property-level
evaluation without simulation. Whether the displacement moves a simulated water
table is the second paper, needs sites with known drain geometry, and the honest
answer may be that it does not.
