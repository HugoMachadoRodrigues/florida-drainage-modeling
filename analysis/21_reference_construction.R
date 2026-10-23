## How the reference D1 is built, and whether the conclusions depend on it.
##
## Added 23 October 2026 at the co-author's review, which asked three things of
## Section 2.3, each answered here and nowhere else.
##
##   1. WHY D1 IS NOT A WHOLE NUMBER. V(d) is evaluated at every whole
##      centimetre of water-table depth, but D1 is the depth at which V(d)
##      reaches 1 cm, and fdm_dq() in analysis/_shared.R locates that crossing by
##      linear interpolation between the two grid depths that bracket it. So D1
##      is continuous although the grid is not. Counted below: how many profiles
##      fall exactly on a grid depth.
##
##   2. THE TWO SIDES ARE BUILT DIFFERENTLY. The measured curve is interpolated
##      linearly in log h between the ten standardised heads; each product curve
##      is a smooth van Genuchten function. The difference in construction could
##      move D1 for the same soil. The test the co-author asked for: fit a van
##      Genuchten curve to the measured water contents of every layer, with the
##      Mualem constraint the products use, recompute the reference D1 through
##      the same integrator and the same 3.5 cm clamp, and evaluate every
##      product against it. A second fitted reference uses the van Genuchten
##      parameters distributed with the GSHP database, so that the answer does
##      not rest on fitting choices made here.
##
##   3. HOW MANY MEASURED POINTS GOVERN D1. With the reference median near 32
##      cm, the interpolated curve between saturation and D1 is set by the
##      measured water contents at the heads at or below D1 and at the next head
##      above it. Counted per profile below.
##
## The fit. Ordinary least squares on water content over the measured heads of
## each layer, theta_r in [0, min theta], theta_s in [max(max theta, 0.15), 0.80],
## alpha in [1e-4, 0.5] cm-1 and n in [1.01, 10]: the physical screen applied to
## every product, with n also capped at 10, so the fitted reference is held to
## the same bounds. The 0.15 floor on theta_s was added at the audit of 23
## October 2026; without it one layer was fitted at 0.146, below the screen. Six starting
## points, one of them the GSHP fit where that is admissible; the best is kept.
## A layer whose measured water content exceeds 0.80 cannot be fitted inside
## those bounds and is left unfitted, which removes its profile from the fitted
## reference only.
##
## Reads:   data/final_sandy_set.rds, data/d1_corrected.rds
## Writes:  data/reference_construction.rds

suppressWarnings(suppressMessages(library(stats)))
set.seed(20260728)
D <- Sys.getenv("FDM_ROOT", unset = ".")
m <- readRDS(file.path(D, "data/final_sandy_set.rds"))
R <- readRDS(file.path(D, "data/d1_corrected.rds"))
num <- function(x) suppressWarnings(as.numeric(x))
for (k in c("alpha","npar","theta_r","theta_s","hzn_top","hzn_bot","sand"))
  m[[k]] <- num(m[[k]])

source(file.path(D, "analysis/_shared.R"))
G <- fdm_grid(150L); DG <- G$DG; HG <- G$HG; HD <- FDM_HD
vg <- fdm_vg
Vd <- function(TS, TH) fdm_vd(TS, TH, DG)
d1 <- function(v) fdm_dq(v, 1, DG)
W  <- as.matrix(m[, paste0("w.", HD)])
NCORE <- max(1L, min(parallel::detectCores() - 1L, 9L))
PR <- c(polaris = "POLARIS", rosetta = "ROSETTA 3", solus_rosetta = "SOLUS100 + R3",
        schaap = "Schaap et al.", ssurgo = "gSSURGO", cogtf = "CoGTF")

## ------------------------------------------------------- 1. the whole-number grid
o <- R$obs[is.finite(R$obs)]
on_grid <- sum(abs(o - round(o)) < 1e-9)
cat("=== 1. D1 IS LOCATED BETWEEN GRID DEPTHS ===\n\n")
cat(sprintf("  %d reference values; %d fall exactly on a whole centimetre\n", length(o), on_grid))
cat(sprintf("  median %.2f cm: V(d) is evaluated at whole centimetres and the crossing\n", median(o)))
cat("  V(d) = 1 cm is located by linear interpolation between the bracketing depths\n")

