## What a prediction can achieve at a profile it has never seen.
##
## Added 23 October 2026 at the co-author's review. Until then the paper leaned
## on CoGTF for the claim that the reference D1 can be predicted at all, and for
## the control behind the population sweep. CoGTF was trained on these Florida
## records, so every one of those arguments rested on an in-sample prediction.
## The review asked for them to be removed or replaced by a benchmark tested
## only on sites it never saw in training. This script builds two, one for each
## kind of product the paper evaluates, and a third for the soil-series point.
##
##   A MAP BENCHMARK, for the four mapped products. Each profile's reference D1
##   is predicted by ordinary kriging from other profiles only. The profiles are
##   split into the ten folds of the cross-validated recalibration, formed by
##   mapped soil component, so no profile is predicted from another in the same
##   component; the variogram is refitted on the nine training folds with the
##   model and the selection rule of Section 2.5; and no profile within 1 km of
##   the one being predicted is used, so the benchmark draws on nothing finer
##   than the coarsest product grid. Sensitivity to that radius: 0, 5 and 10 km.
##
##   A TEXTURE BENCHMARK, for ROSETTA 3, which is not a map: it runs at each
##   profile on that profile's own measured texture. A linear model of the
##   reference D1 on depth-weighted measured sand and clay over 0 to 120 cm and
##   on the maximum measured depth, the covariates of the texture control of
##   Section 3.7, fitted on nine folds and applied to the tenth.
##
## A third, A SERIES BENCHMARK, answers the co-author's point that mapped soil
## series explain only 16% of the variance of D1: each profile is predicted by
## the mean reference D1 of the other profiles mapped to the same soil
## component, excluding any within 1 km. It is leave-one-out by necessity,
## because the folds are formed by component and would leave no other member
## of a profile's component in its training set. A profile with no other member
## takes the mean of its training folds.
##
## The map benchmark is also run across the 19 population definitions of the
## sweep in Section 3.8, on the unrestricted 989-profile run, so that the sweep
## has an out-of-sample control in place of CoGTF.
##
## Reads:   data/final_sandy_set.rds, data/d1_corrected.rds, data/d1_all992.rds,
##          data/target_family.rds, data/filter_sweep.rds
## Writes:  data/out_of_sample_benchmarks.rds

suppressWarnings(suppressMessages(library(stats)))
set.seed(20260728)
D  <- Sys.getenv("FDM_ROOT", unset = ".")
m  <- readRDS(file.path(D, "data/final_sandy_set.rds"))
R  <- readRDS(file.path(D, "data/d1_corrected.rds"))
RA <- readRDS(file.path(D, "data/d1_all992.rds"))
TF <- readRDS(file.path(D, "data/target_family.rds"))
SW <- as.data.frame(readRDS(file.path(D, "data/filter_sweep.rds")))
source(file.path(D, "analysis/_shared.R"))
num <- function(x) suppressWarnings(as.numeric(x))
m$sand <- num(m$sand)
K <- 10L
REX <- c(0, 1, 5, 10)          # exclusion radii, km; 1 km is the reported setting
PR <- c(polaris = "POLARIS", rosetta = "ROSETTA 3", solus_rosetta = "SOLUS100 + R3",
        schaap = "Schaap et al.", ssurgo = "gSSURGO", cogtf = "CoGTF")

loc <- unique(m[, c("profile_id", "lon", "lat")])
loc$lon <- num(loc$lon); loc$lat <- num(loc$lat)

tsd <- function(v) { q <- quantile(v, c(.05, .95)); sd(v[v >= q[1] & v <= q[2]]) }
nse_db <- function(o, p) { p <- p - (mean(p) - mean(o)); 1 - sum((p - o)^2)/sum((o - mean(o))^2) }
bootci <- function(x, y, B = 2000) { set.seed(20260728); n <- length(x)
  unname(quantile(replicate(B, { i <- sample.int(n, n, TRUE)
    suppressWarnings(cor(x[i], y[i], method = "spearman")) }), c(.025, .975), na.rm = TRUE)) }
score <- function(x, y) {
  ok <- is.finite(x) & is.finite(y); x <- x[ok]; y <- y[ok]
  ci <- bootci(x, y); r <- cor(x, y)
  c(n = length(x), err = median(y) - median(x), sdt = tsd(y)/tsd(x),
    r = r, rho = cor(x, y, method = "spearman"), lo = ci[1], hi = ci[2],
    nse = nse_db(x, y), ceiling = if (r >= 0) r^2 else 0)
}

