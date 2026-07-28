# References

Every citation this package rests on, with its **verification status**, because
a plausible-looking reference that turns out to be wrong costs more than a
missing one.

- **verified** — checked against the source or publisher record during
  development, on 27 July 2026.
- **standard** — long-established citation used from working knowledge. Correct
  to the best of the author's knowledge, **but not re-checked against the
  original**; verify before submission.

---

## The model

**Skaggs, R.W. (1980).** *DRAINMOD Reference Report: Methods for design and
evaluation of drainage water management systems for soils with high water
tables.* USDA Soil Conservation Service, South National Technical Center,
Fort Worth, TX. — *verified (title and body), with a caveat:* the literature
carries two imprints for this report, "South National Technical Center, Fort
Worth" and "Washington, DC". Confirm against the copy you cite.
→ The primary reference for the model, and the source of Appendix B
("Preparation of Soil Input Data"), which documents the six required soil
inputs and the programs that derive them.

**Skaggs, R.W., Youssef, M.A., & Chescheir, G.M. (2012).** DRAINMOD: Model use,
calibration, and validation. *Transactions of the ASABE*, **55**(4), 1509–1522.
— *verified*
→ The modern citation for what DRAINMOD requires and how it is calibrated.

**Youssef, M.A., Skaggs, R.W., Chescheir, G.M., & Gilliam, J.W. (2005).** The
nitrogen simulation model, DRAINMOD-N II. *Transactions of the ASAE*, **48**(2),
611–626. — *standard*
→ Relevant only if the nitrogen chain (`DMNITRO`, `.DMN`) is used.

## The drainage physics

**Hooghoudt, S.B. (1940).** Bijdragen tot de kennis van eenige natuurkundige
grootheden van den grond, No. 7. *Verslagen van Landbouwkundige Onderzoekingen*,
**46**, 515–707. — *standard; Dutch original, page ranges vary between citing
works — verify*
→ Steady-state drain flux with the equivalent-depth convergence correction, the
core of DRAINMOD's subsurface drainage and of SWATDRAIN.

**Kirkham, D. (1957).** Theory of land drainage. In: *Drainage of Agricultural
Lands*, Agronomy Monograph 7. American Society of Agronomy, Madison, WI. —
*standard; chapter pages not verified*
→ Drainage under ponded surface conditions.

**Green, W.H., & Ampt, G.A. (1911).** Studies on soil physics: 1. The flow of
air and water through soils. *Journal of Agricultural Science*, **4**(1), 1–24.
— *standard*
→ Infiltration; DRAINMOD tabulates its parameters against water-table depth.

**Thornthwaite, C.W. (1948).** An approach toward a rational classification of
climate. *Geographical Review*, **38**(1), 55–94. — *standard*
→ Potential evapotranspiration from temperature alone, DRAINMOD's default.

## Soil hydraulic functions

**van Genuchten, M.Th. (1980).** A closed-form equation for predicting the
hydraulic conductivity of unsaturated soils. *Soil Science Society of America
Journal*, **44**(5), 892–898. — *standard*
→ DRAINMOD 7's soil preparation runs on these parameters; its routine is named
`HYDK_GENUCHTEN`.

**Mualem, Y. (1976).** A new model for predicting the hydraulic conductivity of
unsaturated porous media. *Water Resources Research*, **12**(3), 513–522. —
*standard*

**Millington, R.J., & Quirk, J.P. (1961).** Permeability of porous solids.
*Transactions of the Faraday Society*, **57**, 1200–1207. — *standard*
→ The unsaturated-conductivity approximation named in Appendix B (`MILNQRK`).

**Schaap, M.G., Leij, F.J., & van Genuchten, M.Th. (2001).** ROSETTA: a computer
program for estimating soil hydraulic parameters with hierarchical pedotransfer
functions. *Journal of Hydrology*, **251**(3–4), 163–176. — *standard*
→ DRAINMOD ships `soils/rosetta.ros`; this is the standard route from texture to
van Genuchten parameters, and the route this project questions.

**Zhang, Y., & Schaap, M.G. (2017).** Weighted recalibration of the Rosetta
pedotransfer model with improved estimates of hydraulic parameter distributions
and summary statistics (Rosetta3). *Journal of Hydrology*, **547**, 39–53. —
*standard*

## Drainable porosity as a function of depth

**Childs, E.C. (1960).** The nonsteady state of the water table in drained land.
*Journal of Geophysical Research*, **65**(2), 780–782. — *standard*

**Duke, H.R. (1972).** Capillary properties of soils — influence upon specific
yield. *Transactions of the ASAE*, **15**(4), 688–691. — *standard*
→ Specific yield varies with water-table depth. The slope of DRAINMOD's
drained-volume relation is the drainable porosity, which is why this matters
here.