## ------------------------------------------------------- 2a. the fit, layer by layer
fit_layer <- function(i) {
  y <- W[i, ]; ok <- is.finite(y)
  if (sum(ok) < 4) return(rep(NA_real_, 5))
  h <- HD[ok]; y <- y[ok]
  lo <- c(FDM_ALPHA_LO, 1.01, 0, max(max(y), FDM_TS_LO)); hi <- c(FDM_ALPHA_HI, 10, min(y), FDM_TS_HI)
  if (lo[4] > hi[4]) return(rep(NA_real_, 5))         # wetter than any admissible theta_s
  ss <- function(p) sum((y - vg(h, p[1], p[2], p[3], p[4]))^2)
  st <- list(c(0.03, 2.5), c(0.01, 4), c(0.1, 1.6), c(0.02, 6), c(0.3, 1.3))
  g0 <- c(m$alpha[i], m$npar[i])
  if (all(is.finite(g0)) && g0[1] >= lo[1] && g0[1] <= hi[1] && g0[2] >= lo[2] && g0[2] <= hi[2])
    st <- c(list(g0), st)
  best <- NULL
  for (s0 in st) {
    p0 <- pmin(pmax(c(s0, min(y) / 2, max(y)), lo), hi)
    f <- tryCatch(optim(p0, ss, method = "L-BFGS-B", lower = lo, upper = hi,
                        control = list(maxit = 2000, factr = 1e5)),
                  error = function(e) NULL)
    if (!is.null(f) && (is.null(best) || f$value < best$value)) best <- f
  }
  if (is.null(best)) return(rep(NA_real_, 5))
  c(best$par, sqrt(best$value / length(y)))
}
t0 <- proc.time()[3]
FIT <- do.call(rbind,
  if (NCORE > 1L && .Platform$OS.type != "windows")
    parallel::mclapply(seq_len(nrow(m)), fit_layer, mc.cores = NCORE)
  else lapply(seq_len(nrow(m)), fit_layer))
colnames(FIT) <- c("alpha", "npar", "theta_r", "theta_s", "rmse")
unfit <- !is.finite(FIT[, "alpha"])
cat("\n\n=== 2a. VAN GENUCHTEN FITTED TO EVERY MEASURED LAYER ===\n\n")
cat(sprintf("  %d of %d layers fitted in %.0f s; %d not fitted, every one of them wetter than 0.80\n",
            sum(!unfit), nrow(m), proc.time()[3] - t0, sum(unfit)))
stopifnot(all(apply(W[unfit, , drop = FALSE], 1, max, na.rm = TRUE) > FDM_TS_HI))
cat(sprintf("  root-mean-square residual per layer: median %.4f, 95th percentile %.4f cm3 cm-3\n",
            median(FIT[!unfit, "rmse"]), quantile(FIT[!unfit, "rmse"], .95)))
cat(sprintf("  at a bound: alpha %d, n %d\n", sum(FIT[!unfit, "alpha"] >= FDM_ALPHA_HI - 1e-9),
            sum(FIT[!unfit, "npar"] >= 10 - 1e-9)))

## ------------------------------------------------------- 2b. the fitted references
gs <- data.frame(profile_id = m$profile_id, gshp_alpha = m$alpha, gshp_npar = m$npar,
                 gshp_theta_r = m$theta_r, gshp_theta_s = m$theta_s)
admG <- fdm_admissible(gs, "gshp")
clamped <- function(A, N, TR, TS) {
  TS35 <- vg(HD[1], A, N, TR, TS)
  TH <- TR + (TS - TR) / (1 + outer(A, pmax(HG, HD[1]))^N)^(1 - 1/N)
  d1(Vd(TS35, TH))
}
REF <- do.call(rbind, lapply(R$profile_id, function(q) {
  col <- fdm_column(m, q, HG); ix <- col$ix; rows <- col$rows
  a <- if (!any(unfit[ix])) clamped(FIT[rows, 1], FIT[rows, 2], FIT[rows, 3], FIT[rows, 4]) else NA_real_
  b <- if (all(admG[ix])) clamped(m$alpha[rows], m$npar[rows], m$theta_r[rows], m$theta_s[rows]) else NA_real_
  data.frame(profile_id = q, interpolated = R$obs[R$profile_id == q], fitted_here = a,
             fitted_gshp = b, stringsAsFactors = FALSE)
}))
cat(sprintf("\n  GSHP-supplied fits admissible under the physical screen: %d of %d layers\n",
            sum(admG), nrow(m)))

tsd <- function(v) { q <- quantile(v, c(.05, .95)); sd(v[v >= q[1] & v <= q[2]]) }
nse_db <- function(o, p) { p <- p - (mean(p) - mean(o)); 1 - sum((p - o)^2)/sum((o - mean(o))^2) }
bootci <- function(x, y, B = 2000) { set.seed(20260728); n <- length(x)
  unname(quantile(replicate(B, { i <- sample.int(n, n, TRUE)
    suppressWarnings(cor(x[i], y[i], method = "spearman")) }), c(.025, .975), na.rm = TRUE)) }

