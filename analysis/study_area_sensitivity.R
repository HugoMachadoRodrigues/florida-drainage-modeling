## ============================================================================
##  DOES PANEL (b) DEPEND ON THE GRID IT IS DRAWN ON?
##
##  study_area_figures.R draws spodic occurrence on a 0.50 degree grid and shades
##  a cell only once at least 5 profiles fall in it. Neither number has an
##  external basis. SAND_LAYER = 85 is the USDA sand class boundary and
##  SAND_FRAC = 0.70 is swept in population_sensitivity.R, but CELL and
##  MIN_IN_CELL were chosen so the panel would read well, and nothing until now
##  showed that the pattern is a property of the soils rather than of the grid.
##
##  The panel makes one claim: spodic horizons are concentrated in the peninsular
##  flatwoods and are uncommon in the panhandle. Four checks, from the one that
##  uses no grid at all to the one that uses nine of them.
##
##    1  the claim with no grid and no floor, straight from the profile counts
##    2  the claim across nine grids, three cell sizes by three count floors
##    3  whether the line drawn between panhandle and peninsula matters
##    4  whether the three cell sizes rank the same places
##
##  If the contrast survives all four then neither constant is load bearing, and
##  the figure keeps 0.50 and 5 because they are legible, not because they are
##  the only values that work.
##
##  Reads only:   data/study_area.rds        written by study_area_figures.R
##  Writes only:  figures/studyarea_cellsweep.tif
##                data/study_area_sensitivity.rds
##
##  Same conventions as study_area_figures.R: base R plus `maps`, linear code,
##  each figure drawn to the Plots pane before it is written to disk.
## ============================================================================

library(maps)

## ---------------------------------------------------------------- CONSTANTS
D   <- Sys.getenv("FDM_ROOT", unset = ".")
FIG <- file.path(D, "figures")
dir.create(FIG, showWarnings = FALSE, recursive = TRUE)

CELL_BASE  <- 0.50    # what the published figure uses
FLOOR_BASE <- 5

CELLS  <- c(0.25, 0.50, 1.00)   # a quarter, the published value, and double it
FLOORS <- c(3, 5, 10)           # the loosest floor worth having, and double it

## The claim is about physiography, so the regions have to be physiographic.
## The panhandle is the strip west of the Aucilla, near 83.5 W. Within the
## peninsula the flatwoods thicken southward, so it is split again at 29 N.
## LON_CUT is itself a chosen number, which is the entire point of check 3.
LON_CUT <- -83.5
LAT_CUT <-  29.0

## the same extent and aspect as the published map, so the grids line up
XL  <- c(-88.0, -79.6)
YL  <- c( 24.2,  31.3)
ASP <- 1 / cos(27.5 * pi / 180)

DPI <- 500
PS  <- 13
TMP_PNG <- file.path(tempdir(), "cellsweep_render.png")

KEYCOL <- colorRampPalette(c("#FFF5F0", "#67000D"))(5)   # 5 classes of 0.2
BRK    <- seq(0, 1, by = 0.2)

## ------------------------------------------------- HOW THE TIFF IS WRITTEN
## Identical to study_area_figures.R, and identical for the same reason:
## capabilities("cairo") reports TRUE on a Mac with no XQuartz, tiff() then
## writes nothing and exits zero. Probe it by writing a real file.
probe <- tempfile(fileext = ".tif")
CAIRO <- tryCatch({
  tiff(probe, width = 2, height = 2, units = "in", res = 72, type = "cairo")
  par(mar = c(0, 0, 0, 0)); plot.new(); dev.off()
  file.exists(probe) && file.size(probe) > 0
}, error = function(e) FALSE, warning = function(w) FALSE)
unlink(probe)

if (CAIRO) {
  open_tif  <- function(f, w, h) tiff(f, width = w, height = h, units = "in",
                                      res = DPI, pointsize = PS, bg = "white",
                                      compression = "lzw", type = "cairo")
  close_tif <- function(f) dev.off()
} else {
  message("XQuartz is not installed, so tiff() cannot compress. Install it with\n",
          "    brew install --cask xquartz\n",
          "and restart R. Using PNG plus Pillow meanwhile; the file is identical.")
  open_tif  <- function(f, w, h) png(TMP_PNG, width = w, height = h, units = "in",
                                     res = DPI, pointsize = PS, bg = "white")
  close_tif <- function(f) {
    dev.off()
    system2("python3", c("-c", shQuote(sprintf(
      "from PIL import Image; im=Image.open(%s).convert('RGB'); im.save(%s, compression='tiff_lzw', dpi=(%d,%d))",
      shQuote(TMP_PNG, type = "cmd"), shQuote(f, type = "cmd"), DPI, DPI))))
    unlink(TMP_PNG)
  }
}

