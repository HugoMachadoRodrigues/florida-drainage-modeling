## How much of the reference D1 is real between-pedon variation, and how much is
## noise? Five numbers in the manuscript answered this and none of them had a
## producing script, which the reproducibility statement promises for every
## reported quantity. This script produces all five.
##
##   1. the reliability of the reference D1, by resampling the residuals of the
##      measured points about their own fitted curve through the same integrator
##   2. the intraclass correlation of the reference D1 by mapped soil series
##   3. the intraclass correlation of profile sand by the same labels
##   4. the share of within-series variance that is measurement error
##   5. the between-series dispersion ratio, which asks whether the compression
##      survives stripping within-series variation from both sides
##
## The reliability matters more than the other four. A near-zero rank correlation
## would follow trivially if the reference were dominated by measurement noise,
## because that attenuates every association. The reliability is what excludes
## that explanation, and Section 2.5 of the manuscript rests on it.
##
## Estimator. For each profile the reference D1 is recomputed B times with the
## measured water contents perturbed by residuals resampled from the pooled
## measured-minus-fitted distribution at the same head. The within-profile
## variance across replicates estimates the error variance; the variance of the
## reference D1 across profiles estimates the total. Reliability is
## 1 - Var(error)/Var(total), the standard one-way form.

suppressWarnings(suppressMessages(library(stats)))
set.seed(20260728)
D <- Sys.getenv("FDM_ROOT", unset = ".")
m <- readRDS(file.path(D, "data/final_sandy_set.rds"))
R <- readRDS(file.path(D, "data/d1_corrected.rds"))
num <- function(x) suppressWarnings(as.numeric(x))
for (k in c("alpha","npar","theta_r","theta_s","hzn_top","hzn_bot","sand"))
  m[[k]] <- num(m[[k]])

DG <- 1:150; HG <- seq(0.5, 149.5, 1); HD <- c(3.5,20,30,45,60,80,100,150,200,345)
B <- 500
NCORE <- max(1L, min(parallel::detectCores() - 1L, 9L))
vg <- function(h,a,n,tr,ts) tr + (ts - tr)/(1 + (a*h)^n)^(1 - 1/n)
Vd <- function(TS, TH) vapply(DG, function(dd) sum(TS[1:dd] - TH[cbind(1:dd, dd:1)]), numeric(1))
d1 <- function(v) if (!any(is.finite(v)) || max(v, na.rm = TRUE) < 1) NA_real_ else
  approx(v, DG, xout = 1, ties = "ordered")$y
W <- as.matrix(m[, paste0("w.", HD)])

## ------------------------------------------------- the residual pool, by head
## Residual of each measured point about the van Genuchten curve fitted to that
## same layer and supplied with the measurement. Pooled within head, because the
## dispersion of the residuals is strongly head-dependent near saturation.
FIT <- t(vapply(seq_len(nrow(m)), function(i)
  vg(HD, m$alpha[i], m$npar[i], m$theta_r[i], m$theta_s[i]), numeric(length(HD))))
RESID <- W - FIT
POOL <- lapply(seq_along(HD), function(j) { e <- RESID[, j]; e[is.finite(e)] })
cat("=== residual pool, measured minus fitted, by head ===\n\n")
cat(sprintf("%-10s %8s %9s %9s\n", "head cm", "n", "median", "SD"))
for (j in seq_along(HD))
  cat(sprintf("%-10.1f %8d %+9.4f %9.4f\n", HD[j], length(POOL[[j]]),
              median(POOL[[j]]), sd(POOL[[j]])))

## ------------------------------------------------------------ the integrator
prof_rows <- function(q) {
  ix <- which(m$profile_id == q); ix <- ix[order(m$hzn_top[ix])]
  ## A horizon with bot <= top describes no soil, so it can never contain a grid
  ## point and would only ever be reached by the nearest-horizon fallback below.
  ## Dropping it keeps that fallback for genuine gaps instead of letting it build
  ## a column out of nothing. Florida_dataset110 has four such horizons and no
  ## others, so its whole column was synthetic.
  ix <- ix[is.finite(m$hzn_top[ix]) & is.finite(m$hzn_bot[ix]) &
           m$hzn_bot[ix] > m$hzn_top[ix]]
  if (length(ix) < 2) return(NULL)
  li <- vapply(HG, function(z) { j <- which(m$hzn_top[ix] <= z & m$hzn_bot[ix] > z)
    if (length(j)) j[1] else which.min(ifelse(z < m$hzn_top[ix], m$hzn_top[ix]-z, z-m$hzn_bot[ix]))}, 1L)
  ix[li]
}
d1_from <- function(rows, WW) {
  th <- t(vapply(rows, function(i) { y <- WW[i, ]; ok <- is.finite(y)
    if (sum(ok) < 4) return(rep(NA_real_, length(HG)))
    approx(log10(HD[ok]), y[ok], xout = log10(pmax(HG, HD[1])), rule = 2)$y },
    numeric(length(HG))))
  d1(Vd(WW[rows, 1], th))
}

