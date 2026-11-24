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
## Tables 1, 2 and 7 are written by hand in the manuscript source.
##
## Shortened at the first round of review at Hydrology (November 2026). The
## editor and Reviewer 2 asked for secondary tables to leave the article; the
## authors keep no supplement, so what the argument needs stayed and the rest
## was removed: Table 8 keeps its first panel, Table 10 its first population,
## Table 12 the saturation references and the discreteness panel, the old
## Table 17 (now 16) its criteria per threshold; the old Tables 15 and 18 and
## the cell-sweep panels of Table 8 are gone, and their results are stated in
## the text. Old Table 16 is now Table 15. Table 14 gained the reference sill
## on each product's own profiles, from data/revision_round1.rds.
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
RV <- readRDS(file.path(D, "data/revision_round1.rds"))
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
wr("**Table 10.** Median difference in volumetric water content (cm^3^ cm^−3^), ",
   "prediction minus measurement, at the ten standardized pressure heads over ",
   "the measured layers containing at least 85% sand, each product after the ",
   "physical parameter screen of Table 3; n is the number of layers. Positive ",
   "means the product is too wet. CoGTF was trained on these records and its ",
   "values are in sample.")
wr("")
wr("")
## The four other layer populations this table carried until the first round
## of review (sand >= 92% with clay <= 6%, the USDA sand and loamy sand classes,
## compound designations excluded) are summarised in Section 3.1 of the text.
POPS <- list("sand at least 85%, the population used throughout" = m$sand >= 85)
for (nm in names(POPS)) {
  base <- which(POPS[[nm]])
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
wr("**Table 12.** Two properties of the evaluation of *D*~1~, the water-table ",
   "depth at which a profile under hydrostatic equilibrium has released 1 cm of ",
   "water. (a) The criteria on the two saturation references of Table 2: median ",
   "error (prediction minus reference), trimmed dispersion ratio γ, Spearman rank ",
   "correlation and debiased Nash-Sutcliffe efficiency (dbNSE). (b) The number of ",
   "distinct values of *D*~1~ at 0.1 cm and the share of profiles in the five ",
   "commonest values. CoGTF was trained on these records and its values are in sample.")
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
## Panels (b) to (d) and (f), the scale statistics, the trimming fraction,
## their bootstrap stability and the fitted reference, left the article at the
## first round of review; Sections 2.5 and 3.6 state their results.
wr("**(b) Discreteness of the predicted distribution.**")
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
## ------------------------------------------------------------------- S5
TF <- readRDS(file.path(D, "data/target_family.rds"))
TGT <- c(30,60,90,120)
sp <- function(oc,pc){ k <- is.finite(TF[[oc]])&is.finite(TF[[pc]])
  suppressWarnings(cor(TF[[oc]][k], TF[[pc]][k], method="spearman")) }
prt <- function(oc,pc){ k <- is.finite(TF[[oc]])&is.finite(TF[[pc]])&is.finite(TF$sand120)&
    is.finite(TF$clay120)&is.finite(TF$maxdep)
  d <- data.frame(x=TF[[oc]][k], y=TF[[pc]][k], s=TF$sand120[k], c=TF$clay120[k], z=TF$maxdep[k])
  cor(resid(lm(x~s+c+z,d)), resid(lm(y~s+c+z,d))) }
wr("**Table 15.** Correlation of each product with the reference for the drained ",
   "volume *V*(*d*) released when the water table stands at depth *d* = 30, 60, 90 ",
   "and 120 cm, with the measured-texture control; *D*~1~, the depth at which 1 cm ",
   "has been released, is one level set of *V*(*d*). The raw columns are Spearman ",
   "rank correlations and the partials are Pearson, so the two sets of columns are ",
   "not the same statistic. CoGTF was trained on these records and its values are in sample.")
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
wr("**Table 16.** The four criteria for *D*~q~, the water-table depth at which a ",
   "profile has released *q* cm of water, at four release thresholds: median error ",
   "(prediction minus reference), trimmed dispersion ratio γ, Spearman ρ with its ",
   "95% bootstrap interval over profiles, and debiased Nash-Sutcliffe efficiency ",
   "(dbNSE). *D*~q~ must fall inside the 1 to 200 cm integration grid and inside ",
   "the profile's own maximum measured depth, so each product is followed on one ",
   "fixed set of profiles, those for which its *D*~q~ is defined at all four ",
   "thresholds. CoGTF was trained on these records and its values are in sample.")
wr("")
## Panel (a), the cost of the fixed samples, and panel (c), the texture
## control by threshold, left the article at the first round of review.
for (qq in as.character(QS)) {
  M <- RES[[qq]]
  d <- RT$Dq[[qq]]; o <- d$obs[is.finite(d$obs)]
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
## Table 18, the population sweep with its out-of-sample control, left the
## article at the first round of review; Section 3.8 states its result, and
## the numbers are those of data/filter_sweep.rds and data/out_of_sample_benchmarks.rds.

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
wr("| Constant | Value | What it rests on |")
wr("|---|---|---|")
wr("| Layer sand content | 85% | External. The sand content at which the USDA sand class begins (Soil Science Division Staff, 2017). The full class definition adds a condition on silt and clay, so this criterion also admits some loamy sands; applying the strict class leaves the layer-scale result unchanged (Section 3.1) |")
wr("| Fraction of layers meeting it | 0.70 | A convention with no external basis, and swept for that reason. Section 3.8 crosses six sand thresholds with three fractions and adds the unfiltered population, 19 definitions in all |")
wr("| Minimum measured layers | 2 | Structural. The target integrates over a layered column, and one layer carries no vertical structure. Costs 11 of 1,003 profiles; the thickness rule then reduces the 992 to 989 |")
wr("| Grid cell of Figure 1b | 0.50 degrees | Display only. Across cells of 0.25, 0.50 and 1.00 degrees and floors of 3, 5 and 10 profiles, the peninsula-minus-panhandle difference in the share of profiles with a described Bh is ", sprintf("%.2f to %.2f", min(SA$sweep$diff), max(SA$sweep$diff)), " and positive on all ", nrow(SA$sweep), " grids |")
wr("| Profiles required per cell | 5 | Display only. Swept with the cell size, as in the row above |")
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
   "Each product's variogram is fitted on its own profiles, and Sill/reference ",
   "divides its sill by the sill of the reference fitted on the same profiles; ",
   "the last column divides it by the reference sill over all 578 profiles. ",
   "CoGTF was trained on these records and its values are in sample.")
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
wr("| Series | Model | Nugget | Sill | Nugget/sill | Range 1, km | Range 2, km | *R*^2^ | Sill/reference, same profiles | Sill/reference, all 578 |")
wr("|---|---|---|---|---|---|---|---|---|---|")
FV <- RV$F
stopifnot(identical(FV$product, c("polaris","rosetta","solus_rosetta","schaap","ssurgo","cogtf")),
          identical(SP$variogram$series[-1], c("POLARIS","ROSETTA 3","SOLUS100 + R3","Schaap et al.","gSSURGO","CoGTF")))
for (i in seq_len(nrow(SP$variogram))) { z <- SP$variogram[i, ]
  own <- if (i == 1) 1 else FV$ratio_own[i - 1]
  wr("| ", z$series, " | ", sprintf("%s | %.2f | %.2f | %.2f | %s | %s | %.2f | %.3f | %.3f |",
     z$model, z$nugget, z$sill, z$nugget_ratio, if (z$range1 >= 400 - 1e-6) "400 (bound)" else sprintf("%.0f", z$range1),
     ifelse(is.na(z$range2), "-", sprintf("%.0f", z$range2)), z$r2, own, z$sill_ratio)) }
wr("")
wr("")
## A placeholder line, FIGURE10IMAGE, was written here from the supplement era
## until 23 October 2026. Nothing consumed it once the supplement was folded
## into the article, so it reached the manuscript as a stray paragraph after
## Table 14. The figure it stood for is placed by its own marker in the source.
close(con)
cat("written:", OUT, "\n")