**Rasmussen, W.C., & Andreasen, G.E. (1959).** Hydrologic budget of the Beaverdam
Creek basin, Maryland. *USGS Water-Supply Paper* 1472. — *standard*
→ Laboratory specific yield exceeds field-effective values.

## Prior automation of DRAINMOD

**Timalsina, H., Hwang, S., Cooke, R.A., & Bhattarai, R. (2023).** Comparative
sensitivity analysis of hydrology and relative corn yield under different
subsurface drainage design using DRAINMOD. *Applied Sciences*, **13**(16), 9252.
<https://doi.org/10.3390/app13169252> — *verified, read directly; CC BY 4.0*
→ Ran DRAINMOD 2,000 times from Python for Monte Carlo calibration, and used
LH-OAT sensitivity analysis. The precedent that DRAINMOD is scriptable, and the
closest existing work to this package's use case. **Note:** frequently
misattributed — it is from the University of Illinois, not from the SWATDRAIN
group.

## The watershed connection

**Golmohammadi, G., Prasher, S.O., Madani, A., Rudra, R.P., & Youssef, M.A.
(2016).** SWATDRAIN, a new model to simulate the hydrology of agricultural
lands, model development and evaluation. *Biosystems Engineering*, **141**,
31–47. — *verified via publisher record (Elsevier PII S1537511015001798,
ISSN 1537-5110)*
→ DRAINMOD's drainage equations embedded in SWAT. **Caution:** several
secondary sources give the journal as "Journal of Biosystems Engineering",
which is a different (Korean) title. The correct journal is Elsevier's
*Biosystems Engineering*.

**Golmohammadi, G., Rudra, R., Prasher, S., Madani, A., Goel, P., & Mohammadi, K.
(2017).** Water budget in a tile drained watershed under future climate change
using SWATDRAIN model. *Climate*, **5**(2), 39. — *standard*

## The models this work sits beside

**Tian, S., Youssef, M.A., Chescheir, G.M., Skaggs, R.W., Cacho, J., &
Nettles, J. (2016).** Development and preliminary evaluation of an integrated
field scale model for perennial bioenergy grass ecosystems in lowland areas.
*Environmental Modelling & Software*, **84**, 226–239. — *verified via Crossref,
OpenAlex, OSTI 1396566, and DOE final report OSTI 1437923*
→ DRAINMOD-GRASS. The model name is not in the title. Adds a perennial grass
growth module to DRAINMOD-FOREST; the hydrology is unmodified DRAINMOD.

