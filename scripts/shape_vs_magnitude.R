## Is the product-versus-measured error in DRAINMOD's soil input a MAGNITUDE
## error or a SHAPE error?
##
## This is the question the design hinges on, and it is answerable without
## running the model.
##
## Diab et al. (2025, J. Hydrol. 663:134138) perturbed the soil water
## characteristic by -30% to +30% in volumetric water content AT ALL PRESSURE
## HEADS and found it the least influential of ten DRAINMOD-urban parameters
## (S_T <= 0.023 on every output; daily drainage NSE moved 0.76-0.79). That is a
## MULTIPLICATIVE perturbation: it scales the drained-volume relation and leaves
## its shape alone.
##
## Workman & Skaggs (1994, Trans. ASAE 37(1):95-102) had already warned against
## exactly that, about the two sensitivity studies preceding theirs:
##
##   "In both studies, the sensitivity to the K(h) relationship was investigated
##    by altering the magnitude of the K(h) values while maintaining the original
##    shape of the relationship. Thus, the sensitivity to the shape of the K(h)
##    relationship was not studied."
##
## They then studied shape and found it mattered, most strongly at tensions
## between 0 and 1.5 m.
##
## So: if the real product error is mostly magnitude, Diab's null applies to it
## and there is no paper. If it is mostly shape, Diab's null does not test it and
## Workman & Skaggs say shape is where the sensitivity lives.
##
## DECOMPOSITION. For each profile, V_m(d) is the measured drained-volume
## relation and V_p(d) a product's. Project one on the other:
##
##   c          = <V_p, V_m> / <V_m, V_m>        best single scale factor
##   magnitude  = |c - 1|                        how much is pure rescaling
##   shape      = ||V_p - c V_m|| / ||V_m||      what no rescaling can remove
##
## The same decomposition is applied to Sy(d) = dV/dd, the drainable porosity
## profile, which is the quantity Paper 1 measured and the quantity DRAINMOD is
## most sensitive to for drain flow.

suppressWarnings(suppressMessages(library(stats)))
EVAL <- "~/Documents/hydroPed/inst/results/florida_evaluation_set.rds"
OUT  <- "~/Documents/florida-drainage-modeling/data/shape_vs_magnitude.csv"

DMAX <- 150      # cm, water table depth range considered
DZ   <- 1        # cm, integration step
PRODUCTS <- c("cogtf", "polaris", "rosetta", "ssurgo", "schaap", "solus_rosetta")

## van Genuchten, Mualem constraint m = 1 - 1/n. h in cm, alpha in cm-1.
vg_theta <- function(h, a, n, tr, ts) {
  m <- 1 - 1 / n
  tr + (ts - tr) / (1 + (a * h)^n)^m
}

## Layered drained volume under hydrostatic equilibrium above the water table.
## V(d) = integral from 0 to d of [theta_s(y) - theta(y, h = d - y)] dy, with
## theta evaluated using the parameters of the layer containing depth y. Depths
## outside the measured layers extend the nearest layer, which is recorded rather
## than hidden.
drained_volume <- function(top, bot, a, n, tr, ts, dmax = DMAX, dz = DZ) {
  y  <- seq(dz / 2, dmax - dz / 2, by = dz)
  ix <- vapply(y, function(yy) {
    j <- which(top <= yy & bot > yy)
    if (length(j)) j[1] else which.min(ifelse(yy < top, top - yy, yy - bot))
  }, 1L)
  A <- a[ix]; N <- n[ix]; TR <- tr[ix]; TS <- ts[ix]
  d <- seq(dz, dmax, by = dz)
  vapply(d, function(dd) {
    k <- y < dd
    if (!any(k)) return(0)
    h <- dd - y[k]
    sum((TS[k] - vg_theta(h, A[k], N[k], TR[k], TS[k]))) * dz
  }, numeric(1))
}

decompose <- function(vp, vm) {
  ok <- is.finite(vp) & is.finite(vm)
  if (sum(ok) < 20 || sum(vm[ok]^2) <= 0) return(c(NA, NA, NA))
  c_hat <- sum(vp[ok] * vm[ok]) / sum(vm[ok]^2)
  res   <- sqrt(sum((vp[ok] - c_hat * vm[ok])^2))
  nrm   <- sqrt(sum(vm[ok]^2))
  c(c_hat, abs(c_hat - 1), res / nrm)
}

d <- readRDS(EVAL)
num <- function(x) suppressWarnings(as.numeric(x))
d$alpha <- num(d$alpha); d$npar <- num(d$npar)
d$theta_r <- num(d$theta_r); d$theta_s <- num(d$theta_s)
d$hzn_top <- num(d$hzn_top); d$hzn_bot <- num(d$hzn_bot)

ok_m <- with(d, is.finite(alpha) & alpha > 0 & is.finite(npar) & npar > 1 &
                is.finite(theta_r) & is.finite(theta_s) & theta_s > theta_r &
                is.finite(hzn_top) & is.finite(hzn_bot) & hzn_bot > hzn_top)
d <- d[ok_m, ]

