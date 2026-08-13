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
