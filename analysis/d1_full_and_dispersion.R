## SUPERSEDED. This script belongs to an earlier generation of the analysis and
## its output describes a population the paper no longer evaluates.
##
## Two defects that the numbered chain fixed and this file still carries:
##   1. the column assembler extends the nearest horizon below the profile and
##      through zero-thickness horizons, which 02_screen_and_d1.R now refuses
##   2. it works on the 579-profile population; the evaluated population is 578
##
## It is kept because it documents how the analysis got here, and because the
## equivalence check it performs against the pre-vectorised integrator is worth
## reading. It must not write an object any numbered script consumes.

if (!nzchar(Sys.getenv("FDM_ALLOW_LEGACY")))
  stop("Superseded script. Nothing in the manuscript comes from it.\n",
       "  The current D1 is analysis/02_screen_and_d1.R -> data/d1_corrected.rds.\n",
       "  To run it anyway, for the historical record: FDM_ALLOW_LEGACY=1 Rscript ",
       "analysis/", "d1_full_and_dispersion.R\n")

## Two things the review asked for before the results are frozen.
##
## 1. AUDIT THE SAMPLE. The D1 analysis ran on 500 of 579 eligible profiles.
##    That cap was a runtime bound on the per-centimetre raw-point integration -
##    NOT, as I said earlier, on the lambda grid, which belongs to a different
##    script (paper2_allprofiles.R) and never touched this analysis. The
##    selection is a simple random sample, unstratified, drawn with set.seed(7).
##    Here it is reproduced, and the 500 selected are compared with the 79 not
##    selected. A convenience cap must not silently bound the headline result, so
##    the integration is vectorised and rerun on ALL 579.
##
##    The vectorised integrator is regression-tested against the stored 500-row
##    result before it is trusted: same D1, to numerical tolerance, or the run
##    aborts.
##
## 2. TEST THE COMPRESSION CONTINUOUSLY. Splitting profiles at D1_obs >= 30 cm
##    and noting that the products barely move is descriptive and deliberately
##    extreme - the split uses the outcome itself. The honest test uses every
##    profile on a continuous scale: SD ratio, IQR ratio, correlation, regression
##    slope, and Lin's concordance decomposed into correlation and scale shift.
##    Classical under-dispersion is SD(pred) << SD(obs) with slope << 1.

suppressWarnings(suppressMessages(library(stats)))
ROOT <- Sys.getenv("FDM_ROOT", unset = ".")
m  <- readRDS(file.path(ROOT, "data/final_sandy_set.rds"))
D5 <- readRDS(file.path(ROOT, "data/d1_sensitivity.rds"))
num <- function(x) suppressWarnings(as.numeric(x))
vg  <- function(h, a, n, tr, ts) tr + (ts - tr) / (1 + (a * h)^n)^(1 - 1 / n)
for (k in c("alpha","npar","theta_r","theta_s","hzn_top","hzn_bot","sand"))
  m[[k]] <- num(m[[k]])

HD <- c(3.5, 20, 30, 45, 60, 80, 100, 150, 200, 345)
DG <- 1:150                      # water-table depths
HG <- seq(0.5, 149.5, 1)         # the only heads that can ever be required
YQ <- seq(0.5, 149.5, 1)         # depth-cell midpoints
PRD <- c(polaris = "POLARIS", ssurgo = "gSSURGO", rosetta = "ROSETTA 3",
         solus_rosetta = "SOLUS100+R3", schaap = "Schaap", cogtf = "CoGTF")
EXT <- names(PRD)[names(PRD) != "cogtf"]

## ------------------------------------------------------------------ 1. the flow
tb <- table(m$profile_id)
ps <- tapply(m$sand, m$profile_id, function(v) mean(v >= 85, na.rm = TRUE))
elig <- names(tb)[tb >= 2 & ps[names(tb)] >= 0.7]; elig <- elig[!is.na(elig)]
set.seed(7); sel500 <- sample(elig, min(500, length(elig)))
stopifnot(identical(as.character(D5$profile_id), as.character(sel500)))
not80 <- setdiff(elig, sel500)

