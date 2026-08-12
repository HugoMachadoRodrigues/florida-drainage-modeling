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
wr("Base and recommended packages only; the analysis loads no contributed package")
wr("beyond those shipped with R. Attached and loaded namespaces at the time of")
wr("writing:")
wr("")
wr("| package | version |")
wr("|---|---|")
for (p in sort(names(si$otherPkgs))) wr("| ", p, " | ", si$otherPkgs[[p]]$Version, " |")
for (p in sort(names(si$loadedOnly))) wr("| ", p, " (loaded) | ", si$loadedOnly[[p]]$Version, " |")
if (!length(si$otherPkgs) && !length(si$loadedOnly)) wr("| none beyond base R | |")
wr("")
wr("There is no `renv` lockfile. The analysis uses base R and the `stats` package")
wr("only, so a lockfile would record nothing a version string does not, but that")
wr("is a judgement and a reader is entitled to disagree with it.")
close(con)
cat("written:", out, "\n")
