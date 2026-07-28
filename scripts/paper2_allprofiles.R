## The same analysis with the spodic filter removed.
##
## Three tests killed the spodic framing: the air-entry displacement is the same
## in non-spodic horizons, it is no worse in ortstein-bearing series, and the
## measured Florida sands agree to within 12-25% with measured sands from eight
## independent databases elsewhere. So the question is whether the result holds
## on every Florida profile, and whether the spodic stratum differs from the rest
## once both are in the same analysis.
##
## Runs the identical machinery as paper2_analysis.R on every profile with at
## least two measured layers, and reports the spodic and non-spodic strata side
## by side.

suppressWarnings(suppressMessages(library(stats)))
set.seed(20260727)

EVAL <- "~/Documents/hydroPed/inst/results/florida_evaluation_set.rds"
OUTD <- "~/Documents/florida-drainage-modeling/data"
DMAX <- 150; DZ <- 1
DGRID <- seq(DZ, DMAX, by = DZ)
LAM <- exp(seq(log(0.05), log(20), length.out = 161))
NBOOT <- 1000
PROD <- c(polaris = "POLARIS", ssurgo = "gSSURGO", rosetta = "ROSETTA 3",
          solus_rosetta = "SOLUS100 + R3", cogtf = "CoGTF", schaap = "Schaap et al.")

vg <- function(h, a, n, tr, ts) tr + (ts - tr) / (1 + (a * h)^n)^(1 - 1 / n)
num <- function(x) suppressWarnings(as.numeric(x))

drained_volume <- function(top, bot, a, n, tr, ts) {
  y <- seq(DZ / 2, DMAX - DZ / 2, by = DZ)
  ix <- vapply(y, function(yy) {
    j <- which(top <= yy & bot > yy)
    if (length(j)) j[1] else which.min(ifelse(yy < top, top - yy, yy - bot))
  }, 1L)
  A <- a[ix]; N <- n[ix]; TR <- tr[ix]; TS <- ts[ix]
  vapply(DGRID, function(dd) {
    k <- y < dd
    if (!any(k)) return(0)
    sum(TS[k] - vg(dd - y[k], A[k], N[k], TR[k], TS[k])) * DZ
  }, numeric(1))
}
depth_at <- function(v, target) {
  if (!any(is.finite(v)) || max(v, na.rm = TRUE) < target) return(NA_real_)
  approx(v, DGRID, xout = target, ties = "ordered")$y
}
partition <- function(vp, vm) {
  nrm2 <- sum(vm^2)
  if (!is.finite(nrm2) || nrm2 <= 0) return(rep(NA_real_, 5))
  c1 <- sum(vp * vm) / nrm2
  s_c <- sqrt(sum((vp - c1 * vm)^2) / nrm2)
  best <- c(Inf, NA, NA)
  for (lam in LAM) {
    dd <- DGRID / lam; k <- dd >= DZ & dd <= DMAX
    if (sum(k) < 40) next
    vmr <- approx(DGRID, vm, xout = dd[k])$y
    y <- vp[k]; ok <- is.finite(vmr) & is.finite(y)
    if (sum(ok) < 40 || sum(vmr[ok]^2) <= 0) next
    ch <- sum(y[ok] * vmr[ok]) / sum(vmr[ok]^2)
    rss <- sum((y[ok] - ch * vmr[ok])^2) / sum(ok) * length(vm)
    if (rss < best[1]) best <- c(rss, ch, lam)
  }
  irr <- sqrt(best[1] / nrm2)
  c(abs(c1 - 1), sqrt(max(s_c^2 - irr^2, 0)), irr, c1, best[3])
}
lin_ccc <- function(x, y) {
  ok <- is.finite(x) & is.finite(y); x <- x[ok]; y <- y[ok]; n <- length(x)
  if (n < 10) return(rep(NA_real_, 6))
  m1 <- mean(x); m2 <- mean(y)
  s1 <- sd(x) * sqrt((n - 1) / n); s2 <- sd(y) * sqrt((n - 1) / n)
  r <- mean((x - m1) * (y - m2)) / (s1 * s2)
  v <- s1 / s2; u <- (m1 - m2) / sqrt(s1 * s2)
  Cb <- 2 / (v + 1 / v + u^2)
  c(r * Cb, r, Cb, v, u, n)
}

d <- readRDS(EVAL)
for (k in c("alpha", "npar", "theta_r", "theta_s", "hzn_top", "hzn_bot")) d[[k]] <- num(d[[k]])
d <- d[with(d, is.finite(alpha) & alpha > 0 & is.finite(npar) & npar > 1 &
              is.finite(theta_r) & is.finite(theta_s) & theta_s > theta_r &
              is.finite(hzn_top) & is.finite(hzn_bot) & hzn_bot > hzn_top), ]

tab <- table(d$profile_id)
keep <- names(tab)[tab >= 2]                       # NO spodic requirement
has_sp <- unique(d$profile_id[d$is_spodic])
message(sprintf("profiles with >=2 measured layers: %d  (with a spodic layer: %d)",
                length(keep), sum(keep %in% has_sp)))