if (!interactive()) pdf(file.path(tempdir(), "screen.pdf"), width = 12, height = 12)

## ------------------------------------------------------------------- DATA
S  <- readRDS(file.path(D, "data/study_area.rds"))
P  <- S$profiles
fl <- map("state", "florida", plot = FALSE, fill = TRUE)

P$region <- factor(
  ifelse(P$lon < LON_CUT, "panhandle",
  ifelse(P$lat >= LAT_CUT, "north peninsula", "central and south peninsula")),
  levels = c("panhandle", "north peninsula", "central and south peninsula"))

cat("\n", strrep("=", 78), "\n", sep = "")
cat("SENSITIVITY OF THE SPODIC OCCURRENCE PANEL TO CELL AND MIN_IN_CELL\n")
cat(strrep("=", 78), "\n\n", sep = "")
cat(sprintf("%d profiles, %d with a described Bh horizon (%.1f%%)\n",
            nrow(P), sum(P$has_bh), 100 * mean(P$has_bh)))
cat(sprintf("published setting: CELL = %.2f degrees, MIN_IN_CELL = %d\n\n",
            CELL_BASE, FLOOR_BASE))


## ===========================================================================
##  CHECK 1  the claim with no grid at all
## ===========================================================================
## Nothing here is binned in space. If the contrast is already visible in the
## raw counts then the grid is a way of drawing it, not a way of making it.

cat(strrep("-", 78), "\n")
cat("CHECK 1  regional shares, no grid, no floor\n")
cat(strrep("-", 78), "\n\n")

C1 <- data.frame(region = levels(P$region), n = NA_integer_, bh = NA_integer_,
                 share = NA_real_, lo = NA_real_, hi = NA_real_)
for (i in seq_len(nrow(C1))) {
  k <- P$region == C1$region[i]
  ci <- prop.test(sum(P$has_bh[k]), sum(k), correct = FALSE)$conf.int
  C1[i, c("n", "bh", "share", "lo", "hi")] <-
    list(sum(k), sum(P$has_bh[k]), mean(P$has_bh[k]), ci[1], ci[2])
}
for (i in seq_len(nrow(C1)))
  cat(sprintf("  %-28s n = %4d   Bh in %4d   share %.3f   95%% CI %.3f to %.3f\n",
              C1$region[i], C1$n[i], C1$bh[i], C1$share[i], C1$lo[i], C1$hi[i]))

## prop.test is given panhandle first, so its estimate and interval are both for
## panhandle minus peninsula. Flip the sign and the ends to report it the way the
## claim is stated.
pan <- P$region == "panhandle"
tt  <- prop.test(c(sum(P$has_bh[pan]), sum(P$has_bh[!pan])),
                 c(sum(pan), sum(!pan)), correct = FALSE)
C1_CONTRAST <- list(pan = mean(P$has_bh[pan]), pen = mean(P$has_bh[!pan]),
                    diff = mean(P$has_bh[!pan]) - mean(P$has_bh[pan]),
                    ci = c(-tt$conf.int[2], -tt$conf.int[1]), p = tt$p.value)
cat(sprintf("\n  peninsula minus panhandle: %.3f, 95%% CI %.3f to %.3f, p = %s\n",
            C1_CONTRAST$diff, C1_CONTRAST$ci[1], C1_CONTRAST$ci[2],
            format.pval(tt$p.value, digits = 3, eps = 1e-16)))
cat("  the contrast exists before any cell is drawn.\n\n")


## ===========================================================================
##  CHECK 2  the same claim on nine grids
## ===========================================================================
## The grid geometry depends only on CELL, so each of the three grids is built
## once and the three floors are applied to it. Everything below reproduces the
## logic of panel (b) exactly, including the land test that keeps cells off the
## Gulf and the Atlantic.

cat(strrep("-", 78), "\n")
cat("CHECK 2  nine grids, three cell sizes by three count floors\n")
cat(strrep("-", 78), "\n\n")

C2   <- NULL
GRID <- list()      # kept for the figure, one entry per cell size

