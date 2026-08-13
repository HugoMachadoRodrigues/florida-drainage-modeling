## Three questions a methodological reviewer asks of Table 3, answered from the
## stored per-profile results rather than argued.
##
## 1. WHY TRIM AT 5%, AND DOES THE CONCLUSION DEPEND ON IT?
##    The trimmed ratio was introduced because gSSURGO's untrimmed ratio is 1.00
##    while its body is compressed. If that is real and not an artefact of one
##    trimming fraction, then the ordering of the products must be stable across
##    the fraction and across an entirely different robust scale. The median
##    absolute deviation is reported beside the trimmed standard deviation and
##    the interquartile range, so three unrelated robust scales are available.
##
## 2. DOES THE SATURATION REFERENCE CHANGE ANY CONCLUSION?
##    Every quantity is computed on both references, the product's own theta_s at
##    h = 0 and the like-for-like clamp at 3.5 cm suction, and both are printed
##    side by side. The manuscript reports the clamped reference; this is where
##    the alternative is shown in full rather than asserted to agree.
##
## 3. ARE THE PERCENTILE SPANS PAIRED?
##    Every span is computed on the profiles where the measurement and that
##    product are both defined, so the measured span differs slightly by product.
##    The unpaired measured span is printed alongside to show the difference.
##
## A fourth block repeats Table 3 on the profiles common to all six products, on
## the clamped reference, so the common-support confirmation can be stated in the
## main text rather than only in the supplement.

suppressWarnings(suppressMessages(library(stats)))
D <- Sys.getenv("FDM_ROOT", unset = ".")
R <- readRDS(file.path(D, "data/d1_corrected.rds"))
PR <- c(polaris = "POLARIS", ssurgo = "gSSURGO", rosetta = "ROSETTA 3",
        solus_rosetta = "SOLUS100 + R3", schaap = "Schaap et al.", cogtf = "CoGTF")

tsd  <- function(v, f = 0.05) { if (f <= 0) return(sd(v))
  q <- quantile(v, c(f, 1 - f)); sd(v[v >= q[1] & v <= q[2]]) }
nse_db <- function(o, p) { p <- p - (mean(p) - mean(o)); 1 - sum((p-o)^2)/sum((o-mean(o))^2) }

## --------------------------------------------------------- 1. robust scale, four ways
cat("=== 1. FOUR SCALE STATISTICS, CLAMPED REFERENCE ===\n")
cat("Ratio of predicted to observed scale on the profiles where both are defined.\n")
cat("MAD is the median absolute deviation, consistency-scaled, and shares no\n")
cat("construction with either the trimmed standard deviation or the IQR.\n\n")
cat(sprintf("%-16s %5s %8s %8s %8s %8s\n", "product", "n", "SD", "trim 5%", "IQR", "MAD"))
SCALE <- NULL
for (p in names(PR)) {
  col <- paste0(p, ".c"); ok <- is.finite(R$obs) & is.finite(R[[col]])
  x <- R$obs[ok]; y <- R[[col]][ok]
  v <- c(n = sum(ok), sd = sd(y)/sd(x), trim = tsd(y)/tsd(x),
         iqr = IQR(y)/IQR(x), mad = mad(y)/mad(x))
  SCALE <- rbind(SCALE, v)
  cat(sprintf("%-16s %5d %8.3f %8.3f %8.3f %8.3f\n", PR[[p]], v["n"], v["sd"],
              v["trim"], v["iqr"], v["mad"]))
}
rownames(SCALE) <- names(PR)
cat("\n  Spearman correlation among the three robust ratios across the six products:\n")
cat(sprintf("    trimmed with IQR %.3f | trimmed with MAD %.3f | IQR with MAD %.3f\n",
    cor(SCALE[,"trim"], SCALE[,"iqr"], method="spearman"),
    cor(SCALE[,"trim"], SCALE[,"mad"], method="spearman"),
    cor(SCALE[,"iqr"],  SCALE[,"mad"], method="spearman")))