## Stratified spodic profiles: a spodic layer plus at least one other measured
## layer, so a layered relation is actually possible.
tab <- table(d$profile_id)
has_sp <- unique(d$profile_id[d$is_spodic])
keep <- intersect(names(tab)[tab >= 2], has_sp)
message(sprintf("stratified spodic profiles with complete curves: %d", length(keep)))

res <- list()
for (pid in keep) {
  p <- d[d$profile_id == pid, ]
  p <- p[order(p$hzn_top), ]
  vm  <- drained_volume(p$hzn_top, p$hzn_bot, p$alpha, p$npar, p$theta_r, p$theta_s)
  sym <- diff(c(0, vm)) / DZ                       # drainable porosity profile
  sp_top <- min(p$hzn_top[p$is_spodic]); sp_bot <- max(p$hzn_bot[p$is_spodic])
  band <- seq(DZ, DMAX, by = DZ) >= sp_top & seq(DZ, DMAX, by = DZ) <= sp_bot

  for (pr in PRODUCTS) {
    g <- function(x) num(p[[paste0(pr, "_", x)]])
    a <- g("alpha"); n <- g("npar"); tr <- g("theta_r"); ts <- g("theta_s")
    if (any(!is.finite(a) | a <= 0 | !is.finite(n) | n <= 1 |
            !is.finite(tr) | !is.finite(ts) | ts <= tr)) next
    vp  <- drained_volume(p$hzn_top, p$hzn_bot, a, n, tr, ts)
    syp <- diff(c(0, vp)) / DZ
    dv  <- decompose(vp, vm)
    ds  <- decompose(syp, sym)
    db  <- if (sum(band) >= 5) decompose(syp[band], sym[band]) else c(NA, NA, NA)
    res[[length(res) + 1]] <- data.frame(
      profile_id = pid, product = pr,
      n_layers = nrow(p), spodic_top = sp_top, spodic_bot = sp_bot,
      V_scale = dv[1], V_magnitude = dv[2], V_shape = dv[3],
      Sy_scale = ds[1], Sy_magnitude = ds[2], Sy_shape = ds[3],
      Syband_scale = db[1], Syband_magnitude = db[2], Syband_shape = db[3])
  }
}
r <- do.call(rbind, res)
write.csv(r, OUT, row.names = FALSE)

fmt <- function(x) sprintf("%6.3f", median(x, na.rm = TRUE))
cat("\n=== magnitude vs shape error in DRAINMOD's soil input ===\n")
cat("Medians over stratified spodic profiles. 'magnitude' is |c-1| after fitting\n")
cat("the single best scale factor c; 'shape' is the residual that no rescaling\n")
cat("can remove, as a fraction of the measured norm.\n\n")
cat(sprintf("%-14s %5s | %-22s | %-22s | %-22s\n", "", "n",
            "drained volume V(d)", "drainable porosity Sy(d)",
            "Sy inside spodic band"))
cat(sprintf("%-14s %5s | %7s %7s %6s | %7s %7s %6s | %7s %7s %6s\n", "product", "",
            "scale", "magn", "shape", "scale", "magn", "shape",
            "scale", "magn", "shape"))
cat(strrep("-", 100), "\n")
for (pr in PRODUCTS) {
  x <- r[r$product == pr, ]
  if (!nrow(x)) next
  cat(sprintf("%-14s %5d | %7s %7s %6s | %7s %7s %6s | %7s %7s %6s\n", pr, nrow(x),
              fmt(x$V_scale), fmt(x$V_magnitude), fmt(x$V_shape),
              fmt(x$Sy_scale), fmt(x$Sy_magnitude), fmt(x$Sy_shape),
              fmt(x$Syband_scale), fmt(x$Syband_magnitude), fmt(x$Syband_shape)))
}

cat("\n=== is the error mostly shape? ===\n")
for (pr in PRODUCTS) {
  x <- r[r$product == pr, ]
  if (!nrow(x)) next
  f <- x$Sy_shape / (x$Sy_shape + x$Sy_magnitude)
  cat(sprintf("  %-14s shape / (shape + magnitude) on Sy(d): median %.2f  (%d of %d profiles above 0.5)\n",
              pr, median(f, na.rm = TRUE), sum(f > 0.5, na.rm = TRUE), sum(is.finite(f))))
}

cat("\n=== what a +/-30%% MAGNITUDE-only perturbation looks like, for scale ===\n")
cat("Diab et al. (2025) perturbed theta by +/-30%% at all heads. On this\n")
cat("decomposition that is magnitude = 0.30, shape = 0. Compare the shape column\n")
cat("above: if product shape error exceeds 0.30, the perturbation Diab found\n")
cat("insensitive is smaller than the error the products actually make, and in\n")
cat("the one component that perturbation never touched.\n")
cat(sprintf("\nwritten: %s (%d rows)\n", OUT, nrow(r)))