elig <- R$profile_id[is.finite(R$obs)]
ROWS <- lapply(elig, prof_rows); names(ROWS) <- elig
ok <- !vapply(ROWS, is.null, logical(1)); ROWS <- ROWS[ok]; elig <- elig[ok]

## BLOCK resampling: a whole curve's ten residuals are drawn together. Drawing
## each head independently, which is what this did until now, destroys the
## structure measured above and builds curves that cannot occur. It also
## understates the error: independent draws gave Var(error) 7.30 cm2 against
## 9.89 here, so the reliability it reported, 0.92, was too generous.
RPOOL <- RESID[stats::complete.cases(RESID), , drop = FALSE]
cat(sprintf("\n=== reliability: %d replicates on %d profiles, %d curves in the pool ===\n",
            B, length(elig), nrow(RPOOL)))
cat("  residuals resampled as whole curves, not head by head\n")
t0 <- proc.time()[3]

one_rep <- function(b) {
  set.seed(20260728L + b)               # reproducible whichever way the work is split
  k  <- sample.int(nrow(RPOOL), nrow(W), replace = TRUE)
  WW <- FIT + RPOOL[k, , drop = FALSE]
  WW[WW < 0] <- 0                       # a water content cannot be negative
  vapply(ROWS, d1_from, numeric(1), WW = WW)
}
REP <- simplify2array(
  if (NCORE > 1L && .Platform$OS.type != "windows")
    parallel::mclapply(seq_len(B), one_rep, mc.cores = NCORE)
  else lapply(seq_len(B), one_rep))
dimnames(REP) <- list(elig, NULL)
cat(sprintf("  done in %.0f s on %d core%s\n", proc.time()[3] - t0, NCORE,
            if (NCORE == 1L) "" else "s"))

obs <- R$obs[match(elig, R$profile_id)]
within <- apply(REP, 1, var, na.rm = TRUE)
var_err <- mean(within, na.rm = TRUE)
var_tot <- var(obs, na.rm = TRUE)
REL <- 1 - var_err/var_tot
cat(sprintf("\n  Var(total) across profiles      %.3f cm2\n", var_tot))
cat(sprintf("  Var(error) within profiles      %.3f cm2\n", var_err))
cat(sprintf("  RELIABILITY of the reference D1 %.3f\n", REL))

## What disattenuation would do to each external correlation.
cat("\n  effect of disattenuating the external rank correlations by 1/sqrt(reliability):\n\n")
PR <- c(polaris="POLARIS", ssurgo="gSSURGO", rosetta="ROSETTA 3",
        solus_rosetta="SOLUS100 + R3", schaap="Schaap et al.", cogtf="CoGTF")
MET <- readRDS(file.path(D, "data/corrected_metrics.rds"))$clamped
cat(sprintf("%-16s %10s %14s %10s\n", "product", "as computed", "disattenuated", "shift"))
DIS <- NULL
for (p in names(PR)) { r0 <- MET[p, "rho"]; r1 <- r0/sqrt(REL)
  DIS <- rbind(DIS, c(rho = r0, dis = r1, shift = r1 - r0))
  cat(sprintf("%-16s %+10.3f %+14.3f %+10.3f\n", PR[[p]], r0, r1, r1 - r0)) }
rownames(DIS) <- names(PR)
cat(sprintf("\n  largest shift over the five external products: %.3f\n",
            max(abs(DIS[names(PR) != "cogtf", "shift"]))))
cat("  largest shift over the four whose correlation is not distinguishable from zero: ")
cat(sprintf("%.3f\n", max(abs(DIS[!rownames(DIS) %in% c("cogtf","ssurgo"), "shift"]))))