cat("=== SAMPLE FLOW ===\n\n")
cat(sprintf("  %-52s %5d\n", "layers with a full measured retention curve", nrow(m)))
cat(sprintf("  %-52s %5d\n", "profiles represented", length(tb)))
cat(sprintf("  %-52s %5d\n", "  ...with at least 2 measured layers", sum(tb >= 2)))
cat(sprintf("  %-52s %5d\n", "  ...and >=70% of layers with sand >=85%", length(elig)))
cat(sprintf("  %-52s %5d\n", "  ...drawn at random, seed 7, unstratified", length(sel500)))
cat(sprintf("  %-52s %5d\n", "  ...not drawn", length(not80)))
cat("\n  The seed-7 draw is reproduced exactly by this script and matches the\n")
cat("  stored 500-row result row for row, so the selection is auditable.\n")

## ------------------------------------ 2. do the 500 differ from the 79 left out?
prof <- data.frame(profile_id = elig, stringsAsFactors = FALSE)
gp <- function(f) vapply(elig, function(q) f(m[m$profile_id == q, ]), numeric(1))
prof$sand    <- gp(function(x) median(x$sand, na.rm = TRUE))
prof$depth   <- gp(function(x) max(x$hzn_bot, na.rm = TRUE))
prof$nlay    <- gp(function(x) nrow(x))
prof$bh      <- gp(function(x) as.numeric(any(x$is_spodic)))
prof$thin    <- gp(function(x) median(x$hzn_bot - x$hzn_top, na.rm = TRUE))
prof$ts      <- gp(function(x) median(x$w.3.5, na.rm = TRUE))
prof$insamp  <- prof$profile_id %in% sel500

cat("\n\n=== SELECTED (500) vs NOT SELECTED (79) ===\n")
cat("medians, except Bh which is a percentage. A random draw should show no\n")
cat("systematic difference; a Wilcoxon p-value per column is given as a check.\n\n")
cat(sprintf("%-16s %6s %8s %9s %8s %9s %10s\n", "group", "n", "sand%",
            "depth cm", "layers", "layer cm", "% with Bh"))
for (g in c(TRUE, FALSE)) {
  x <- prof[prof$insamp == g, ]
  cat(sprintf("%-16s %6d %8.1f %9.0f %8.0f %9.0f %9.0f%%\n",
              if (g) "selected" else "not selected", nrow(x),
              median(x$sand), median(x$depth), median(x$nlay),
              median(x$thin), 100 * mean(x$bh)))
}
cat("\n")
for (v in c("sand","depth","nlay","thin","ts")) {
  p <- suppressWarnings(wilcox.test(prof[[v]] ~ prof$insamp))$p.value
  cat(sprintf("  %-10s Wilcoxon p = %.2f\n", v, p))
}
p <- suppressWarnings(prop.test(table(prof$insamp, prof$bh))$p.value)
cat(sprintf("  %-10s two-proportion p = %.2f\n", "Bh present", p))

## ------------------------------------------------ 3. vectorised D1, all profiles
## V(d) = sum_{q<=d} [ theta_s(q) - theta(q, d - y_q) ]. The heads d - y_q take
## only the 150 values in HG, so the whole profile is one 150x150 matrix and the
## depth integral is 150 vectorised lookups instead of 22,500 function calls.
d1 <- function(v) if (!any(is.finite(v)) || max(v, na.rm = TRUE) < 1) NA_real_ else
  approx(v, DG, xout = 1, ties = "ordered")$y
Vd <- function(TS, TH) vapply(DG, function(dd)
  sum(TS[1:dd] - TH[cbind(1:dd, dd:1)]), numeric(1))

W <- as.matrix(m[, paste0("w.", HD)])
raw_rows <- function(rows, mode) {           # theta at HG for each layer row
  t(vapply(rows, function(i) {
    y <- W[i, ]; ok <- is.finite(y)
    if (sum(ok) < 4) return(rep(NA_real_, length(HG)))
    if (mode == "log") approx(log10(HD[ok]), y[ok], xout = log10(pmax(HG, HD[1])), rule = 2)$y
    else               approx(HD[ok],        y[ok], xout = pmax(HG, HD[1]),        rule = 2)$y
  }, numeric(length(HG))))
}

