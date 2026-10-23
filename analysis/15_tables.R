## The fourteen computed tables of the article, written end to end by this
## script so that nothing in them can drift from the analysis that produced
## them. They were a separate supplement until 15 October 2026 and are now
## numbered with the four written by hand in manuscript/manuscript.md, in order
## of first mention:
##
##   Table 3   the parameter screen
##   Table 4   reliability of the reference, its structure by mapped soil
##             series, and the out-of-sample benchmarks
##   Table 5   the component-clustered band and the cross-validated recalibration
##   Table 6   the efficiency identity per product
##   Table 8   the constants defining the population, and the Figure 1b grid sweep
##   Table 9   the parametric stage in the metrics of Nasta et al. (2021)
##   Table 10  retention bias under five population definitions
##   Table 11  the 0 to 30 cm depth-band attribution
##   Table 12  the choices that could drive the result: saturation reference,
##             scale statistic, trimming fraction, and the construction of the
##             measured curve
##   Table 13  the functional stage in the format of Dhungel et al. (2025)
##   Table 14  the variograms behind Figure 6
##   Table 16  the depth family of targets and its texture control
##   Table 17  the release-threshold family and its texture control
##   Table 18  the population sweep with its out-of-sample control
##
## Tables 1, 2, 7 and 15 are written by hand in the manuscript source.
## Changed 23 October 2026 at the co-author's review: Table 4 gained the
## benchmarks, Table 12 the fitted reference, Table 14 lost the kriged maps, and
## Table 18 takes the out-of-sample benchmark as its control in place of CoGTF.

suppressWarnings(suppressMessages(library(stats)))
set.seed(20260728)
D <- Sys.getenv("FDM_ROOT", unset = ".")
OUT <- file.path(D, "manuscript/tables.md")
m  <- readRDS(file.path(D, "data/final_sandy_set.rds"))
RC <- readRDS(file.path(D, "data/d1_corrected.rds"))
RA <- readRDS(file.path(D, "data/d1_all992.rds"))
SW <- as.data.frame(readRDS(file.path(D, "data/filter_sweep.rds")))
MET <- readRDS(file.path(D, "data/corrected_metrics.rds"))
IC  <- readRDS(file.path(D, "data/identity_ceiling.rds"))
DR  <- readRDS(file.path(D, "data/dispersion_and_reference.rds"))
RT  <- readRDS(file.path(D, "data/release_threshold.rds"))
RR  <- readRDS(file.path(D, "data/reference_reliability.rds"))
BC  <- readRDS(file.path(D, "data/band_contributions.rds"))
SA  <- readRDS(file.path(D, "data/study_area_sensitivity.rds"))
FE  <- readRDS(file.path(D, "data/functional_evaluation_metrics.rds"))
SP  <- readRDS(file.path(D, "data/spatial_structure.rds"))
RCN <- readRDS(file.path(D, "data/reference_construction.rds"))
BM  <- readRDS(file.path(D, "data/out_of_sample_benchmarks.rds"))
source(file.path(D, "analysis/_shared.R"))   # FDM_TS_HI, the screen's theta_s ceiling
num <- function(x) suppressWarnings(as.numeric(x))
vg <- function(h,a,n,tr,ts) tr + (ts-tr)/(1+(a*h)^n)^(1-1/n)
for (k in c("alpha","npar","theta_r","theta_s","sand","silt","clay")) m[[k]] <- num(m[[k]])
m$compound <- grepl("/", m$hzn_desgn)
m$usda <- ifelse(m$sand>=85 & (m$silt+1.5*m$clay)<15, "sand",
          ifelse(m$sand>=70 & m$sand<91 & (m$silt+1.5*m$clay)>=15 & (m$silt+2*m$clay)<30,
                 "loamy sand", "other"))
HD <- c(3.5,20,30,45,60,80,100,150,200,345); HDL <- HD
PR <- c(polaris="POLARIS", ssurgo="gSSURGO", rosetta="ROSETTA 3",
        solus_rosetta="SOLUS100 + ROSETTA 3", schaap="Schaap et al.", cogtf="CoGTF")
ORD <- c("polaris","rosetta","solus_rosetta","schaap","ssurgo","cogtf")
gp <- function(p,w) num(m[[paste0(p,"_",w)]])
ADM <- MET$admissible
con <- file(OUT, "w")
## Every table row passes through one formatter, so that the computed tables
## print numbers the way the text and the hand-written tables do: the minus sign
## U+2212 rather than a hyphen, no plus sign on a zero, and the product names of Table 1.
## Added at the pre-submission review of 23 October 2026.
fmt_row <- function(x) {
  if (!startsWith(x, "|") || grepl("^\\|(-+\\|)+$", x)) return(x)
  x <- gsub("(?<![\\w.])\\+(0\\.0+)(?![0-9])", "\\1", x, perl = TRUE)
  x <- gsub("(?<![\\w.\\-])-(?=[0-9.])", "\u2212", x, perl = TRUE)
  gsub("SOLUS100 + R3", "SOLUS100 + ROSETTA 3", x, fixed = TRUE)
}
wr <- function(...) cat(fmt_row(paste0(...)), "\n", sep = "", file = con)
big <- function(k) formatC(k, big.mark = ",", format = "d")
sci <- function(x) { e <- floor(log10(abs(x))); sprintf("%.3g × 10^%s^", x / 10^e, sub("^-", "\u2212", e)) }

wr("**Table 6.** The efficiency identity evaluated per product: the untrimmed ",
   "dispersion ratio γ = SD(*p*)/SD(*o*), on which the identity is exact, the ",
   "Pearson correlation, the achieved debiased efficiency, the ",
   "attainable ceiling with its 95% interval, and the calibration diagnostic ",
   "γ − max(*r*, 0).")
