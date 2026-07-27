# Verification scripts

The queries and computations behind the numbers in `docs/`. Each is standalone
and hits public APIs; none needs a DRAINMOD installation.

| script | what it establishes |
|---|---|
| `fl_statewide.R` | the 121 active Florida stream gauges, their record lengths, and the dominant soil order at each. Produces `data/florida_streamgages.csv`. |
| `soils_at_gages.R` | soil series and taxonomic order at candidate gauge locations, through Soil Data Access. |
| `spacing.py` | drain spacing from NHD ditch length per unit area, over four contrasting landscapes. |
| `derive_field_sites.R` | drain spacing from NHD within 3 km of each of the 68 monitored wells. Produces `data/florida_field_sites.csv`. |
| `validate_wdv.R` | reproduces DRAINMOD's own drained-volume relation from the retention curves it ships, across three layers and 603 points. Needs two files from a licensed DRAINMOD installation, which are not distributed here. |

`validate_wdv.R` is the one that will not run without local files. See
`drainmodR/REFERENCE_FILES.md` for the manifest and checksums.