one_profile <- function(q) {
  ix <- which(m$profile_id == q); ix <- ix[order(m$hzn_top[ix])]
  if (any(!is.finite(m$hzn_top[ix]) | !is.finite(m$hzn_bot[ix]))) return(NULL)
  li <- vapply(YQ, function(z) {
    j <- which(m$hzn_top[ix] <= z & m$hzn_bot[ix] > z)
    if (length(j)) j[1] else
      which.min(ifelse(z < m$hzn_top[ix], m$hzn_top[ix] - z, z - m$hzn_bot[ix]))
  }, 1L)
  rows <- ix[li]                              # m-row supplying each depth cell
  r <- data.frame(profile_id = q, stringsAsFactors = FALSE)
  for (md in c("log", "lin")) r[[paste0("raw_", md)]] <- d1(Vd(W[rows, 1], raw_rows(rows, md)))
  ## The guard is applied over ALL layers of the profile, as in the original
  ## script - not over the layers that actually enter the integral. A profile is
  ## therefore dropped for a product if any layer lacks parameters, even a layer
  ## below 150 cm that never contributes. Kept as-is so the population is
  ## unchanged; its cost is quantified below.
  mk <- function(a, n, tr, ts, guard = NULL) {
    if (!is.null(guard)) {
      A0 <- a[guard]; N0 <- n[guard]
      if (any(!is.finite(A0) | A0 <= 0 | !is.finite(N0) | N0 <= 1)) return(NA_real_)
    }
    A <- a[rows]; N <- n[rows]; TR <- tr[rows]; TS <- ts[rows]
    d1(Vd(TS, TR + (TS - TR) / (1 + outer(A, HG)^N)^(1 - 1 / N)))
  }
  r$fitted <- mk(m$alpha, m$npar, m$theta_r, m$theta_s)     # ungvarded, as before
  for (p in names(PRD)) {
    g <- function(x) num(m[[paste0(p, "_", x)]])
    r[[p]] <- mk(g("alpha"), g("npar"), g("theta_r"), g("theta_s"), guard = ix)
    ## same thing, guarding only the layers that reach into the top 150 cm
    r[[paste0(p, ".used")]] <- mk(g("alpha"), g("npar"), g("theta_r"), g("theta_s"),
                                  guard = rows)
  }
  r
}

cat("\n\n=== RECOMPUTING D1 ON ALL", length(elig), "ELIGIBLE PROFILES ===\n")
t0 <- proc.time()[3]
R <- do.call(rbind, lapply(elig, one_profile))
cat(sprintf("  done in %.0f s\n", proc.time()[3] - t0))

## regression check against the stored 500 before anything is believed
chk <- merge(R, D5, by = "profile_id", suffixes = c("", ".old"))
worst <- 0
for (v in c("raw_log","raw_lin","fitted", names(PRD))) {
  a <- chk[[v]]; b <- chk[[paste0(v, ".old")]]
  ok <- is.finite(a) & is.finite(b)
  stopifnot(identical(is.finite(a), is.finite(b)))
  worst <- max(worst, max(abs(a[ok] - b[ok])))
}
cat(sprintf("  regression check vs the stored 500: largest |difference| = %.2e cm\n", worst))
stopifnot(worst < 1e-8)
cat("  the vectorised integrator reproduces the original exactly.\n")
saveRDS(R, file.path(ROOT, "data/d1_all_eligible.rds"))

cat("\n\n=== PRODUCT COVERAGE: are all products evaluated on the same profiles? ===\n")
cat("No. Coverage differs by product, so every comparison is paired within\n")
cat("product. The last column is the same computation guarding only the layers\n")
cat("that reach into the top 150 cm, i.e. what would be gained by not dropping\n")
cat("profiles over a deep layer that never enters the integral.\n\n")
cat(sprintf("%-14s %8s %10s %14s %12s\n", "product", "n", "% of 579",
            "n if guarded", "median D1"))
cat(sprintf("%-14s %8s %10s %14s %12s\n", "", "", "", "on used layers", "unchanged?"))
for (p in names(PRD)) {
  a <- R[[p]]; b <- R[[paste0(p, ".used")]]
  cat(sprintf("%-14s %8d %9.0f%% %14d %12.1f\n", PRD[[p]], sum(is.finite(a)),
              100 * mean(is.finite(a)), sum(is.finite(b)), median(b, na.rm = TRUE)))
}
common <- Reduce(`&`, lapply(c("raw_log", names(PRD)), function(p) is.finite(R[[p]])))
cat(sprintf("\n  profiles where the observation and ALL six products are finite: %d\n", sum(common)))

cat("\n\n=== D1 ON ALL 579 vs THE 500 SUBSET ===\n")
cat("median cm; if the cap mattered these columns would differ\n\n")
cat(sprintf("%-16s %12s %12s %12s\n", "", "all 579", "the 500", "the 79 left out"))
for (v in c("raw_log", names(PRD))) {
  nm <- if (v == "raw_log") "MEASURED" else PRD[[v]]
  cat(sprintf("%-16s %12.1f %12.1f %12.1f\n", nm,
              median(R[[v]], na.rm = TRUE),
              median(R[[v]][R$profile_id %in% sel500], na.rm = TRUE),
              median(R[[v]][R$profile_id %in% not80], na.rm = TRUE)))
}

