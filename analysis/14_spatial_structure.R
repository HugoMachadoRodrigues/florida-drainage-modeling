## ============================================================================
##  MAPPING THE SPATIAL STRUCTURE OF THE WATER-RELEASE DEPTH
##
##  One script, four steps, in order:
##
##    1  EMPIRICAL VARIOGRAMS   robust and classical, on uneven lag classes
##    2  MODEL FITTING          single structure against nested, chosen by AICc
##    3  ORDINARY KRIGING       each series on its own selected model
##    4  TWO FIGURES            the variograms, and the maps
##
##  ---------------------------------------------------------------------------
##  WHY EACH CHOICE IS WHAT IT IS
##
##  Lag classes are uneven, narrow near the origin and widening outward. There
##  are 1,039 pairs closer than 10 km, and uniform 20 km classes throw all of
##  that resolution away, leaving the nugget unidentifiable.
##
##  The empirical estimator is the robust one of Cressie and Hawkins (1980).
##  Matheron's squares the differences, and gSSURGO carries a few profiles whose
##  reconstructed curves place D1 past 100 cm; pairs involving those dominate
##  every lag class they enter. Both are computed and the classical one is kept
##  alongside, because the gap between them is itself diagnostic.
##
##  The fitting weights are N(h)/gamma(h)^2. Weighting by pair count alone gives
##  the 168 pairs closer than 2 km no influence against the thirty thousand
##  beyond 200 km, and the fit then walks past the short lags and absorbs them
##  into the nugget.
##
##  The model is the one of Nasta et al. (2021) with a nugget restored, fitted
##  with one structure and with two, the second taken only where AICc prefers it
##  by more than two units:
##
##      one    gamma(h) = c0 + c1 [1 - exp(-(h/a1)^1.5)]
##      two    gamma(h) = c0 + c1 [1 - exp(-(h/a1)^1.5)]
##                          + c2 [1 - exp(-(h/a2)^1.5)],      a2 > a1
##
##  with gamma(0) = 0. The practical range of a component is sqrt(3) a.
##
##  The nested form matters. Fitted with one structure the reference reads as
##  48% nugget; fitted with two it is 38%, because a seventh of what the single
##  structure called nugget is a real component with a range near 17 km. The
##  figures printed below are computed, not copied from this header, which said
##  74% and a half until 14 October 2026.
##
##  ---------------------------------------------------------------------------
##  HOW TO READ THE MAPS
##
##  Kriging shrinks toward the local mean in proportion to the nugget, so the
##  spread of a kriged map is not on its own a virtue: a series with a small
##  nugget keeps more of its variation whatever that variation is worth. What
##  separates a useful map from a merely varying one is whether it varies in the
##  same places as the reference map. That is the correlation reported beside
##  each map, and it is the number to read first.
##
##  Reads only:   data/final_sandy_set.rds, data/d1_corrected.rds
##  Writes only:  data/spatial_structure.rds
##                figures/variograms.png
##                figures/kriged_maps.png
## ============================================================================

suppressWarnings(suppressMessages(library(stats)))
library(maps)
set.seed(20260728)

## ---------------------------------------------------------------- SETTINGS
D   <- Sys.getenv("FDM_ROOT", unset = ".")
FIG <- file.path(D, "figures"); dir.create(FIG, showWarnings = FALSE, recursive = TRUE)

LAG   <- c(0, 2, 5, 8, 12, 17, 25, 35, 50, 70, 100, 140, 190, 250, 320, 400)
MINP  <- 60               # a lag class is fitted only with at least this many pairs
AMAX  <- 400 / sqrt(3)    # no component may range beyond the study area
DAICC <- -2               # the nested model is taken only if it wins by more than this
KN    <- 40               # neighbours entering each kriging system
CELL  <- 0.10             # grid spacing of the maps, degrees
DPI   <- 600
## Both figures carry eight panels. Drawn 12 inches wide and printed at the
## journal's 180 mm they were reduced by a factor of 1.7, which took 12 pt type
## down to about 7 pt on the page. They are now drawn three panels across on a
## 10 inch canvas at 17 pt, so the same reduction lands near 12 pt.
PS    <- 17

