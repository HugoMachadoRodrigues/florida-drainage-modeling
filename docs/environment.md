# Environment of record

Written by `analysis/19_record_environment.R`. Regenerate it whenever the
analysis is rerun, and quote the R version from here in Section 2.7 of the
manuscript rather than citing R by year alone.

| field | value |
|---|---|
| R version | R version 4.6.1 (2026-06-24) |
| Platform | aarch64-apple-darwin23 |
| Running under | macOS Golden Gate 27.0.1 |
| BLAS | libRblas.0.dylib |
| Recorded | 2026-10-14 |

Base and recommended packages, plus one contributed package: `maps` supplies
the Florida outline of Figs. 1, 6, 7 and S1 and the land mask of the kriging
grid in `14_spatial_structure.R`. Its installed version, and the attached and
loaded namespaces at the time of writing:

| package | version |
|---|---|
| compiler (loaded) | 4.6.1 |
| maps (contributed) | 3.4.3 |

There is no `renv` lockfile. The analysis uses base R, the `stats` package and
`maps`, so a lockfile would record little beyond these version strings, but
that is a judgement and a reader is entitled to disagree with it.