wr("")
wr("| Product | *n* | γ (untrimmed) | *r* (Pearson) | Achieved dbNSE | Ceiling | 95% CI on the ceiling | γ − max(*r*, 0) |")
wr("|---|---|---|---|---|---|---|---|")
rowof <- function(p) IC[IC$product == c(PR[p], "SOLUS100 + R3")[1 + (p=="solus_rosetta")], ]
for (p in ORD) { z <- rowof(p)
  wr("| ", PR[[p]], " | ", z$n, " | ", sprintf("%.3f | %+.3f | %+.4f | %.4f | %.3f to %.3f | %.3f |",
     z$alpha, z$r, z$nse_emp, z$ceiling, z$ceil_lo, z$ceil_hi, z$unearned)) }
wr("")
wr("")

## ------------------------------------------------------------------- S1
wr("**Table 3.** The physical bounds applied to every product's parameters ",
   "before any integration, with what each bound removes. The bounds are ",
   "stated rather than tuned. Two products lose material for reasons of the ",
   "extraction rather than of the model: 1,154 Schaap et al. nodata ",
   "sentinels, which carry *n* exactly 1, and 70 divergent gSSURGO fits.")
wr("")
wr("")
wr("| Product | Layers with finite α and *n* | Admissible | Removed | % | Reason |")
wr("|---|---|---|---|---|---|")
for (p in ORD) {
  a <- gp(p,"alpha"); n <- gp(p,"npar"); fin <- is.finite(a) & is.finite(n)
  ok <- ADM[[p]]
  why <- if (p=="schaap") sprintf("%s nodata sentinels carrying *n* = 1 exactly, reported as valid by the status field", big(sum(fin & n==1, na.rm=TRUE)))
         else if (p=="ssurgo") sprintf("%d divergent fits with α above 0.5 cm^−1^, maximum %s cm^−1^", sum(fin & a>0.5, na.rm=TRUE), sci(max(a[fin], na.rm=TRUE)))
         else { tsv <- gp(p, "theta_s"); k <- sum(fin & !ok & tsv > FDM_TS_HI, na.rm = TRUE)
                if (k) sprintf("%d with θ~s~ above 0.80", k) else "none" }
  wr("| ", PR[[p]], " | ", big(sum(fin)), " | ", big(sum(ok)), " | ", big(sum(fin)-sum(ok)), " | ",
     sprintf("%.1f", 100*(sum(fin)-sum(ok))/max(1,sum(fin))), " | ", why, " |")
}
wr("")
wr("")

## ------------------------------------------------------------------- S2
wr("**Table 10.** Median difference in volumetric water content, prediction ",
   "minus measurement, at the ten standardized heads under five definitions ",
   "of the evaluated population, after the screen of Table 3. Positive ",
   "means too wet. The sign of every product's bias and the head at which ",
   "each bias peaks are unchanged across the three sand-class definitions, ",
   "and the same in (e) except that POLARIS at 60 cm, within 0.001 of zero, ",
   "turns negative there; the ordering among products is unchanged except ",
   "that POLARIS and ROSETTA 3 exchange places at 30 cm in (b).")
wr("")
wr("")
POPS <- list(
  "(a) sand at least 85%, the population used throughout" = m$sand >= 85,
  "(b) sand at least 92% and clay at most 6%" = m$sand >= 92 & m$clay <= 6,
  "(c) USDA texture class sand" = m$usda == "sand",
  "(d) USDA texture class loamy sand" = m$usda == "loamy sand",
  "(e) sand at least 85%, compound horizon designations excluded" = m$sand >= 85 & !m$compound)
for (nm in names(POPS)) {
  base <- which(POPS[[nm]])
  wr("*", nm, "*")
  wr("")
  wr("| Head (cm) | ", paste(HDL, collapse=" | "), " | n |")
  wr("|---|", paste(rep("---", length(HDL)+1), collapse="|"), "|")
  wr("| Measured | ", paste(sprintf("%.3f", vapply(HD, function(h)
     median(m[[paste0("w.",h)]][base], na.rm=TRUE), numeric(1))), collapse=" | "),
     " | ", big(length(base)), " |")
  for (p in ORD) {
    k <- base[ADM[[p]][base]]
    b <- vapply(HD, function(h) median(vg(h, gp(p,"alpha")[k], gp(p,"npar")[k],
         gp(p,"theta_r")[k], gp(p,"theta_s")[k]) - m[[paste0("w.",h)]][k], na.rm=TRUE), numeric(1))
    wr("| ", PR[[p]], " | ", paste(sprintf("%+.3f", b), collapse=" | "), " | ", big(length(k)), " |")
  }
  wr("")
}

## ------------------------------------------------------------------- S3
wr("**Table 11.** Excess water released by each product at each profile's ",
   "own reference *D*~1~, attributed to the depth band it came from, as ",
   "means over each product's profiles among the 320 eligible profiles whose ",
   "reference *D*~1~ reaches 30 cm (last column), so the bands sum to the ",
   "total exactly. This is the contribution of the 0 to 30 cm interval and ",
   "not a decomposition of the whole profile. Both sides are on the clamped ",
   "reference, except in the column that repeats the total on the native one.")
wr("")
wr("")
wr("")
wr("| Product | 0 to 10 cm | 10 to 20 cm | 20 to 30 cm | Total, clamped | Total, native | Profiles |")
wr("|---|---|---|---|---|---|---|")
for (p in ORD) { z <- BC[p, ]
  wr("| ", PR[[p]], " | ", sprintf("%.3f | %.3f | %.3f | %.3f | %.3f | %.0f |",
     z[1], z[2], z[3], z[4], z[6], z[5])) }
wr("")

## ------------------------------------------------------------------- S4
wr("**Table 12.** Four choices that could each be argued to drive the ",
   "result, varied in turn: the saturation reference, the scale statistic, ",
   "the trimming fraction, and how the measured curve is drawn between the ",
   "measured heads. The defaults used throughout are the clamped reference, ",
   "the trimmed standard deviation, 5% trimming and linear interpolation in ",
   "log *h*. (d) gives the bootstrap standard error of each spread statistic ",
   "and, as rel., that error divided by the statistic; (e) the number of ",
   "distinct values of *D*~1~ at 0.1 cm and the share of profiles in the five ",
   "commonest; (f) the reference itself under each construction, the measured ",
   "heads that set it, and the four criteria per product on each.")