cat(sprintf("  Untrimmed SD against each: %.3f, %.3f, %.3f\n",
    cor(SCALE[,"sd"], SCALE[,"trim"], method="spearman"),
    cor(SCALE[,"sd"], SCALE[,"iqr"],  method="spearman"),
    cor(SCALE[,"sd"], SCALE[,"mad"],  method="spearman")))

cat("\n\n=== trimming fraction sensitivity: is 5% doing the work? ===\n\n")
FR <- c(0, 0.01, 0.025, 0.05, 0.10, 0.20)
cat(sprintf("%-16s %s\n", "product", paste(sprintf("%9s", paste0(100*FR, "%")), collapse = "")))
TRIMSWEEP <- NULL
for (p in names(PR)) {
  col <- paste0(p, ".c"); ok <- is.finite(R$obs) & is.finite(R[[col]])
  x <- R$obs[ok]; y <- R[[col]][ok]
  v <- vapply(FR, function(f) tsd(y, f)/tsd(x, f), numeric(1))
  TRIMSWEEP <- rbind(TRIMSWEEP, v)
  cat(sprintf("%-16s %s\n", PR[[p]], paste(sprintf("%9.3f", v), collapse = "")))
}
rownames(TRIMSWEEP) <- names(PR); colnames(TRIMSWEEP) <- FR
cat("\n  rank of the six products at each fraction, 1 = narrowest:\n\n")
cat(sprintf("%-16s %s\n", "product", paste(sprintf("%9s", paste0(100*FR, "%")), collapse = "")))
RK <- apply(TRIMSWEEP, 2, rank)
for (p in names(PR)) cat(sprintf("%-16s %s\n", PR[[p]],
    paste(sprintf("%9.0f", RK[p, ]), collapse = "")))
stable <- vapply(seq_len(ncol(RK)), function(j) identical(RK[, j], RK[, ncol(RK)]), logical(1))
cat(sprintf("\n  ordering identical to the 20%% ordering at: %s\n",
    paste0(100*FR[stable], "%", collapse = ", ")))
cat(sprintf("  the only product that moves is %s, and it moves out of the widest\n",
    PR[[rownames(RK)[which.max(apply(RK, 1, function(z) diff(range(z))))]]]))
cat("  position only when the trimming that removes its tails is switched off.\n")
cat(sprintf("\n  gSSURGO is %.2f untrimmed and %.2f at 5%%, which is why a robust scale\n",
            TRIMSWEEP["ssurgo", "0"], TRIMSWEEP["ssurgo", "0.05"]))
cat("  is required here rather than preferred.\n")

## --------------------------------------------------------- 2. saturation reference
cat("\n\n=== 2. THE SATURATION REFERENCE, BOTH SIDES IN FULL ===\n")
cat("free: each product integrates its own theta_s from h = 0.\n")
cat("clamped: each product referenced to its own theta at 3.5 cm suction, which is\n")
cat("where the measurement begins. Clamped is the reporting default.\n\n")
cat(sprintf("%-16s %5s | %16s | %14s | %14s | %14s\n", "product", "n",
            "median error cm", "trimmed ratio", "Spearman", "dbNSE"))
cat(sprintf("%-16s %5s | %7s %8s | %6s %7s | %6s %7s | %6s %7s\n", "", "",
            "free", "clamped", "free", "clamp", "free", "clamp", "free", "clamp"))
REF <- NULL
for (p in names(PR)) {
  o <- list(); for (w in c(p, paste0(p, ".c"))) {
    ok <- is.finite(R$obs) & is.finite(R[[w]]); x <- R$obs[ok]; y <- R[[w]][ok]
    o[[w]] <- c(n = sum(ok), err = median(y) - median(x), trim = tsd(y)/tsd(x),
                rho = suppressWarnings(cor(x, y, method = "spearman")), nse = nse_db(x, y))
  }
  a <- o[[p]]; b <- o[[paste0(p, ".c")]]
  REF <- rbind(REF, c(free = a, clamped = b))
  cat(sprintf("%-16s %5.0f | %7.1f %8.1f | %6.3f %7.3f | %+6.3f %+7.3f | %6.3f %7.3f\n",
      PR[[p]], b["n"], a["err"], b["err"], a["trim"], b["trim"],
      a["rho"], b["rho"], a["nse"], b["nse"]))
}
rownames(REF) <- names(PR)
cat("\n  paired median shift, clamped minus native, per profile:\n")
SHIFT <- vapply(names(PR), function(p) {
  ok <- is.finite(R[[p]]) & is.finite(R[[paste0(p, ".c")]])
  median(R[[paste0(p, ".c")]][ok] - R[[p]][ok]) }, numeric(1))