PR  <- c(polaris = "POLARIS", rosetta = "ROSETTA 3", solus_rosetta = "SOLUS100 + R3",
         schaap = "Schaap et al.", ssurgo = "gSSURGO", cogtf = "CoGTF")
ORD <- names(PR)
SER <- c("reference", ORD)
NM  <- c(reference = "reference", PR)
## colour, line type and symbol per product are the conventions of
## analysis/16_figures.R, unchanged, so that a reader moving between a main-text
## figure and this one meets one visual language rather than two
COL <- c(reference = "black", polaris = "#E69F00", rosetta = "#0072B2",
         solus_rosetta = "#56B4E9", schaap = "#3A5FCD", ssurgo = "#7F7F7F",
         cogtf = "#009E73")
LTY <- c(reference = 1, polaris = 1, rosetta = 1, solus_rosetta = 2,
         schaap = 4, ssurgo = 3, cogtf = 5)
PCH <- c(reference = 21, polaris = 21, rosetta = 24, solus_rosetta = 25,
         schaap = 23, ssurgo = 22, cogtf = 8)

## ------------------------------------------------------------------- DATA
m <- readRDS(file.path(D, "data/final_sandy_set.rds"))
R <- readRDS(file.path(D, "data/d1_corrected.rds"))
num <- function(x) suppressWarnings(as.numeric(x))

loc <- unique(m[, c("profile_id", "lon", "lat")])
G <- merge(R, loc, by = "profile_id")
G$lon <- num(G$lon); G$lat <- num(G$lat)
G <- G[is.finite(G$lon) & is.finite(G$lat), ]
CL <- setNames(paste0(ORD, ".c"), ORD)
series <- function(s) if (s == "reference") G$obs else G[[CL[s]]]

## great-circle distance in km, adequate over one state
gcd <- function(lo1, la1, lo2, la2) {
  lam <- outer(la1, la2, function(a, b) (a + b) / 2) * pi / 180
  6371 * sqrt((outer(la1, la2, "-") * pi / 180)^2 +
              (cos(lam) * outer(lo1, lo2, "-") * pi / 180)^2)
}
DM <- gcd(G$lon, G$lat, G$lon, G$lat)
UT <- upper.tri(DM)

cat("\n", strrep("=", 78), "\n", sep = "")
cat("SPATIAL STRUCTURE OF THE WATER-RELEASE DEPTH\n")
cat(strrep("=", 78), "\n", sep = "")
cat(sprintf("\n%d profiles, %s pairs, %d closer than 10 km, %d closer than 2 km\n",
            nrow(G), format(sum(UT), big.mark = ","),
            sum(DM[UT] < 10), sum(DM[UT] < 2)))


## ===========================================================================
##  1. EMPIRICAL VARIOGRAMS
## ===========================================================================