wr("")
wr("")
wr("**(a) The two saturation references.**")
wr("")
wr("| Product | Profiles | Median error, native (cm) | Median error, clamped (cm) | trimmed γ, native | trimmed γ, clamped | Spearman, native | Spearman, clamped | dbNSE, native | dbNSE, clamped |")
wr("|---|---|---|---|---|---|---|---|---|---|")
RF <- DR$reference
for (p in ORD) { z <- RF[p, ]
  wr("| ", PR[[p]], " | ", sprintf("%.0f | %+.1f | %+.1f | %.3f | %.3f | %+.3f | %+.3f | %+.3f | %+.3f |",
     z["clamped.n"], z["free.err"], z["clamped.err"], z["free.trim"], z["clamped.trim"],
     z["free.rho"], z["clamped.rho"], z["free.nse"], z["clamped.nse"])) }
wr("")
wr("")
wr("**(b) Four scale statistics on the clamped reference.**")
wr("")
wr("| Product | Profiles | SD ratio | Trimmed 5% | IQR ratio | MAD ratio |")
wr("|---|---|---|---|---|---|")
SC <- DR$scale
for (p in ORD) { z <- SC[p, ]
  wr("| ", PR[[p]], " | ", sprintf("%.0f | %.3f | %.3f | %.3f | %.3f |",
     z["n"], z["sd"], z["trim"], z["iqr"], z["mad"])) }
wr("")
wr("")
wr("**(c) The trimming fraction.**")
wr("")
TS <- DR$trimsweep
wr("| Product | ", paste(sprintf("%g%%", 100*as.numeric(colnames(TS))), collapse=" | "), " |")
wr("|---|", paste(rep("---", ncol(TS)), collapse="|"), "|")
for (p in ORD) wr("| ", PR[[p]], " | ", paste(sprintf("%.3f", TS[p,]), collapse=" | "), " |")
wr("")
wr("")
wr("**(d) Which spread statistic is the most stable?**")
wr("")
ST <- DR$stability
wr("| Product | SE trimmed | SE IQR | SE MAD | SE span | rel. trimmed | rel. IQR | rel. MAD | rel. span |")
wr("|---|---|---|---|---|---|---|---|---|")
for (p in ORD) { z <- ST[p, ]
  wr("| ", PR[[p]], " | ", sprintf("%.3f | %.3f | %.3f | %.3f | %.2f | %.2f | %.2f | %.2f |",
     z["se.trim"], z["se.iqr"], z["se.mad"], z["se.span"],
     z["rel.trim"], z["rel.iqr"], z["rel.mad"], z["rel.span"])) }
wr("")
wr("")
wr("**(e) Discreteness of the predicted distribution.**")
wr("")
DC <- DR$discreteness
wr("| Series | Profiles | Distinct values | Share in the five commonest |")
wr("|---|---|---|---|")
wr("| Reference | ", sprintf("%.0f | %.0f | %.0f%% |", DC["MEASURED","n"], DC["MEASURED","k"],
   100*DC["MEASURED","share"]))
for (p in ORD) { z <- DC[p, ]
  wr("| ", PR[[p]], " | ", sprintf("%.0f | %.0f | %.0f%% |", z["n"], z["k"], 100*z["share"])) }
wr("")
wr("")
wr("**(f) The measured curve interpolated, or fitted with the van Genuchten function the products use.**")
wr("")
CMP <- RCN$compare
wr("| Reference built by | Profiles | Median (cm) | Trimmed SD (cm) | Spearman with the default | Median shift (cm) |")
wr("|---|---|---|---|---|---|")
for (i in seq_len(nrow(CMP))) { z <- CMP[i, ]
  wr("| ", c(interpolated = "Linear interpolation in log *h* (default)",
            fitted_here = "van Genuchten fitted here",
            fitted_gshp = "van Genuchten supplied with GSHP")[[z$reference]], " | ",
     sprintf("%d | %.1f | %.2f | %.3f | %+.1f |",
     z$n, z$median, z$trim_sd, z$rho_with_default, z$shift_median)) }
wr("")
HT <- RCN$heads_table
wr("Measured heads that set the interpolated reference between saturation and *D*~1~, ",
   "those at or below *D*~1~ and the next one above it: ",
   paste(sprintf("%s heads in %d profiles (%s)", names(HT), as.integer(HT),
                 ifelse(100 * as.integer(HT) / sum(HT) < 1, "<1%",
                        sprintf("%.0f%%", 100 * as.integer(HT) / sum(HT)))), collapse = "; "), ".")
wr("")
wr("| Product | Reference | Profiles | Median error (cm) | Trimmed γ | Spearman ρ (95% CI) | dbNSE |")
wr("|---|---|---|---|---|---|---|")
for (p in ORD) for (rf in names(RCN$labels)) { z <- RCN$metrics[[rf]][p, ]
  wr("| ", if (rf == names(RCN$labels)[1]) PR[[p]] else "", " | ",
     c(interpolated = "interpolated", fitted_here = "fitted here",
       fitted_gshp = "fitted, GSHP")[[rf]], " | ",
     sprintf("%.0f | %+.1f | %.3f | %+.3f (%+.2f, %+.2f) | %+.3f |",
             z["n"], z["err"], z["sdt"], z["rho"], z["lo"], z["hi"], z["nse"])) }
wr("")
wr("")

## ------------------------------------------------------------------- S5
TF <- readRDS(file.path(D, "data/target_family.rds"))
TGT <- c(30,60,90,120)
sp <- function(oc,pc){ k <- is.finite(TF[[oc]])&is.finite(TF[[pc]])
  suppressWarnings(cor(TF[[oc]][k], TF[[pc]][k], method="spearman")) }