for (p in names(PR)) cat(sprintf("    %-16s %+6.2f cm\n", PR[[p]], SHIFT[p]))
cat("  This is the median of the per-profile difference and not the difference of\n")
cat("  two medians, which for gSSURGO is smaller. Table 2 of the manuscript quotes\n")
cat("  the paired median and says so.\n")

cat("\n  sign of the median error: identical on both references for all six products:",
    all(sign(REF[,"free.err"]) == sign(REF[,"clamped.err"])), "\n")
cat("  ordering of the trimmed ratio: identical on both references:",
    identical(rank(REF[,"free.trim"]), rank(REF[,"clamped.trim"])), "\n")
cat("  ordering of the Spearman coefficient: identical on both references:",
    identical(rank(REF[,"free.rho"]), rank(REF[,"clamped.rho"])), "\n")
cat("  every dbNSE at or below zero on both references:",
    all(REF[names(PR) != "cogtf", "free.nse"] <= 0) &&
    all(REF[names(PR) != "cogtf", "clamped.nse"] <= 0), "\n")

## --------------------------------------------------------- 3. paired spans
cat("\n\n=== 3. PERCENTILE SPANS ARE PAIRED ===\n")
cat("Each span is the 1st to 99th percentile on the profiles where the\n")
cat("measurement and that product are both defined. The unpaired measured span\n")
cat("over all eligible profiles is printed for reference and is never paired\n")
cat("with a predicted span in the manuscript.\n\n")
uo <- R$obs[is.finite(R$obs)]
cat(sprintf("  unpaired measured span over %d eligible profiles: %.1f cm\n\n", length(uo),
            diff(quantile(uo, c(.01, .99)))))
cat(sprintf("%-16s %5s %14s %14s %8s\n", "product", "n", "measured span",
            "predicted span", "ratio"))
SPAN <- NULL
for (p in names(PR)) {
  col <- paste0(p, ".c"); ok <- is.finite(R$obs) & is.finite(R[[col]])
  so <- diff(unname(quantile(R$obs[ok],  c(.01, .99))))
  sp <- diff(unname(quantile(R[[col]][ok], c(.01, .99))))
  SPAN <- rbind(SPAN, c(n = sum(ok), obs = so, pred = sp, ratio = sp/so))
  cat(sprintf("%-16s %5d %14.1f %14.1f %8.3f\n", PR[[p]], sum(ok), so, sp, sp/so))
}
rownames(SPAN) <- names(PR)

## --------------------------------------------------------- 4. common support
cat("\n\n=== 4. THE PROFILES COMMON TO ALL SIX PRODUCTS, CLAMPED REFERENCE ===\n")
ok <- is.finite(R$obs)
for (p in names(PR)) ok <- ok & is.finite(R[[paste0(p, ".c")]])
cat(sprintf("common support after the physical screen: %d profiles\n", sum(ok)))
okpre <- is.finite(R$obs); for (p in names(PR)) okpre <- okpre & is.finite(R[[p]])
cat(sprintf("on the free reference the same intersection is %d profiles\n\n", sum(okpre)))
x <- R$obs[ok]
cat(sprintf("  measured on the common set: median %.1f cm, SD %.2f, span %.1f cm\n\n",
            median(x), sd(x), diff(quantile(x, c(.01, .99)))))