## Cross-validated ordinary kriging over a population P of profiles. Returns the
## out-of-fold prediction for every profile in P at each exclusion radius.
cv_krige <- function(P, rex = REX) {
  P <- P[order(P$profile_id), ]                  # the row order 06 uses for its folds
  DM <- fdm_gcd(P$lon, P$lat, P$lon, P$lat)
  fold <- fdm_folds(fdm_component(m, P$profile_id), K)
  out <- matrix(NA_real_, nrow(P), length(rex), dimnames = list(P$profile_id, paste0("km", rex)))
  for (f in seq_len(K)) {
    tr <- which(fold != f); te <- which(fold == f)
    z <- P$obs; z[-tr] <- NA                      # the variogram sees training folds only
    p <- fdm_fit_variogram(fdm_vario(z, DM))$fit$p
    for (i in te) for (j in seq_along(rex)) {
      use <- tr[DM[i, tr] > rex[j]]
      out[i, j] <- fdm_krige_point(P$obs[use], DM[use, use, drop = FALSE], DM[i, use], p)[["pred"]]
    }
  }
  list(P = P, pred = out, fold = fold, DM = DM)
}

## ================================================== the eligible population, D1
E <- merge(R[, c("profile_id", "obs", paste0(names(PR), ".c"))], loc, by = "profile_id")
E <- E[is.finite(E$obs) & is.finite(E$lon) & is.finite(E$lat), ]
t0 <- proc.time()[3]
KR <- cv_krige(E)
E <- KR$P
cat(sprintf("=== MAP BENCHMARK: cross-validated kriging, %d profiles, %.0f s ===\n\n",
            nrow(E), proc.time()[3] - t0))

## the folds are the recalibration's: same rule, same seed, same row order
fold06 <- fdm_folds(fdm_component(m, TF$profile_id[order(TF$profile_id)]), K)
stopifnot(identical(KR$fold, fold06))

MAP <- t(vapply(seq_along(REX), function(j) score(E$obs, KR$pred[, j]), numeric(9)))
rownames(MAP) <- paste0("km", REX)
for (j in seq_along(REX)) { v <- MAP[j, ]
  cat(sprintf("  exclusion %2g km: n %3.0f  median error %+5.1f  trimmed gamma %.3f  r %+.3f  rho %+.3f (%+.2f, %+.2f)  dbNSE %+.3f\n",
      REX[j], v["n"], v["err"], v["sdt"], v["r"], v["rho"], v["lo"], v["hi"], v["nse"])) }

## ------------------------------------------------------- the texture benchmark
X <- merge(E[, c("profile_id", "obs")], TF[, c("profile_id", "sand120", "clay120", "maxdep")],
           by = "profile_id")
X <- X[order(X$profile_id), ]
stopifnot(identical(X$profile_id, E$profile_id))
X$fold <- KR$fold
X$pred <- NA_real_
for (f in seq_len(K)) {
  tr <- X$fold != f & is.finite(X$sand120) & is.finite(X$clay120) & is.finite(X$maxdep)
  te <- X$fold == f
  fit <- lm(obs ~ sand120 + clay120 + maxdep, data = X[tr, ])
  X$pred[te] <- predict(fit, newdata = X[te, ])
}
TEX <- score(X$obs, X$pred)
ins <- summary(lm(obs ~ sand120 + clay120 + maxdep, data = X))$r.squared
cat(sprintf("\n=== TEXTURE BENCHMARK: measured texture, out of fold ===\n\n  n %.0f  median error %+5.1f  trimmed gamma %.3f  r %+.3f  rho %+.3f (%+.2f, %+.2f)  dbNSE %+.3f\n",
            TEX["n"], TEX["err"], TEX["sdt"], TEX["r"], TEX["rho"], TEX["lo"], TEX["hi"], TEX["nse"]))
cat(sprintf("  the same model in sample: r = %.3f\n", sqrt(ins)))

## ------------------------------------------------------- the series benchmark
comp <- fdm_component(m, E$profile_id)
real <- !startsWith(comp, "_unresolved_")
SERP <- vapply(seq_len(nrow(E)), function(i) {
  j <- which(real & comp == comp[i] & seq_len(nrow(E)) != i & KR$DM[i, ] > 1)
  if (length(j)) mean(E$obs[j]) else mean(E$obs[KR$fold != KR$fold[i]])
}, numeric(1))
has_member <- vapply(seq_len(nrow(E)), function(i)
  any(real & comp == comp[i] & seq_len(nrow(E)) != i & KR$DM[i, ] > 1), logical(1))
SER <- score(E$obs, SERP)
cat(sprintf("\n=== SERIES BENCHMARK: mean of the other profiles in the same mapped component ===\n\n  n %.0f (%d with another member beyond 1 km)  median error %+5.1f  trimmed gamma %.3f  r %+.3f  rho %+.3f (%+.2f, %+.2f)  dbNSE %+.3f\n",
            SER["n"], sum(has_member), SER["err"], SER["sdt"], SER["r"], SER["rho"], SER["lo"], SER["hi"], SER["nse"]))

## ------------------------------------------------------- on each product's own profiles
ON <- t(vapply(names(PR), function(p) {
  k <- is.finite(E[[paste0(p, ".c")]])
  score(E$obs[k], KR$pred[k, "km1"]) }, numeric(9)))
