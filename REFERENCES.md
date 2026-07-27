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