REFS <- c(interpolated = "linear in log h (default)", fitted_here = "van Genuchten fitted here",
          fitted_gshp = "van Genuchten supplied with GSHP")
cat("\n\n=== 2b. THE THREE REFERENCES ===\n\n")
COMPARE <- NULL
for (rf in names(REFS)) {
  x <- REF[[rf]]; k <- is.finite(x) & is.finite(REF$interpolated)
  d <- REF[[rf]][k] - REF$interpolated[k]
  COMPARE <- rbind(COMPARE, data.frame(reference = rf, n = sum(is.finite(x)),
    median = median(x, na.rm = TRUE), trim_sd = tsd(x[is.finite(x)]),
    span = diff(quantile(x, c(.01, .99), na.rm = TRUE)),
    rho_with_default = cor(REF$interpolated[k], x[k], method = "spearman"),
    shift_median = median(d), shift_q25 = quantile(d, .25), shift_q75 = quantile(d, .75),
    row.names = NULL))
}
for (i in seq_len(nrow(COMPARE))) { z <- COMPARE[i, ]
  cat(sprintf("  %-34s n %3d  median %5.1f cm  trimmed SD %.2f  span %.1f  rho with default %.3f  shift %+.2f (%+.2f to %+.2f)\n",
      REFS[[z$reference]], z$n, z$median, z$trim_sd, z$span, z$rho_with_default,
      z$shift_median, z$shift_q25, z$shift_q75)) }

## ------------------------------------------------------- 2c. every product against each
metrics <- function(x, y) {
  ok <- is.finite(x) & is.finite(y); x <- x[ok]; y <- y[ok]
  ci <- bootci(x, y)
  c(n = length(x), err = median(y) - median(x), sdt = tsd(y)/tsd(x),
    rho = suppressWarnings(cor(x, y, method = "spearman")), lo = ci[1], hi = ci[2],
    nse = nse_db(x, y))
}
MET <- lapply(names(REFS), function(rf)
  t(vapply(names(PR), function(p) metrics(REF[[rf]], R[[paste0(p, ".c")]][match(REF$profile_id, R$profile_id)]),
           numeric(7))))
names(MET) <- names(REFS)
cat("\n\n=== 2c. THE FOUR CRITERIA AGAINST EACH REFERENCE, clamped products ===\n")
for (rf in names(REFS)) {
  cat(sprintf("\n  against the reference built %s\n", REFS[[rf]]))
  for (p in names(PR)) { v <- MET[[rf]][p, ]
    cat(sprintf("    %-16s n %3.0f  median error %+6.1f  trimmed gamma %.3f  rho %+.3f (%+.2f, %+.2f)  dbNSE %+.3f\n",
        PR[[p]], v["n"], v["err"], v["sdt"], v["rho"], v["lo"], v["hi"], v["nse"])) }
}
under <- c("polaris", "rosetta", "solus_rosetta", "schaap")
for (rf in names(REFS)[-1]) {
  M <- MET[[rf]][under, ]
  cat(sprintf("\n  %s, four under test: trimmed gamma %.2f to %.2f, rho %+.2f to %+.2f, every interval spans zero: %s, dbNSE at most %+.3f\n",
      REFS[[rf]], min(M[, "sdt"]), max(M[, "sdt"]), min(M[, "rho"]), max(M[, "rho"]),
      all(M[, "lo"] < 0 & M[, "hi"] > 0), max(M[, "nse"])))
}

## ------------------------------------------------------- 3. points governing D1
## The heads at or below D1, which the column spans between the water table and
## the surface, plus the next head above D1, which the interpolation needs to
## reach D1. Below 3.5 cm the curve is held at its 3.5 cm value.
heads_used <- vapply(R$obs, function(d) if (!is.finite(d)) NA_real_ else
  sum(HD <= d) + (d < max(HD)), numeric(1))
HEADS <- table(heads_used)
cat("\n\n=== 3. MEASURED HEADS GOVERNING THE INTERPOLATED REFERENCE AT D1 ===\n\n")
for (k in names(HEADS))
  cat(sprintf("  %s heads: %3d profiles (%.0f%%)\n", k, HEADS[[k]], 100 * HEADS[[k]] / sum(HEADS)))
cat(sprintf("  median %.0f: for a profile at the reference median, the heads at 3.5, 20, 30 and 45 cm\n",
            median(heads_used, na.rm = TRUE)))

saveRDS(list(fits = FIT, unfitted_layers = sum(unfit), d1 = REF, compare = COMPARE,
             metrics = MET, labels = REFS, heads_used = heads_used, heads_table = HEADS,
             on_grid = on_grid, gshp_admissible_layers = sum(admG)),
        file.path(D, "data/reference_construction.rds"))
cat("\nwritten: data/reference_construction.rds\n")