## ---------------------------------------------------------------------------
## THREE-WAY DECOMPOSITION, added after review.
##
## The c-only projection above is not defensible as published. In soil physics
## "scale" means scaling of the PRESSURE-HEAD axis (alpha), not of amplitude
## (Haverkamp et al. 2005 SSSAJ; Lassabatere et al. 2006 BEST). An alpha error of
## 4x is a HORIZONTAL displacement of the Sy profile, and a c-only projection
## scores that as "shape" by construction. The evidence is in the numbers above:
## the shape fraction tracks the alpha error (POLARIS 0.64, alpha 3.9x high) and
## not the n error (Schaap 0.28, alpha correct, similar n error).
##
## So refit over the two-parameter family
##
##     V_p(d)  ~=  c * V_m(d / lambda)
##
## and split the total error three ways. Because each residual is orthogonal to
## the fitted subspace, the squared norms add:
##
##   amplitude    (c - 1)^2                       vertical rescaling
##   displacement shape_c^2 - shape_clambda^2      depth-axis relocation
##   irreducible  shape_clambda^2                  what neither can remove
##
## The squared partition is also the correct one for the c-only split, since
## ||V_p - V_m||^2 = ||V_p - c V_m||^2 + (c-1)^2 ||V_m||^2. The linear ratio
## reported above mixes an L2 norm with an L1-style ratio and is superseded.

decompose2 <- function(vp, vm, dgrid) {
  n <- length(vm)
  best <- list(rss = Inf, c = NA, lam = NA)
  for (lam in exp(seq(log(0.25), log(4), length.out = 121))) {
    dd <- dgrid / lam
    k  <- dd >= min(dgrid) & dd <= max(dgrid)
    if (sum(k) < 30) next
    vmr <- approx(dgrid, vm, xout = dd[k])$y
    y   <- vp[k]
    ok  <- is.finite(vmr) & is.finite(y)
    if (sum(ok) < 30 || sum(vmr[ok]^2) <= 0) next
    ch  <- sum(y[ok] * vmr[ok]) / sum(vmr[ok]^2)
    rss <- sum((y[ok] - ch * vmr[ok])^2) / sum(ok) * n   # per-point, rescaled
    if (rss < best$rss) best <- list(rss = rss, c = ch, lam = lam)
  }
  nrm2 <- sum(vm^2)
  c(best$c, best$lam, sqrt(best$rss / nrm2))
}

message("\nrefitting with horizontal rescaling ...")
res2 <- list()
for (pid in keep) {
  p <- d[d$profile_id == pid, ]; p <- p[order(p$hzn_top), ]
  dg  <- seq(DZ, DMAX, by = DZ)
  vm  <- drained_volume(p$hzn_top, p$hzn_bot, p$alpha, p$npar, p$theta_r, p$theta_s)
  sym <- diff(c(0, vm)) / DZ
  for (pr in PRODUCTS) {
    g <- function(x) num(p[[paste0(pr, "_", x)]])
    a <- g("alpha"); n <- g("npar"); tr <- g("theta_r"); ts <- g("theta_s")
    if (any(!is.finite(a) | a <= 0 | !is.finite(n) | n <= 1 |
            !is.finite(tr) | !is.finite(ts) | ts <= tr)) next
    vp  <- drained_volume(p$hzn_top, p$hzn_bot, a, n, tr, ts)
    syp <- diff(c(0, vp)) / DZ
    for (nm in c("V", "Sy")) {
      P <- if (nm == "V") vp else syp; M <- if (nm == "V") vm else sym
      d1 <- decompose(P, M)                    # c only
      d2 <- decompose2(P, M, dg)               # c and lambda
      tot <- sqrt(sum((P - M)^2) / sum(M^2))
      res2[[length(res2) + 1]] <- data.frame(
        profile_id = pid, product = pr, quantity = nm, total = tot,
        amp = d1[2], shape_c = d1[3],
        c2 = d2[1], lambda = d2[2], irreducible = d2[3])
    }
  }
}
r2 <- do.call(rbind, res2)
r2$displacement <- sqrt(pmax(r2$shape_c^2 - r2$irreducible^2, 0))
write.csv(r2, "~/Documents/florida-drainage-modeling/data/shape_three_way.csv",
          row.names = FALSE)

for (nm in c("V", "Sy")) {
  cat(sprintf("\n=== three-way partition of squared error, %s ===\n", nm))
  cat("shares of total squared error; lambda > 1 means the product needs a\n")
  cat("DEEPER water table to release the same volume\n\n")
  cat(sprintf("%-14s %5s | %8s | %10s %13s %12s\n", "product", "n", "lambda",
              "amplitude", "displacement", "irreducible"))
  cat(strrep("-", 70), "\n")
  for (pr in PRODUCTS) {
    x <- r2[r2$product == pr & r2$quantity == nm, ]
    if (!nrow(x)) next
    tot2 <- x$amp^2 + x$displacement^2 + x$irreducible^2
    f <- function(v) median(v^2 / tot2, na.rm = TRUE)
    cat(sprintf("%-14s %5d | %8.2f | %9.2f %12.2f %12.2f\n", pr, nrow(x),
                median(x$lambda, na.rm = TRUE),
                f(x$amp), f(x$displacement), f(x$irreducible)))
  }
}
