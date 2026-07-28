## Paper 2, complete analysis.
##
## Produces every number and every input to every figure. Writes one RDS so the
## figure script and the manuscript draw from the same object.
##
## Quantities computed, per stratified spodic profile and per product:
##
##  V(d)        drained volume against water-table depth, layered, hydrostatic
##  Sy(d)       dV/dd, the drainable porosity profile
##  d1, d2, d5  water-table depth at which V reaches 1, 2 and 5 cm - the depth
##              the water table must fall to release that much water, which is
##              the operational form of the whole result
##  three-way orthogonal partition of squared error in V and Sy:
##              amplitude     (c - 1)^2         vertical rescaling
##              displacement  by refitting c and lambda in V_p(d) ~ c V_m(d/lambda)
##              irreducible   what neither removes
##  Lin's concordance and its decomposition, rho_c = r * C_b, with
##              v = s1/s2 (scale shift) and u = (m1-m2)/sqrt(s1 s2) (location shift)
##
## Bootstrap over profiles for every summary.

suppressWarnings(suppressMessages(library(stats)))
set.seed(20260727)

EVAL <- "~/Documents/hydroPed/inst/results/florida_evaluation_set.rds"
OUTD <- "~/Documents/florida-drainage-modeling/data"

DMAX <- 150; DZ <- 1
DGRID <- seq(DZ, DMAX, by = DZ)
LAM <- exp(seq(log(0.05), log(20), length.out = 241))
NBOOT <- 2000
PROD <- c(polaris = "POLARIS", ssurgo = "gSSURGO", rosetta = "ROSETTA 3",
          solus_rosetta = "SOLUS100 + ROSETTA 3", cogtf = "CoGTF",
          schaap = "Schaap et al.")

vg_theta <- function(h, a, n, tr, ts) tr + (ts - tr) / (1 + (a * h)^n)^(1 - 1 / n)

## Layered drained volume, hydrostatic equilibrium above the water table.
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
    sum(TS[k] - vg_theta(dd - y[k], A[k], N[k], TR[k], TS[k])) * DZ
  }, numeric(1))
}

depth_at_volume <- function(v, target) {
  if (max(v, na.rm = TRUE) < target) return(NA_real_)
  approx(v, DGRID, xout = target, ties = "ordered")$y
}

partition <- function(vp, vm) {
  nrm2 <- sum(vm^2)
  if (!is.finite(nrm2) || nrm2 <= 0) return(rep(NA_real_, 5))
  c1 <- sum(vp * vm) / nrm2
  s_c <- sqrt(sum((vp - c1 * vm)^2) / nrm2)          # residual after c only
  best <- c(Inf, NA, NA)
  for (lam in LAM) {
    dd <- DGRID / lam
    k <- dd >= DZ & dd <= DMAX
    if (sum(k) < 40) next
    vmr <- approx(DGRID, vm, xout = dd[k])$y
    y <- vp[k]; ok <- is.finite(vmr) & is.finite(y)
    if (sum(ok) < 40 || sum(vmr[ok]^2) <= 0) next
    ch <- sum(y[ok] * vmr[ok]) / sum(vmr[ok]^2)
    rss <- sum((y[ok] - ch * vmr[ok])^2) / sum(ok) * length(vm)
    if (rss < best[1]) best <- c(rss, ch, lam)
  }
  irr <- sqrt(best[1] / nrm2)
  disp <- sqrt(max(s_c^2 - irr^2, 0))
  ## amplitude, displacement, irreducible, c, lambda
  c(abs(c1 - 1), disp, irr, c1, best[3])
}

lin_ccc <- function(x, y) {                      # x measured, y predicted
  ok <- is.finite(x) & is.finite(y)
  x <- x[ok]; y <- y[ok]; n <- length(x)
  if (n < 10) return(rep(NA_real_, 6))
  m1 <- mean(x); m2 <- mean(y)
  s1 <- sd(x) * sqrt((n - 1) / n); s2 <- sd(y) * sqrt((n - 1) / n)
  s12 <- mean((x - m1) * (y - m2))
  r <- s12 / (s1 * s2)
  v <- s1 / s2
  u <- (m1 - m2) / sqrt(s1 * s2)
  Cb <- 2 / (v + 1 / v + u^2)
  c(r * Cb, r, Cb, v, u, n)
}

