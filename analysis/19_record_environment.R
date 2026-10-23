## The exact environment a run was made in, written to docs/environment.md.
##
## The manuscript cites R by year only, which does not identify a version, and a
## reviewer reproducing the chain found they were on a different one. This is the
## honest minimum: what R, what platform, what packages, what date. It is not a
## substitute for renv, and the file says so.

D <- Sys.getenv("FDM_ROOT", unset = ".")
si <- sessionInfo()
out <- file.path(D, "docs/environment.md")
con <- file(out, "w"); wr <- function(...) cat(..., "\n", sep = "", file = con)

wr("# Environment of record")
wr("")
wr("Written by `analysis/19_record_environment.R`. Regenerate it whenever the")
wr("analysis is rerun, and quote the R version from here in Section 2.7 of the")
wr("manuscript rather than citing R by year alone.")
wr("")
wr("| field | value |")
wr("|---|---|")
wr("| R version | ", si$R.version$version.string, " |")
wr("| Platform | ", si$platform, " |")
wr("| Running under | ", si$running, " |")
wr("| BLAS | ", basename(si$BLAS), " |")
wr("| Recorded | ", format(Sys.Date()), " |")
wr("")
wr("Base and recommended packages, plus one contributed package: `maps` supplies")
wr("the Florida outline and land mask of Figures 1 and 9, drawn by")
wr("`17_study_area_figures.R` and `18_study_area_sensitivity.R`. Its installed version, and the attached and")
wr("loaded namespaces at the time of writing:")
wr("")
wr("| package | version |")
wr("|---|---|")
for (p in sort(names(si$otherPkgs))) wr("| ", p, " | ", si$otherPkgs[[p]]$Version, " |")
for (p in sort(names(si$loadedOnly))) wr("| ", p, " (loaded) | ", si$loadedOnly[[p]]$Version, " |")
wr("| maps (contributed) | ", as.character(packageVersion("maps")), " |")
wr("")
wr("There is no `renv` lockfile. The analysis uses base R, the `stats` package and")
wr("`maps`, so a lockfile would record little beyond these version strings, but")
wr("that is a judgement and a reader is entitled to disagree with it.")
close(con)
cat("written:", out, "\n")