## ------------------------------------------ 4. continuous test of the compression
ts_slope <- function(x, y) {                 # Theil-Sen, robust to the skew
  n <- length(x); i <- combn(n, 2)
  dx <- x[i[2, ]] - x[i[1, ]]; dy <- y[i[2, ]] - y[i[1, ]]
  median(dy[dx != 0] / dx[dx != 0])
}
lin <- function(x, y) {                      # x = observed, y = predicted
  n <- length(x); m1 <- mean(x); m2 <- mean(y)
  s1 <- sd(x) * sqrt((n - 1) / n); s2 <- sd(y) * sqrt((n - 1) / n)
  r <- mean((x - m1) * (y - m2)) / (s1 * s2)
  v <- s2 / s1; u <- (m2 - m1) / sqrt(s1 * s2)
  c(rho_c = r * 2 / (v + 1 / v + u^2), r = r, Cb = 2 / (v + 1 / v + u^2), v = v, u = u)
}
metrics <- function(x, y) {
  L <- lin(x, y)
  c(n = length(x),
    sd_ratio  = sd(y) / sd(x),
    iqr_ratio = IQR(y) / IQR(x),
    r         = L[["r"]],
    rho_sp    = suppressWarnings(cor(x, y, method = "spearman")),
    slope     = unname(coef(lm(y ~ x))[2]),
    slope_ts  = ts_slope(x, y),
    rho_c     = L[["rho_c"]], Cb = L[["Cb"]], v = L[["v"]], u = L[["u"]])
}
boot_ci <- function(x, y, f, B = 2000) {
  set.seed(20260728); n <- length(x)
  b <- replicate(B, { i <- sample.int(n, n, TRUE); f(x[i], y[i]) })
  quantile(b, c(.025, .975), na.rm = TRUE)
}

cat("\n\n=========== CONTINUOUS TEST OF VARIABILITY COMPRESSION ===========\n")
cat("Every eligible profile, D1_pred against D1_obs on a continuous scale.\n")
cat("Under-dispersion is SD ratio << 1 with slope << 1. r says whether the\n")
cat("product ORDERS the profiles correctly; the SD ratio says whether it\n")
cat("SPREADS them correctly. The two are independent failures.\n\n")
cat(sprintf("%-14s %5s %8s %8s %7s %7s %8s %8s\n", "product", "n",
            "SD rat", "IQR rat", "r", "rho_sp", "slope", "slope_TS"))
cat(strrep("-", 72), "\n")
MET <- list()
for (p in names(PRD)) {
  ok <- is.finite(R$raw_log) & is.finite(R[[p]])
  x <- R$raw_log[ok]; y <- R[[p]][ok]
  M <- metrics(x, y); MET[[p]] <- M
  cat(sprintf("%-14s %5.0f %8.2f %8.2f %7.2f %7.2f %8.2f %8.2f%s\n", PRD[[p]],
              M[["n"]], M[["sd_ratio"]], M[["iqr_ratio"]], M[["r"]],
              M[["rho_sp"]], M[["slope"]], M[["slope_ts"]],
              if (p == "cogtf") "  *" else ""))
}
cat("\n* CoGTF is the training-domain benchmark: every Florida layer is inside\n")
cat("  its training block, so its performance is expected and is not evidence\n")
cat("  that the measurements are right. It is the upper bound, not a competitor.\n")

cat("\n\n=== 95% BOOTSTRAP INTERVALS ON THE TWO DECISIVE NUMBERS ===\n")
cat("2000 resamples of profiles. SD ratio = 1 and slope = 1 are the null of\n")
cat("no compression; an interval excluding 1 is the evidence.\n\n")
cat(sprintf("%-14s %24s %24s\n", "product", "SD(pred)/SD(obs)", "slope of pred on obs"))
for (p in names(PRD)) {
  ok <- is.finite(R$raw_log) & is.finite(R[[p]])
  x <- R$raw_log[ok]; y <- R[[p]][ok]
  c1 <- boot_ci(x, y, function(a, b) sd(b) / sd(a))
  c2 <- boot_ci(x, y, function(a, b) unname(coef(lm(b ~ a))[2]))
  cat(sprintf("%-14s %10.2f (%.2f-%.2f) %13.2f (%.2f-%.2f)%s\n", PRD[[p]],
              MET[[p]][["sd_ratio"]], c1[1], c1[2],
              MET[[p]][["slope"]], c2[1], c2[2], if (p == "cogtf") "  *" else ""))
}

