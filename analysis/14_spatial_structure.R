## ============================================================================
##  THE SPATIAL STRUCTURE OF THE WATER-RELEASE DEPTH
##
##  One script, three steps, in order:
##
##    1  EMPIRICAL VARIOGRAMS   robust and classical, on uneven lag classes
##    2  MODEL FITTING          single structure against nested, chosen by AICc
##    3  ONE FIGURE             the variograms
##
##  Until 23 October 2026 there was a fourth step: each series was kriged onto a
##  0.1 degree grid of the whole state and the maps were drawn as Figure 7, with
##  the correlation between each kriged map and the kriged reference map printed
##  beneath it. The co-author's review removed it, for three reasons that hold:
##  those correlations carried no statement of their uncertainty; two of the
##  maps were close to one colour; and the grid covered south Florida, where few
##  profiles were measured, so much of every map there was interpolation rather
##  than information. What the maps were standing in for, whether a map can
##  place variation correctly at a profile it has not seen, is now tested at the
##  measured profiles themselves by the cross-validated kriging of
##  analysis/22_out_of_sample_benchmarks.R. The variogram code that both scripts
##  need moved to analysis/_shared.R on the same day.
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
##  with gamma(0) = 0. The range reported for a component is sqrt(3) a, following
##  Nasta et al. (2021). For this exponent that is the lag at which the component
##  reaches 90% of its partial sill, not the 95% that defines a practical range,
##  which is 3^(2/3) a; the manuscript states which it reports.
##
##  The nested form matters. Fitted with one structure the reference reads as
##  48% nugget; fitted with two it is 38%, because a seventh of what the single
##  structure called nugget is a real component with a range near 17 km. The
##  figures printed below are computed, not copied from this header, which said
##  74% and a half until 14 October 2026.
##
##  Reads only:   data/final_sandy_set.rds, data/d1_corrected.rds
##  Writes only:  data/spatial_structure.rds
##                figures/variograms.png
## ============================================================================

suppressWarnings(suppressMessages(library(stats)))
set.seed(20260728)

## ---------------------------------------------------------------- SETTINGS
D   <- Sys.getenv("FDM_ROOT", unset = ".")
FIG <- file.path(D, "figures"); dir.create(FIG, showWarnings = FALSE, recursive = TRUE)

source(file.path(D, "analysis/_shared.R"))
LAG   <- FDM_LAG
MINP  <- FDM_MINP
DPI   <- 600
## The figure carries eight panels. Drawn 12 inches wide and printed at the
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

DM <- fdm_gcd(G$lon, G$lat, G$lon, G$lat)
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

vario <- function(z, robust = TRUE) fdm_vario(z, DM, robust)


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

gmod <- fdm_gmod

sill_of   <- function(p) sum(p[c(1, 2, if (length(p) == 5) 4)])
ranges_of <- function(p) sqrt(3) * p[c(3, if (length(p) == 5) 5)]

VG <- NULL; VE <- list()
for (s in SER) {
  vr <- vario(series(s), TRUE); vm <- vario(series(s), FALSE)
  fv <- fdm_fit_variogram(vr); f1 <- fv$single; f2 <- fv$nested; f <- fv$fit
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
cat("  without magnitude. POLARIS, ROSETTA 3, Schaap et al. and gSSURGO are each\n")
cat("  fitted by a single structure: they have nothing to nest.\n")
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


saveRDS(list(variogram = VG, empirical = VE, distribution = DIST,
             lags = LAG, min_pairs = MINP),
        file.path(D, "data/spatial_structure.rds"))
cat("\nwritten: data/spatial_structure.rds\n")


## ===========================================================================
##  3. THE FIGURE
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
  ## the key sits in the ninth slot, so it hides none of the sill plateaus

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
          else sprintf("%s, range %.0f km%s", VG$model[i], rg[1], if (rg[1] >= 400 - 1e-6) " (bound)" else ""),
          3, line = 0.20, adj = 0, cex = 0.62, col = "grey25")
  }
  ## the ninth slot carries what would otherwise run off the foot of the figure
  ## the ninth slot holds the key of panel (a) above a short note; its margins
  ## are released so that both fit without overlapping
  op9 <- par(mar = c(0.2, 0.5, 0.5, 0.2))
  plot.new()
  legend("top", bty = "n", cex = 0.8, lwd = c(3.2, rep(1.9, 6)), seg.len = 2.2,
         lty = LTY[SER], col = COL[SER], legend = unname(NM[SER]), y.intersp = 0.95)
  legend("bottom", bty = "n", cex = 0.72, adj = 0, y.intersp = 0.95,
         legend = c("(a) shares one axis, so the sills",
                    "compare; the other panels have",
                    "their own, for nugget and ranges.",
                    "Dashed line the nugget, dotted the",
                    "sill, vertical lines the ranges."))
  par(op9)
  mtext("Semi-variograms of the water-release depth", 3, outer = TRUE,
        line = 1.0, font = 2, cex = 1.15)
  if (target == "file") dev.off()
}

if (!interactive()) invisible(dev.off())

## the kriged maps were Figure 7 until 23 October 2026; a stale copy must not
## survive in figures/ to be mistaken for a current one
unlink(file.path(FIG, outer(c("variograms", "kriged_maps"), c(".eps", ".tif"), paste0)))
unlink(file.path(FIG, "kriged_maps.png"))
cat("written: figures/variograms.png\n\n")