prt <- function(oc,pc){ k <- is.finite(TF[[oc]])&is.finite(TF[[pc]])&is.finite(TF$sand120)&
    is.finite(TF$clay120)&is.finite(TF$maxdep)
  d <- data.frame(x=TF[[oc]][k], y=TF[[pc]][k], s=TF$sand120[k], c=TF$clay120[k], z=TF$maxdep[k])
  cor(resid(lm(x~s+c+z,d)), resid(lm(y~s+c+z,d))) }
wr("**Table 16.** Correlation with the reference for the drained volume at ",
   "four water-table depths, with the measured-texture control; *D*~1~ is ",
   "one level set of *V*(*d*). The raw columns are Spearman rank ",
   "correlations and the partials are Pearson, so the two sets of columns are ",
   "not the same statistic.")
wr("")
wr("**(a) The drained volume at each water-table depth: Spearman ρ as computed, and Pearson *r* after partialling out depth-weighted measured sand and clay over 0 to 120 cm and maximum measured depth.**")
wr("")
wr("| Product | ", paste(sprintf("V(%d) Spearman", TGT), collapse=" | "), " | ",
   paste(sprintf("V(%d) Pearson partial", TGT), collapse=" | "), " |")
wr("|---|", paste(rep("---", 2*length(TGT)), collapse="|"), "|")
for (p in ORD) {
  raw <- vapply(TGT, function(g) sp(paste0("obs",g), paste0(p,g)), numeric(1))
  par2 <- vapply(TGT, function(g) prt(paste0("obs",g), paste0(p,g)), numeric(1))
  wr("| ", PR[[p]], " | ", paste(sprintf("%+.3f", raw), collapse=" | "), " | ",
     paste(sprintf("%+.3f", par2), collapse=" | "), " |")
}
wr("")
wr("**(b) Spearman ρ for the increments of drained volume between successive water-table depths. These are increments of water-table depth, not bands of soil depth: each includes water released by the whole column above the deeper water table.**")
wr("")
wr("| Product | V(30) | V(60) − V(30) | V(90) − V(60) | V(120) − V(90) |")
wr("|---|---|---|---|---|")
for (p in ORD) {
  v <- c(sp("obs30", paste0(p,"30")))
  for (j in 2:4) { lo <- TGT[j-1]; hi <- TGT[j]
    o <- TF[[paste0("obs",hi)]] - TF[[paste0("obs",lo)]]
    y <- TF[[paste0(p,hi)]] - TF[[paste0(p,lo)]]
    k <- is.finite(o)&is.finite(y); v <- c(v, suppressWarnings(cor(o[k],y[k],method="spearman"))) }
  wr("| ", PR[[p]], " | ", paste(sprintf("%+.3f", v), collapse=" | "), " |")
}
wr("")

## ------------------------------------------------------------------- S6
QS <- c(0.5, 1, 2, 5); RES <- RT$threshold
wr("**Table 17.** *D*~q~ at four release thresholds, holding the depth ",
   "implicit and moving the threshold. Two censoring rules apply: *D*~q~ ",
   "must fall inside the 1 to 200 cm integration grid and inside the ",
   "profile's own maximum measured depth, so each product is followed on ",
   "one fixed set of profiles, those for which its *D*~q~ is defined at all ",
   "four thresholds.")
wr("")
wr("**(a) The fixed sample of each product, and what it costs against *q* = 1 cm under the same censoring.**")
wr("")
wr("| Product | Fixed sample | Defined at q = 1 alone | Cost |")
wr("|---|---|---|---|")
for (p in ORD) { nf <- RT$threshold[["1"]][p,"n"]
  n1 <- sum(is.finite(RT$Dq[["1"]]$obs) & is.finite(RT$Dq[["1"]][[p]]))
  wr("| ", PR[[p]], " | ", sprintf("%.0f | %d | %d |", nf, n1, n1 - nf)) }
wr("")
wr("")
for (qq in as.character(QS)) {
  M <- RES[[qq]]
  d <- RT$Dq[[qq]]; o <- d$obs[is.finite(d$obs)]
  if (qq == as.character(QS[1])) { wr("**(b) The four criteria at each threshold, on the fixed samples.**"); wr("") }
  wr("*q* = ", qq, " cm released. Reference *D*~q~: n = ", length(o), ", median ",
     sprintf("%.1f", median(o)), " cm, 1st to 99th percentile span ",
     sprintf("%.1f", diff(quantile(o, c(.01,.99)))), " cm.")
  wr("")
  wr("| Product | Profiles | Median error (cm) | Trimmed γ | Spearman ρ (95% CI) | dbNSE |")
  wr("|---|---|---|---|---|---|")
  for (p in ORD) { if (!p %in% rownames(M)) next; z <- M[p, ]
    wr("| ", PR[[p]], " | ", sprintf("%.0f | %+.1f | %.3f | %+.3f (%+.2f, %+.2f) | %+.3f |",
       z["n"], z["err"], z["sdt"], z["rho"], z["lo"], z["hi"], z["nse"])) }
  wr("")
}
wr("**(c) The texture control: Pearson *r* with the reference, raw and after partialling out depth-weighted measured sand and clay over 0 to 120 cm and maximum measured depth, on the profiles for which *D*~q~ is defined at that threshold rather than on the fixed samples above.**")
wr("")
CT <- RT$control
wr("| Product | ", paste(sprintf("q = %g raw | q = %g partial", QS, QS), collapse=" | "), " |")
wr("|---|", paste(rep("---", 2*length(QS)), collapse="|"), "|")
for (p in ORD) {
  z <- CT[CT$product == PR[[p]] | CT$product == sub(" ROSETTA 3", " R3", PR[[p]]), ]
  z <- z[match(QS, z$q), ]
  wr("| ", PR[[p]], " | ", paste(sprintf("%+.3f | %+.3f", z$raw, z$partial), collapse=" | "), " |")
}
wr("")
wr("")