cat("\n\n=== CORRELATION WITH ITS INTERVAL, AND THE POSITIVE CONTROL ===\n")
cat("A near-zero r could in principle mean D1_obs is mostly noise, which would\n")
cat("attenuate every correlation toward zero. CoGTF is measured against the SAME\n")
cat("observations, so if it correlates, the observation carries real signal and\n")
cat("attenuation cannot explain the external products' r.\n\n")
cat(sprintf("%-14s %5s %26s %26s\n", "product", "n", "Pearson r", "Spearman rho"))
for (p in names(PRD)) {
  ok <- is.finite(R$raw_log) & is.finite(R[[p]])
  x <- R$raw_log[ok]; y <- R[[p]][ok]
  c1 <- boot_ci(x, y, function(a, b) cor(a, b))
  c2 <- boot_ci(x, y, function(a, b) suppressWarnings(cor(a, b, method = "spearman")))
  cat(sprintf("%-14s %5d %12.2f (%+.2f,%+.2f) %12.2f (%+.2f,%+.2f)%s\n", PRD[[p]], sum(ok),
              MET[[p]][["r"]], c1[1], c1[2], MET[[p]][["rho_sp"]], c2[1], c2[2],
              if (p == "cogtf") "  *" else ""))
}

cat("\n\n=== THE SAME TABLE ON THE PROFILES COMMON TO ALL SIX PRODUCTS ===\n")
cat("Coverage differs by product, so this repeats the test on one identical set\n")
cat("of profiles. n is small; this is a consistency check, not the headline.\n\n")
cat(sprintf("%-14s %5s %8s %8s %8s %8s\n", "product", "n", "SD rat", "r", "slope", "rho_c"))
for (p in names(PRD)) {
  x <- R$raw_log[common]; y <- R[[p]][common]
  M <- metrics(x, y)
  cat(sprintf("%-14s %5.0f %8.2f %8.2f %8.2f %8.3f%s\n", PRD[[p]], M[["n"]],
              M[["sd_ratio"]], M[["r"]], M[["slope"]], M[["rho_c"]],
              if (p == "cogtf") "  *" else ""))
}

cat("\n\n=== LIN'S CONCORDANCE ON D1, DECOMPOSED ===\n")
cat("rho_c = r * Cb. r is how well the product orders the profiles; Cb is how\n")
cat("far the cloud sits from the 1:1 line, split into a scale shift v =\n")
cat("SD(pred)/SD(obs) and a location shift u.\n\n")
cat(sprintf("%-14s %8s %8s %8s %8s %8s\n", "product", "rho_c", "r", "C_b", "v", "u"))
for (p in names(PRD)) {
  M <- MET[[p]]
  cat(sprintf("%-14s %8.3f %8.3f %8.3f %8.3f %8.3f%s\n", PRD[[p]],
              M[["rho_c"]], M[["r"]], M[["Cb"]], M[["v"]], M[["u"]],
              if (p == "cogtf") "  *" else ""))
}

cat("\n\n=== DISPERSION OF D1 ITSELF, cm ===\n\n")
cat(sprintf("%-14s %8s %8s %8s %8s %8s\n", "", "median", "SD", "IQR", "p10", "p90"))
q <- function(v, p) quantile(v, p, na.rm = TRUE)
cat(sprintf("%-14s %8.1f %8.1f %8.1f %8.1f %8.1f\n", "MEASURED",
            median(R$raw_log, na.rm = TRUE), sd(R$raw_log, na.rm = TRUE),
            IQR(R$raw_log, na.rm = TRUE), q(R$raw_log, .1), q(R$raw_log, .9)))
for (p in names(PRD)) {
  v <- R[[p]]
  cat(sprintf("%-14s %8.1f %8.1f %8.1f %8.1f %8.1f%s\n", PRD[[p]],
              median(v, na.rm = TRUE), sd(v, na.rm = TRUE), IQR(v, na.rm = TRUE),
              q(v, .1), q(v, .9), if (p == "cogtf") "  *" else ""))
}
cat(sprintf("\nwritten: %s\n", file.path(ROOT, "data/d1_all_eligible.rds")))