cat("\n=== THE MAP BENCHMARK ON EACH PRODUCT'S OWN PROFILES, 1 km ===\n\n")
for (p in names(PR)) { v <- ON[p, ]
  cat(sprintf("  %-16s n %3.0f  rho %+.3f (%+.2f, %+.2f)  trimmed gamma %.3f  dbNSE %+.3f\n",
      PR[[p]], v["n"], v["rho"], v["lo"], v["hi"], v["sdt"], v["nse"])) }
common <- Reduce(`&`, lapply(names(PR), function(p) is.finite(E[[paste0(p, ".c")]])))
COMMON <- rbind(map = score(E$obs[common], KR$pred[common, "km1"]),
                texture = score(X$obs[common], X$pred[common]))
cat(sprintf("\n  on the %d profiles common to all six: map rho %+.3f (%+.2f, %+.2f), dbNSE %+.3f; texture rho %+.3f (%+.2f, %+.2f), dbNSE %+.3f\n",
    sum(common), COMMON["map", "rho"], COMMON["map", "lo"], COMMON["map", "hi"], COMMON["map", "nse"],
    COMMON["texture", "rho"], COMMON["texture", "lo"], COMMON["texture", "hi"], COMMON["texture", "nse"]))

## ================================================== the 19 population definitions
## Membership by the rule of 03: at least a fraction f of a profile's layers
## carry at least t% sand, every profile when t = 0. Checked against the profile
## counts 03 stored, so the two scripts cannot drift apart unnoticed.
A <- merge(RA[, c("profile_id", "obs")], loc, by = "profile_id")
A <- A[is.finite(A$obs) & is.finite(A$lon) & is.finite(A$lat), ]
SWB <- NULL
t0 <- proc.time()[3]
for (i in seq_len(nrow(SW))) {
  t <- SW$t[i]; f <- SW$f[i]
  keep <- if (t == 0) rep(TRUE, nrow(A)) else {
    fr <- tapply(m$sand, m$profile_id, function(v) mean(v >= t, na.rm = TRUE))
    unname(fr[as.character(A$profile_id)]) >= f }
  P <- A[keep %in% TRUE, ]                       # a profile with no sand values is out
  stopifnot(nrow(P) == SW$n[i])
  kr <- cv_krige(P, rex = 1)
  s <- score(kr$P$obs, kr$pred[, 1])
  SWB <- rbind(SWB, c(t = t, f = f, n = nrow(P), sdt = s[["sdt"]], rho = s[["rho"]],
                      r = s[["r"]], nse = s[["nse"]], ref_tsd = tsd(kr$P$obs)))
}
SWB <- as.data.frame(SWB)
cat(sprintf("\n=== THE MAP BENCHMARK ACROSS THE 19 POPULATION DEFINITIONS, %.0f s ===\n\n",
            proc.time()[3] - t0))
cat(sprintf("  %-22s %5s %9s %8s %8s %12s %12s\n", "filter", "n", "trim gam", "rho", "dbNSE",
            "ref trim SD", "ROSETTA gam"))
for (i in seq_len(nrow(SWB))) { z <- SWB[i, ]
  cat(sprintf("  %-22s %5d %9.3f %+8.3f %+8.3f %12.2f %12.3f\n",
      if (z$t == 0) "none" else sprintf("sand>=%g%% in >=%g%%", z$t, 100 * z$f),
      as.integer(z$n), z$sdt, z$rho, z$nse, z$ref_tsd, SW$rosetta[i])) }
el <- SWB$t == 85 & SWB$f == 0.7
stopifnot(abs(SWB$rho[el] - MAP["km1", "rho"]) < 1e-12)
cat(sprintf("\n  benchmark trimmed gamma %.2f to %.2f and rho %.2f to %.2f at every setting;\n",
            min(SWB$sdt), max(SWB$sdt), min(SWB$rho), max(SWB$rho)))
cat(sprintf("  the reference's own trimmed SD moves only from %.2f to %.2f cm, while\n",
            SWB$ref_tsd[SWB$t == 0], min(SWB$ref_tsd)))
cat(sprintf("  ROSETTA 3 falls from %.2f to %.2f\n", max(SW$rosetta), min(SW$rosetta)))

saveRDS(list(map = MAP, texture = TEX, texture_insample_r = sqrt(ins), series = SER,
             series_with_member = sum(has_member), on_products = ON, common = COMMON,
             n_common = sum(common), sweep = SWB, exclusion_km = REX, folds = K,
             predictions = data.frame(profile_id = E$profile_id, obs = E$obs,
                                      map = KR$pred[, "km1"], texture = X$pred,
                                      series = SERP)),
        file.path(D, "data/out_of_sample_benchmarks.rds"))
cat("\nwritten: data/out_of_sample_benchmarks.rds\n")
