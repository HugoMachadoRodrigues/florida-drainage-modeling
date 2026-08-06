## ============================================================================
##  STUDY AREA, SAMPLE INVENTORY, AND WHERE THE SPODIC HORIZONS ARE
##
##  Three figures, written to figures/ as LZW-compressed TIFF at 500 dpi and
##  nothing else. Run inside RStudio and each figure is drawn to the Plots pane
##  first, so you see it before it is written to disk.
##
##  Each figure block runs twice. The first pass draws into whatever device is
##  already open, which in RStudio is the Plots pane, so you can look at the
##  figure. The second pass draws the same thing into the file. Nothing else
##  differs between the two, and there is no other reason for the loop.
##
##  How the file is written is decided once, in the block marked HOW THE TIFF IS
##  WRITTEN below, and never again.
##
##  The code is deliberately linear. Everything is base R plus the `maps`
##  package, the plotting is written out in full for each panel rather than
##  hidden behind helper functions, and every constant that decides what is
##  drawn sits in one block below.
##
##  Reads only:
##    data/final_sandy_set.rds   one row per measured layer: lon, lat, horizon
##                               designation, spodic flag, sand, and each
##                               product's van Genuchten parameters
##    data/d1_corrected.rds      one row per eligible profile; a finite value in
##                               a ".c" column means that product survived the
##                               parameter screen on every layer of that profile
##
##  Writes only:  figures/studyarea_map.tif
##                figures/studyarea_inventory.tif
##                figures/studyarea_flow.tif
##                data/study_area.rds
## ============================================================================

library(maps)
set.seed(20260728)

## ---------------------------------------------------------------- CONSTANTS
D   <- Sys.getenv("FDM_ROOT", unset = ".")
FIG <- file.path(D, "figures")
dir.create(FIG, showWarnings = FALSE, recursive = TRUE)

SAND_LAYER  <- 85     # a layer counts as sandy at or above this % sand
SAND_FRAC   <- 0.70   # a profile is eligible if this fraction of layers is sandy
MIN_LAYERS  <- 2      # and has at least this many measured layers
CELL        <- 0.50   # side of the Bh-occurrence grid cell, in degrees
MIN_IN_CELL <- 5      # a cell is shaded only once this many profiles fall in it

DPI <- 500            # every figure is written at this resolution
TMP_PNG <- file.path(tempdir(), "studyarea_render.png")   # deleted after each figure
PS  <- 12             # base font size in points; raise it to enlarge every label

## products, in the order used throughout the paper
PR  <- c(polaris = "POLARIS", rosetta = "ROSETTA 3", solus_rosetta = "SOLUS100 + R3",
         schaap = "Schaap et al.", ssurgo = "gSSURGO", cogtf = "CoGTF")
ORD <- names(PR)
COL <- c(polaris = "#E69F00", rosetta = "#0072B2", solus_rosetta = "#56B4E9",
         schaap = "#3A5FCD", ssurgo = "#7F7F7F", cogtf = "#009E73")
PCH <- c(polaris = 21, rosetta = 24, solus_rosetta = 25,
         schaap = 23, ssurgo = 22, cogtf = 8)

## the physical parameter screen, identical to analysis/screen_and_d1.R
ALPHA_LO <- 1e-4; ALPHA_HI <- 0.5; TS_LO <- 0.15; TS_HI <- 0.80

## ------------------------------------------------- HOW THE TIFF IS WRITTEN
## capabilities("cairo") cannot be trusted: on a Mac without XQuartz it still
## reports TRUE, tiff(type = "cairo") then falls back to the null device, and the
## script writes nothing while exiting zero. So write a small cairo TIFF and see
## whether a file actually appears. The probe is 2 inches square with no margins,
## because a 1-inch device cannot hold the default ones and would fail for a
## reason that has nothing to do with cairo.
probe <- tempfile(fileext = ".tif")
CAIRO <- tryCatch({
  tiff(probe, width = 2, height = 2, units = "in", res = 72, type = "cairo")
  par(mar = c(0, 0, 0, 0)); plot.new(); dev.off()
  file.exists(probe) && file.size(probe) > 0
}, error = function(e) FALSE, warning = function(w) FALSE)
unlink(probe)

