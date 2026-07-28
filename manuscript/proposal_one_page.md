# A paper we can write now, with data already in hand

**Hugo Rodrigues Machado — for Golmar Golmohammadi**

**The idea.** Published soil maps get the *amount* of water in Florida's cemented
spodic horizons about right, and the *depth* at which that water is released
badly wrong — and the way these maps are normally checked cannot see it. In the
flatwoods the water table sits in the top 0–30 cm in wet periods, so what governs
grazing, trafficability and drainage design is not how much water the soil holds
but how far the table must fall before the soil gives water up. Our measurements
say **31 cm to release 1 cm of water. POLARIS says 15 cm** — and says roughly the
same for every soil we tested.

**The data.** 589 laboratory retention curves from cemented spodic (Bh) horizons
in 294 Florida profiles, reaching us through GSHP but originally from UF's own
soil characterization programme. Six published products compared at the same
horizons: POLARIS, gSSURGO, ROSETTA 3, SOLUS100, CoGTF and Schaap et al. (2024).
All 67 soil series checked against their Official Series Descriptions: 89% are
Spodosol series, and eight carry the *ortstein* family modifier, so cementation
is a taxonomic fact rather than our inference. **Nothing here needs a model run** —
no DRAINMOD, no calibration, no field site.

**Skaggs warned about this in 1994.** Workman & Skaggs (*Trans. ASAE* 37:95–102 —
Workman and Skaggs, not Schaap) concluded that "the ability to simulate soil-water
storage and movement with PREFLO or DRAINMOD was more a function of input data
accuracy than the model." In the same paper they noted that earlier sensitivity
studies varied only the *magnitude* of the hydraulic functions while holding
*shape* fixed, so shape sensitivity "was not studied". They then studied it, and
it mattered.

**The thirty years since went upward, not downward.** DRAINMOD-N and N II added
nitrogen; DRAINMOD-FOREST (Tian et al., 2012) added forest growth, changing only
above-ground hydrology — Penman-Monteith ET and canopy interception; DRAINMOD-
GRASS did the same for perennial grass; DRAINMOD-P added phosphorus; -GIS,
-DUFLOW and -W added routing. **This is not a criticism.** A plant module has no
business rewriting the soil core, and each solved the problem it set out to
solve. The point is only where the effort went: everything above the soil, and
nothing about how the soil hydraulic numbers get in.

**SWATDRAIN is the exception, in the right direction.** It is the one model in the
family that carries a real van Genuchten curve into a watershed — it requires
DRAINMOD .SIN and .MIS files and overwrites SWAT's stored-water variable
through the retention curve, which standard SWAT cannot do. What it does not ask
is where that curve comes from: the documented path is Rosetta, a texture-driven
function with no term for cementation.

**And when the retention curve was finally tested, the test could not see this.**
Diab et al. (2025, *J. Hydrol.* 663:134138) ran a Sobol analysis on
DRAINMOD-urban and found the curve the least influential of ten parameters. They
perturbed water content by ±30% *at every pressure head* — magnitude changed,
shape held fixed. That is exactly the design Workman & Skaggs objected to in
1994. Our measurement shows the products' real error is **not** magnitude: it is
a displacement along the depth axis, 23–49% of the total, which their
perturbation never touched.

**The claim.** That checking these maps by water content at fixed suctions, or by
cumulative drained volume, averages the failure away — and that reporting the
*slope* instead of the *integral* exposes it. Target: *Vadose Zone Journal*,
which publishes property-level evaluations without simulation.

**Then what.** Whether this displacement moves a simulated water table is a
DRAINMOD or SWATDRAIN study, needs sites with known drain geometry, and the
honest answer may be that it does not. Worth doing second.