**Golmohammadi, G. (2014).** Development and evaluation of SWATDRAIN, a new
model to simulate the hydrology of agricultural tile drained watersheds. PhD
thesis, Dept. of Bioresource Engineering, McGill University.
DOI [10.82308/26419](https://doi.org/10.82308/26419) — *verified; full text
openly available and far more detailed than any journal version, all of which
are paywalled*
→ **Cite this, not the journal paper, for anything about model internals.** The
thesis and the published abstract disagree on tile-flow NSE and PBIAS, so name
the source for any performance figure.

## Prior art that must be answered

**Workman, S.R., & Skaggs, R.W. (1994).** Sensitivity of water management models
to approaches for determining soil hydraulic properties. *Transactions of the
ASAE*, **37**(1), 95–102. — *full text read*
→ **Cite this for the premise.** Skaggs's own conclusion: "The ability to
simulate soil-water storage and movement with PREFLO or DRAINMOD was more a
function of input data accuracy than the model." It also made the
shape-versus-magnitude distinction that Diab et al. (2025) did not: prior
sensitivity studies altered "the magnitude of the K(h) values while maintaining
the original shape... Thus, the sensitivity to the shape of the K(h) relationship
was not studied." They then studied shape and found it mattered, most strongly at
tensions between 0 and 1.5 m. The one sandy soil where estimation worked was
free-draining at 186 cm/day. **This project is an extension of it, not a
correction.**

**Askar, M.H., Ghane, E., Youssef, M.A., Shedekar, V.S., King, K.W., &
Bhattarai, R. (2024).** Feasibility of predicting subsurface drainage discharge
with DRAINMOD parameterized by uncalibrated SSURGO soil properties and ROSETTA3.
*Journal of Natural Resources and Agricultural Ecosystems*, **2**(2), 39–52.
DOI [10.13031/jnrae.15735](https://doi.org/10.13031/jnrae.15735) — *verified via
the ASABE eLibrary record*
→ **The published null this study must beat.** Three sites, 15 site-years,
monthly NSE 0.65–0.86 uncalibrated against 0.76–0.87 calibrated, difference not
significant (p > 0.05). Concludes SSURGO + ROSETTA3 is "an acceptable approach".

**Borin, M., Morari, F., Bonaiti, G., Paasch, M., & Skaggs, R.W. (2000).**
Analysis of DRAINMOD performances with different detail of soil input data in
the Veneto Region of Italy. *Agricultural Water Management*, **42**(3), 259–272.
— *full text read*
→ **Not adverse: it carves out this project's case by name.** The null is bounded
by the authors to "soils where the profile is homogeneous", and they write that
"if the model has to be used for soils with heterogeneous profile, a better
description, as in H2, could be suggested." Their stated mechanism is that the
estimated and measured curves agreed below 100 cm tension — the wet end that
governs drainable porosity under a shallow water table — while disagreeing most
at 100–1000 cm. Also a precedent for `hydroPed`'s method: their H3 derived
drainable porosity from the rain-to-rise ratio μ = P/ΔH, citing Kabat (1988).
Their own indices are weaker than the abstract: water-table efficiency index
0.55/0.51/0.64 (measured inputs best) but drainage-volume efficiency index
0.39/0.42/0.10 and monthly R² 0.32–0.46.

**Salazar, O., Wesström, I., & Joel, A. (2008).** Evaluation of DRAINMOD using
saturated hydraulic conductivity estimated by a pedotransfer function model.
*Agricultural Water Management*, **95**(10), 1135–1143. — *standard*
→ ROSETTA Ksat performs as well as laboratory-measured Ksat **in coarse-textured
soils**, which is this project's textural class.

**Diab, G., Brown, R.A., Hunt, W.F., & Hathaway, J.M. (2025).** Drainmod-urban
for bioretention hydrology: a comprehensive sensitivity analysis. *Journal of
Hydrology*, **663**, 134138.
DOI [10.1016/j.jhydrol.2025.134138](https://doi.org/10.1016/j.jhydrol.2025.134138)
— *full text read*
→ **Cuts both ways, and both edges matter.** Supplies the strongest published
statement of this project's premise: estimating drained volume as saturation
minus field capacity, rather than from the soil water characteristic curve, errs
by up to **−6017%** at shallow water table depth where capillary rise occurs
(quoting Brown et al. 2013) — which is the Florida flatwoods regime, and which is
the shortcut SWATDRAIN uses at `IWTDN = 1`. But it is also the fourth and most
rigorous paper in the "soil data does not matter" line: a Sobol analysis over
22,528 runs found the SWCC **the least influential of ten parameters**, with
S_T ≤ 0.023 on every output, and daily drainage NSE moving only 0.76–0.79 under a
±30% perturbation of θ at all heads. The perturbation was multiplicative, so it
preserved curve shape; the cell had an unrestricted underdrain. Answer it
explicitly.

**Noa-Yarasca, E., Osorio Leyton, J.M., White, M.J., Gao, J., & Arnold, J.G.
(2025).** Assessing the use of alternative soil data in hydrological and water
quality modeling with SWAT+: SSURGO and POLARIS at sub-basin and field scales.
*Water*, **17**(5), 670. — *verified via Semantic Scholar; MDPI returned 403*
→ SSURGO-versus-POLARIS agreement "very good" in 88.9% of sub-basin comparisons,
collapsing to 42.9% and 33.3% at field scale. The argument for working at field
scale.

**Qasemipour, E., Pahlow, M., Cochrane, T.A., Kitlasten, W., & Altaner, C.
(2026).** The effect of different soil databases on parameter and prediction
uncertainty quantification for hydrological modelling. *Stochastic Environmental
Research and Risk Assessment*. — *verified via Semantic Scholar*
→ Similar evaluation metrics across four soil databases while prediction
uncertainty diverged sharply. Fit statistics will not detect the effect.

**Weihermüller, L., Lehmann, P., Herbst, M., et al. (2021).** Choice of
pedotransfer functions matters when simulating soil water balance fluxes.
*JAMES*, **13**(3), e2020MS002404. — *verified via Semantic Scholar; publisher
blocked, numeric spread not retrieved*

**Zakizadeh Abkenar, F., & Rasoulzadeh, A. (2019).** Functional evaluation of
pedotransfer functions for simulation of soil profile drainage. *Irrigation and
Drainage*. DOI 10.1002/ird.2328 — *abstract verified verbatim*
→ A PTF can be accurate on the properties and still fail on drainage, and
ROSETTA failed worst on loam and **loamy sand**.

**Mallants, D., Tseng, P.-H., Vanclooster, M., & Feyen, J. (1998).** Predicted
drainage for a sandy loam soil: sensitivity to hydraulic property description.
*Journal of Hydrology*. — *title and design from search records only*
→ Every core-derived description underestimated outflow; only scaled properties
matched. The precedent for defending the sign of the error rather than the point
value of a core measurement.

## Soil data

**Hengl, T., & Gupta, S. (2025).** *An open compendium of soil datasets: soil
observations and measurements* [Data set]. Zenodo.
<https://doi.org/10.5281/zenodo.4748499> (v1.1, record 19731002, 24 April 2026)
— *verified against the Zenodo API*

**Gupta, S., Hengl, T., Lehmann, P., Bonetti, S., & Or, D. (2021).** SoilKsatDB:
global database of soil saturated hydraulic conductivity measurements for
geoscience applications. *Earth System Science Data*, **13**(4), 1593–1612. —
*standard*

---

## Self-citation

This package is downstream of `hydroPed` (Paper 1), which established that seven
published soil hydraulic products fail to predict drainable porosity in Florida
spodic horizons (Lin's concordance ≤ 0.06). That result is the reason this
package exists: the slope of the relation DRAINMOD ingests **is** drainable
porosity. Cite the eventual publication, not the repository.

## Watershed modelling

**Golmohammadi, G., Rudra, R.P., Prasher, S.O., Madani, A., Goel, P.K., &
Mohammadi, K. (2016).** Modeling the effects of controlled drainage at a
watershed scale using SWATDRAIN. *Arabian Journal of Geosciences*, **9**, 601.
<https://doi.org/10.1007/s12517-016-2608-2> — *standard*

**Arnold, J.G., Srinivasan, R., Muttiah, R.S., & Williams, J.R. (1998).** Large
area hydrologic modeling and assessment part I: model development. *Journal of
the American Water Resources Association*, **34**(1), 73–89. — *standard*
→ SWAT, the watershed half of SWATDRAIN.

**Schürz, C. (2019+).** `SWATplusR` / `SWATrunR`: running SWAT2012 and SWAT+ from
R. — *standard; software, cite the current release*
→ The existing R route to SWAT, relevant if the drainage core has to be coupled
rather than obtained.

## Data sources used directly

**Thornton, M.M., Shrestha, R., Wei, Y., Thornton, P.E., Kao, S., & Wilson, B.E.
(2022).** Daymet: daily surface weather data on a 1-km grid for North America,
version 4 R1. ORNL DAAC. <https://doi.org/10.3334/ORNLDAAC/2129> — *standard*

**U.S. Geological Survey.** National Water Information System (NWIS). Water
services REST API. Accessed July 2026. — *verified by query*

**U.S. Geological Survey.** National Hydrography Dataset, high resolution.
Accessed July 2026 through the hydro.nationalmap.gov map service. — *verified by
query*

**USDA Natural Resources Conservation Service.** Soil Data Access, gSSURGO.
Accessed July 2026. — *verified by query*

**South Florida Water Management District.** AHED Canals and Streams; DBHYDRO.
Accessed July 2026. — *verified by download*

---

## Recovered from the Desktop, 28 July 2026 — not yet read

Two PDFs were sitting loose on the Desktop and are relevant enough to record
here. They were filed under `literature/`, which is gitignored, because publisher
PDFs are not redistributed through this repository. **Neither has been read
yet**, so nothing in the manuscript rests on either; they are logged so the
pointer is not lost.

**Wadoux, A. M. J.-C., Heuvelink, G. B. M., de Bruin, S., & Brus, D. J. (2021).**
*Spatial cross-validation is not the right way to evaluate map accuracy.*
Ecological Modelling, 457, 109692. — *citation taken from the PDF before it was
deleted; not independently verified against the publisher record*
→ **The PDF is no longer held locally** (deleted 28 July 2026). The citation is
kept because the paper is directly adjacent to Section 3.4, which argues that
aggregate accuracy and between-site discrimination are separable properties of a
gridded product; this paper argues about how map accuracy should be estimated at
all. Before submission, either obtain it again and read it — it may support the
framing, sharpen it, or require the discrimination argument to be stated more
carefully — or decide deliberately not to engage with it. Verify the volume,
issue and article number against the publisher record before citing, since the
source PDF is gone.

**Timalsina, H., Hwang, S., Cooke, R. A., & Bhattarai, R. (2023).** *Comparative
sensitivity analysis of hydrology and relative corn yield under different
subsurface drainage design using DRAINMOD.* Applied Sciences, 13(16), 9252. —
*citation read from the PDF metadata, not independently verified*
→ Belongs with the prior art in `docs/11-positioning.md`. An LH-OAT sensitivity
analysis of 17 DRAINMOD parameters over six objective functions, reporting that
flow and yield are most sensitive to drainage depth and spacing, and winter flow
and water balance to soil thermal parameters. That is the same class of result as
Diab et al. (2025): the retention function is varied in magnitude, with its
position on the pressure-head axis held fixed. It should be cited alongside
Diab, and checked for whether any of the 17 parameters is in fact a position
parameter, which would weaken our claim that the question has not been asked.