vario <- function(z, robust = TRUE) {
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


## ---- is a transformation needed before any of this? ------------------------
## Variogram practice usually asks for a symmetric target, because the classical
## estimator squares differences and a heavy tail then dominates every lag class.
## Tested rather than assumed, and the answer is no: the reference is the one
## series that is already symmetric, and a logarithm makes it worse.
skew <- function(x) { x <- x[is.finite(x)]
  mean((x - mean(x))^3) / mean((x - mean(x))^2)^1.5 }
kurt <- function(x) { x <- x[is.finite(x)]
  mean((x - mean(x))^4) / mean((x - mean(x))^2)^2 - 3 }
DIST <- NULL
for (s in SER) {
  z <- series(s); z <- z[is.finite(z) & z > 0]
  DIST <- rbind(DIST, data.frame(series = NM[[s]], n = length(z),
    skew = skew(z), kurt = kurt(z), sw_p = shapiro.test(z)$p.value,
    skew_log = skew(log(z)), kurt_log = kurt(log(z)),
    sw_log_p = shapiro.test(log(z))$p.value))
}
rownames(DIST) <- NULL
cat("\n", strrep("-", 78), "\n", sep = "")
cat("IS A TRANSFORMATION NEEDED?  D1 on the original and the logarithmic scale\n")
cat(strrep("-", 78), "\n\n", sep = "")
cat(sprintf("  %-15s %5s %8s %9s %10s %9s %9s %10s\n", "series", "n", "skew",
            "kurtosis", "Shapiro p", "skew log", "kurt log", "Shapiro p"))
for (i in seq_len(nrow(DIST))) { z <- DIST[i, ]
  cat(sprintf("  %-15s %5d %+8.2f %+9.2f %10.1e %+9.2f %+9.2f %10.1e\n", z$series,
              z$n, z$skew, z$kurt, z$sw_p, z$skew_log, z$kurt_log, z$sw_log_p)) }
cat("\n  The reference is already near-symmetric and the logarithm makes it worse.\n")
cat("  The products are strongly right-skewed and the logarithm does not repair\n")
cat("  them either. Transforming would damage the only well-behaved series, fail\n")
cat("  on the six others, and put the sills on a scale on which they are no longer\n")
cat("  variances of the quantity under study. The heavy tails are an estimator\n")
cat("  problem and take the estimator solution above.\n")


## ===========================================================================
##  2. MODEL FITTING
## ===========================================================================

gmod <- function(h, p) {            # p = c0, c1, a1 [, c2, a2]
  y <- p[1] + p[2] * (1 - exp(-(h / p[3])^1.5))
  if (length(p) == 5) y <- y + p[4] * (1 - exp(-(h / p[5])^1.5))
  ifelse(h <= 0, 0, y)
}

## Parameters are squared so they stay non-negative, and a2 is built as a1 plus
## something so the long component cannot slide under the short one and swap
## identities. The range is capped at the study area: an essentially flat
## variogram is otherwise fitted by an arbitrarily long range with an
## arbitrarily large partial sill, which is what POLARIS did before the cap.
unpack <- function(q) {
  if (length(q) == 3) c(q[1]^2, q[2]^2, min(q[3]^2, AMAX))
  else c(q[1]^2, q[2]^2, min(q[3]^2, AMAX), q[4]^2, min(q[3]^2 + q[5]^2, AMAX))
}

fit_one <- function(v, nested) {
  v  <- v[is.finite(v$gamma) & v$pairs >= MINP, ]
  w  <- v$pairs / pmax(v$gamma, 1e-8)^2
  ss <- function(q) sum(w * (v$gamma - gmod(v$h, unpack(q)))^2)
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
  p  <- unpack(best$par); n <- nrow(v); np <- length(p)
  wm <- weighted.mean(v$gamma, w)
  list(p = p, nested = nested,
       r2   = 1 - best$value / sum(w * (v$gamma - wm)^2),
       aicc = n * log(best$value / n) + 2*np + 2*np*(np + 1) / max(1, n - np - 1))
}

sill_of   <- function(p) sum(p[c(1, 2, if (length(p) == 5) 4)])
ranges_of <- function(p) sqrt(3) * p[c(3, if (length(p) == 5) 5)]

VG <- NULL; VE <- list()
for (s in SER) {
  vr <- vario(series(s), TRUE); vm <- vario(series(s), FALSE)
  f1 <- fit_one(vr, FALSE); f2 <- fit_one(vr, TRUE)
  f  <- if (f2$aicc - f1$aicc < DAICC) f2 else f1
  rg <- ranges_of(f$p); sl <- sill_of(f$p)
  VE[[s]] <- list(robust = vr, matheron = vm, fit = f, single = f1, nested = f2)
  VG <- rbind(VG, data.frame(
    series = NM[[s]], model = if (f$nested) "nested" else "single",
    nugget = f$p[1], sill = sl, nugget_ratio = f$p[1] / sl,
    range1 = rg[1], range2 = if (length(rg) == 2) rg[2] else NA_real_,
    r2 = f$r2, d_aicc = f2$aicc - f1$aicc))
}
rownames(VG) <- NULL
VG$sill_ratio <- VG$sill / VG$sill[1]

cat("\n", strrep("-", 78), "\n", sep = "")
cat("2. FITTED VARIOGRAMS  single structure against nested, chosen by AICc\n")
cat(strrep("-", 78), "\n\n", sep = "")
cat(sprintf("  %-15s %7s %8s %8s %9s %8s %8s %6s %9s\n", "series", "model",
            "nugget", "sill", "nug/sill", "range 1", "range 2", "R2", "sill/ref"))
for (i in seq_len(nrow(VG))) { z <- VG[i, ]
  cat(sprintf("  %-15s %7s %8.2f %8.2f %9.2f %7.0fkm %8s %6.2f %9.3f\n",
              z$series, z$model, z$nugget, z$sill, z$nugget_ratio, z$range1,
              ifelse(is.na(z$range2), "-", sprintf("%.0fkm", z$range2)),
              z$r2, z$sill_ratio)) }
cat(sprintf("\n  The nested form is selected for %d of the seven series: %s.\n",
            sum(VG$model == "nested"), paste(VG$series[VG$model == "nested"], collapse = ", ")))
cat("  The reference and the in-domain benchmark both resolve a short component\n")
cat("  near 17 km and a long one near 370 km; SOLUS100 with ROSETTA 3 nests at 9\n")
cat("  and 313 km in a sill that is 1.0% of the reference, which is structure\n")
cat("  without magnitude. The other four under test have nothing to nest.\n")
cat(sprintf("\n  Fitted with one structure the reference reads as %.0f%% nugget; fitted with\n",
            100 * VE$reference$single$p[1] / sill_of(VE$reference$single$p)))
cat(sprintf("  two it is %.0f%%. A %s of what the single structure called nugget is a\n",
            100 * VG$nugget_ratio[1],
            {f <- (VE$reference$single$p[1] - VG$nugget[1]) / VE$reference$single$p[1]
             if (f > 0.4) "half" else if (f > 0.28) "third" else
             if (f > 0.22) "quarter" else if (f > 0.18) "fifth" else
             if (f > 0.155) "sixth" else "seventh"}))
cat("  component with a range near 17 km, so the single-structure fit overstates\n")
cat("  how unstructured the reference is.\n")


## ===========================================================================
##  3. ORDINARY KRIGING
## ===========================================================================

fl  <- map("state", "florida", plot = FALSE, fill = TRUE)
gx  <- seq(-87.7, -79.9, by = CELL)
gy  <- seq( 24.4,  31.1, by = CELL)
GRD <- expand.grid(lon = gx, lat = gy)
GRD <- GRD[grepl("^florida", map.where("state", GRD$lon, GRD$lat)), ]
cat(sprintf("\n  kriging grid %.2f degrees, %d cells on land, %d neighbours per system\n",
            CELL, nrow(GRD), KN))

krige <- function(z, p) {
  keep <- is.finite(z)
  x <- G$lon[keep]; y <- G$lat[keep]; v <- z[keep]
  DD <- gcd(x, y, x, y)
  d0 <- gcd(GRD$lon, GRD$lat, x, y)
  pred <- numeric(nrow(GRD)); sdev <- numeric(nrow(GRD))
  for (i in seq_len(nrow(GRD))) {
    nb  <- order(d0[i, ])[seq_len(min(KN, length(v)))]
    k   <- length(nb)
    A   <- matrix(1, k + 1, k + 1); A[k + 1, k + 1] <- 0
    A[1:k, 1:k] <- gmod(DD[nb, nb], p)
    b   <- c(gmod(d0[i, nb], p), 1)
    sol <- tryCatch(solve(A, b), error = function(e) NULL)
    if (is.null(sol)) { pred[i] <- mean(v[nb]); sdev[i] <- NA_real_; next }
    lam <- sol[1:k]
    pred[i] <- sum(lam * v[nb])
    sdev[i] <- sqrt(max(0, sum(lam * gmod(d0[i, nb], p)) + sol[k + 1]))
  }
  list(pred = pred, sd = sdev)
}

KR <- list()
for (s in SER) KR[[s]] <- krige(series(s), VE[[s]]$fit$p)

MAP <- data.frame(
  series   = unname(NM[SER]),
  n_loc    = vapply(SER, function(s) sum(is.finite(series(s))), 0),
  map_min  = vapply(SER, function(s) min(KR[[s]]$pred), 0),
  map_max  = vapply(SER, function(s) max(KR[[s]]$pred), 0),
  map_sd   = vapply(SER, function(s) sd(KR[[s]]$pred), 0),
  krige_sd = vapply(SER, function(s) mean(KR[[s]]$sd, na.rm = TRUE), 0),
  map_r    = vapply(SER, function(s) cor(KR[[s]]$pred, KR$reference$pred), 0),
  map_rho  = vapply(SER, function(s)
               cor(KR[[s]]$pred, KR$reference$pred, method = "spearman"), 0))
MAP$map_sd_ratio <- MAP$map_sd / MAP$map_sd[1]
rownames(MAP) <- NULL

cat("\n", strrep("-", 78), "\n", sep = "")
cat("3. WHAT THE KRIGED MAPS CARRY\n")
cat(strrep("-", 78), "\n\n", sep = "")
cat(sprintf("  %-15s %7s %8s %8s %8s %10s %9s %9s %8s\n", "series", "n loc",
            "map min", "map max", "map SD", "kriging SD", "SD / ref", "r vs ref", "rho"))
for (i in seq_len(nrow(MAP))) { z <- MAP[i, ]
  cat(sprintf("  %-15s %7.0f %8.1f %8.1f %8.2f %10.2f %9.3f %+9.3f %+8.3f\n", z$series,
              z$n_loc, z$map_min, z$map_max, z$map_sd, z$krige_sd, z$map_sd_ratio,
              z$map_r, z$map_rho)) }
cat("\n  The location counts differ by design: each series is kriged where it is\n")
cat("  defined, so coverage and skill are not separated in these panels. The\n")
cat("  comparison a reader should trust is the correlation, which is taken\n")
cat("  between kriged surfaces on one common grid.\n")
cat("\n  Read the correlation before the spread. Every product under test gives a\n")
cat("  map that disagrees with the reference map, and gSSURGO does so while\n")
cat(sprintf("  carrying %.0f%% of its variation: it varies in the wrong places, which is\n",
            100 * MAP$map_sd_ratio[6]))
cat("  worse than a flat map for anyone choosing between two fields. Only the\n")
cat(sprintf("  in-domain benchmark agrees, at %+.2f.\n", MAP$map_r[7]))

saveRDS(list(variogram = VG, empirical = VE, kriged = KR, grid = GRD, maps = MAP,
             distribution = DIST,
             lags = LAG, neighbours = KN, cell = CELL, min_pairs = MINP),
        file.path(D, "data/spatial_structure.rds"))
cat("\nwritten: data/spatial_structure.rds\n")


## ===========================================================================
##  4. FIGURES
## ===========================================================================

if (!interactive()) pdf(file.path(tempdir(), "screen.pdf"), width = 10, height = 10.4)
hh <- seq(0.5, max(LAG), length.out = 500)

## ---- the variograms: shared axis once, free axes seven times ---------------
for (target in c("screen", "file")) {
  if (target == "file")
    png(file.path(FIG, "variograms.png"), width = 10, height = 10.4, units = "in",
        res = DPI, pointsize = PS, family = "Helvetica", bg = "white")
  par(mfrow = c(3, 3), mar = c(3.6, 4.2, 3.6, 0.9), oma = c(3.4, 1.2, 3.6, 0.5),
      mgp = c(2.4, 0.6, 0), tcl = -0.3, las = 1)

  ymax <- max(vapply(SER, function(s) sill_of(VE[[s]]$fit$p), 0)) * 1.08
  plot(NA, xlim = c(0, max(LAG)), ylim = c(0, ymax), xlab = "lag distance, km",
       ylab = expression(gamma(h)*","~cm^2), cex.axis = 1.0, cex.lab = 1.05)
  grid(col = "grey92", lty = 1)
  for (s in SER)
    lines(hh, gmod(hh, VE[[s]]$fit$p), col = COL[[s]], lty = LTY[[s]],
          lwd = if (s == "reference") 3.2 else 1.9)
  mtext("(a) fitted models, shared axis", 3, line = 1.85, adj = 0, font = 2, cex = 0.95)
  legend("right", bty = "n", cex = 0.76, lwd = c(3.2, rep(1.9, 6)),
         lty = LTY[SER], col = COL[SER], legend = unname(NM[SER]))

  for (s in SER) {
    i <- which(SER == s)
    v <- VE[[s]]$robust; v <- v[v$pairs >= MINP, ]
    p <- VE[[s]]$fit$p; sl <- sill_of(p); rg <- ranges_of(p)
    plot(NA, xlim = c(0, max(LAG)), ylim = c(0, max(c(v$gamma, sl)) * 1.14),
         xlab = "lag distance, km", ylab = expression(gamma(h)*","~cm^2),
         cex.axis = 1.0, cex.lab = 1.05)
    grid(col = "grey92", lty = 1)
    abline(h = sl,   col = COL[[s]], lty = 3, lwd = 1.1)
    abline(h = p[1], col = COL[[s]], lty = 2, lwd = 1.0)
    for (rr in rg) abline(v = rr, col = "grey55", lty = 4, lwd = 1.0)
    lines(hh, gmod(hh, p), col = COL[[s]], lwd = 2.4, lty = LTY[[s]])
    points(v$h, v$gamma, pch = PCH[[s]], bg = "white", col = COL[[s]],
           cex = 1.05, lwd = 1.3)
    mtext(sprintf("(%s) %s", letters[i + 1], NM[[s]]), 3, line = 1.75,
          adj = 0, font = 2, cex = 0.92)
    mtext(sprintf("nugget %.2f, sill %.2f", p[1], sl),
          3, line = 0.95, adj = 0, cex = 0.62, col = "grey25")
    mtext(if (length(rg) == 2) sprintf("%s, ranges %.0f and %.0f km", VG$model[i], rg[1], rg[2])
          else sprintf("%s, range %.0f km", VG$model[i], rg[1]),
          3, line = 0.20, adj = 0, cex = 0.62, col = "grey25")
  }
  ## the ninth slot carries what would otherwise run off the foot of the figure
  plot.new()
  legend("center", bty = "n", cex = 0.85, adj = 0,
         legend = c("Panel (a) shares one axis, so the",
                    "sills can be compared. Every other",
                    "panel has its own, so the nugget",
                    "and the ranges can be read.",
                    "",
                    "Dashed line the nugget.",
                    "Dotted line the sill.",
                    "Vertical lines the ranges."))
  mtext("Semi-variograms of the water-release depth", 3, outer = TRUE,
        line = 1.0, font = 2, cex = 1.15)
  if (target == "file") dev.off()
}

## ---- the kriged maps -------------------------------------------------------
ASP <- 1 / cos(27.5 * pi / 180)
BRK <- seq(10, 45, length.out = 9)
KEY <- colorRampPalette(c("#08306B", "#4292C6", "#F7F7F7", "#EF8A62", "#67001F"))(length(BRK) - 1)

for (target in c("screen", "file")) {
  if (target == "file")
    png(file.path(FIG, "kriged_maps.png"), width = 10, height = 10.8, units = "in",
        res = DPI, pointsize = PS, family = "Helvetica", bg = "white")
  par(mfrow = c(3, 3), mar = c(1.9, 2.1, 3.6, 0.5), oma = c(5.5, 0.8, 3.6, 0.8),
      xaxs = "i", yaxs = "i")

  ## A map carries coordinates, a scale and a north arrow (journal requirement,
  ## and Figure 1 already does). Coordinates on every panel; the scale bar and
  ## the arrow once, on the reference panel, in the water off the south-west and
  ## north-east corners of the extent so they cover no land.
  lon_at <- seq(-87, -81, 2); lat_at <- seq(25, 31, 2)
  for (s in SER) {
    i <- which(SER == s)
    plot(NA, xlim = range(gx), ylim = range(gy), xlab = "", ylab = "",
         axes = FALSE, asp = ASP)
    axis(1, at = lon_at, labels = paste0(abs(lon_at), "\u00b0W"), lwd = 0,
         lwd.ticks = 0.8, cex.axis = 0.62, mgp = c(0, 0.35, 0), tck = -0.02)
    axis(2, at = lat_at, labels = paste0(lat_at, "\u00b0N"), lwd = 0,
         lwd.ticks = 0.8, cex.axis = 0.62, mgp = c(0, 0.45, 0), tck = -0.02, las = 1)
    rect(min(gx), min(gy), max(gx), max(gy), col = "#F4F8FB", border = NA)
    polygon(fl$x, fl$y, col = "white", border = NA)
    kk <- pmax(1, pmin(length(KEY),
                findInterval(KR[[s]]$pred, BRK, rightmost.closed = TRUE)))
    rect(GRD$lon - CELL/2, GRD$lat - CELL/2, GRD$lon + CELL/2, GRD$lat + CELL/2,
         col = KEY[kk], border = NA)
    polygon(fl$x, fl$y, border = "grey30", lwd = 1.0)
    if (s == "reference") {
      dx <- 150 / (111.320 * cos(27.5 * pi / 180))   # 150 km in degrees of longitude
      x0 <- min(gx) + 0.35; y0 <- min(gy) + 0.55
      segments(x0, y0, x0 + dx, y0, lwd = 2.2)
      segments(c(x0, x0 + dx), y0 - 0.12, c(x0, x0 + dx), y0 + 0.12, lwd = 2.2)
      text(x0 + dx / 2, y0 + 0.38, "150 km", cex = 0.72)
      xn <- max(gx) - 0.45; yn <- max(gy) - 1.55
      arrows(xn, yn, xn, yn + 0.8, length = 0.07, lwd = 1.9)
      text(xn, yn + 1.12, "N", cex = 0.9, font = 2)
    }
    box(lwd = if (s == "reference") 2.6 else 1.0,
        col = if (s == "reference") "black" else "grey40")
    mtext(sprintf("(%s) %s", letters[i], NM[[s]]), 3, line = 1.85,
          adj = 0, font = 2, cex = 0.98)
    mtext(if (s == "reference") sprintf("map SD %.2f cm", MAP$map_sd[1])
          else sprintf("map SD %.2f cm, %.0f%% of ref.",
                       MAP$map_sd[i], 100 * MAP$map_sd_ratio[i]),
          3, line = 0.95, adj = 0, cex = 0.68, col = "grey25")
    mtext(if (s == "reference")
            sprintf("nugget %.0f%% of sill", 100 * VG$nugget_ratio[1])
          else sprintf("r with reference %+.2f", MAP$map_r[i]),
          3, line = 0.20, adj = 0, cex = 0.68,
          col = if (s != "reference" && MAP$map_r[i] < 0) "#8B1A1A" else "grey25")
  }

  par(mar = c(0.5, 0.5, 3.6, 0.5))   # the note panel keeps the pre-axis margins
  plot.new()
  legend("center", bty = "n", cex = 0.85, adj = 0,
         legend = c(
           "Each map is kriged on its own",
           sprintf("variogram, from the %d to %d", min(MAP$n_loc), max(MAP$n_loc)),
           "locations where that series is",
           "defined, on one colour scale.",
           "",
           "Read the correlation before the",
           "spread: kriging shrinks toward the",
           "local mean in proportion to the",
           "nugget, so spread alone rewards a",
           "small nugget, not a useful map.",
           "",
           sprintf("gSSURGO carries %.0f%% of the", 100 * MAP$map_sd_ratio[6]),
           sprintf("reference variation at r = %+.2f.", MAP$map_r[6]),
           "It varies in the wrong places."))

  par(mfrow = c(1, 1), oma = c(0, 0, 0, 0), mar = c(0, 0, 0, 0), fig = c(0, 1, 0, 1))
  par(new = TRUE)
  plot(NA, xlim = c(0, 1), ylim = c(0, 1), axes = FALSE, xlab = "", ylab = "")
  kx <- seq(0.30, 0.70, length.out = length(BRK))
  rect(kx[-length(kx)], 0.050, kx[-1], 0.074, col = KEY, border = "white", lwd = 0.5)
  rect(min(kx), 0.050, max(kx), 0.074, border = "grey35", lwd = 0.6)
  text(kx, 0.030, sprintf("%.0f", BRK), cex = 0.92)
  text(0.5, 0.098, expression("ordinary kriging estimate of "*D[1]*", cm"), cex = 1.0)
  mtext("Ordinary kriging of the release depth", 3, line = -2.0, cex = 1.15, font = 2)
  if (target == "file") dev.off()
}
if (!interactive()) invisible(dev.off())

unlink(file.path(FIG, outer(c("variograms", "kriged_maps"), c(".eps", ".tif"), paste0)))
cat("written: figures/variograms.png\n")
cat("written: figures/kriged_maps.png\n\n")