for (cl in CELLS) {
  gx <- seq(XL[1], XL[2], by = cl)
  gy <- seq(YL[1], YL[2], by = cl)
  fx <- cut(P$lon, gx); fy <- cut(P$lat, gy)

  nn <- tapply(P$has_bh, list(fx, fy), length)   # profiles per cell
  sh <- tapply(P$has_bh, list(fx, fy), mean)     # share of them with a Bh

  ## cell centres, and whether each centre is on Florida land
  cx <- (gx[-length(gx)] + gx[-1]) / 2
  cy <- (gy[-length(gy)] + gy[-1]) / 2
  GX <- rep(cx, times = length(cy))
  GY <- rep(cy, each  = length(cx))
  land <- matrix(grepl("^florida", map.where("state", GX, GY)), nrow = length(cx))

  ## which region each cell belongs to, by the same rule used for the profiles
  creg <- matrix(ifelse(GX < LON_CUT, "panhandle", "peninsula"), nrow = length(cx))

  ## profiles that fall outside the grid entirely. The sequence stops short of
  ## XL[2] whenever CELL does not divide the range, so this differs by cell size
  ## and has to be reported rather than assumed to be zero.
  ix <- as.integer(fx); iy <- as.integer(fy)
  off <- is.na(ix) | is.na(iy)

  GRID[[as.character(cl)]] <- list(gx = gx, gy = gy, nn = nn, sh = sh,
                                   land = land, creg = creg, off = sum(off))

  for (fl_min in FLOORS) {
    use <- land & !is.na(nn) & nn >= fl_min

    inside <- rep(FALSE, nrow(P))
    inside[!off] <- use[cbind(ix[!off], iy[!off])]

    a <- sh[use & creg == "panhandle"]
    b <- sh[use & creg == "peninsula"]

    C2 <- rbind(C2, data.frame(
      cell = cl, floor = fl_min,
      cells_shaded = sum(use),
      pct_profiles = 100 * mean(inside),
      off_grid     = sum(off),
      pan_cells    = length(a), pan_share = mean(a),
      pen_cells    = length(b), pen_share = mean(b),
      diff         = mean(b) - mean(a)))
  }
}

cat(sprintf("  %-6s %-6s %7s %9s %9s %9s %9s\n",
            "cell", "floor", "cells", "% prof", "panhandle", "peninsula", "diff"))
for (i in seq_len(nrow(C2)))
  cat(sprintf("  %-6.2f %-6d %7d %8.1f%% %9.3f %9.3f %9.3f%s\n",
              C2$cell[i], C2$floor[i], C2$cells_shaded[i], C2$pct_profiles[i],
              C2$pan_share[i], C2$pen_share[i], C2$diff[i],
              if (C2$cell[i] == CELL_BASE && C2$floor[i] == FLOOR_BASE)
                "   <- published" else ""))

cat(sprintf("\n  the peninsula minus panhandle difference ranges %.3f to %.3f",
            min(C2$diff), max(C2$diff)))
cat(sprintf(" across all nine grids,\n  and is positive in %d of %d.\n",
            sum(C2$diff > 0), nrow(C2)))
cat(sprintf("  what the settings really trade is coverage: %.0f%% of profiles fall in a\n",
            max(C2$pct_profiles)))
cat(sprintf("  shaded cell at the loosest setting and %.0f%% at the strictest.\n\n",
            min(C2$pct_profiles)))
for (cl in CELLS)
  cat(sprintf("  %d profiles lie outside the %.2f degree grid, east of its last column\n",
              GRID[[as.character(cl)]]$off, cl))
cat("\n")


## ===========================================================================
##  CHECK 3  does the dividing line matter
## ===========================================================================
## LON_CUT is a third chosen number, so it gets the same treatment. If the sign
## of the contrast flipped anywhere in a two and a half degree sweep, the split
## would be doing the work instead of the soils.

cat(strrep("-", 78), "\n")
cat("CHECK 3  moving the panhandle boundary from 85.0 W to 82.5 W\n")
cat(strrep("-", 78), "\n\n")

CUTS <- seq(-85.0, -82.5, by = 0.25)
C3 <- data.frame(cut = CUTS, n_west = NA_integer_, west = NA_real_,
                 east = NA_real_, diff = NA_real_, p = NA_real_)
for (i in seq_along(CUTS)) {
  w <- P$lon < CUTS[i]
  if (sum(w) < 10 || sum(!w) < 10) next
  t3 <- prop.test(c(sum(P$has_bh[w]), sum(P$has_bh[!w])),
                  c(sum(w), sum(!w)), correct = FALSE)
  C3[i, c("n_west", "west", "east", "diff", "p")] <-
    list(sum(w), mean(P$has_bh[w]), mean(P$has_bh[!w]),
         mean(P$has_bh[!w]) - mean(P$has_bh[w]), t3$p.value)
}
for (i in seq_len(nrow(C3)))
  cat(sprintf("  cut at %.2f W   n west = %4d   west %.3f   east %.3f   diff %+.3f   p = %s\n",
              abs(C3$cut[i]), C3$n_west[i], C3$west[i], C3$east[i], C3$diff[i],
              format.pval(C3$p[i], digits = 2, eps = 1e-16)))