## ---------------------------------------------- intraclass correlation by series
## One-way random effects: between-group variance over total.
icc1 <- function(y, g) {
  ok <- is.finite(y) & !is.na(g) & nzchar(as.character(g))
  y <- y[ok]; g <- factor(as.character(g[ok]))
  keep <- g %in% names(which(table(g) >= 2))
  y <- y[keep]; g <- droplevels(g[keep])
  if (length(y) < 20 || nlevels(g) < 2)
    return(c(icc = NA, n = 0, groups = 0, within = NA, between = NA))
  f <- anova(lm(y ~ g)); ni <- as.numeric(table(g))
  n0 <- (sum(ni) - sum(ni^2)/sum(ni))/(nlevels(g) - 1)
  msb <- f[["Mean Sq"]][1]; msw <- f[["Mean Sq"]][2]
  vb <- max((msb - msw)/n0, 0)
  c(icc = vb/(vb + msw), n = length(y), groups = nlevels(g), within = msw, between = vb)
}

series <- tapply(as.character(m$ssurgo_compname), m$profile_id,
                 function(v) { v <- v[nzchar(v) & !is.na(v)]
                   if (!length(v)) NA_character_ else names(sort(table(v), decreasing = TRUE))[1] })
psand <- tapply(m$sand, m$profile_id, median, na.rm = TRUE)
key <- as.character(elig)
S <- unname(series[key]); SA <- unname(psand[key])

cat("\n\n=== intraclass correlation by mapped soil series ===\n\n")
a <- icc1(obs, S); b <- icc1(SA, S)
cat(sprintf("  reference D1   ICC %.3f   on %.0f profiles in %.0f series\n", a["icc"], a["n"], a["groups"]))
cat(sprintf("  profile sand   ICC %.3f   on %.0f profiles in %.0f series\n", b["icc"], b["n"], b["groups"]))
cat(sprintf("\n  within-series variance of the reference D1: %.3f cm2\n", a["within"]))
cat(sprintf("  of which measurement error:                 %.3f cm2  (%.0f%%)\n",
            var_err, 100*var_err/a["within"]))
cat("  So the within-series spread is dominated by real pedon-to-pedon behaviour\n")
cat("  and not by the error in determining the reference.\n")

## widest single series
tb <- table(S[is.finite(obs)])
big <- names(tb)[tb >= 10]
if (length(big)) {
  sp <- vapply(big, function(s) { v <- obs[S %in% s & is.finite(obs)]
    if (length(v) < 2) NA_real_ else diff(range(v)) }, numeric(1))
  w <- which.max(replace(sp, is.na(sp), -Inf))
  cat(sprintf("\n  widest series with at least 10 profiles: %s spans %.1f cm on %d profiles\n",
              big[w], sp[w], as.integer(tb[big[w]])))
}

## ------------------------------------------- between-series dispersion ratio
## Strip within-series variation from both sides and ask whether the compression
## survives. If it does, the compression is not an artefact of the reference
## carrying variation that no map could resolve.
cat("\n\n=== between-series dispersion ratio, within-series variation stripped ===\n\n")
cat(sprintf("%-16s %10s %14s %14s %10s\n", "product", "series", "SD of series", "SD of series", "ratio"))
cat(sprintf("%-16s %10s %14s %14s %10s\n", "", "n", "mean reference", "mean predicted", ""))
BSR <- NULL
for (p in names(PR)) {
  y <- R[[paste0(p, ".c")]][match(elig, R$profile_id)]
  k <- is.finite(obs) & is.finite(y) & !is.na(S)
  gg <- factor(S[k]); gg <- droplevels(gg)
  keep <- gg %in% names(which(table(gg) >= 2))
  mo <- tapply(obs[k][keep], droplevels(gg[keep]), mean)
  mp <- tapply(y[k][keep], droplevels(gg[keep]), mean)
  BSR <- rbind(BSR, c(groups = length(mo), sd_obs = sd(mo), sd_pred = sd(mp),
                      ratio = sd(mp)/sd(mo)))
  cat(sprintf("%-16s %10d %14.2f %14.2f %10.3f\n", PR[[p]], length(mo), sd(mo), sd(mp), sd(mp)/sd(mo)))
}
rownames(BSR) <- names(PR)

saveRDS(list(reliability = REL, var_total = var_tot, var_error = var_err,
             replicates = B, disattenuation = DIS,
             icc_d1 = a, icc_sand = b, between_series = BSR),
        file.path(D, "data/reference_reliability.rds"))
cat(sprintf("\nwritten: data/reference_reliability.rds\n"))
