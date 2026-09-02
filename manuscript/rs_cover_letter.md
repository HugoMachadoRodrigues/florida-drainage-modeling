Hugo Rodrigues Machado
Range Cattle Research and Education Center, Institute of Food and Agricultural Sciences, University of Florida
3401 Experiment Station, Ona, FL 33865, USA
rodrigues.machado.hugo@gmail.com

1 September 2026

Editorial Office, *Remote Sensing*
MDPI

Dear Editors,

I am submitting the manuscript "Evaluation of Six Soil Hydraulic Products Against Water-Release Depth in Florida Sands" for consideration as an Article in *Remote Sensing*.

**What the study does.** Continuous soil hydraulic property surfaces are now produced at national and global scale from machine learning on geospatial covariate stacks, and they are increasingly the only description of the subsurface available to drainage and irrigation design. They are usually accepted on an aggregate error statistic. This study asks a question that statistic cannot answer: whether such a product, having matched the regional median, still tells one site from another. Six products were evaluated against 6,008 laboratory water-retention curves from the Florida block of the Global Soil Hydraulic Properties database and propagated under hydrostatic equilibrium to the water-table depth that releases 1 cm of water, on 578 sandy profiles. Regional agreement, dispersion and discrimination were reported as separate criteria, and the design holds one pedotransfer model fixed while changing only what is supplied to it, so that the covariate set can be separated from the class of learner as far as the data allow.

**Why it belongs in this journal.** Four of the six products are built on geospatial covariate stacks, many of which are remotely sensed or derived from remotely sensed data: POLARIS on 30 m elevation and airborne radiometrics; the maps of Schaap et al. on SoilGrids+, itself built on terrain attributes, MODIS and Landsat layers, climate, land cover and geology; CoGTF on 1 km terrain, climate, vegetation and soil covariates; and SOLUS100 on environmental covariate stacks joined to soil survey data. The other two, a point pedotransfer function fed with measured texture and the conventional soil survey, are the comparators such an evaluation needs. One of the products evaluated, CoGTF, was published in *Remote Sensing* (Gupta et al., 2022, vol. 14, 1947), and this study reports how it and its peers perform on an independent, measurement-based functional target. The contribution is a functional validation of remote-sensing-derived soil products for a downstream hydrologic decision, not a new sensor or a new algorithm, and the paper is written for readers who build or use such products.

**What was found.** Two of the five products under test reproduce the regional median release depth to within 3.6 cm, and one places 98% of profiles inside a 4.2 cm window where the measurements span 42.0 cm. None of the five preserves the dispersion among sites, none preserves their ordering, and none beats a constant prediction of the mean at this target; out-of-fold recalibration lifts none above zero. The correlation the texture-driven products gain at deeper targets is removed by partialling out measured texture, while the in-domain benchmark is unaffected. The practical recommendation is small and general: a robust dispersion ratio, a rank correlation and an efficiency against a constant should be reported beside any aggregate error statistic before such a product is used to rank sites.

**Reproducibility.** Every number in the manuscript is produced by a scripted chain from the stored data, with a record of the population, filters, sampling unit and interval attached to each reported value. The harmonized measured extract, the analysis code and every derived quantity are held in a repository that will be made public on acceptance and is available to the editors and reviewers on request before then. The acquisition script names the endpoint of every product and re-fetches from it, so the product values can be checked against their sources.

**Declarations.** I am the sole author. The manuscript is original, has not been published, and is not under consideration elsewhere. I declare no conflict of interest. The work received no external funding. Grammarly was used to check grammar and readability; no generative AI tool contributed to the analysis, the figures or the results.

Thank you for considering this submission.

Yours sincerely,

Hugo Rodrigues Machado