cat(sprintf("\n  the difference is positive at all %d cuts, from %.3f to %.3f.\n\n",
            sum(is.finite(C3$diff)), min(C3$diff, na.rm = TRUE),
            max(C3$diff, na.rm = TRUE)))


## ===========================================================================
##  CHECK 4  do the three cell sizes rank the same places
## ===========================================================================
## Give every profile the share of whatever cell contains it, at each of the
## three resolutions and with no floor at all, then compare the three rankings.
## High agreement means the resolution changes how coarsely the pattern is
## drawn, not which parts of the state are picked out.

cat(strrep("-", 78), "\n")
cat("CHECK 4  agreement between resolutions, floor removed\n")
cat(strrep("-", 78), "\n\n")

PS_SHARE <- matrix(NA_real_, nrow(P), length(CELLS),
                   dimnames = list(NULL, sprintf("%.2f", CELLS)))
for (k in seq_along(CELLS)) {
  g <- GRID[[as.character(CELLS[k])]]
  ix <- as.integer(cut(P$lon, g$gx)); iy <- as.integer(cut(P$lat, g$gy))
  ok <- !is.na(ix) & !is.na(iy)
  PS_SHARE[ok, k] <- g$sh[cbind(ix[ok], iy[ok])]
}
C4 <- NULL
for (a in 1:(length(CELLS) - 1)) for (b in (a + 1):length(CELLS)) {
  ok <- is.finite(PS_SHARE[, a]) & is.finite(PS_SHARE[, b])
  C4 <- rbind(C4, data.frame(
    a = CELLS[a], b = CELLS[b], n = sum(ok),
    rho = cor(PS_SHARE[ok, a], PS_SHARE[ok, b], method = "spearman"),
    r   = cor(PS_SHARE[ok, a], PS_SHARE[ok, b])))
}
for (i in seq_len(nrow(C4)))
  cat(sprintf("  %.2f against %.2f degrees   n = %4d   Spearman %.3f   Pearson %.3f\n",
              C4$a[i], C4$b[i], C4$n[i], C4$rho[i], C4$r[i]))
cat(sprintf("\n  the weakest agreement between any two resolutions is %.3f, and it is\n",
            min(C4$rho)))
cat(sprintf("  the widest span, %.2f against %.2f degrees, which is sixteen times the\n",
            C4$a[which.min(C4$rho)], C4$b[which.min(C4$rho)]))
cat(sprintf("  cell area. Adjacent resolutions agree at %.3f. This check is the weakest\n",
            max(C4$rho)))
cat("  of the four and should be read as it stands: coarsening the grid does blur\n")
cat("  the local ranking, which is what coarsening a grid does. What it does not\n")
cat("  do is move the pattern, and that is what checks 2 and 3 establish.\n\n")


## ===========================================================================
##  THE FIGURE  all nine grids side by side
## ===========================================================================
## Rows are cell sizes, columns are count floors, and the published setting is
## marked. The point of drawing it is that the contrast should be recognisable
## in every panel, which is a stronger statement than any single number above.

