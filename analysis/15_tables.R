## Supplementary material for the Vadose Zone Journal submission, written end to
## end by this script so that nothing here can drift from the analysis that
## produced it.
##
##   Text S1  the efficiency identity, the attainable ceiling, and the
##            calibration condition, moved out of the main text at review
##   S1  parameter screen: what each product loses to physical bounds and why
##   S2  retention bias at ten heads under five population definitions
##   S3  depth-band attribution of excess release, moved out of the main text
##   S4  the two saturation references in full, and the robust-scale and
##       trimming sensitivity of every dispersion ratio
##   S5  the depth family of targets and its texture control
##   S6  the release-threshold family and its texture control
##   S7  the 19-setting filter sweep, the unrestricted run, and the stratum
##       demeaning, which together answer the population objection
##   S8  the component-clustered simultaneous band and the cross-validated
##       recalibration
##   S9  reliability of the reference and its structure by mapped soil series
##  S10  what every constant defining the population rests on, and the sweep of
##       the two that decide only how Figure 1b is drawn
##  S11  the parametric stage in the metrics of Nasta et al. (2021)
##  S12  the functional stage in the format of Dhungel et al. (2025), and the
##       link between the two stages
##  S13  spatial structure: variograms, the nested model, and ordinary kriging
##
## The profiles common to all six products moved the other way, from the
## supplement into main-text Table 6, because coverage differs by a factor of 2.5
## and a reader should not have to leave the paper to see that it does not matter.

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
con <- file(OUT, "w"); wr <- function(...) cat(..., "\n", sep="", file=con)

wr("**Table 6.** The efficiency identity evaluated per product: the dispersion ",
   "ratio, the Pearson correlation, the achieved debiased efficiency, the ",
   "attainable ceiling with its 95% interval, and the calibration diagnostic ",
   "gamma - max(*r*, 0).")
wr("")
wr("| Product | *n* | gamma | *r* (Pearson) | Achieved dbNSE | Ceiling | 95% CI on the ceiling | gamma - max(*r*, 0) |")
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
wr("| Product | Layers with finite parameters | Admissible | Removed | % | Reason |")
wr("|---|---|---|---|---|---|")
for (p in ORD) {
  a <- gp(p,"alpha"); n <- gp(p,"npar"); fin <- is.finite(a) & is.finite(n)
  ok <- ADM[[p]]
  why <- if (p=="schaap") sprintf("%d nodata sentinels carrying n = 1 exactly, reported as valid by the status field", sum(fin & n==1, na.rm=TRUE))
         else if (p=="ssurgo") sprintf("%d divergent fits with alpha above 0.5 cm^-1, maximum %.3g", sum(fin & a>0.5, na.rm=TRUE), max(a[fin], na.rm=TRUE))
         else "none of consequence"
  wr("| ", PR[[p]], " | ", sum(fin), " | ", sum(ok), " | ", sum(fin)-sum(ok), " | ",
     sprintf("%.1f", 100*(sum(fin)-sum(ok))/max(1,sum(fin))), " | ", why, " |")
}
wr("")
wr("")

## ------------------------------------------------------------------- S2
wr("**Table 10.** Median difference in volumetric water content, prediction ",
   "minus measurement, at the ten standardized heads under five definitions ",
   "of the evaluated population, after the screen of Table 3. Positive ",
   "means too wet. The sign of every product, the ordering among products ",
   "and the head at which each bias peaks are unchanged across the three ",
   "sand-class definitions.")
wr("")
wr("")
POPS <- list(
  "(a) sand at least 85%, the population used in the main text" = m$sand >= 85,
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
     " | ", length(base), " |")
  for (p in ORD) {
    k <- base[ADM[[p]][base]]
    b <- vapply(HD, function(h) median(vg(h, gp(p,"alpha")[k], gp(p,"npar")[k],
         gp(p,"theta_r")[k], gp(p,"theta_s")[k]) - m[[paste0("w.",h)]][k], na.rm=TRUE), numeric(1))
    wr("| ", PR[[p]], " | ", paste(sprintf("%+.3f", b), collapse=" | "), " | ", length(k), " |")
  }
  wr("")
}