if (CAIRO) {
  ## the direct route: R writes the compressed TIFF itself
  open_tif  <- function(f, w, h) tiff(f, width = w, height = h, units = "in",
                                      res = DPI, pointsize = PS, bg = "white",
                                      compression = "lzw", type = "cairo")
  close_tif <- function(f) dev.off()
} else {
  ## without XQuartz, tiff() cannot compress, so render a PNG and convert it
  message("XQuartz is not installed, so tiff() cannot compress. Install it with\n",
          "    brew install --cask xquartz\n",
          "and restart R; the file is identical either way. Using PNG plus Pillow.")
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

## With Rscript there is no Plots pane, so a throwaway PDF stands in for it and
## the first pass of each figure has somewhere to draw. Closed at the end.
if (!interactive()) pdf(file.path(tempdir(), "screen.pdf"), width = 11, height = 11)

## map extent, and the aspect that gives a degree of longitude its right width
XL  <- c(-88.0, -79.6)
YL  <- c(24.2, 31.3)
ASP <- 1 / cos(27.5 * pi / 180)

## ---------------------------------------------------------------- LOAD
m <- readRDS(file.path(D, "data/final_sandy_set.rds"))
for (k in c("alpha","npar","theta_r","theta_s","hzn_top","hzn_bot","sand","lon","lat"))
  m[[k]] <- suppressWarnings(as.numeric(m[[k]]))
R <- readRDS(file.path(D, "data/d1_corrected.rds"))

## ------------------------------------------------- one row per profile
## tapply returns a vector named by the sorted unique profile_id, so indexing it
## by `ids` puts every column in the same order as P.
ids <- sort(unique(m$profile_id))
P   <- data.frame(profile_id = ids, stringsAsFactors = FALSE)

P$lon    <- as.numeric(tapply(m$lon, m$profile_id, function(z) z[1])[ids])
P$lat    <- as.numeric(tapply(m$lat, m$profile_id, function(z) z[1])[ids])
P$nlayer <- as.numeric(tapply(m$lon, m$profile_id, length)[ids])
P$sand   <- as.numeric(tapply(m$sand, m$profile_id, median, na.rm = TRUE)[ids])
P$frac85 <- as.numeric(tapply(m$sand, m$profile_id,
                              function(z) mean(z >= SAND_LAYER, na.rm = TRUE))[ids])
P$has_bh <- as.logical(tapply(m$is_spodic, m$profile_id,
                              function(z) any(z %in% TRUE))[ids])

## depth to the top of the shallowest Bh, and the total Bh thickness
bh_top_layer <- ifelse(m$is_spodic %in% TRUE, m$hzn_top, NA_real_)
bh_thk_layer <- ifelse(m$is_spodic %in% TRUE, m$hzn_bot - m$hzn_top, NA_real_)
P$bh_top   <- as.numeric(tapply(bh_top_layer, m$profile_id,
                     function(z) if (all(is.na(z))) NA else min(z, na.rm = TRUE))[ids])
P$bh_thick <- as.numeric(tapply(bh_thk_layer, m$profile_id,
                     function(z) if (all(is.na(z))) NA else sum(z, na.rm = TRUE))[ids])

P$eligible <- is.finite(P$frac85) & P$frac85 >= SAND_FRAC & P$nlayer >= MIN_LAYERS

## ------------------------------------------------- coverage, per product
## "pre" is whether the product supplied a complete parameter set on every layer
## of the profile; "cov" is whether it also survived the screen and produced a D1.
for (p in ORD) {
  a  <- suppressWarnings(as.numeric(m[[paste0(p, "_alpha")]]))
  n  <- suppressWarnings(as.numeric(m[[paste0(p, "_npar")]]))
  tr <- suppressWarnings(as.numeric(m[[paste0(p, "_theta_r")]]))
  ts <- suppressWarnings(as.numeric(m[[paste0(p, "_theta_s")]]))

  has <- is.finite(a) & is.finite(n) & is.finite(tr) & is.finite(ts)
  P[[paste0("pre_", p)]] <- as.logical(tapply(has, m$profile_id, all)[ids])
  P[[paste0("cov_", p)]] <- P$profile_id %in%
                            R$profile_id[is.finite(R[[paste0(p, ".c")]])]
}

E <- P[P$eligible, ]
E$common <- Reduce(`&`, lapply(ORD, function(p) E[[paste0("cov_", p)]]))

COV <- as.matrix(E[, paste0("cov_", ORD)]); colnames(COV) <- ORD
PRE <- as.matrix(E[, paste0("pre_", ORD)]); colnames(PRE) <- ORD

cat(sprintf("profiles: %d total, %d eligible, %d with a described Bh horizon\n",
            nrow(P), nrow(E), sum(P$has_bh)))
cat(sprintf("common to all six after the screen: %d\n", sum(E$common)))

## the Florida outline, and the United States for the locator inset
fl  <- map("state", "florida", plot = FALSE, fill = TRUE)
usa <- map("state", plot = FALSE, fill = TRUE)

## ============================================================================
##  FIGURE 1   the study area
## ============================================================================
## Each figure is drawn twice: pass 1 to whatever device is already open, which
## in RStudio is the Plots pane, and pass 2 into the TIFF.

for (target in c("screen", "file")) {
  if (target == "file") open_tif(file.path(FIG, "studyarea_map.tif"), 11, 11.4)

  par(mfrow = c(2, 2), mar = c(4.0, 4.6, 3.0, 1.0), oma = c(0, 0, 2.4, 0),
      mgp = c(2.7, 0.7, 0), tcl = -0.3, las = 1, xaxs = "i", yaxs = "i")

  ## ---------------------------------------------------- (a) measured profiles
  plot(NA, xlim = XL, ylim = YL, xlab = "", ylab = "", axes = FALSE, asp = ASP)
  rect(XL[1], YL[1], XL[2], YL[2], col = "#F4F8FB", border = NA)
  abline(v = seq(-88, -80, 2), col = "grey88", lwd = 0.6)
  abline(h = seq(25, 31, 2),   col = "grey88", lwd = 0.6)
  polygon(fl$x, fl$y, col = "white", border = "grey45", lwd = 1.0)

  points(P$lon[!P$eligible], P$lat[!P$eligible], pch = 1,  cex = 0.60,
         col = "grey60", lwd = 0.8)
  points(P$lon[P$eligible],  P$lat[P$eligible],  pch = 21, cex = 0.80,
         bg = adjustcolor("#0072B2", 0.75), col = "#08306B", lwd = 0.5)

  ## The locator inset is drawn in map coordinates rather than as a second
  ## device, and sits over the Gulf of Mexico so it covers no data. Its height
  ## is set so the United States keeps a sensible shape after ASP has stretched
  ## the latitudes.
  bx <- c(-87.95, -84.25)
  by <- c(24.95, 24.95 + 3.70 / (1.788 * ASP))
  ux <- range(usa$x, na.rm = TRUE); uy <- range(usa$y, na.rm = TRUE)
  rect(bx[1], by[1], bx[2], by[2], col = "white", border = "grey40", lwd = 1.0)
  polygon(bx[1] + (usa$x - ux[1]) / diff(ux) * diff(bx),
          by[1] + (usa$y - uy[1]) / diff(uy) * diff(by),
          col = "grey92", border = "grey72", lwd = 0.4)
  polygon(bx[1] + (fl$x - ux[1]) / diff(ux) * diff(bx),
          by[1] + (fl$y - uy[1]) / diff(uy) * diff(by),
          col = "#0072B2", border = "#08306B", lwd = 0.6)

  ## scale bar, in degrees of longitude at this latitude, and a north arrow
  dx <- 150 / (111.320 * cos(27.5 * pi / 180))
  segments(-87.8, 27.55, -87.8 + dx, 27.55, lwd = 2.6)
  segments(c(-87.8, -87.8 + dx), 27.42, c(-87.8, -87.8 + dx), 27.68, lwd = 2.6)
  text(-87.8 + dx / 2, 27.95, "150 km", cex = 1.0)
  arrows(-80.4, 29.4, -80.4, 30.3, length = 0.09, lwd = 2.2)
  text(-80.4, 30.68, "N", cex = 1.25, font = 2)

  axis(1, at = seq(-87, -81, 2), labels = paste0(abs(seq(-87, -81, 2)), "°W"),
       lwd = 0, lwd.ticks = 1, cex.axis = 1.05)
  axis(2, at = seq(25, 31, 2), labels = paste0(seq(25, 31, 2), "°N"),
       lwd = 0, lwd.ticks = 1, cex.axis = 1.05)
  box(lwd = 1.0)
  legend("bottomright", bty = "n", cex = 1.0, pt.cex = c(0.9, 1.1), inset = c(0.01, 0.01),
         pch = c(1, 21), col = c("grey60", "#08306B"),
         pt.bg = c(NA, adjustcolor("#0072B2", 0.75)),
         legend = c(sprintf("all profiles (%d)", nrow(P)),
                    sprintf("eligible (%d)", nrow(E))))
  mtext("(a) measured profiles", 3, line = 0.8, adj = 0, font = 2, cex = 1.15)

  ## ---------------------------------------------------- (b) spodic occurrence
  ## The share is counted directly in grid cells. Dividing two kernel densities
  ## instead saturates at one wherever the two have the same shape, and then it
  ## cannot be read as a proportion at all.
  plot(NA, xlim = XL, ylim = YL, xlab = "", ylab = "", axes = FALSE, asp = ASP)
  rect(XL[1], YL[1], XL[2], YL[2], col = "#F4F8FB", border = NA)
  polygon(fl$x, fl$y, col = "white", border = "grey45", lwd = 1.0)

  gx  <- seq(XL[1], XL[2], by = CELL)
  gy  <- seq(YL[1], YL[2], by = CELL)
  nn  <- tapply(P$has_bh, list(cut(P$lon, gx), cut(P$lat, gy)), length)
  sh  <- tapply(P$has_bh, list(cut(P$lon, gx), cut(P$lat, gy)), mean)
  brk <- seq(0, 1, by = 0.2)
  key <- colorRampPalette(c("#FFF5F0", "#67000D"))(length(brk) - 1)

  for (i in seq_len(nrow(nn))) for (j in seq_len(ncol(nn))) {
    if (is.na(nn[i, j]) || nn[i, j] < MIN_IN_CELL) next
    w <- map.where("state", (gx[i] + gx[i+1]) / 2, (gy[j] + gy[j+1]) / 2)
    if (is.na(w) || !grepl("^florida", w)) next          # keep the grid on land
    k <- findInterval(sh[i, j], brk, rightmost.closed = TRUE)
    rect(gx[i], gy[j], gx[i+1], gy[j+1], col = key[k], border = "white", lwd = 0.5)
  }
  polygon(fl$x, fl$y, border = "grey35", lwd = 1.0)
  points(P$lon[!P$has_bh], P$lat[!P$has_bh], pch = 3,  cex = 0.45,
         col = "grey35", lwd = 0.7)
  points(P$lon[P$has_bh],  P$lat[P$has_bh],  pch = 21, cex = 0.65,
         bg = "#67000D", col = "white", lwd = 0.4)

  axis(1, at = seq(-87, -81, 2), labels = paste0(abs(seq(-87, -81, 2)), "°W"),
       lwd = 0, lwd.ticks = 1, cex.axis = 1.05)
  axis(2, at = seq(25, 31, 2), labels = paste0(seq(25, 31, 2), "°N"),
       lwd = 0, lwd.ticks = 1, cex.axis = 1.05)
  box(lwd = 1.0)
  legend(-87.9, 29.9, bty = "n", cex = 1.0, pch = c(21, 3), xjust = 0,
         pt.bg = c("#67000D", NA), col = c("white", "grey35"),
         legend = c(sprintf("Bh described (%d)", sum(P$has_bh)),
                    sprintf("no Bh (%d)", sum(!P$has_bh))))
  kx <- seq(-87.8, -84.6, length.out = length(brk))
  rect(kx[-length(kx)], 24.72, kx[-1], 25.16, col = key, border = "white", lwd = 0.5)
  rect(min(kx), 24.72, max(kx), 25.16, border = "grey35", lwd = 0.6)
  text(kx, 24.47, sprintf("%.1f", brk), cex = 0.9)
  text(mean(kx), 25.52, sprintf("share with Bh, %g° cells, n >= %d",
                                CELL, MIN_IN_CELL), cex = 0.95)
  mtext("(b) spodic occurrence, from the field descriptions", 3, line = 0.8,
        adj = 0, font = 2, cex = 1.15)

  ## ---------------------------------------------------- (c) depth to the Bh
  plot(NA, xlim = XL, ylim = YL, xlab = "", ylab = "", axes = FALSE, asp = ASP)
  rect(XL[1], YL[1], XL[2], YL[2], col = "#F4F8FB", border = NA)
  polygon(fl$x, fl$y, col = "white", border = "grey45", lwd = 1.0)

  b     <- P[P$has_bh & is.finite(P$bh_top), ]
  cut_b <- cut(b$bh_top, breaks = c(0, 40, 60, 80, 100, 150, Inf), right = FALSE)
  col_b <- colorRampPalette(c("#7F2704", "#FEE6CE"))(nlevels(cut_b))  # shallow dark
  points(b$lon, b$lat, pch = 21, cex = 1.0, bg = col_b[as.integer(cut_b)],
         col = "grey25", lwd = 0.5)

  axis(1, at = seq(-87, -81, 2), labels = paste0(abs(seq(-87, -81, 2)), "°W"),
       lwd = 0, lwd.ticks = 1, cex.axis = 1.05)
  axis(2, at = seq(25, 31, 2), labels = paste0(seq(25, 31, 2), "°N"),
       lwd = 0, lwd.ticks = 1, cex.axis = 1.05)
  box(lwd = 1.0)
  legend("bottomleft", bty = "n", cex = 0.95, pt.cex = 1.2, inset = c(0.01, 0.01),
         pch = 21, pt.bg = col_b, col = "grey25", title.adj = 0,
         title = "depth to top of Bh",
         legend = c("0 to 40 cm", "40 to 60", "60 to 80", "80 to 100",
                    "100 to 150", "150 or more"))
  mtext(sprintf("(c) depth to the shallowest Bh, %d profiles", nrow(b)), 3,
        line = 0.8, adj = 0, font = 2, cex = 1.15)

  ## ---------------------------------------------------- (d) sand content
  plot(NA, xlim = XL, ylim = YL, xlab = "", ylab = "", axes = FALSE, asp = ASP)
  rect(XL[1], YL[1], XL[2], YL[2], col = "#F4F8FB", border = NA)
  polygon(fl$x, fl$y, col = "white", border = "grey45", lwd = 1.0)

  cut_s <- cut(P$sand, breaks = c(0, 70, 80, 85, 90, 95, 100), right = FALSE)
  col_s <- colorRampPalette(c("#F7FCF5", "#00441B"))(nlevels(cut_s))
  points(P$lon, P$lat, pch = 21, cex = 0.85, bg = col_s[as.integer(cut_s)],
         col = "grey30", lwd = 0.4)

  axis(1, at = seq(-87, -81, 2), labels = paste0(abs(seq(-87, -81, 2)), "°W"),
       lwd = 0, lwd.ticks = 1, cex.axis = 1.05)
  axis(2, at = seq(25, 31, 2), labels = paste0(seq(25, 31, 2), "°N"),
       lwd = 0, lwd.ticks = 1, cex.axis = 1.05)
  box(lwd = 1.0)
  legend("bottomleft", bty = "n", cex = 0.95, pt.cex = 1.2, inset = c(0.01, 0.01),
         pch = 21, pt.bg = col_s, col = "grey30", title.adj = 0,
         title = "profile median sand (%)",
         legend = c("under 70", "70 to 80", "80 to 85", "85 to 90",
                    "90 to 95", "95 to 100"))
  mtext("(d) profile median sand content", 3, line = 0.8, adj = 0, font = 2, cex = 1.15)

  mtext("Florida soil-hydraulic profiles: location, spodic occurrence, Bh depth and texture",
        3, outer = TRUE, line = 0.3, font = 2, cex = 1.35)

  if (target == "file") close_tif(file.path(FIG, "studyarea_map.tif"))
}
stopifnot(file.exists(file.path(FIG, "studyarea_map.tif")))
cat("written: figures/studyarea_map.tif\n")

## ============================================================================
##  FIGURE 2   the sample inventory
## ============================================================================
## how many profiles each pair of products shares
pairs_shared <- matrix(0L, length(ORD), length(ORD), dimnames = list(PR[ORD], PR[ORD]))
for (i in seq_along(ORD)) for (j in seq_along(ORD))
  pairs_shared[i, j] <- sum(COV[, i] & COV[, j])

## every profile's coverage pattern, tallied, largest first
patt <- apply(COV, 1, function(z) paste(as.integer(z), collapse = ""))
tp   <- sort(table(patt), decreasing = TRUE)
tp   <- tp[seq_len(min(10, length(tp)))]

for (target in c("screen", "file")) {
  if (target == "file") open_tif(file.path(FIG, "studyarea_inventory.tif"), 11.5, 12)

  par(mfrow = c(2, 2), oma = c(0, 0, 2.4, 0), mgp = c(2.7, 0.7, 0),
      tcl = -0.3, las = 1)

  ## ---------------------------------------------------- (a) coverage per product
  par(mar = c(4.8, 11.5, 4.0, 1.4), xaxs = "r", yaxs = "r")
  rr   <- rev(ORD)                        # barplot fills upward, so reverse
  pre  <- colSums(PRE)[rr]
  post <- colSums(COV)[rr]
  yy <- barplot(rbind(post, pre - post), horiz = TRUE, las = 1, names.arg = PR[rr],
                cex.names = 1.05, cex.axis = 1.0, xlim = c(0, nrow(E) * 1.36),
                col = c(adjustcolor("#0072B2", 0.85), adjustcolor("#0072B2", 0.25)),
                border = "white", xlab = "eligible profiles covered", cex.lab = 1.1)
  abline(v = nrow(E), lty = 2, col = "grey40")
  text(nrow(E) * 1.06, yy, sprintf("%d", post), adj = 0, cex = 1.05, font = 2)
  text(nrow(E) * 1.19, yy, ifelse(pre > post, sprintf("of %d", pre), ""),
       adj = 0, cex = 0.9, col = "grey35")
  legend("top", inset = c(0, -0.19), horiz = TRUE, bty = "n", cex = 0.95, xpd = NA,
         fill = c(adjustcolor("#0072B2", 0.85), adjustcolor("#0072B2", 0.25)),
         border = "white",
         legend = c("survives the physical screen", "lost to the screen"))
  mtext("(a) coverage per product", 3, line = 2.0, adj = 0, font = 2, cex = 1.15)

  ## ---------------------------------------------------- (b) shared profiles
  par(mar = c(9.0, 10.0, 4.0, 2.8), xaxs = "i", yaxs = "i")
  nprod <- length(ORD)
  plot(NA, xlim = c(0.5, nprod + 0.5), ylim = c(nprod + 0.5, 0.5),
       axes = FALSE, xlab = "", ylab = "")
  shade <- colorRampPalette(c("#FFFFFF", "#08306B"))(100)
  for (i in 1:nprod) for (j in 1:nprod) {
    v <- pairs_shared[i, j]
    rect(j - 0.5, i - 0.5, j + 0.5, i + 0.5, border = "white", lwd = 1.0,
         col = shade[max(1, round(100 * v / max(pairs_shared)))])
    text(j, i, v, cex = 1.05, font = if (i == j) 2 else 1,
         col = if (v > 0.55 * max(pairs_shared)) "white" else "grey15")
  }
  axis(1, at = 1:nprod, labels = PR[ORD], las = 2, lwd = 0, cex.axis = 1.05)
  axis(2, at = 1:nprod, labels = PR[ORD], las = 1, lwd = 0, cex.axis = 1.05)
  mtext("(b) profiles shared by each pair", 3, line = 2.0, adj = 0, font = 2, cex = 1.15)
  mtext("the diagonal is the product's own coverage", 1, line = 7.4, cex = 0.9,
        font = 3, col = "grey35")

  ## ---------------------------------------------------- (c) coverage patterns
  par(mar = c(4.8, 1.4, 4.0, 10.5), xaxs = "r", yaxs = "r")
  mx <- max(as.numeric(tp))
  bb <- barplot(rev(as.numeric(tp)), horiz = TRUE, col = adjustcolor("#6A1B1A", 0.75),
                border = "white", xlab = "profiles", cex.lab = 1.1, cex.axis = 1.0,
                xlim = c(0, mx * 1.02), names.arg = rep("", length(tp)))
  text(mx * 1.06, bb, sprintf("%d", rev(as.numeric(tp))), adj = 0, cex = 1.05,
       font = 2, xpd = NA)
  step <- mx * 0.052
  x0   <- mx * 1.22
  for (k in seq_along(tp)) {
    bits <- as.integer(strsplit(rev(names(tp))[k], "")[[1]])
    for (j in seq_along(ORD))
      points(x0 + (j - 1) * step, bb[k], pch = 21, cex = 1.15, xpd = NA,
             bg = if (bits[j] == 1) COL[ORD[j]] else "white",
             col = if (bits[j] == 1) "grey20" else "grey72", lwd = 0.8)
  }
  text(x0 + (seq_along(ORD) - 1) * step, max(bb) + diff(range(bb)) * 0.10,
       substr(PR[ORD], 1, 3), cex = 0.9, srt = 90, adj = 0, xpd = NA,
       col = COL[ORD], font = 2)
  mtext("(c) coverage patterns", 3, line = 2.0, adj = 0, font = 2, cex = 1.15)

  ## ---------------------------------------------------- (d) the common support
  par(mar = c(4.2, 4.6, 4.0, 1.2), xaxs = "i", yaxs = "i")
  plot(NA, xlim = XL, ylim = YL, xlab = "", ylab = "", axes = FALSE, asp = ASP)
  rect(XL[1], YL[1], XL[2], YL[2], col = "#F4F8FB", border = NA)
  polygon(fl$x, fl$y, col = "white", border = "grey45", lwd = 1.0)
  points(E$lon[!E$common], E$lat[!E$common], pch = 1,  cex = 0.65,
         col = "grey60", lwd = 0.8)
  points(E$lon[E$common],  E$lat[E$common],  pch = 21, cex = 1.1,
         bg = "#D55E00", col = "white", lwd = 0.7)
  axis(1, at = seq(-87, -81, 2), labels = paste0(abs(seq(-87, -81, 2)), "°W"),
       lwd = 0, lwd.ticks = 1, cex.axis = 1.05)
  axis(2, at = seq(25, 31, 2), labels = paste0(seq(25, 31, 2), "°N"),
       lwd = 0, lwd.ticks = 1, cex.axis = 1.05)
  box(lwd = 1.0)
  legend("bottomleft", bty = "n", cex = 1.0, inset = c(0.01, 0.01), pch = c(21, 1),
         pt.bg = c("#D55E00", NA), col = c("white", "grey60"),
         legend = c(sprintf("common to all six (%d)", sum(E$common)),
                    sprintf("eligible, not common (%d)", sum(!E$common))))
  mtext("(d) the common support", 3, line = 2.0, adj = 0, font = 2, cex = 1.15)

  mtext("Which profiles each product covers, and which they share",
        3, outer = TRUE, line = 0.3, font = 2, cex = 1.35)

  if (target == "file") close_tif(file.path(FIG, "studyarea_inventory.tif"))
}
stopifnot(file.exists(file.path(FIG, "studyarea_inventory.tif")))
cat("written: figures/studyarea_inventory.tif\n")

## ============================================================================
##  FIGURE 3   the sample cascade
## ============================================================================
## The first step counts LAYERS and the rest count PROFILES, so a percentage is
## only formed between steps that count the same thing.
steps <- c("measured layers"         = nrow(m),
           "profiles"                = nrow(P),
           "profiles with 2+ layers" = sum(P$nlayer >= MIN_LAYERS),
           "eligible profiles"       = nrow(E),
           "common to all six"       = sum(E$common))
unit  <- c("layers", "profiles", "profiles", "profiles", "profiles")

for (target in c("screen", "file")) {
  if (target == "file") open_tif(file.path(FIG, "studyarea_flow.tif"), 11.5, 6)

  par(mfrow = c(1, 1), mar = c(0.8, 1.2, 2.6, 1.2), oma = c(0, 0, 0, 0),
      xaxs = "i", yaxs = "i")
  nst <- length(steps)
  w   <- steps / max(steps)
  plot(NA, xlim = c(0, 1.38), ylim = c(0, nst + 1.45), axes = FALSE,
       xlab = "", ylab = "")

  for (i in seq_len(nst)) {
    y <- nst + 2 - i
    rect(0, y - 0.32, w[i], y + 0.32, border = "white", lwd = 1.4,
         col = adjustcolor("#0072B2", 0.30 + 0.13 * i))
    if (w[i] > 0.30) {
      text(0.012, y, names(steps)[i], adj = 0, cex = 1.15, font = 2, col = "white")
      text(w[i] + 0.015, y, format(steps[i], big.mark = ","), adj = 0,
           cex = 1.15, font = 2)
    } else {
      text(w[i] + 0.015, y + 0.18, names(steps)[i], adj = 0, cex = 1.15, font = 2)
      text(w[i] + 0.015, y - 0.20, format(steps[i], big.mark = ","), adj = 0,
           cex = 1.15, font = 2)
    }
    if (i > 1 && unit[i] == unit[i - 1])
      text(0.54, y - 0.46, sprintf("%.0f%% of the step above",
           100 * steps[i] / steps[i-1]), adj = 0, cex = 1.0, col = "grey35")
  }

  segments(0, 1.34, 1.38, 1.34, col = "grey80", lwd = 1.0)
  text(0, 1.00, "of the 579 eligible profiles, each product covers", adj = 0,
       cex = 1.08, font = 3, col = "grey25")
  post <- sort(colSums(COV), decreasing = TRUE)
  xs   <- seq(0.02, 0.88, length.out = length(post))
  for (j in seq_along(post)) {
    nm <- names(post)[j]
    points(xs[j], 0.56, pch = PCH[nm], bg = "white", col = COL[nm], cex = 2.0, lwd = 2.2)
    text(xs[j] + 0.032, 0.56, post[j], adj = 0, cex = 1.15, font = 2)
    text(xs[j], 0.13, PR[nm], adj = 0, cex = 1.0, col = COL[nm], font = 2)
  }
  mtext("From measured layers to the evaluated population", 3, line = 0.6,
        font = 2, cex = 1.35)

  if (target == "file") close_tif(file.path(FIG, "studyarea_flow.tif"))
}
stopifnot(file.exists(file.path(FIG, "studyarea_flow.tif")))
cat("written: figures/studyarea_flow.tif\n")

## ---------------------------------------------------------------- SUMMARY
cat("\n=== coverage of the eligible population ===\n\n")
cat(sprintf("%-16s %11s %10s %7s\n", "product", "pre-screen", "screened", "lost"))
for (p in ORD)
  cat(sprintf("%-16s %11d %10d %7d\n", PR[[p]], sum(PRE[, p]), sum(COV[, p]),
              sum(PRE[, p]) - sum(COV[, p])))

cat("\n=== profiles shared by each pair, after the screen ===\n\n")
print(pairs_shared)

cat("\n=== the ten commonest coverage patterns, 1 = covered ===\n\n")
for (k in seq_along(tp))
  cat(sprintf("  %s  %5d profiles   (%s)\n", names(tp)[k], tp[k],
              paste(PR[ORD][as.integer(strsplit(names(tp)[k], "")[[1]]) == 1],
                    collapse = ", ")))

cat("\n=== spodic occurrence ===\n\n")
cat(sprintf("  Bh described in %d of %d profiles (%.0f%%), and in %d of %d eligible (%.0f%%)\n",
            sum(P$has_bh), nrow(P), 100 * mean(P$has_bh),
            sum(E$has_bh), nrow(E), 100 * mean(E$has_bh)))
cat(sprintf("  depth to the shallowest Bh: median %.0f cm, 10th to 90th percentile %.0f to %.0f cm\n",
            median(P$bh_top, na.rm = TRUE),
            quantile(P$bh_top, 0.1, na.rm = TRUE), quantile(P$bh_top, 0.9, na.rm = TRUE)))
cat(sprintf("  total Bh thickness: median %.0f cm\n", median(P$bh_thick, na.rm = TRUE)))

saveRDS(list(profiles = P, eligible = E, coverage = COV, pre = PRE,
             pairs = pairs_shared, patterns = tp),
        file.path(D, "data/study_area.rds"))
cat("\nwritten: data/study_area.rds\n")

if (!interactive()) invisible(dev.off())   # the stand-in for the Plots pane