rows <- list()
for (i in seq_along(keep)) {
  pid <- keep[i]
  p <- d[d$profile_id == pid, ]; p <- p[order(p$hzn_top), ]
  vm <- drained_volume(p$hzn_top, p$hzn_bot, p$alpha, p$npar, p$theta_r, p$theta_s)
  base <- data.frame(profile_id = pid, n_layers = nrow(p),
                     has_spodic = pid %in% has_sp)
  for (pr in names(PROD)) {
    g <- function(x) num(p[[paste0(pr, "_", x)]])
    a <- g("alpha"); n <- g("npar"); tr <- g("theta_r"); ts <- g("theta_s")
    if (any(!is.finite(a) | a <= 0 | !is.finite(n) | n <= 1 |
            !is.finite(tr) | !is.finite(ts) | ts <= tr)) next
    vp <- drained_volume(p$hzn_top, p$hzn_bot, a, n, tr, ts)
    ps <- partition(diff(c(0, vp)) / DZ, diff(c(0, vm)) / DZ)
    rows[[length(rows) + 1]] <- cbind(base, data.frame(
      product = pr, amp = ps[1], disp = ps[2], irr = ps[3], lam = ps[5],
      d1_m = depth_at(vm, 1), d1_p = depth_at(vp, 1),
      d2_m = depth_at(vm, 2), d2_p = depth_at(vp, 2)))
  }
  if (i %% 100 == 0) message(sprintf("  %d/%d", i, length(keep)))
}
R <- do.call(rbind, rows)
saveRDS(R, file.path(OUTD, "paper2_allprofiles.rds"))

shares <- function(x, B = NBOOT) {
  ok <- is.finite(x$amp) & is.finite(x$disp) & is.finite(x$irr)
  a <- x$amp[ok]; ds <- x$disp[ok]; ir <- x$irr[ok]; n <- length(a)
  if (n < 10) return(NULL)
  t2 <- a^2 + ds^2 + ir^2
  S <- cbind(a^2 / t2, ds^2 / t2, ir^2 / t2)
  bb <- replicate(B, colMeans(S[sample(n, n, replace = TRUE), , drop = FALSE]))
  list(pt = colMeans(S), lo = apply(bb, 1, quantile, .025),
       hi = apply(bb, 1, quantile, .975), n = n)
}

cat("\n\n=========== THREE-WAY PARTITION OF Sy(d), ALL PROFILES ===========\n")
cat("mean of per-profile shares, 95% bootstrap CI; compare with the spodic-only run\n\n")
cat(sprintf("%-15s %6s | %-20s %-20s %-20s %8s\n", "product", "n",
            "amplitude", "displacement", "irreducible", "lambda"))
for (pr in names(PROD)) {
  x <- R[R$product == pr, ]; s <- shares(x)
  if (is.null(s)) next
  f <- function(i) sprintf("%.2f (%.2f-%.2f)", s$pt[i], s$lo[i], s$hi[i])
  cat(sprintf("%-15s %6d | %-20s %-20s %-20s %8.2f\n", PROD[[pr]], s$n,
              f(1), f(2), f(3), median(x$lam, na.rm = TRUE)))
}

cat("\n=========== SAME, SPLIT BY WHETHER THE PROFILE HAS A SPODIC LAYER ===========\n\n")
cat(sprintf("%-15s %-28s %-28s\n", "product", "profiles WITH spodic", "profiles WITHOUT"))
cat(sprintf("%-15s %8s %8s %9s  %8s %8s %9s\n", "", "n", "disp", "irr", "n", "disp", "irr"))
for (pr in names(PROD)) {
  a <- shares(R[R$product == pr & R$has_spodic, ])
  b <- shares(R[R$product == pr & !R$has_spodic, ])
  if (is.null(a) || is.null(b)) next
  cat(sprintf("%-15s %8d %8.2f %9.2f  %8d %8.2f %9.2f\n", PROD[[pr]],
              a$n, a$pt[2], a$pt[3], b$n, b$pt[2], b$pt[3]))
}

cat("\n=========== RELEASE DEPTH d(V = 1 cm), cm ===========\n\n")
mr <- R[R$product == "polaris", ]
cat(sprintf("%-15s %10s %10s %10s | %s\n", "", "all", "w/ spodic", "w/o spodic", "paired p"))
cat(sprintf("%-15s %10.1f %10.1f %10.1f |\n", "MEASURED",
            median(mr$d1_m, na.rm = TRUE),
            median(mr$d1_m[mr$has_spodic], na.rm = TRUE),
            median(mr$d1_m[!mr$has_spodic], na.rm = TRUE)))
for (pr in names(PROD)) {
  x <- R[R$product == pr, ]
  w <- suppressWarnings(wilcox.test(x$d1_p, x$d1_m, paired = TRUE))$p.value
  cat(sprintf("%-15s %10.1f %10.1f %10.1f | %.2g\n", PROD[[pr]],
              median(x$d1_p, na.rm = TRUE),
              median(x$d1_p[x$has_spodic], na.rm = TRUE),
              median(x$d1_p[!x$has_spodic], na.rm = TRUE), w))
}

cat("\n=========== LIN'S CONCORDANCE ON d(V = 1 cm) ===========\n")
cat("across profiles; v > 1 means the measurements are more variable than the product\n\n")
cat(sprintf("%-15s %7s %8s %8s %8s %8s\n", "product", "n", "rho_c", "r", "C_b", "v"))
for (pr in names(PROD)) {
  x <- R[R$product == pr, ]; L <- lin_ccc(x$d1_m, x$d1_p)
  if (!is.finite(L[1])) next
  cat(sprintf("%-15s %7.0f %8.3f %8.3f %8.3f %8.3f\n", PROD[[pr]], L[6], L[1], L[2], L[3], L[4]))
}
cat(sprintf("\nwritten: %s/paper2_allprofiles.rds\n", OUTD))