## ------------------------------------------------------------------- S3
wr("**Table 11.** Excess water released by each product at each profile's ",
   "own reference *D*~1~, attributed to the depth band it came from, as ",
   "means over the 320 eligible profiles whose reference *D*~1~ reaches 30 ",
   "cm, so the bands sum to the total exactly. This is the contribution of ",
   "the 0 to 30 cm interval and not a decomposition of the whole profile. ",
   "Both sides are on the clamped reference.")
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
wr("**Table 12.** Three choices that could each be argued to drive the ",
   "dispersion result, varied in turn: the saturation reference, the scale ",
   "statistic and the trimming fraction. The clamped reference is the ",
   "like-for-like comparison and the reporting default of the main text.")
wr("")
wr("")
wr("**(a) The two saturation references.**")
wr("")
wr("| Product | Profiles | Median error, native (cm) | Median error, clamped (cm) | trimmed gamma, native | trimmed gamma, clamped | Spearman, native | Spearman, clamped | dbNSE, native | dbNSE, clamped |")
wr("|---|---|---|---|---|---|---|---|---|---|")
RF <- DR$reference
for (p in ORD) { z <- RF[p, ]
  wr("| ", PR[[p]], " | ", sprintf("%.0f | %.1f | %.1f | %.3f | %.3f | %+.3f | %+.3f | %+.3f | %+.3f |",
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
   "correlations and the partials are Pearson, so the two blocks are not ",
   "the same statistic.")
wr("")
wr("")
wr("")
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
wr("")
wr("")
wr("")
wr("| Product | 0 to 30 | 30 to 60 | 60 to 90 | 90 to 120 |")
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
wr("")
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
  wr("*q = ", qq, " cm released. Reference D_q: n = ", length(o), ", median ",
     sprintf("%.1f", median(o)), " cm, 1st to 99th percentile span ",
     sprintf("%.1f", diff(quantile(o, c(.01,.99)))), " cm.*")
  wr("")
  wr("| Product | Profiles | Median error (cm) | Trimmed gamma | Spearman (95% CI) | dbNSE |")
  wr("|---|---|---|---|---|---|")
  for (p in ORD) { if (!p %in% rownames(M)) next; z <- M[p, ]
    wr("| ", PR[[p]], " | ", sprintf("%.0f | %.1f | %.3f | %+.3f (%+.2f, %+.2f) | %+.3f |",
       z["n"], z["err"], z["sdt"], z["rho"], z["lo"], z["hi"], z["nse"])) }
  wr("")
}
wr("")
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
wr("**Table 18.** The restriction objection answered three ways, every ",
   "quantity on the clamped reference. CoGTF, which predicts from ",
   "environmental covariates rather than from texture, is the control: if ",
   "restriction compressed predictions mechanically, every column would ",
   "fall together. The number of profiles changes with the setting by ",
   "construction, from 989 to 312, so these are not the same profiles ",
   "throughout.")
wr("")
wr("")
wr("")
wr("**(a) A sweep across 19 population definitions.**")
wr("")
wr("| Sand threshold | Fraction of layers | n profiles | ",
   paste(PR[ORD], collapse=" | "), " |")
wr("|---|---|---|", paste(rep("---", length(PR)), collapse="|"), "|")
for (i in seq_len(nrow(SW))) {
  r <- SW[i,]
  lab <- if (r$t == 0) c("none", "n/a") else c(sprintf("%g%%", r$t), sprintf("%g%%", 100*r$f))
  wr("| ", lab[1], " | ", lab[2], " | ", r$n, " | ",
     paste(sprintf("%.3f", as.numeric(r[ORD])), collapse=" | "), " |")
}
wr("")
wr("")
wr("")
wr("| Sand threshold | Fraction of layers | n profiles | ",
   paste(PR[ORD], collapse=" | "), " |")
wr("|---|---|---|", paste(rep("---", length(PR)), collapse="|"), "|")
for (i in seq_len(nrow(SW))) {
  r <- SW[i,]
  lab <- if (r$t == 0) c("none", "n/a") else c(sprintf("%g%%", r$t), sprintf("%g%%", 100*r$f))
  wr("| ", lab[1], " | ", lab[2], " | ", r$n, " | ",
     paste(sprintf("%+.3f", as.numeric(r[paste0("rho_", ORD)])), collapse=" | "), " |")
}
wr("")
for (p in ORD)
wr("")
wr("**(b) The unrestricted population**")
wr("")
wr("| Product | n eligible | trimmed gamma | Spearman | RMSE (cm) | dbNSE | n all | trimmed gamma | Spearman | RMSE (cm) | dbNSE |")
wr("|---|---|---|---|---|---|---|---|---|---|---|")
for (p in ORD) { a <- st(E,paste0(p,".c")); b <- st(RA,paste0(p,".c"))
  wr("| ", PR[[p]], " | ", sprintf("%.0f | %.3f | %+.3f | %.2f | %+.2f | ", a[1],a[2],a[3],a[4],a[5]),
     sprintf("%.0f | %.3f | %+.3f | %.2f | %+.2f |", b[1],b[2],b[3],b[4],b[5])) }
wr("")
wr("")
wr("**(c) Is the pooled association a between-stratum artefact?**")
wr("")
dm <- function(v,g){ g <- as.character(g); v - unname(tapply(v,g,mean,na.rm=TRUE)[g]) }
RA$dec <- cut(RA$sand, quantile(RA$sand, seq(0,1,.1), na.rm=TRUE), include.lowest=TRUE)
wr("| Product | Pooled | Demeaned within stratum | Demeaned within sand decile | Partialled on profile sand |")
wr("|---|---|---|---|---|")
for (p in ORD) {
  cp <- paste0(p, ".c")
  ok <- is.finite(RA$obs)&is.finite(RA[[cp]])&!is.na(RA$dec); d <- RA[ok,]
  rx <- resid(lm(d$obs ~ d$sand)); ry <- resid(lm(d[[cp]] ~ d$sand))
  wr("| ", PR[[p]], " | ", sprintf("%+.3f | %+.3f | %+.3f | %+.3f |",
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
   "a pointwise normal interval would use.")
wr("")
wr("")
wr("| Product | Target | Spearman | Simultaneous 95% | Pointwise 95% |")
wr("|---|---|---|---|---|")
for (p in ORD) { b <- BAND[[p]]
  for (i in seq_len(nrow(b)))
    wr("| ", if (i==1) PR[[p]] else "", " | ", b$target[i], " | ",
       sprintf("%+.3f | (%+.2f, %+.2f) | (%+.2f, %+.2f) |",
               b$rho[i], b$sim_lo[i], b$sim_hi[i], b$pw_lo[i], b$pw_hi[i])) }
wr("")
wr("")
wr("")
wr("| Product | Target | *n* | As issued | Best in-sample | Out-of-fold | Fitted slope |")
wr("|---|---|---|---|---|---|---|")
for (i in seq_len(nrow(CV))) { z <- CV[i,]
  wr("| ", z$product, " | ", z$target, " | ", z$n, " | ",
     sprintf("%+.3f | %+.3f | %+.3f | %+.3f |", z$raw, z$insample, z$oof, z$slope)) }
wr("")
wr("")

## ------------------------------------------------------------------- S9
wr("**Table 4.** Reliability of the reference *D*~1~ and its structure by ",
   "mapped soil series. The reference was recomputed 500 times per profile ",
   "with the measured-minus-fitted residual curves resampled, so that a ",
   "near-zero rank correlation cannot be attributed to noise in the ",
   "reference.")
wr("")
wr("")
wr("**(a) Reliability.**")
wr("")
wr("| Quantity | Value |")
wr("|---|---|")
wr("| Variance of the reference D1 across profiles | ", sprintf("%.2f cm2", RR$var_total), " |")
wr("| Variance within profiles across replicates | ", sprintf("%.2f cm2", RR$var_error), " |")
wr("| **Reliability, 1 - Var(error)/Var(total)** | **", sprintf("%.2f", RR$reliability), "** |")
wr("")
wr("")
wr("| Product | As computed | Disattenuated | Shift |")
wr("|---|---|---|---|")
for (p in ORD) { z <- RR$disattenuation[p, ]
  wr("| ", PR[[p]], " | ", sprintf("%+.3f | %+.3f | %+.3f |", z["rho"], z["dis"], z["shift"])) }
wr("")
wr("")
wr("**(b) Structure by mapped soil series.**")
wr("")
wr("| Quantity | ICC | Profiles | Series |")
wr("|---|---|---|---|")
wr("| Reference D1 | ", sprintf("%.3f | %.0f | %.0f |", RR$icc_d1["icc"], RR$icc_d1["n"], RR$icc_d1["groups"]))
wr("| Profile sand | ", sprintf("%.3f | %.0f | %.0f |", RR$icc_sand["icc"], RR$icc_sand["n"], RR$icc_sand["groups"]))
wr("")
wr("")
wr("**(c) Between-series dispersion ratio.**")
wr("")
wr("| Product | Series | SD of series mean reference (cm) | SD of series mean prediction (cm) | Ratio |")
wr("|---|---|---|---|---|")
for (p in ORD) { z <- RR$between_series[p, ]
  wr("| ", PR[[p]], " | ", sprintf("%.0f | %.2f | %.2f | %.3f |",
     z["groups"], z["sd_obs"], z["sd_pred"], z["ratio"])) }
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
wr("| Layer sand content | 85% | External. The sand content at which the USDA sand class begins (Soil Survey Staff, 2022). The full class definition adds a condition on silt and clay, so this criterion also admits some loamy sands; Table S2 reports the strict class separately |")
wr("| Fraction of layers meeting it | 0.70 | A convention with no external basis, and swept for that reason. Table S7 crosses six sand thresholds with three fractions and adds the unfiltered population, 19 definitions in all |")
wr("| Minimum measured layers | 2 | Structural. The target integrates over a layered column, and one layer carries no vertical structure. Costs 11 of 1,003 profiles; the thickness rule then reduces the 992 to 989 |")
wr("| Grid cell of Figure 1b | 0.50 degrees | Display only. Swept in (b) below |")
wr("| Profiles required per cell | 5 | Display only. Swept in (b) below |")
wr("")
wr("**(b) The two display constants.**")
wr("")
wr("| Check | Result |")
wr("|---|---|")
for (i in seq_len(nrow(SA$no_grid))) { z <- SA$no_grid[i, ]
  wr("| Share with a described Bh, ", z$region, ", no grid | ",
     sprintf("%.3f of %d profiles, 95%% CI %.3f to %.3f", z$share, z$n, z$lo, z$hi), " |") }
wr("| Peninsula minus panhandle, no grid | ",
   sprintf("%.3f, 95%% CI %.3f to %.3f, p = %s", SA$no_grid_contrast$diff,
           SA$no_grid_contrast$ci[1], SA$no_grid_contrast$ci[2],
           format.pval(SA$no_grid_contrast$p, digits = 2, eps = 1e-16)), " |")
wr("| Nine grids, cell 0.25/0.50/1.00 by floor 3/5/10 | ",
   sprintf("difference %.3f to %.3f, positive in %d of %d", min(SA$sweep$diff),
           max(SA$sweep$diff), sum(SA$sweep$diff > 0), nrow(SA$sweep)), " |")
wr("| Panhandle boundary moved from 85.0 to 82.5 W | ",
   sprintf("difference %.3f to %.3f, positive in %d of %d", min(SA$boundary$diff, na.rm = TRUE),
           max(SA$boundary$diff, na.rm = TRUE), sum(SA$boundary$diff > 0, na.rm = TRUE),
           sum(is.finite(SA$boundary$diff))), " |")
wr("| Agreement between resolutions, floor removed | ",
   sprintf("Spearman %.3f for adjacent cell sizes, %.3f across the widest span",
           max(SA$resolution$rho), min(SA$resolution$rho)), " |")
wr("")
wr("**(c) The nine grids in full.**")
wr("")
wr("| Cell, degrees | Profiles per cell required | Cells shaded | Profiles in a shaded cell | Panhandle | Peninsula | Difference |")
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
   "pooled layer-by-head cells, not 1 − SSE/SST.")
wr("")
wr("")
wr("| Product | Layers | RMSE | *r*^2^ | MRE % | IMD, full span | IMD, wet end |")
wr("|---|---|---|---|---|---|---|")
for (i in seq_len(nrow(FE$parametric))) { z <- FE$parametric[i, ]
  wr("| ", z$product, " | ", sprintf("%d | %.4f | %.2f | %+.1f | %+.4f | %+.4f |",
     z$layers, z$rmse, z$r2, z$mre, z$imd_all, z$imd_wet)) }
wr("")
wr("")
wr("")

## ------------------------------------------------------------------ S12
wr("**Table 13.** The release depth *D*~1~ in cm, on the clamped saturation ",
   "reference, over each product's own screened profiles, in the format of ",
   "Dhungel et al. (2025). MAD is the mean absolute difference from the ",
   "reference, and the SD ratio is the standard deviation of the prediction ",
   "against that of the reference on those same profiles.")
wr("")
wr("")
wr("**(a) Descriptive comparison.**")
wr("")
wr("| Series | n | Mean | SD | Min | Max | Median | MAD | RMSE | Pearson r | SD ratio |")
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
wr("| Product | n | Pearson r | Spearman rho |")
wr("|---|---|---|---|")
for (i in seq_len(nrow(FE$link))) { z <- FE$link[i, ]
  wr("| ", z$product, " | ", sprintf("%d | %+.3f | %+.3f |", z$n, z$r, z$rho)) }
wr("")
wr("")

## ------------------------------------------------------------------ S13
wr("**Table 14.** The spatial half of the functional evaluation: the fitted ",
   "semi-variograms, the ordinary kriging and the distribution checks ",
   "behind Figures 6 and 7. Whether to transform the target was tested ",
   "rather than assumed.")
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
wr("| Series | Model | Nugget | Sill | Nugget/sill | Range 1, km | Range 2, km | R2 | Sill/reference |")
wr("|---|---|---|---|---|---|---|---|---|")
for (i in seq_len(nrow(SP$variogram))) { z <- SP$variogram[i, ]
  wr("| ", z$series, " | ", sprintf("%s | %.2f | %.2f | %.2f | %.0f | %s | %.2f | %.3f |",
     z$model, z$nugget, z$sill, z$nugget_ratio, z$range1,
     ifelse(is.na(z$range2), "-", sprintf("%.0f", z$range2)), z$r2, z$sill_ratio)) }
wr("")
wr("")
wr("**(c) Ordinary kriging.**")
wr("")
wr("| Series | Map min | Map max | Map SD | Kriging SD | Map SD / reference | r with reference map | rho |")
wr("|---|---|---|---|---|---|---|---|")
for (i in seq_len(nrow(SP$maps))) { z <- SP$maps[i, ]
  wr("| ", z$series, " | ", sprintf("%.1f | %.1f | %.2f | %.2f | %.3f | %+.3f | %+.3f |",
     z$map_min, z$map_max, z$map_sd, z$krige_sd, z$map_sd_ratio, z$map_r, z$map_rho)) }
wr("")
wr("")

## ----------------------------------------------------------- FIGURES S2, S3
wr("FIGURE10IMAGE")
wr("")
wr("")
wr("")
close(con)
cat("written:", OUT, "\n")
