## Shared definitions. This file is SOURCED, never run: the leading underscore
## says so, and run_all() does not list it.
##
## It exists because the same four pieces of arithmetic had been written out
## eight times between 02 and 16, in copies that had drifted apart in ways nobody
## could see from one file. Three separate reviews arrived at the same
## recommendation from three directions, and each had already caught a divergence
## the hard way: a script that screened where its neighbour did not, a script
## that assembled a column through horizons of zero thickness after the others
## had stopped, a figure drawn before the screen it was supposed to apply.
##
## The rule from here: if the manuscript describes a rule once, this file
## implements it once.
##
## Nothing here changes a number. It was introduced by replacing each copy in
## turn and requiring every object under data/ to come back byte for byte
## identical, which they did.

FDM_HD <- c(3.5, 20, 30, 45, 60, 80, 100, 150, 200, 345)

fdm_num <- function(x) suppressWarnings(as.numeric(x))

## ---------------------------------------------------------------- the grid
## A depth grid of 1 cm cells to dmax, and the height of each cell's midpoint.
## HG is used twice, as the depth midpoints and as the suction axis, which is
## what makes the dmax by dmax matrix in fdm_vd() work: above a hydrostatic
## water table the suction at a height equals that height.
fdm_grid <- function(dmax = 150L)
  list(DG = seq_len(dmax), HG = seq(0.5, dmax - 0.5, 1))

## ------------------------------------------------ the physical screen, 2.5
## alpha in [1e-4, 0.5] cm-1, n > 1, theta_s above theta_r and inside [0.15,
## 0.80]. Schaap carries an undocumented stored zero that reads back as exactly
## 1 for alpha and n and 0 for theta_s, all finite and all plausible-looking,
## so it is rejected by value.
FDM_ALPHA_LO <- 1e-4; FDM_ALPHA_HI <- 0.5
FDM_TS_LO    <- 0.15; FDM_TS_HI    <- 0.80

fdm_admissible <- function(df, p) {
  g  <- function(w) fdm_num(df[[paste0(p, "_", w)]])
  a  <- g("alpha"); n <- g("npar"); tr <- g("theta_r"); ts <- g("theta_s")
  ok <- is.finite(a) & is.finite(n) & is.finite(tr) & is.finite(ts) &
        a >= FDM_ALPHA_LO & a <= FDM_ALPHA_HI & n > 1 &
        ts > tr & ts >= FDM_TS_LO & ts <= FDM_TS_HI
  if (p == "schaap") ok <- ok & !(a == 1 | n == 1 | ts == 0)
  ok
}

## ------------------------------------------------------- van Genuchten
## Mualem constraint m = 1 - 1/n throughout.
fdm_vg <- function(h, a, n, tr, ts) tr + (ts - tr)/(1 + (a*h)^n)^(1 - 1/n)

## ------------------------------------------------- assembling one column
## Returns the row of `m` governing each 1 cm cell of the grid, or NULL if the
## profile cannot be assembled.
##
## Two rules, and the second is the one that keeps being forgotten:
##   1. a horizon with bot <= top describes no soil, so it never enters
##   2. a cell outside every horizon takes the nearest one. That fills genuine
##      gaps between described horizons, and it also carries the deepest horizon
##      below the profile. The second is why D_q is censored at the profile's own
##      measured depth wherever the target can reach that far, in 05.
fdm_column <- function(m, q, HG) {
  ix <- which(m$profile_id == q)
  ix <- ix[order(m$hzn_top[ix])]
  ix <- ix[is.finite(m$hzn_top[ix]) & is.finite(m$hzn_bot[ix]) &
           m$hzn_bot[ix] > m$hzn_top[ix]]
  if (length(ix) < 2) return(NULL)
  li <- vapply(HG, function(z) {
    j <- which(m$hzn_top[ix] <= z & m$hzn_bot[ix] > z)
    if (length(j)) j[1]
    else which.min(ifelse(z < m$hzn_top[ix], m$hzn_top[ix] - z, z - m$hzn_bot[ix]))
  }, 1L)
  list(ix = ix, rows = ix[li])
}