## ------------------------------------------------------------------- data

d <- readRDS(EVAL)
num <- function(x) suppressWarnings(as.numeric(x))
for (k in c("alpha", "npar", "theta_r", "theta_s", "hzn_top", "hzn_bot",
            "sand", "silt", "clay", "ksat")) d[[k]] <- num(d[[k]])

complete_m <- with(d, is.finite(alpha) & alpha > 0 & is.finite(npar) & npar > 1 &
                     is.finite(theta_r) & is.finite(theta_s) & theta_s > theta_r &
                     is.finite(hzn_top) & is.finite(hzn_bot) & hzn_bot > hzn_top)
dd <- d[complete_m, ]
tabp <- table(dd$profile_id)
keep <- intersect(names(tabp)[tabp >= 2], unique(dd$profile_id[dd$is_spodic]))
message(sprintf("profiles: %d | layers: %d | spodic layers: %d",
                length(keep), sum(dd$profile_id %in% keep),
                sum(dd$is_spodic & dd$profile_id %in% keep)))

## ------------------------------------------------------ per-profile results

rows <- list(); curves <- list()
for (pid in keep) {
  p <- dd[dd$profile_id == pid, ]; p <- p[order(p$hzn_top), ]
  vm <- drained_volume(p$hzn_top, p$hzn_bot, p$alpha, p$npar, p$theta_r, p$theta_s)
  sym <- diff(c(0, vm)) / DZ
  spt <- min(p$hzn_top[p$is_spodic]); spb <- max(p$hzn_bot[p$is_spodic])
  spmid <- (spt + spb) / 2
  base <- data.frame(profile_id = pid, n_layers = nrow(p),
                     spodic_top = spt, spodic_bot = spb,
                     lon = p$lon[1], lat = p$lat[1])
  curves[[pid]] <- list(p = p, vm = vm, sym = sym, spt = spt, spb = spb)

  for (pr in names(PROD)) {
    g <- function(x) num(p[[paste0(pr, "_", x)]])
    a <- g("alpha"); n <- g("npar"); tr <- g("theta_r"); ts <- g("theta_s")
    if (any(!is.finite(a) | a <= 0 | !is.finite(n) | n <= 1 |
            !is.finite(tr) | !is.finite(ts) | ts <= tr)) next
    vp <- drained_volume(p$hzn_top, p$hzn_bot, a, n, tr, ts)
    syp <- diff(c(0, vp)) / DZ
    pv <- partition(vp, vm); ps <- partition(syp, sym)
    curves[[pid]][[pr]] <- list(vp = vp, syp = syp)
    rows[[length(rows) + 1]] <- cbind(base, data.frame(
      product = pr,
      V_amp = pv[1], V_disp = pv[2], V_irr = pv[3], V_c = pv[4], V_lam = pv[5],
      Sy_amp = ps[1], Sy_disp = ps[2], Sy_irr = ps[3], Sy_c = ps[4], Sy_lam = ps[5],
      d1_m = depth_at_volume(vm, 1), d1_p = depth_at_volume(vp, 1),
      d2_m = depth_at_volume(vm, 2), d2_p = depth_at_volume(vp, 2),
      d5_m = depth_at_volume(vm, 5), d5_p = depth_at_volume(vp, 5),
      sy_mid_m = sym[round(min(spmid, DMAX))], sy_mid_p = syp[round(min(spmid, DMAX))]))
  }
}
R <- do.call(rbind, rows)
saveRDS(list(R = R, curves = curves, keep = keep, dd = dd),
        file.path(OUTD, "paper2_results.rds"))

## ---------------------------------------------------------------- bootstrap