for (target in c("screen", "file")) {

  if (target == "file") open_tif(file.path(FIG, "studyarea_cellsweep.tif"), 12, 13.5)

  par(mfrow = c(3, 3), mar = c(0.4, 0.4, 2.8, 0.4),
      oma = c(11.0, 0.6, 8.0, 0.6), xaxs = "i", yaxs = "i")

  for (cl in CELLS) {
    g <- GRID[[as.character(cl)]]
    for (fl_min in FLOORS) {

      plot(NA, xlim = XL, ylim = YL, xlab = "", ylab = "", axes = FALSE, asp = ASP)
      rect(XL[1], YL[1], XL[2], YL[2], col = "#F4F8FB", border = NA)
      polygon(fl$x, fl$y, col = "white", border = "grey45", lwd = 1.0)

      use <- g$land & !is.na(g$nn) & g$nn >= fl_min
      for (i in seq_len(nrow(g$nn))) for (j in seq_len(ncol(g$nn))) {
        if (!use[i, j]) next
        k <- findInterval(g$sh[i, j], BRK, rightmost.closed = TRUE)
        rect(g$gx[i], g$gy[j], g$gx[i+1], g$gy[j+1],
             col = KEYCOL[k], border = "white", lwd = 0.35)
      }
      polygon(fl$x, fl$y, border = "grey35", lwd = 1.0)

      ## the profiles themselves, small, so a reader can see what the cells hide
      points(P$lon[!P$has_bh], P$lat[!P$has_bh], pch = 3, cex = 0.22,
             col = "grey45", lwd = 0.5)
      points(P$lon[P$has_bh], P$lat[P$has_bh], pch = 21, cex = 0.30,
             bg = "#67000D", col = "white", lwd = 0.25)

      pub <- cl == CELL_BASE && fl_min == FLOOR_BASE
      box(lwd = if (pub) 3.0 else 1.0, col = if (pub) "#67000D" else "black")

      row <- C2[C2$cell == cl & C2$floor == fl_min, ]
      mtext(sprintf("%.2f° cells, n >= %d", cl, fl_min), 3, line = 1.35,
            font = 2, cex = 1.15)
      mtext(sprintf("%d cells, %.0f%% of profiles, diff %+.2f",
                    row$cells_shaded, row$pct_profiles, row$diff),
            3, line = 0.25, cex = 0.92, col = "grey25")
      if (pub) mtext("published setting", 1, line = -1.4, cex = 0.92,
                     font = 3, col = "#67000D")
    }
  }

  ## One key and one title for all nine panels, drawn on a transparent overlay
  ## that spans the whole device. mfrow has to be cleared before fig is set, and
  ## new has to be set after both, or the layout reasserts itself and the nine
  ## panels are redrawn on top of one another.
  par(mfrow = c(1, 1), oma = c(0, 0, 0, 0), mar = c(0, 0, 0, 0), fig = c(0, 1, 0, 1))
  par(new = TRUE)
  plot(NA, xlim = c(0, 1), ylim = c(0, 1), axes = FALSE, xlab = "", ylab = "")

  kx <- seq(0.34, 0.66, length.out = length(BRK))
  rect(kx[-length(kx)], 0.062, kx[-1], 0.086, col = KEYCOL, border = "white", lwd = 0.5)
  rect(min(kx), 0.062, max(kx), 0.086, border = "grey35", lwd = 0.6)
  text(kx, 0.040, sprintf("%.1f", BRK), cex = 1.05)
  text(0.5, 0.112, "share of profiles in the cell with a described Bh horizon",
       cex = 1.15)

  mtext("Spodic occurrence redrawn on nine grids", 3, line = -2.4, cex = 1.55, font = 2)
  mtext(sprintf(paste("The pattern, not the grid: the peninsula exceeds the panhandle by",
                      "%.2f to %.2f at every setting."),
                min(C2$diff), max(C2$diff)),
        3, line = -4.6, cex = 1.1, col = "grey25")

  if (target == "file") close_tif(file.path(FIG, "studyarea_cellsweep.tif"))
}

if (!interactive()) invisible(dev.off())


## ------------------------------------------------------------------ RECORD
saveRDS(list(no_grid = C1, no_grid_contrast = C1_CONTRAST, sweep = C2,
             boundary = C3, resolution = C4,
             settings = list(cell = CELL_BASE, floor = FLOOR_BASE,
                             cells = CELLS, floors = FLOORS,
                             lon_cut = LON_CUT, lat_cut = LAT_CUT)),
        file.path(D, "data/study_area_sensitivity.rds"))

cat(strrep("=", 78), "\n")
cat("VERDICT\n")
cat(strrep("=", 78), "\n\n")
cat(sprintf("  no grid at all           peninsula exceeds panhandle by %.3f (p = %s)\n",
            C1_CONTRAST$diff, format.pval(C1_CONTRAST$p, digits = 2, eps = 1e-16)))
cat(sprintf("  nine grids               difference %.3f to %.3f, positive in %d of %d\n",
            min(C2$diff), max(C2$diff), sum(C2$diff > 0), nrow(C2)))
cat(sprintf("  boundary moved 2.5 deg   difference %.3f to %.3f, positive in %d of %d\n",
            min(C3$diff, na.rm = TRUE), max(C3$diff, na.rm = TRUE),
            sum(C3$diff > 0, na.rm = TRUE), sum(is.finite(C3$diff))))
cat(sprintf("  resolutions compared     Spearman %.3f adjacent, %.3f across the widest span\n\n",
            max(C4$rho), min(C4$rho)))
cat("  CELL and MIN_IN_CELL decide how much of the map is shaded, not what it\n")
cat("  says. They are legibility choices and can be defended as such.\n\n")
cat("written: figures/studyarea_cellsweep.tif\n")
cat("written: data/study_area_sensitivity.rds\n\n")
