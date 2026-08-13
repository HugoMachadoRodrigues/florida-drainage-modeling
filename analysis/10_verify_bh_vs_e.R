## What the products get wrong at the spodic Bh horizon, stated as three
## separate quantities because they are three separate claims.
##
## The measurements place Bh WETTER than the E horizon above it in about 91% of
## paired profiles, by a median of +0.072 cm3 cm-3, which is what illuviation of
## organic matter and aluminium into a sandy horizon does to retention.
##
## An earlier version of this script computed mean(bias_Bh < bias_E), named the
## result "drier", and the manuscript reported it as "the product places Bh drier
## than its own E". That reading is wrong. Writing bias = predicted - measured,
##
##     bias_Bh < bias_E   <=>   pred_Bh - pred_E  <  meas_Bh - meas_E
##
## so the count says the predicted increase from E to Bh falls short of the
## measured increase. It says nothing about the sign of pred_Bh - pred_E. A
## product can place Bh wetter than E, as most do, and still be counted, simply
## by not placing it wetter enough. Computed directly, the products place Bh
## drier than E in 7 to 31% of profiles, not 67 to 89%.
##
## Three quantities, identical profiles, identical aggregation:
##
##   A  pred_Bh < pred_E          the product inverts the observed ordering
##   B  bias_Bh < bias_E          the product under-predicts the E to Bh increase
##   C  |bias_Bh| > |bias_E|      the Bh error is larger in magnitude
##
## B is the pedologically interesting one and is what the manuscript reports. C
## depends on the sign of the product's own bias: for a wet-biased product the
## extra dryness at Bh moves the estimate toward the measurement, so B can be
## high while C is low.
##
## The physical parameter screen is applied here, as it is everywhere else in the
## paper. It was not applied in the earlier version, which let 99 of Schaap's 275
## pairs enter through parameters the manuscript itself calls inadmissible.

suppressWarnings(suppressMessages(library(stats)))
set.seed(20260728)
D <- Sys.getenv("FDM_ROOT", unset = ".")
m <- readRDS(file.path(D, "data/final_sandy_set.rds"))
num <- function(x) suppressWarnings(as.numeric(x))
vg <- function(h,a,n,tr,ts) tr + (ts-tr)/(1+(a*h)^n)^(1-1/n)
for (k in c("alpha","npar","theta_r","theta_s","sand")) m[[k]] <- num(m[[k]])

PR <- c(polaris="POLARIS", ssurgo="gSSURGO", rosetta="ROSETTA 3",
        solus_rosetta="SOLUS100+R3", schaap="Schaap", cogtf="CoGTF*")
ORD <- c("polaris","rosetta","solus_rosetta","schaap","ssurgo","cogtf")
HH <- c(30, 45, 60)
ALPHA_LO <- 1e-4; ALPHA_HI <- 0.5; TS_LO <- 0.15; TS_HI <- 0.80

s <- m[which(m$sand >= 85), ]
hd <- s$hzn_desgn
s$hz <- ifelse(s$is_spodic, "Bh", ifelse(grepl("^E", hd), "E", "other"))
meas3 <- rowMeans(sapply(HH, function(h) s[[paste0("w.", h)]]))

admissible <- function(p) {
  g <- function(w) num(s[[paste0(p,"_",w)]])
  a <- g("alpha"); n <- g("npar"); tr <- g("theta_r"); ts <- g("theta_s")
  ok <- is.finite(a) & is.finite(n) & is.finite(tr) & is.finite(ts) &
        a >= ALPHA_LO & a <= ALPHA_HI & n > 1 & ts > tr & ts >= TS_LO & ts <= TS_HI
  if (p == "schaap") ok <- ok & !(a == 1 | n == 1 | ts == 0)
  ok
}

pairs_for <- function(p) {
  g <- function(w) num(s[[paste0(p,"_",w)]])
  pred3 <- rowMeans(sapply(HH, function(h)
    vg(h, g("alpha"), g("npar"), g("theta_r"), g("theta_s"))))
  keep <- is.finite(pred3) & is.finite(meas3) & admissible(p)
  per <- function(hz, v) tapply(v[s$hz == hz & keep], s$profile_id[s$hz == hz & keep], median)
  pb <- per("Bh", pred3); pe <- per("E", pred3)
  mb <- per("Bh", meas3); me <- per("E", meas3)
  cm <- Reduce(intersect, list(names(pb), names(pe), names(mb), names(me)))
  data.frame(profile_id = cm,
             pred_bh = as.numeric(pb[cm]), pred_e = as.numeric(pe[cm]),
             meas_bh = as.numeric(mb[cm]), meas_e = as.numeric(me[cm]))
}
bpc <- function(v, B = 2000) { b <- replicate(B, mean(sample(v, length(v), TRUE)))
  100 * unname(quantile(b, c(.025, .975))) }