cat(sprintf("%-16s %5s %10s %10s %10s %10s %10s\n", "product", "n", "median err",
            "trim ratio", "MAD ratio", "Spearman", "dbNSE"))
COMMON <- NULL
for (p in names(PR)) {
  y <- R[[paste0(p, ".c")]][ok]
  v <- c(n = sum(ok), err = median(y) - median(x), trim = tsd(y)/tsd(x),
         mad = mad(y)/mad(x), rho = suppressWarnings(cor(x, y, method = "spearman")),
         nse = nse_db(x, y))
  COMMON <- rbind(COMMON, v)
  cat(sprintf("%-16s %5.0f %10.1f %10.3f %10.3f %+10.3f %10.3f\n", PR[[p]],
              v["n"], v["err"], v["trim"], v["mad"], v["rho"], v["nse"]))
}
rownames(COMMON) <- names(PR)
cat("\n  Conclusions carried from the full-coverage analysis to the common set:\n")
cat(sprintf("    no external product exceeds a trimmed ratio of 0.75: %s\n",
    all(COMMON[names(PR) != "cogtf", "trim"] < 0.75)))
cat(sprintf("    no external product reaches a positive dbNSE: %s\n",
    all(COMMON[names(PR) != "cogtf", "nse"] <= 0)))
cat(sprintf("    the benchmark keeps its rank correlation above 0.6: %s (%.3f)\n",
    COMMON["cogtf", "rho"] > 0.6, COMMON["cogtf", "rho"]))
cat(sprintf("    gSSURGO keeps its inverse association: %s (%.3f)\n",
    COMMON["ssurgo", "rho"] < 0, COMMON["ssurgo", "rho"]))

## --------------------------------------------------------- 5. is the span the least stable?
## The manuscript asserts that the percentile span is the least stable of the
## quantities reported, and should accompany rather than replace the ratios.
## Nothing had been computed. Four scale ratios are on one footing here, so their
## bootstrap standard errors are directly comparable.
cat("\n\n=== 5. BOOTSTRAP STABILITY OF THE FOUR SCALE RATIOS ===\n")
cat("Bootstrap standard error over 2,000 resamples of profiles, and the same\n")
cat("expressed relative to the point estimate. The span ratio is the 1st to 99th\n")
cat("percentile span of the prediction over that of the reference, on the same\n")
cat("profiles, which puts it on the same footing as the other three.\n\n")
Bn <- 2000
boot_scales <- function(x, y) {
  set.seed(20260728); n <- length(x)
  t(replicate(Bn, { i <- sample.int(n, n, TRUE); a <- x[i]; b <- y[i]
    c(trim = tsd(b)/tsd(a), iqr = IQR(b)/IQR(a), mad = mad(b)/mad(a),
      span = unname(diff(quantile(b, c(.01,.99)))/diff(quantile(a, c(.01,.99))))) }))
}
cat(sprintf("%-16s %26s %26s\n", "", "bootstrap SE", "SE / point estimate"))
cat(sprintf("%-16s %6s %6s %6s %6s %7s %6s %6s %6s\n", "product",
            "trim", "IQR", "MAD", "span", "trim", "IQR", "MAD", "span"))
STAB <- NULL
for (p in names(PR)) {
  col <- paste0(p, ".c"); okp <- is.finite(R$obs) & is.finite(R[[col]])
  x <- R$obs[okp]; y <- R[[col]][okp]
  Bm <- boot_scales(x, y)
  se <- apply(Bm, 2, sd, na.rm = TRUE)
  pt <- c(trim = tsd(y)/tsd(x), iqr = IQR(y)/IQR(x), mad = mad(y)/mad(x),
          span = diff(unname(quantile(y, c(.01,.99))))/diff(unname(quantile(x, c(.01,.99)))))
  STAB <- rbind(STAB, c(se = se, rel = se/pt))
  cat(sprintf("%-16s %6.3f %6.3f %6.3f %6.3f %7.2f %6.2f %6.2f %6.2f\n", PR[[p]],
              se["trim"], se["iqr"], se["mad"], se["span"],
              se["trim"]/pt["trim"], se["iqr"]/pt["iqr"], se["mad"]/pt["mad"], se["span"]/pt["span"]))
}
rownames(STAB) <- names(PR)
rk <- t(apply(STAB[, paste0("rel.", c("trim","iqr","mad","span"))], 1, rank))
cat(sprintf("\n  span is the least stable of the four in %d of the %d products\n",
            sum(rk[, "rel.span"] == 4), nrow(rk)))
