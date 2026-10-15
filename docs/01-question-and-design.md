# Question and design

## The question

Does the source of soil hydraulic data change what a drainage model predicts in
Florida, and does it matter more in some soils than in others?

Both halves matter. A single statewide average would be a weak result. Knowing
*where* the choice of data source changes the answer is what a practitioner can
act on.

## Why Florida, and why now

Florida is not one landscape. Of the 121 gauged catchments with active records
longer than ten years, eight soil orders are represented: Alfisols (39),
Mollisols (20), Spodosols (20), Entisols (15), Inceptisols (6), Histosols (4),
Ultisols (4) and Vertisols (2). Flatwoods Spodosols perch water above a cemented
horizon and drain slowly; ridge Entisols drain almost freely; Histosols behave
differently again.

Paper 1, the benchmark in this repository, evaluated six published soil hydraulic
products against 6,008 measured Florida retention curves and propagated them to
D1, the water-table depth that releases 1 cm of water. It found regional
agreement without dispersion or discrimination: one product placed 98% of
profiles inside a 4.2 cm window where the reference spanned 42.0 cm, rank
correlations against the reference ran from -0.29 to 0.06, and at that target no
product beat a constant prediction of the population mean. DRAINMOD's reference
report states that the slope of its central soil input, the drainage-volume
against water-table-depth relation, **is** the drainable porosity. D1 is a point
on that same relation. The quantity the products cannot resolve between sites is
the quantity the model leans on hardest.

## Design

Factorial. The same catchments, the same weather, the same drainage
configuration, changing only the source of the soil hydraulic input, repeated
across soil orders.

The variance in predicted water table and drainage volume is then decomposed into
three parts: how much comes from the data source, how much from the soil, and how
much from their interaction. A sensitivity analysis in the style of Timalsina et
al. (2023), who ran two thousand DRAINMOD simulations for a comparable purpose in
Illinois, identifies which parameters carry the effect.

**Treatments.** Seven estimated products (gSSURGO, POLARIS, SOLUS100 with
ROSETTA 3, ROSETTA 3, CoGTF, HiHydroSoil, Schaap et al.) plus two measured sets
(the Florida characterization data, and OpenLandMap-soildb). Nine levels.

**Strata.** Soil order at catchment scale, weighted by composition rather than
taken at the outlet point.

**Validation.** Two independent targets: 68 surficial-aquifer wells with median
34-year daily records for water table, and 121 gauged catchments for outflow.

**Scale.** Watershed, using SWATDRAIN. See [`04-swatdrain.md`](../archive/field-scale/04-swatdrain.md)
for why, and for what is unresolved about obtaining it.

## What a negative result would mean

If the sources agree, that is publishable and useful: it means the convenient
products are good enough for drainage modelling in Florida, which nobody has
shown. If they disagree, the result names the soils in which the choice matters.

Neither outcome depends on the effect being large, which is the property a
well-posed comparison should have.

## Scope discipline

Three things this study is not:

**Not a critique of DRAINMOD or SWATDRAIN.** The models are the instrument. What
is under examination is the soil data fed to them.

**Not a global claim.** OpenLandMap-soildb is 70% North American, and Florida
holds 18 curve-fittable spodic horizons in it against 1,385 elsewhere on the
continent. Any statement beyond Florida needs its own evidence.

**Not a controlled-drainage study, unless the weir schedules can be obtained.**
The weir setting was shown to move annual drainage by 9.2% and the water table by
up to 90 cm, so it cannot be assumed away, and it is not in any GIS layer.