## ------------------------------------------------------- what the soils do
## What the soils do cannot depend on which product happens to pass a screen, so
## the measured contrast is taken on every profile with a measured Bh and a
## measured E, with no product involved. It used to be read off
## pairs_for("rosetta"), whose screen is very nearly transparent on this set: the
## two definitions agree to 0.0000 cm3 cm-3 and to the same 279 profiles. The
## point is provenance, not a correction.
measured_pairs <- function() {
  keep <- is.finite(meas3)
  per <- function(hz) tapply(meas3[s$hz == hz & keep], s$profile_id[s$hz == hz & keep], median)
  mb <- per("Bh"); me <- per("E")
  cm <- intersect(names(mb), names(me))
  data.frame(profile_id = cm, meas_bh = as.numeric(mb[cm]), meas_e = as.numeric(me[cm]))
}
x0 <- measured_pairs()
cat("=== THE MEASURED CONTRAST, which fixes how everything below must be read ===\n\n")
cat(sprintf("  over %d paired profiles the measurements place Bh wetter than E in %.0f%%\n",
            nrow(x0), 100*mean(x0$meas_bh > x0$meas_e)))
cat(sprintf("  median measured Bh minus E: %+.3f cm3 cm-3 at 30 to 60 cm suction\n",
            median(x0$meas_bh - x0$meas_e)))
cat("  Retention rises from E to Bh. A product that fails to reproduce that rise\n")
cat("  is under-predicting an increase, which is not the same as inverting it.\n")

## ------------------------------------------------------- the three quantities
cat("\n\n=== THREE QUANTITIES, same profiles, same aggregation, screen applied ===\n\n")
cat(sprintf("%-13s %6s | %-23s | %-23s | %-23s\n", "product", "pairs",
            "A inverts the order", "B under-predicts rise", "C larger absolute error"))
cat(strrep("-", 100), "\n")
OUT <- NULL
for (p in ORD) {
  x <- pairs_for(p)
  bb <- x$pred_bh - x$meas_bh; be <- x$pred_e - x$meas_e
  A <- x$pred_bh < x$pred_e; B <- bb < be; C <- abs(bb) > abs(be)
  ca <- bpc(A); cb <- bpc(B); cc <- bpc(C)
  OUT <- rbind(OUT, data.frame(product = PR[[p]], n = nrow(x),
    invert = 100*mean(A), invert_lo = ca[1], invert_hi = ca[2],
    under = 100*mean(B), under_lo = cb[1], under_hi = cb[2],
    larger = 100*mean(C), larger_lo = cc[1], larger_hi = cc[2],
    bias_bh = median(bb), bias_e = median(be),
    pred_gap = median(x$pred_bh - x$pred_e), meas_gap = median(x$meas_bh - x$meas_e)))
  cat(sprintf("%-13s %6d | %5.0f%% (%3.0f-%3.0f) of them | %5.0f%% (%3.0f-%3.0f) of them | %5.0f%% (%3.0f-%3.0f) of them\n",
      PR[[p]], nrow(x), 100*mean(A), ca[1], ca[2], 100*mean(B), cb[1], cb[2],
      100*mean(C), cc[1], cc[2]))
}
cat("\n95% intervals are bootstrap over the paired profiles.\n")

## ------------------------------------------------------- the size of the shortfall
cat("\n\n=== HOW BIG IS THE SHORTFALL? predicted against measured Bh minus E ===\n\n")
cat(sprintf("%-13s %16s %16s %16s\n", "product", "measured gap", "predicted gap", "share reproduced"))
for (i in seq_len(nrow(OUT))) { z <- OUT[i, ]
  cat(sprintf("%-13s %+16.3f %+16.3f %15.0f%%\n", z$product, z$meas_gap, z$pred_gap,
              100*z$pred_gap/z$meas_gap)) }
cat("\nEvery product reproduces only a fraction of the observed rise in retention\n")
cat("from the eluvial horizon to the illuvial one.\n")

## ------------------------------------------------------- why B and C diverge
cat("\n\n=== WHY B AND C DIVERGE ===\n\n")
cat("A product biased dry compounds the shortfall into a larger absolute error.\n")
cat("A product biased wet has the same shortfall move it TOWARD the measurement.\n\n")
for (i in seq_len(nrow(OUT))) { z <- OUT[i, ]
  cat(sprintf("  %-13s bias at E %+.3f (%-3s)  ->  under-predicts %2.0f%%, larger error %2.0f%%\n",
      z$product, z$bias_e, if (z$bias_e < 0) "dry" else "wet", z$under, z$larger)) }

saveRDS(OUT, file.path(D, "data/bh_vs_e.rds"))
cat(sprintf("\nwritten: data/bh_vs_e.rds\n"))