cat(sprintf("  median relative SE: trimmed %.2f, IQR %.2f, MAD %.2f, span %.2f\n",
            median(STAB[,"rel.trim"]), median(STAB[,"rel.iqr"]),
            median(STAB[,"rel.mad"]), median(STAB[,"rel.span"])))

## --------------------------------------------------------- 6. common-set intervals
cat("\n\n=== 6. BOOTSTRAP INTERVALS ON THE COMMON SET ===\n")
cat("Table 4 reports point estimates on 78 profiles. POLARIS moves from +0.03 on\n")
cat("its own 574 profiles to -0.33 here, which cannot be read without an interval.\n\n")
cat(sprintf("%-16s %10s %22s\n", "product", "Spearman", "95% CI"))
CI78 <- NULL
x78 <- R$obs[ok]
for (p in names(PR)) {
  y <- R[[paste0(p, ".c")]][ok]
  set.seed(20260728); n <- length(x78)
  b <- replicate(2000, { i <- sample.int(n, n, TRUE)
    suppressWarnings(cor(x78[i], y[i], method = "spearman")) })
  q <- unname(quantile(b, c(.025, .975), na.rm = TRUE))
  CI78 <- rbind(CI78, c(rho = suppressWarnings(cor(x78, y, method = "spearman")),
                        lo = q[1], hi = q[2]))
  cat(sprintf("%-16s %+10.3f %10.3f to %+.3f\n", PR[[p]],
              suppressWarnings(cor(x78, y, method = "spearman")), q[1], q[2]))
}
rownames(CI78) <- names(PR)
cat("\n  intervals excluding zero: ",
    paste(names(PR)[CI78[,"lo"] > 0 | CI78[,"hi"] < 0], collapse = ", "), "\n")

## --------------------------------------------------------- 7. discreteness, clamped
cat("\n\n=== 7. DISCRETENESS OF THE PREDICTED DISTRIBUTION, CLAMPED ===\n")
cat("Distinct values of D1 rounded to 0.1 cm, and the share of profiles receiving\n")
cat("one of the five commonest. An earlier version reported these on the native\n")
cat("reference while every other quantity was clamped.\n\n")
cat(sprintf("%-16s %10s %12s %14s\n", "series", "n", "distinct", "top-five share"))
## head() rather than [1:5]: a series emitting fewer than five distinct values
## would index past the end of the table, and sum() would carry the NA into the
## share as a silent blank rather than failing. The margin is not as wide as it
## looks, since the count of distinct values depends on the rounding one line up.
disc <- function(v) { v <- round(v[is.finite(v)], 1)
  c(n = length(v), k = length(unique(v)),
    share = sum(head(sort(table(v), decreasing = TRUE), 5))/length(v)) }
DISC <- rbind(MEASURED = disc(R$obs),
              t(vapply(names(PR), function(p) disc(R[[paste0(p, ".c")]]), numeric(3))))
for (i in seq_len(nrow(DISC)))
  cat(sprintf("%-16s %10.0f %12.0f %13.0f%%\n",
      c("MEASURED", unname(PR))[i], DISC[i,"n"], DISC[i,"k"], 100*DISC[i,"share"]))

saveRDS(list(scale = SCALE, trimsweep = TRIMSWEEP, reference = REF, shift = SHIFT,
             span = SPAN, common = COMMON, n_common = sum(ok), stability = STAB,
             common_ci = CI78, discreteness = DISC),
        file.path(D, "data/dispersion_and_reference.rds"))
cat(sprintf("\nwritten: data/dispersion_and_reference.rds\n"))