boot_med <- function(x, B = NBOOT) {
  x <- x[is.finite(x)]
  if (!length(x)) return(c(NA, NA, NA))
  b <- replicate(B, median(sample(x, length(x), replace = TRUE)))
  c(median(x), quantile(b, 0.025), quantile(b, 0.975))
}
boot_share <- function(a, dsp, irr, B = NBOOT) {
  ok <- is.finite(a) & is.finite(dsp) & is.finite(irr)
  a <- a[ok]; dsp <- dsp[ok]; irr <- irr[ok]; n <- length(a)
  f <- function(i) { t2 <- a[i]^2 + dsp[i]^2 + irr[i]^2
    c(median(a[i]^2 / t2), median(dsp[i]^2 / t2), median(irr[i]^2 / t2)) }
  pt <- f(seq_len(n))
  bb <- replicate(B, f(sample(n, n, replace = TRUE)))
  cbind(point = pt, lo = apply(bb, 1, quantile, 0.025),
        hi = apply(bb, 1, quantile, 0.975))
}

cat("\n\n================ TABLE 3: three-way partition ================\n")
cat("shares of total squared error, median over profiles, bootstrap 95% CI\n\n")
part <- list()
for (q in c("Sy", "V")) {
  cat(sprintf("-- %s --\n", if (q == "Sy") "drainable porosity Sy(d)" else "drained volume V(d)"))
  cat(sprintf("%-22s %5s  %-18s %-18s %-18s %s\n", "product", "n",
              "amplitude", "displacement", "irreducible", "lambda"))
  for (pr in names(PROD)) {
    x <- R[R$product == pr, ]
    if (!nrow(x)) next
    s <- boot_share(x[[paste0(q, "_amp")]], x[[paste0(q, "_disp")]], x[[paste0(q, "_irr")]])
    lm_ <- boot_med(x[[paste0(q, "_lam")]])
    f <- function(i) sprintf("%.2f (%.2f-%.2f)", s[i, 1], s[i, 2], s[i, 3])
    cat(sprintf("%-22s %5d  %-18s %-18s %-18s %.2f (%.2f-%.2f)\n",
                PROD[[pr]], nrow(x), f(1), f(2), f(3), lm_[1], lm_[2], lm_[3]))
    part[[paste(q, pr)]] <- list(share = s, lambda = lm_, n = nrow(x))
  }
  cat("\n")
}

cat("\n================ TABLE 4: Lin's concordance, decomposed ================\n")
cat("drainable porosity at the spodic horizon midpoint depth\n\n")
cat(sprintf("%-22s %5s %8s %8s %8s %8s %8s\n", "product", "n",
            "rho_c", "r", "C_b", "v", "u"))
ccc <- list()
for (pr in names(PROD)) {
  x <- R[R$product == pr, ]
  if (!nrow(x)) next
  L <- lin_ccc(x$sy_mid_m, x$sy_mid_p)
  ccc[[pr]] <- L
  cat(sprintf("%-22s %5.0f %8.3f %8.3f %8.3f %8.3f %8.3f\n",
              PROD[[pr]], L[6], L[1], L[2], L[3], L[4], L[5]))
}

cat("\n\n=========== TABLE 5: depth the water table must fall ===========\n")
cat("to release 1, 2 and 5 cm of drainage water, cm below surface\n")
cat("median (bootstrap 95% CI); paired Wilcoxon against measured\n\n")
cat(sprintf("%-22s %5s | %-22s %-22s %-22s\n", "product", "n",
            "d(V=1 cm)", "d(V=2 cm)", "d(V=5 cm)"))
mr <- R[R$product == "polaris", ]
mm <- c(boot_med(mr$d1_m)[1], boot_med(mr$d2_m)[1], boot_med(mr$d5_m)[1])
cat(sprintf("%-22s %5d | %-22s %-22s %-22s\n", "MEASURED", nrow(mr),
            sprintf("%.1f", mm[1]), sprintf("%.1f", mm[2]), sprintf("%.1f", mm[3])))