## ------------------------------------------------ the drained volume V(d)
## V(d) = sum over the cells above d of (theta_s - theta at suction d - y).
## TH[i, k] is the water content of cell i at suction HG[k], so the cell at depth
## dd - i + 1 reads column dd - i + 1: hence the cbind(1:dd, dd:1) index.
fdm_vd <- function(TS, TH, DG)
  vapply(DG, function(dd) sum(TS[1:dd] - TH[cbind(1:dd, dd:1)]), numeric(1))

## ---------------------------------------------------------- the level set
## D_q = min{d : V(d) >= q}. V is non-decreasing in d by construction, because
## deepening the water table by 1 cm raises the suction at every height above it
## and adds a non-negative cell, so inverting it with approx() and searching for
## the first crossing give the same answer. That was checked rather than assumed:
## over 578 profiles, six products and both saturation references the two agree
## to exactly 0, and one profile of 578 shows any decrease at all, of 6e-3 cm3.
fdm_dq <- function(v, q, DG) {
  if (!any(is.finite(v)) || max(v, na.rm = TRUE) < q) return(NA_real_)
  approx(v, DG, xout = q, ties = "ordered")$y
}

## ------------------------------------- the measured curve on the fine grid
## Linear interpolation in log h between the ten standardised heads, held flat
## outside them, evaluated at every cell of the suction axis. Below the first
## measured head the curve is held at its 3.5 cm value, which is what the clamped
## saturation reference means.
fdm_raw_rows <- function(W, rows, HG, HD = FDM_HD)
  t(vapply(rows, function(i) {
    y <- W[i, ]; ok <- is.finite(y)
    if (sum(ok) < 4) return(rep(NA_real_, length(HG)))
    approx(log10(HD[ok]), y[ok], xout = log10(pmax(HG, HD[1])), rule = 2)$y
  }, numeric(length(HG))))

## ------------------------------------------- mapped component and CV folds
## The dominant mapped soil component of each profile, and the ten folds built
## from components, exactly as 06 has always built them since the
## cross-validated recalibration was introduced. A profile with no mapped
## component becomes its own singleton, numbered in the order `ids` gives;
## components enter the fold draw in sorted-name order, because split() sorts.
## The out-of-sample benchmarks of 22 use the same folds, so the recalibration
## and the benchmarks are tested on the same partition.
fdm_component <- function(m, ids) {
  cn <- as.character(unlist(lapply(m$ssurgo_compname,
          function(z) if (length(z)) as.character(z)[1] else NA)))
  comp <- vapply(split(cn, m$profile_id), function(v) { v <- v[!is.na(v)]
    if (!length(v)) NA_character_ else names(sort(table(v), decreasing = TRUE))[1] },
    character(1))
  out <- unname(comp[as.character(ids)])
  out[is.na(out)] <- paste0("_unresolved_", seq_len(sum(is.na(out))))
  out
}

fdm_folds <- function(comp, K = 10L, seed = 20260728L) {
  cl <- split(seq_along(comp), comp)
  set.seed(seed)
  f <- sample(rep_len(seq_len(K), length(cl)))
  unname(setNames(f, names(cl))[comp])
}

## ------------------------------------------- the semi-variogram, Section 2.5
## Written once here because two scripts need it: 14 fits it to every series,
## and 22 refits it on each training fold of the out-of-sample benchmark. The
## choices, and why each is what it is, are set out at the top of 14.
FDM_LAG   <- c(0, 2, 5, 8, 12, 17, 25, 35, 50, 70, 100, 140, 190, 250, 320, 400)
FDM_MINP  <- 60             # a lag class is fitted only with at least this many pairs
FDM_AMAX  <- 400 / sqrt(3)  # no reported range, sqrt(3) a, may exceed the longest lag fitted, 400 km
FDM_DAICC <- -2             # the nested model is taken only if it wins by more than this
FDM_KN    <- 40             # neighbours entering each kriging system

## great-circle distance in km, adequate over one state
fdm_gcd <- function(lo1, la1, lo2, la2) {
  lam <- outer(la1, la2, function(a, b) (a + b) / 2) * pi / 180
  6371 * sqrt((outer(la1, la2, "-") * pi / 180)^2 +
              (cos(lam) * outer(lo1, lo2, "-") * pi / 180)^2)
}