## ------------------------------------------------------------------- S7
tsd <- function(v){ q <- quantile(v,c(.05,.95)); sd(v[v>=q[1]&v<=q[2]]) }
nse_db <- function(o,p){ p <- p-(mean(p)-mean(o)); 1-sum((p-o)^2)/sum((o-mean(o))^2) }
ps <- tapply(m$sand, m$profile_id, function(v) mean(v>=85, na.rm=TRUE))
pmed <- tapply(m$sand, m$profile_id, median, na.rm=TRUE)
RA$elig <- unname(ps[as.character(RA$profile_id)]) >= 0.7
RA$sand <- unname(pmed[as.character(RA$profile_id)])
st <- function(d,p){ ok <- is.finite(d$obs)&is.finite(d[[p]]); if (sum(ok)<25) return(rep(NA,5))
  x <- d$obs[ok]; y <- d[[p]][ok]
  c(sum(ok), tsd(y)/tsd(x), suppressWarnings(cor(x,y,method="spearman")),
    sqrt(mean((y-x)^2)), nse_db(x,y)) }
E <- RA[RA$elig %in% TRUE, ]
SWB <- BM$sweep
wr("**Table 18.** The restriction objection answered three ways, every ",
   "quantity on the clamped reference. The control is the out-of-sample map ",
   "benchmark of Table 4, refitted and cross-validated within each ",
   "population: if restriction compressed the reference, the benchmark would ",
   "fall with the products. The number of profiles changes with the setting ",
   "by construction, from 989 to 312, so these are not the same profiles ",
   "throughout.")
wr("")
wr("")
wr("")
stopifnot(identical(as.numeric(SWB$n), as.numeric(SW$n)))
wr("**(a) A sweep across 19 population definitions: trimmed dispersion ratio, with the reference's own trimmed standard deviation.**")
wr("")
wr("| Sand threshold | Fraction of layers | n profiles | Reference trimmed SD (cm) | Benchmark | ",
   paste(PR[ORD], collapse=" | "), " |")
wr("|---|---|---|---|---|", paste(rep("---", length(PR)), collapse="|"), "|")
for (i in seq_len(nrow(SW))) {
  r <- SW[i,]
  lab <- if (r$t == 0) c("none", "n/a") else c(sprintf("%g%%", r$t), sprintf("%g%%", 100*r$f))
  wr("| ", lab[1], " | ", lab[2], " | ", r$n, " | ", sprintf("%.2f | %.3f | ", SWB$ref_tsd[i], SWB$sdt[i]),
     paste(sprintf("%.3f", as.numeric(r[ORD])), collapse=" | "), " |")
}
wr("")
wr("")
wr("**The same sweep: Spearman rank correlation.**")
wr("")
wr("| Sand threshold | Fraction of layers | n profiles | Benchmark | ",
   paste(PR[ORD], collapse=" | "), " |")
wr("|---|---|---|---|", paste(rep("---", length(PR)), collapse="|"), "|")
for (i in seq_len(nrow(SW))) {
  r <- SW[i,]
  lab <- if (r$t == 0) c("none", "n/a") else c(sprintf("%g%%", r$t), sprintf("%g%%", 100*r$f))
  wr("| ", lab[1], " | ", lab[2], " | ", r$n, " | ", sprintf("%+.3f | ", SWB$rho[i]),
     paste(sprintf("%+.3f", as.numeric(r[paste0("rho_", ORD)])), collapse=" | "), " |")
}
wr("")
wr("**(b) The unrestricted population**")
wr("")
wr("| Product | n eligible | trimmed γ | Spearman | RMSE (cm) | dbNSE | n all | trimmed γ | Spearman | RMSE (cm) | dbNSE |")
wr("|---|---|---|---|---|---|---|---|---|---|---|")
for (p in ORD) { a <- st(E,paste0(p,".c")); b <- st(RA,paste0(p,".c"))
  wr("| ", PR[[p]], " | ", sprintf("%.0f | %.3f | %+.3f | %.2f | %+.2f | ", a[1],a[2],a[3],a[4],a[5]),
     sprintf("%.0f | %.3f | %+.3f | %.2f | %+.2f |", b[1],b[2],b[3],b[4],b[5])) }
wr("")
wr("")
wr("**(c) Is the pooled association a between-stratum artifact? Computed on the profiles with a measured sand median, 981 of the 989, so the pooled column differs slightly from the Spearman correlation of (b).**")
wr("")
dm <- function(v,g){ g <- as.character(g); v - unname(tapply(v,g,mean,na.rm=TRUE)[g]) }
RA$dec <- cut(RA$sand, quantile(RA$sand, seq(0,1,.1), na.rm=TRUE), include.lowest=TRUE)
wr("| Product | Profiles | Pooled | Demeaned within stratum | Demeaned within sand decile | Partialled on profile sand |")
wr("|---|---|---|---|---|---|")
for (p in ORD) {
  cp <- paste0(p, ".c")
  ok <- is.finite(RA$obs)&is.finite(RA[[cp]])&!is.na(RA$dec); d <- RA[ok,]
  rx <- resid(lm(d$obs ~ d$sand)); ry <- resid(lm(d[[cp]] ~ d$sand))
  wr("| ", PR[[p]], " | ", sprintf("%d | %+.3f | %+.3f | %+.3f | %+.3f |", nrow(d),
     cor(d$obs,d[[cp]],method="spearman"),
     cor(dm(d$obs,d$elig), dm(d[[cp]],d$elig), method="spearman"),
     cor(dm(d$obs,d$dec),  dm(d[[cp]],d$dec),  method="spearman"),
     cor(rx,ry,method="spearman"))) }
wr("")
wr("")