dep <- list()
for (pr in names(PROD)) {
  x <- R[R$product == pr, ]
  if (!nrow(x)) next
  cell <- character(3); pv <- numeric(3)
  for (j in seq_along(c("d1", "d2", "d5"))) {
    k <- c("d1", "d2", "d5")[j]
    b <- boot_med(x[[paste0(k, "_p")]])
    w <- suppressWarnings(wilcox.test(x[[paste0(k, "_p")]], x[[paste0(k, "_m")]],
                                      paired = TRUE))
    pv[j] <- w$p.value
    cell[j] <- sprintf("%.1f (%.1f-%.1f)%s", b[1], b[2], b[3],
                       if (is.finite(w$p.value) && w$p.value < 0.001) "***" else
                       if (is.finite(w$p.value) && w$p.value < 0.01) "**" else
                       if (is.finite(w$p.value) && w$p.value < 0.05) "*" else "")
  }
  dep[[pr]] <- list(cell = cell, p = pv)
  cat(sprintf("%-22s %5d | %-22s %-22s %-22s\n", PROD[[pr]], nrow(x),
              cell[1], cell[2], cell[3]))
}

cat("\n\n=========== TABLE 2: van Genuchten parameters, spodic layers ===========\n")
sp <- dd[dd$is_spodic & dd$profile_id %in% keep, ]
cat(sprintf("measured n = %d\n\n", nrow(sp)))
q3 <- function(v) { v <- v[is.finite(v)]
  sprintf("%.4f (%.4f-%.4f)", median(v), quantile(v, .25), quantile(v, .75)) }
cat(sprintf("%-22s %26s %26s %22s %22s\n", "source", "alpha (cm-1)",
            "1/alpha (cm)", "n (-)", "theta_s (cm3 cm-3)"))
cat(sprintf("%-22s %26s %26s %22s %22s\n", "MEASURED", q3(sp$alpha),
            sprintf("%.1f (%.1f-%.1f)", median(1/sp$alpha), quantile(1/sp$alpha,.25),
                    quantile(1/sp$alpha,.75)),
            q3(sp$npar), q3(sp$theta_s)))
par_tab <- list()
for (pr in names(PROD)) {
  g <- function(x) num(sp[[paste0(pr, "_", x)]])
  a <- g("alpha"); n <- g("npar"); ts <- g("theta_s")
  ok <- is.finite(a) & a > 0 & is.finite(n) & n > 1 & is.finite(ts)
  wa <- suppressWarnings(wilcox.test(a[ok], sp$alpha[ok], paired = TRUE))$p.value
  wn <- suppressWarnings(wilcox.test(n[ok], sp$npar[ok], paired = TRUE))$p.value
  wt <- suppressWarnings(wilcox.test(ts[ok], sp$theta_s[ok], paired = TRUE))$p.value
  star <- function(p) if (!is.finite(p)) "" else
    if (p < 0.001) "***" else if (p < 0.01) "**" else if (p < 0.05) "*" else " ns"
  par_tab[[pr]] <- list(n = sum(ok), alpha = a[ok], npar = n[ok], theta_s = ts[ok],
                        p = c(wa, wn, wt))
  cat(sprintf("%-22s %23s%3s %26s %19s%3s %19s%3s\n", PROD[[pr]],
              q3(a[ok]), star(wa),
              sprintf("%.1f (%.1f-%.1f)", median(1/a[ok]), quantile(1/a[ok],.25),
                      quantile(1/a[ok],.75)),
              q3(n[ok]), star(wn), q3(ts[ok]), star(wt)))
}
cat("\n*** p<0.001, ** p<0.01, * p<0.05, ns = not significant; paired Wilcoxon\n")

saveRDS(list(part = part, ccc = ccc, dep = dep, par_tab = par_tab,
             measured_depths = mm, n_spodic = nrow(sp),
             n_profiles = length(keep)),
        file.path(OUTD, "paper2_tables.rds"))
cat(sprintf("\nwritten: %s/paper2_results.rds and paper2_tables.rds\n", OUTD))