## empirical variogram of z over the profiles where z is finite; DM is the
## distance matrix of all profiles, so a subset is taken by setting the rest NA
fdm_vario <- function(z, DM, robust = TRUE, LAG = FDM_LAG) {
  ok  <- is.finite(z)
  dd  <- DM[ok, ok]; zz <- z[ok]
  u   <- upper.tri(dd)
  dif <- outer(zz, zz, "-")[u]
  b   <- cut(dd[u], LAG)
  g <- if (robust)
    tapply(dif, b, function(v) { n <- length(v)
      (mean(abs(v)^0.5)^4) / (0.457 + 0.494/n + 0.045/n^2) / 2 })
  else tapply(dif, b, function(v) mean(v^2) / 2)
  data.frame(h = as.numeric(tapply(dd[u], b, mean)), gamma = as.numeric(g),
             pairs = as.numeric(tapply(dif, b, length)))
}

fdm_gmod <- function(h, p) {        # p = c0, c1, a1 [, c2, a2]
  y <- p[1] + p[2] * (1 - exp(-(h / p[3])^1.5))
  if (length(p) == 5) y <- y + p[4] * (1 - exp(-(h / p[5])^1.5))
  ifelse(h <= 0, 0, y)
}

## Parameters are squared so they stay non-negative, and a2 is built as a1 plus
## something so the long component cannot slide under the short one. The range
## is capped at the study area: an essentially flat variogram is otherwise
## fitted by an arbitrarily long range with an arbitrarily large partial sill.
fdm_unpack <- function(q) {
  if (length(q) == 3) c(q[1]^2, q[2]^2, min(q[3]^2, FDM_AMAX))
  else c(q[1]^2, q[2]^2, min(q[3]^2, FDM_AMAX), q[4]^2, min(q[3]^2 + q[5]^2, FDM_AMAX))
}

fdm_fit_one <- function(v, nested) {
  v  <- v[is.finite(v$gamma) & v$pairs >= FDM_MINP, ]
  w  <- v$pairs / pmax(v$gamma, 1e-8)^2
  ss <- function(q) sum(w * (v$gamma - fdm_gmod(v$h, fdm_unpack(q)))^2)
  g0 <- max(v$gamma)
  starts <- if (!nested)
    lapply(c(10, 30, 80, 200), function(a) c(sqrt(g0/2), sqrt(g0/2), sqrt(a)))
  else
    unlist(lapply(c(3, 8, 20), function(a1) lapply(c(60, 150, 300), function(a2)
      c(sqrt(g0/3), sqrt(g0/3), sqrt(a1), sqrt(g0/3), sqrt(a2 - a1)))),
      recursive = FALSE)
  best <- NULL
  for (s0 in starts) {
    o <- optim(s0, ss, method = "Nelder-Mead",
               control = list(maxit = 8000, reltol = 1e-12))
    if (is.null(best) || o$value < best$value) best <- o
  }
  p  <- fdm_unpack(best$par); n <- nrow(v); np <- length(p)
  wm <- weighted.mean(v$gamma, w)
  list(p = p, nested = nested,
       r2   = 1 - best$value / sum(w * (v$gamma - wm)^2),
       aicc = n * log(best$value / n) + 2*np + 2*np*(np + 1) / max(1, n - np - 1))
}

## one structure against two, the second taken only where AICc prefers it
fdm_fit_variogram <- function(v) {
  f1 <- fdm_fit_one(v, FALSE); f2 <- fdm_fit_one(v, TRUE)
  list(fit = if (f2$aicc - f1$aicc < FDM_DAICC) f2 else f1, single = f1, nested = f2)
}

## ordinary kriging of the point whose distances to the data are d0, from the
## KN nearest of the data values v whose mutual distances are DD
fdm_krige_point <- function(v, DD, d0, p, KN = FDM_KN) {
  nb  <- order(d0)[seq_len(min(KN, length(v)))]
  k   <- length(nb)
  A   <- matrix(1, k + 1, k + 1); A[k + 1, k + 1] <- 0
  A[1:k, 1:k] <- fdm_gmod(DD[nb, nb], p)
  b   <- c(fdm_gmod(d0[nb], p), 1)
  sol <- tryCatch(solve(A, b), error = function(e) NULL)
  if (is.null(sol)) return(c(pred = mean(v[nb]), sd = NA_real_))
  lam <- sol[1:k]
  c(pred = sum(lam * v[nb]), sd = sqrt(max(0, sum(lam * fdm_gmod(d0[nb], p)) + sol[k + 1])))
}