## ------------------------------------------------------------------- S8
BAND <- readRDS(file.path(D, "data/target_family_band.rds"))
CV   <- readRDS(file.path(D, "data/cv_recalibration.rds"))
wr("**Table 5.** The component-clustered simultaneous band and the ",
   "cross-validated recalibration. The band resamples mapped soil ",
   "components rather than profiles, reuses one draw at every target and ",
   "applies a sup-t multiplier, so that it covers all five targets jointly ",
   "with 95% probability; the multipliers are 2.32 to 2.43 against the 1.96 ",
   "a pointwise normal interval would use. The slope in (b) is that of the ",
   "in-sample recalibration of the reference on the prediction, *r*/γ, not ",
   "the slope of prediction on reference that Section 3.4 reports.")
wr("")
wr("**(a) Spearman ρ with the reference at each target of the depth family, with simultaneous and pointwise 95% intervals.**")
wr("")
wr("| Product | Target | Spearman | Simultaneous 95% | Pointwise 95% |")
wr("|---|---|---|---|---|")
for (p in ORD) { b <- BAND[[p]]
  for (i in seq_len(nrow(b)))
    wr("| ", if (i==1) PR[[p]] else "", " | ", sub("^D1$", "*D*~1~", b$target[i]), " | ",
       sprintf("%+.3f | (%+.2f, %+.2f) | (%+.2f, %+.2f) |",
               b$rho[i], b$sim_lo[i], b$sim_hi[i], b$pw_lo[i], b$pw_hi[i])) }
wr("")
wr("**(b) Efficiency as issued (debiased), and after a free-slope affine recalibration fitted in sample and out of fold.**")
wr("")
## rows in the order of every other table: the four under test, then gSSURGO,
## then CoGTF; 06 stores them in its own loop order
CVLAB <- c("POLARIS", "ROSETTA 3", "SOLUS100 + R3", "Schaap et al.", "gSSURGO", "CoGTF")
stopifnot(all(CV$product %in% CVLAB))
CV <- CV[order(match(CV$target, unique(CV$target)), match(CV$product, CVLAB)), ]
wr("| Product | Target | *n* | As issued | Best in-sample | Out-of-fold | Slope, reference on prediction |")
wr("|---|---|---|---|---|---|---|")
for (i in seq_len(nrow(CV))) { z <- CV[i,]
  wr("| ", sub("SOLUS100 + R3", "SOLUS100 + ROSETTA 3", z$product, fixed = TRUE), " | ", sub("^D1$", "*D*~1~", z$target), " | ", z$n, " | ",
     sprintf("%+.3f | %+.3f | %+.3f | %+.3f |", z$raw, z$insample, z$oof, z$slope)) }
wr("")
wr("")

## ------------------------------------------------------------------- S9
wr("**Table 4.** The reference *D*~1~: its reliability, its structure by ",
   "mapped soil series, and what a prediction reaches at profiles it has not ",
   "seen. The reliability recomputes the reference 500 times per profile with ",
   "whole measured-minus-fitted residual curves resampled; an error that ",
   "displaces a whole curve leaves no residual, so it is a partial estimate.")
wr("")
wr("")
wr("**(a) Reliability, and each product's Spearman ρ with the reference as computed and as corrected for attenuation by it.**")
wr("")
wr("| Quantity | Value |")
wr("|---|---|")
wr("| Variance of the reference *D*~1~ across profiles | ", sprintf("%.2f cm^2^", RR$var_total), " |")
wr("| Variance within profiles across replicates | ", sprintf("%.2f cm^2^", RR$var_error), " |")
wr("| **Reliability, 1 − Var(error)/Var(total)** | **", sprintf("%.2f", RR$reliability), "** |")
wr("")
wr("")
wr("| Product | As computed | Disattenuated | Shift |")
wr("|---|---|---|---|")
for (p in ORD) { z <- RR$disattenuation[p, ]
  wr("| ", PR[[p]], " | ", sprintf("%+.3f | %+.3f | %+.3f |", z["rho"], z["dis"], z["shift"])) }
wr("")
wr("")
wr("**(b) Structure by mapped soil series: the intraclass correlation (ICC), over the series holding at least two profiles, with the within-series variance.**")
wr("")
wr("| Quantity | ICC | Profiles | Series | Within-series variance |")
wr("|---|---|---|---|---|")
wr("| Reference *D*~1~ | ", sprintf("%.3f | %.0f | %.0f | %.2f cm^2^ |", RR$icc_d1["icc"], RR$icc_d1["n"], RR$icc_d1["groups"], RR$icc_d1["within"]))
wr("| Profile sand | ", sprintf("%.3f | %.0f | %.0f | %.1f %%^2^ |", RR$icc_sand["icc"], RR$icc_sand["n"], RR$icc_sand["groups"], RR$icc_sand["within"]))
wr("")
wr("")
wr("**(c) Between-series dispersion ratio: the SD of the series means of the prediction over that of the reference.**")
wr("")
wr("| Product | Series | SD of series mean reference (cm) | SD of series mean prediction (cm) | Ratio |")
wr("|---|---|---|---|---|")
for (p in ORD) { z <- RR$between_series[p, ]
  wr("| ", PR[[p]], " | ", sprintf("%.0f | %.2f | %.2f | %.3f |",
     z["groups"], z["sd_obs"], z["sd_pred"], z["ratio"])) }
wr("")
wr("")
wr("**(d) Out-of-sample benchmarks over the ", BM$map["km1","n"], " eligible profiles, ",
   "each profile predicted without its own value.**")
wr("")
bmrow <- function(lab, z) wr("| ", lab, " | ", sprintf("%.0f | %+.1f | %.3f | %+.3f | %+.3f (%+.2f, %+.2f) | %+.3f |",
  z["n"], z["err"], z["sdt"], z["r"], z["rho"], z["lo"], z["hi"], z["nse"]))
