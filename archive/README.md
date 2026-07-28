# Data and code archive

Supporting archive for the manuscript *Soil hydraulic products misplace the
release depth of cemented spodic horizons*, submitted to *Vadose Zone Journal*.

## Creators

H. R. Machado and G. Golmohammadi, Range Cattle Research and Education Center,
Department of Soil, Water, and Ecosystem Sciences, University of Florida/IFAS,
Ona, Florida, USA.

## Year

2026

## Title

Data and code for: Soil hydraulic products misplace the release depth of
cemented spodic horizons

## Version

1.0.0

## External repository

*[To be completed on deposit. Insert the repository name, the landing-page URL
and the version DOI. See DEPOSIT.md in the manuscript directory for the routes
considered.]*

## Description of the archive

Everything needed to reproduce every number, table and figure in the manuscript
from the published source data. The measured soil hydraulic data are **not**
redistributed here: they are the Florida block of the Global Soil Hydraulic
Properties database (GSHP), publicly archived by Gupta et al. (2022), and the
code retrieves them.

```
code/                R sources, run in this order
  shape_vs_magnitude.R   the amplitude / displacement / shape decomposition,
                         including the two-parameter refit over c and lambda
  paper2_analysis.R      all quantities and tables: layered drained volume,
                         drainable porosity, three-way partition with bootstrap,
                         concordance decomposition, release depths
  paper2_figures.R       Figures 1-5, PDF for submission and PNG at 300 dpi
data/                derived data, one row per profile and product unless noted
  shape_vs_magnitude.csv    amplitude-only projection, per profile and product
  shape_three_way.csv       three-way partition with the fitted lambda
  rosetta3_model_codes.csv  ROSETTA 3 hierarchical model member per layer
  paper2_results.rds        per-profile results and the full V(d), Sy(d) curves
  paper2_tables.rds         table objects, bootstrap intervals, concordance
  paper2_shares.rds         partition shares with bootstrap intervals
figures/             Figures 1-5 as PDF (vector) and PNG (300 dpi)
MANIFEST.txt         SHA-256, size and path of every file
```

## Description of the files

**`shape_vs_magnitude.csv`** — one row per (profile, product). `V_scale`,
`V_magnitude`, `V_shape` and the matching `Sy_*` columns are the amplitude-only
projection; `Syband_*` restricts to the spodic depth band.

**`shape_three_way.csv`** — adds the two-parameter refit: `lambda` is the fitted
horizontal scale factor, `irr` the irreducible shape residual, `boundary` flags
any solution at the edge of the lambda search grid (none are).

**`rosetta3_model_codes.csv`** — `model_code` is the ROSETTA 3 hierarchical
member actually used for each layer: 2 = H2, texture only; 3 = H3, texture plus
bulk density; −1 = the call returned no estimate.

**`paper2_results.rds`** — an R list. `R` is the per-(profile, product) result
frame. `curves` holds, per profile, the measured layer table and the full
V(d) and Sy(d) curves on a 1 cm grid to 150 cm for the measurements and for
every product. `keep` is the profile identifiers. `dd` is the filtered layer
table the analysis ran on.

## Reproduction

```
Rscript code/shape_vs_magnitude.R
Rscript code/paper2_analysis.R
Rscript code/paper2_figures.R
```

R 4.5 or later, base packages only (`stats`, `grDevices`). No external R
packages are required to reproduce the analysis; retrieving the source data
uses `httr2` and `jsonlite`. Runtime is about 20 minutes, dominated by the
lambda grid search in the three-way partition.

Paths at the head of each script point at the working repository and must be
edited to the location of this archive.

Random seeds are fixed (`set.seed(20260727)`), so the 2000-resample bootstrap
intervals reproduce exactly.

## Licensing

Code: MIT. Derived data and figures: CC BY 4.0. The measured soil hydraulic
data are not redistributed here; GSHP is CC BY 4.0 from its own archive.

## Citation

*[Insert the archive citation on deposit, in the form:]*

Machado, H. R., & Golmohammadi, G. (2026). *Data and code for: Soil hydraulic
products misplace the release depth of cemented spodic horizons* (Version
1.0.0) [Data set]. *[Repository]*. *[DOI]*

## Instructions for use

Read the manuscript's Materials and Methods first; the code follows its section
order. The decomposition in Section 2.4 is implemented in
`code/shape_vs_magnitude.R` as `partition()`, and the two-parameter refit as
the lambda loop inside it. `MANIFEST.txt` gives a SHA-256 for every file so the
archive can be checked for completeness after download.