wr("| Benchmark | Profiles | Median error (cm) | Trimmed γ | *r* | Spearman ρ (95% CI) | dbNSE |")
wr("|---|---|---|---|---|---|---|")
for (k in BM$exclusion_km)
  bmrow(if (k == 0) "Map: kriged from other profiles, no exclusion"
        else sprintf("Map: kriged from other profiles, none within %g km%s", k,
                     if (k == 1) " (reported)" else ""), BM$map[paste0("km", k), ])
bmrow("Series: mean of the other profiles in the same mapped component", BM$series)
bmrow("Texture: measured texture, out of fold", BM$texture)
wr("")
wr("")
wr("**(e) The map benchmark on each product's own profiles, beside the product.**")
wr("")
wr("| Product | Profiles | Benchmark ρ (95% CI) | Benchmark dbNSE | Product ρ | Product dbNSE |")
wr("|---|---|---|---|---|---|")
for (p in ORD) { z <- BM$on_products[c(polaris="polaris", rosetta="rosetta", solus_rosetta="solus_rosetta",
                                       schaap="schaap", ssurgo="ssurgo", cogtf="cogtf")[[p]], ]
  q <- MET$clamped[p, ]
  wr("| ", PR[[p]], " | ", sprintf("%.0f | %+.3f (%+.2f, %+.2f) | %+.3f | %+.3f | %+.3f |",
     z["n"], z["rho"], z["lo"], z["hi"], z["nse"], q["rho"], q["nse"])) }
wr("")

## ------------------------------------------------------------------ S10
wr("**Table 8.** The five constants that decide which profiles are ",
   "evaluated and how Figure 1b is drawn, with what each rests on. They do ",
   "not have the same standing, and the difference is stated here rather ",
   "than left to be inferred.")
wr("")
wr("")
wr("**(a) Standing of each constant.**")
wr("")
wr("| Constant | Value | What it rests on |")
wr("|---|---|---|")
wr("| Layer sand content | 85% | External. The sand content at which the USDA sand class begins (Soil Science Division Staff, 2017). The full class definition adds a condition on silt and clay, so this criterion also admits some loamy sands; Table 10 reports the strict class separately |")
wr("| Fraction of layers meeting it | 0.70 | A convention with no external basis, and swept for that reason. Table 18 crosses six sand thresholds with three fractions and adds the unfiltered population, 19 definitions in all |")
wr("| Minimum measured layers | 2 | Structural. The target integrates over a layered column, and one layer carries no vertical structure. Costs 11 of 1,003 profiles; the thickness rule then reduces the 992 to 989 |")
wr("| Grid cell of Figure 1b | 0.50 degrees | Display only. Swept in (b) below |")
wr("| Profiles required per cell | 5 | Display only. Swept in (b) below |")
wr("")
wr("**(b) The two display constants. The panhandle is taken as west of 83.5° W and the peninsula is divided at 29° N; the shares carry score intervals, and their difference a normal-approximation interval with a chi-square test, without continuity correction.**")
wr("")
wr("| Check | Result |")
wr("|---|---|")
for (i in seq_len(nrow(SA$no_grid))) { z <- SA$no_grid[i, ]
  wr("| Share with a described Bh, ", z$region, ", no grid | ",
     sprintf("%.3f of %d profiles, 95%% CI %.3f to %.3f", z$share, z$n, z$lo, z$hi), " |") }
wr("| Peninsula minus panhandle, no grid | ",
   sprintf("%.3f, 95%% CI %.3f to %.3f, *p* = %s", SA$no_grid_contrast$diff,
           SA$no_grid_contrast$ci[1], SA$no_grid_contrast$ci[2],
           sci(SA$no_grid_contrast$p)), " |")
wr("| Nine grids, cell 0.25/0.50/1.00 by floor 3/5/10 | ",
   sprintf("difference %.3f to %.3f, positive in %d of %d", min(SA$sweep$diff),
           max(SA$sweep$diff), sum(SA$sweep$diff > 0), nrow(SA$sweep)), " |")
wr("| Panhandle boundary moved from 85.0° W to 82.5° W (default 83.5° W) | ",
   sprintf("difference %.3f to %.3f, positive in %d of %d", min(SA$boundary$diff, na.rm = TRUE),
           max(SA$boundary$diff, na.rm = TRUE), sum(SA$boundary$diff > 0, na.rm = TRUE),
           sum(is.finite(SA$boundary$diff))), " |")
wr("| Agreement between resolutions, floor removed | ",
   with(SA$resolution, sprintf("Spearman %.3f for 0.25 against 0.50 degrees, %.3f for 0.50 against 1.00 and %.3f for 0.25 against 1.00",
           rho[a == 0.25 & b == 0.5], rho[a == 0.5 & b == 1], rho[a == 0.25 & b == 1])), " |")
wr("")
wr("**(c) The nine grids in full.**")
wr("")
wr("| Cell, degrees | Profiles per cell required | Cells shaded | Profiles in a shaded cell | Panhandle, mean cell share | Peninsula, mean cell share | Difference |")
wr("|---|---|---|---|---|---|---|")
for (i in seq_len(nrow(SA$sweep))) { z <- SA$sweep[i, ]
  wr("| ", sprintf("%.2f | %d | %d | %.0f%% | %.3f | %.3f | %+.3f |", z$cell, z$floor,
     z$cells_shaded, z$pct_profiles, z$pan_share, z$pen_share, z$diff)) }
wr("")
wr("")
wr("")
wr("")

## ------------------------------------------------------------------ S11
wr("**Table 9.** Predicted against measured water content over the layers ",
   "containing at least 85% sand, after the parameter screen, in the ",
   "metrics of Nasta et al. (2021). A positive MRE or IMD means the product ",
   "is systematically too dry, which is their sign convention. IMD ",
   "integrates over ln(*h*) for each layer and is reported as the median ",
   "over layers, over the full measured span and over the wet end from 3.5 ",
   "to 100 cm. Here *r*^2^ is the squared Pearson correlation over the ",
   "pooled layer-by-head cells, not 1 − SSE/SST. For POLARIS and gSSURGO, ",
   "MRE and IMD differ in sign: MRE averages relative errors, which ",
   "are largest at the dry heads, where water contents are small and both ",
   "products are too wet, while IMD keeps the larger dry bias of the steep ",
   "interval.")
wr("")
wr("")
wr("| Product | Layers | RMSE | *r*^2^ | MRE % | IMD, full span | IMD, wet end |")
wr("|---|---|---|---|---|---|---|")
for (i in seq_len(nrow(FE$parametric))) { z <- FE$parametric[i, ]
  wr("| ", z$product, " | ", sprintf("%s | %.4f | %.2f | %+.1f | %+.4f | %+.4f |",
     big(z$layers), z$rmse, z$r2, z$mre, z$imd_all, z$imd_wet)) }
wr("")
wr("")
wr("")

## ------------------------------------------------------------------ S12
wr("**Table 13.** The release depth *D*~1~ in cm, on the clamped saturation ",
   "reference, over each product's own screened profiles, in the format of ",
   "Dhungel et al. (2025). MAE is the mean absolute error, the mean absolute ",
   "difference from the reference, and the SD ratio is the standard deviation ",
   "of the prediction against that of the reference on those same profiles. ",
   "In (c) the parametric error is the profile mean of 1 − *P*/*O* over the ",
   "heads from 3.5 to 100 cm, positive when the product is too dry as in ",
   "Table 9, and the functional error is the relative *D*~1~ error, ",
   "(predicted − reference)/reference, positive when the predicted *D*~1~ ",
   "is too deep; a product that is too dry releases water sooner, so the ",
   "correlation is negative. Section 3.3 reports the same coupling with both ",
   "errors as prediction minus measurement, where it is positive.")
wr("")
wr("")
wr("**(a) Descriptive comparison.**")
wr("")
wr("| Series | n | Mean | SD | Min | Max | Median | MAE | RMSE | Pearson *r* | SD ratio |")
wr("|---|---|---|---|---|---|---|---|---|---|---|")
for (i in seq_len(nrow(FE$functional))) { z <- FE$functional[i, ]
  wr("| ", z$product, " | ", sprintf("%d | %.1f | %.2f | %.1f | %.1f | %.1f | %s | %s | %s | %.3f |",
     z$n, z$mean, z$sd, z$min, z$max, z$median,
     ifelse(is.na(z$mad_diff), "-", sprintf("%.2f", z$mad_diff)),
     ifelse(is.na(z$rmse), "-", sprintf("%.2f", z$rmse)),
     ifelse(is.na(z$r), "-", sprintf("%+.3f", z$r)), z$sd_ratio)) }
wr("")
wr("**(b) Share of each sample in fixed depth classes, percent.**")
wr("")
wr("| Series | ", paste(FE$bin_labels, collapse = " | "), " |")
wr("|---|", paste(rep("---", length(FE$bin_labels)), collapse = "|"), "|")
for (i in seq_len(nrow(FE$bins))) { z <- FE$bins[i, ]
  wr("| ", z[[1]], " | ", paste(sprintf("%.1f", unlist(z[-1])), collapse = " | "), " |") }
wr("")
wr("**(c) Does the parametric error predict the functional error?**")
wr("")
wr("| Product | n | Pearson *r* | Spearman ρ |")
wr("|---|---|---|---|")
for (i in seq_len(nrow(FE$link))) { z <- FE$link[i, ]
  wr("| ", z$product, " | ", sprintf("%d | %+.3f | %+.3f |", z$n, z$r, z$rho)) }
wr("")
wr("")

## ------------------------------------------------------------------ S13
wr("**Table 14.** The spatial half of the functional evaluation: the fitted ",
   "semi-variograms and the distribution checks behind Figure 6. Whether to ",
   "transform the target was tested rather than assumed. Ranges are √3 *a*, ",
   "the lag at which a component reaches 90% of its partial sill; a range ",
   "of 400 km is the upper bound imposed on the fit, not an estimate. ",
   "Sill/reference divides each sill by the reference sill over all 578 ",
   "profiles, whereas each product's variogram is fitted on its own profiles.")
wr("")
wr("")
wr("**(a) Is a transformation needed?**")
wr("")
wr("| Series | n | Skewness | Excess kurtosis | Skewness, log | Excess kurtosis, log |")
wr("|---|---|---|---|---|---|")
for (i in seq_len(nrow(SP$distribution))) { z <- SP$distribution[i, ]
  wr("| ", z$series, " | ", sprintf("%d | %+.2f | %+.2f | %+.2f | %+.2f |",
     z$n, z$skew, z$kurt, z$skew_log, z$kurt_log)) }
wr("")
wr("")
wr("**(b) Fitted variograms.**")
wr("")
wr("| Series | Model | Nugget | Sill | Nugget/sill | Range 1, km | Range 2, km | *R*^2^ | Sill/reference |")
wr("|---|---|---|---|---|---|---|---|---|")
for (i in seq_len(nrow(SP$variogram))) { z <- SP$variogram[i, ]
  wr("| ", z$series, " | ", sprintf("%s | %.2f | %.2f | %.2f | %s | %s | %.2f | %.3f |",
     z$model, z$nugget, z$sill, z$nugget_ratio, if (z$range1 >= 400 - 1e-6) "400 (bound)" else sprintf("%.0f", z$range1),
     ifelse(is.na(z$range2), "-", sprintf("%.0f", z$range2)), z$r2, z$sill_ratio)) }
wr("")
wr("")
## A placeholder line, FIGURE10IMAGE, was written here from the supplement era
## until 23 October 2026. Nothing consumed it once the supplement was folded
## into the article, so it reached the manuscript as a stray paragraph after
## Table 14. The figure it stood for is placed by its own marker in the source.
close(con)
cat("written:", OUT, "\n")
