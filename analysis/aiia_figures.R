## Figures for the Artificial Intelligence in Agriculture submission.
##
## Journal requirements, from the KeAi guide for authors:
##   * EPS (vector) or TIFF; line art >= 1000 dpi, halftone >= 300, combination >= 500
##   * fonts limited to Arial, Courier, Times, Symbol
##   * colour is free on the web
##
## So: Helvetica throughout (the PostScript name of the Arial-metric font), EPS
## for vector submission, TIFF at 500 dpi for the combination figures, and PNG at
## 300 dpi for our own inspection only.
##
## Design intent. This is an evaluation of machine-learning predictions, so the
## figures must carry three separable properties, not one: accuracy of the
## central tendency, reproduction of the dispersion, and preservation of the
## ordering among sites. Figure 5 puts the three side by side, which is the
## argument of the paper in one panel.

suppressWarnings(suppressMessages(library(stats)))
set.seed(20260728)
D   <- "~/Documents/florida-drainage-modeling"
FIG <- file.path(D, "figures/aiia"); dir.create(FIG, showWarnings = FALSE, recursive = TRUE)

m  <- readRDS(file.path(D, "data/final_sandy_set.rds"))
## corrected D1: physical guards on the parameters, and both saturation
## references. Column "obs" replaces the old "raw_log".
R  <- readRDS(file.path(D, "data/d1_corrected.rds"))
R$raw_log <- R$obs
SW <- readRDS(file.path(D, "data/filter_sweep.rds"))
RA <- readRDS(file.path(D, "data/d1_all992.rds"))
BC <- readRDS(file.path(D, "data/band_contributions.rds"))
num <- function(v) suppressWarnings(as.numeric(v))
for (k in c("alpha","npar","theta_r","theta_s","hzn_top","hzn_bot","sand"))
  m[[k]] <- num(m[[k]])

HD <- c(3.5, 20, 30, 45, 60, 80, 100, 150, 200, 345)
PR <- c(polaris = "POLARIS", ssurgo = "gSSURGO", rosetta = "ROSETTA 3",
        solus_rosetta = "SOLUS100 + R3", schaap = "Schaap et al.", cogtf = "CoGTF")
## learner family drives the colour: neural nets blue, tree ensembles orange,
## the non-learned survey product grey, the in-domain benchmark green
COL <- c(polaris = "#E69F00", ssurgo = "#7F7F7F", rosetta = "#0072B2",
         solus_rosetta = "#56B4E9", schaap = "#3A5FCD", cogtf = "#009E73")
LTY <- c(polaris = 1, ssurgo = 3, rosetta = 1, solus_rosetta = 2, schaap = 4, cogtf = 5)
PCH <- c(polaris = 21, ssurgo = 22, rosetta = 24, solus_rosetta = 25, schaap = 23, cogtf = 8)
FAM <- c(polaris = "Tree ensemble", ssurgo = "Not learned", rosetta = "Neural network",
         solus_rosetta = "Tree + neural", schaap = "Neural network",
         cogtf = "Tree ensemble")
## Blend a colour toward white and return it OPAQUE. EPS has no alpha channel,
## and production houses flatten it unpredictably, so no adjustcolor() anywhere.
blend <- function(col, f, bg = "white") {
  a <- col2rgb(col) / 255; b <- col2rgb(bg) / 255
  rgb(f * a[1] + (1-f) * b[1], f * a[2] + (1-f) * b[2], f * a[3] + (1-f) * b[3])
}
vg <- function(h, a, n, tr, ts) tr + (ts - tr) / (1 + (a * h)^n)^(1 - 1 / n)
gp <- function(s, p, w) num(s[[paste0(p, "_", w)]])
S <- m[which(m$sand >= 85), ]

## ------------------------------------------------------------------ devices
render <- function(name, w, h, draw, oma = c(0, 0, 0, 0), dpi = 500) {
  for (dev in c("eps", "tiff", "png")) {
    if (dev == "eps")
      postscript(file.path(FIG, paste0(name, ".eps")), width = w, height = h,
                 pointsize = 9, horizontal = FALSE, onefile = FALSE, paper = "special",
                 family = "Helvetica", colormodel = "rgb")
    ## cairo is unavailable in this R build, so the tiff() device cannot compress
    ## and writes 30 MB files. Render the high-resolution raster as PNG instead
    ## and convert it to LZW TIFF afterwards; see tiffify() at the end.
    if (dev == "tiff")
      png(file.path(FIG, paste0(name, "_hires.png")), width = w, height = h, units = "in",
          res = dpi, pointsize = 9, family = "Helvetica", bg = "white")
    if (dev == "png")
      png(file.path(FIG, paste0(name, ".png")), width = w, height = h, units = "in",
          res = 300, pointsize = 9, family = "Helvetica", bg = "white")
    par(mgp = c(2.2, 0.55, 0), tcl = -0.28, las = 1, oma = oma, xaxs = "i", yaxs = "i")
    draw(); dev.off()
  }
}
panel <- function(lab, adj = 0.02, line = -1.25)
  mtext(lab, 3, adj = adj, line = line, font = 2, cex = 1.0)
axgrid <- function(v = NULL, h = NULL, col = "grey90") {
  if (!is.null(v)) abline(v = v, col = col, lwd = 0.6)
  if (!is.null(h)) abline(h = h, col = col, lwd = 0.6)
}
logax <- function(side, at) {
  axis(side, at = at, labels = at, lwd = 0, lwd.ticks = 0.8)
  mm <- as.vector(outer(2:9, 10^(-1:3)))
  axis(side, at = mm[mm >= min(at) & mm <= max(at)], labels = FALSE,
       tcl = -0.15, lwd = 0, lwd.ticks = 0.6)
}

## ===================================================== FIGURE 1  workflow
## Three columns, left to right: what goes in, how it is propagated to the
## agronomic target, and the three properties the target is evaluated on. Every
## product follows the same path, which is the point: the products differ only
## in the learner that produced them.
render("fig1_workflow", 7.2, 4.1, oma = c(0, 0, 0, 0), draw = function() {
  par(mar = c(0.3, 0.3, 0.3, 0.3))
  plot(NA, xlim = c(0, 100), ylim = c(0, 100), axes = FALSE, xlab = "", ylab = "")
  bx <- function(x, y, w, h, lab, sub = NULL, fill = "white", bord = "grey30", cex = 0.76) {
    rect(x, y, x + w, y + h, col = fill, border = bord, lwd = 1.2)
    if (is.null(sub)) text(x + w/2, y + h/2, lab, cex = cex, font = 2)
    else { text(x + w/2, y + h*0.63, lab, cex = cex, font = 2)
           text(x + w/2, y + h*0.27, sub, cex = cex*0.87, col = "grey25") }
  }
  arr <- function(x0, y0, x1, y1, lty = 1)
    arrows(x0, y0, x1, y1, length = 0.065, lwd = 1.3, col = "grey30", lty = lty)
  hdr <- function(x, lab) text(x, 96.5, lab, cex = 0.8, font = 2, col = "grey20")

  hdr(16, "Inputs"); hdr(50, "Propagation"); hdr(84, "Evaluation")
  segments(2, 93.5, 98, 93.5, col = "grey75")

  ## column 1
  text(16, 89, "Reference measurements", cex = 0.66, font = 3, col = "grey35")
  bx(2, 74, 28, 13, "6,008 laboratory curves", "1,003 Florida profiles, GSHP", fill = "grey94")
  bx(2, 58, 28, 13, "579 eligible profiles", "at least 70% of layers >= 85% sand", fill = "grey94")
  arr(16, 74, 16, 71.5)

  text(16, 53, "Predictions under test", cex = 0.66, font = 3, col = "grey35")
  bx(2, 36, 28, 12, "Neural network ensembles", "ROSETTA 3; Schaap et al.",
     fill = "#DEEBF7", bord = "#0072B2")
  bx(2, 21, 28, 12, "Tree ensembles", "POLARIS; SOLUS100+R3; CoGTF",
     fill = "#FDEBD0", bord = "#E69F00")
  bx(2, 6, 28, 12, "Not learned", "gSSURGO survey polygons", fill = "grey92")

  ## column 2
  bx(36, 44, 28, 26, "", fill = "grey97", bord = "grey45")
  text(50, 66, "Layered hydrostatic", cex = 0.78, font = 2)
  text(50, 62, "propagation", cex = 0.78, font = 2)
  text(50, 56.5, expression(italic(V)(italic(d)) == integral(paste("[", theta[s] - theta, "]"))),
       cex = 0.82)
  text(50, 50.5, expression(bold(italic(D)[1])*": depth releasing 1 cm"), cex = 0.72)
  text(50, 47.6, "computed identically for the", cex = 0.6, col = "grey30")
  text(50, 45.0, "measurement and every product", cex = 0.6, col = "grey30")

  arr(30, 64.5, 36, 60); arr(30, 42, 36, 51); arr(30, 27, 36, 49); arr(30, 12, 36, 46)

  ## column 3
  bx(70, 76, 28, 12, "1. Accuracy", expression("median error in "*italic(D)[1]), fill = "white")
  bx(70, 60, 28, 12, "2. Dispersion", "SD and IQR ratios, 5% trimmed", fill = "white")
  bx(70, 44, 28, 12, "3. Discrimination", "rank correlation and slope", fill = "white")
  arr(64, 62, 70, 82); arr(64, 58, 70, 66); arr(64, 54, 70, 50)

  bx(70, 16, 28, 14, "Can the product rank", "one field against another?",
     fill = "#E8F5E9", bord = "#009E73")
  segments(84, 44, 84, 34, col = "grey30", lwd = 1.3); arr(84, 34, 84, 30.5)
  text(50, 26, "Accuracy, dispersion and discrimination", cex = 0.66, font = 3, col = "grey35")
  text(50, 21.5, "are separable properties. Only the", cex = 0.66, font = 3, col = "grey35")
  text(50, 17, "third supports a site-specific decision.", cex = 0.66, font = 3, col = "grey35")
  box(col = "grey80")
})

## ===================================================== FIGURE 2  retention bias
render("fig2_retention_bias", 7.2, 3.5, oma = c(0, 0, 1.9, 0), draw = function() {
  par(mfrow = c(1, 2), mar = c(3.3, 3.5, 0.5, 0.7))
  hs <- exp(seq(log(3.5), log(345), length.out = 300))
  plot(NA, xlim = c(3.3, 360), ylim = c(0, 0.46), log = "x", axes = FALSE,
       xlab = "Matric suction |h| (cm)",
       ylab = expression("Volumetric water content ("*cm^3~cm^-3*")"))
  axgrid(v = c(10, 100), h = seq(0.1, 0.4, 0.1))
  for (p in names(PR)) {
    a <- median(gp(S,p,"alpha"), na.rm = TRUE); n <- median(gp(S,p,"npar"), na.rm = TRUE)
    tr <- median(gp(S,p,"theta_r"), na.rm = TRUE); ts <- median(gp(S,p,"theta_s"), na.rm = TRUE)
    lines(hs, vg(hs, a, n, tr, ts), col = COL[p], lty = LTY[p], lwd = 1.7)
  }
  th <- vapply(HD, function(h) median(S[[paste0("w.", h)]], na.rm = TRUE), numeric(1))
  lines(HD, th, col = "white", lwd = 4.5); lines(HD, th, lwd = 2.3)
  points(HD, th, pch = 21, bg = "white", cex = 0.85, lwd = 1.5)
  logax(1, c(5, 10, 30, 100, 300)); axis(2, lwd = 0, lwd.ticks = 0.8); box(lwd = 0.9)
  panel("(a)")

  plot(NA, xlim = c(3.3, 360), ylim = c(-0.135, 0.135), log = "x", axes = FALSE,
       xlab = "Matric suction |h| (cm)",
       ylab = expression("Prediction bias ("*cm^3~cm^-3*")"))
  rect(30, -1, 60, 1, col = "#F2F2F2", border = NA)
  axgrid(v = c(10, 100), h = seq(-0.1, 0.1, 0.05))
  abline(h = 0, lwd = 1.1)
  for (p in names(PR)) {
    b <- vapply(HD, function(h) median(vg(h, gp(S,p,"alpha"), gp(S,p,"npar"),
         gp(S,p,"theta_r"), gp(S,p,"theta_s")) - S[[paste0("w.", h)]], na.rm = TRUE), numeric(1))
    lines(HD, b, col = COL[p], lty = LTY[p], lwd = 1.7)
    points(HD, b, col = COL[p], bg = "white", pch = PCH[p], cex = 0.62, lwd = 1.1)
  }
  text(42, 0.125, "operational range\nof a shallow water table", cex = 0.58, col = "grey35")
  logax(1, c(5, 10, 30, 100, 300)); axis(2, lwd = 0, lwd.ticks = 0.8); box(lwd = 0.9)
  panel("(b)")

  op <- par(fig = c(0,1,0,1), oma = c(0,0,0,0), mar = c(0,0,0,0), new = TRUE)
  plot(0, 0, type = "n", axes = FALSE); legend("top", ncol = 4, bty = "n", cex = 0.66,
    seg.len = 2.4, xpd = TRUE, legend = c("Measured", PR),
    col = c("black", COL[names(PR)]), lty = c(1, LTY[names(PR)]),
    lwd = c(2.3, rep(1.7, 6)), pch = c(21, PCH[names(PR)]), pt.bg = "white", pt.cex = 0.7)
  par(op)
})

## ===================================================== FIGURE 3  horizon effect
h <- m$hzn_desgn
m$hz <- ifelse(m$is_spodic, "Bh", ifelse(grepl("^A", h), "A", ifelse(grepl("^E", h), "E",
        ifelse(grepl("^Bt", h), "Bt", ifelse(grepl("^B", h), "other B",
        ifelse(grepl("^C", h), "C", "other"))))))
S$hz <- m$hz[which(m$sand >= 85)]
GG <- c("A", "E", "Bh", "other B", "Bt", "C")
b3 <- function(s, p) rowMeans(vapply(c(30, 45, 60), function(hh)
  vg(hh, gp(s,p,"alpha"), gp(s,p,"npar"), gp(s,p,"theta_r"), gp(s,p,"theta_s")) -
    s[[paste0("w.", hh)]], numeric(nrow(s))))
BOOT <- array(NA_real_, c(length(PR), length(GG), 3), dimnames = list(names(PR), GG, c("e","lo","hi")))
drier <- worse <- setNames(numeric(length(PR)), names(PR))
for (p in names(PR)) {
  S$b <- b3(S, p)
  for (g in GG) {
    x <- S[S$hz == g & is.finite(S$b), ]; if (nrow(x) < 20) next
    idx <- split(seq_len(nrow(x)), x$profile_id); np <- length(idx)
    bb <- replicate(600, median(x$b[unlist(idx[sample.int(np, np, TRUE)], use.names = FALSE)]))
    BOOT[p, g, ] <- c(median(x$b), quantile(bb, .025), quantile(bb, .975))
  }
  k <- is.finite(S$b)
  d1 <- tapply(S$b[S$hz=="Bh" & k], S$profile_id[S$hz=="Bh" & k], median)
  d2 <- tapply(S$b[S$hz=="E"  & k], S$profile_id[S$hz=="E"  & k], median)
  cm <- intersect(names(d1), names(d2)); a <- as.numeric(d1[cm]); e <- as.numeric(d2[cm])
  ok <- is.finite(a) & is.finite(e)
  drier[p] <- 100*mean(a[ok] < e[ok]); worse[p] <- 100*mean(abs(a[ok]) > abs(e[ok]))
}

render("fig3_horizon", 7.2, 4.3, oma = c(0, 0, 1.9, 0), draw = function() {
  layout(matrix(c(1,2), 1), widths = c(2.15, 1))
  par(mar = c(3.3, 3.6, 0.5, 0.4))
  plot(NA, xlim = c(0.5, length(GG)+0.5), ylim = c(-0.185, 0.115), axes = FALSE,
       xlab = "", ylab = expression("Prediction bias at 30-60 cm suction ("*cm^3~cm^-3*")"))
  axgrid(h = seq(-0.15, 0.10, 0.05))
  rect(2.5, -1, 3.5, 1, col = "#FFF6E5", border = NA)
  abline(h = 0, lwd = 1.1)
  off <- seq(-0.29, 0.29, length.out = length(PR))
  for (i in seq_along(PR)) {
    p <- names(PR)[i]; xx <- seq_along(GG) + off[i]
    segments(xx, BOOT[p,,"lo"], xx, BOOT[p,,"hi"], col = COL[p], lwd = 1.5)
    points(xx, BOOT[p,,"e"], col = COL[p], bg = "white", pch = PCH[p], cex = 0.8, lwd = 1.2)
  }
  axis(1, at = seq_along(GG), labels = GG, lwd = 0, lwd.ticks = 0.8)
  axis(2, lwd = 0, lwd.ticks = 0.8); box(lwd = 0.9)
  mtext("USDA horizon designation", 1, line = 2.0, cex = 0.95)
  text(3, 0.105, "spodic", cex = 0.62, col = "#B8860B", font = 3)
  panel("(a)", adj = 0.015)

  par(mar = c(3.3, 0.6, 0.5, 0.6))
  plot(NA, xlim = c(0, 100), ylim = c(0.4, length(PR) + 0.9), axes = FALSE, xlab = "", ylab = "")
  abline(v = 50, col = "grey60", lty = 2, lwd = 0.9)
  axgrid(v = c(0, 25, 75, 100))
  for (i in seq_along(PR)) {
    p <- names(PR)[i]; y <- length(PR) - i + 1
    segments(0, y + 0.12, drier[p], y + 0.12, col = COL[p], lwd = 4, lend = 1)
    segments(0, y - 0.16, worse[p], y - 0.16, col = COL[p], lwd = 4, lend = 1)
    points(worse[p], y - 0.16, pch = 124, col = "white", cex = 0.9)
    text(2, y + 0.52, PR[[p]], adj = 0, cex = 0.66, font = 2, col = COL[p])
    text(drier[p] + 2, y + 0.12, sprintf("%.0f", drier[p]), adj = 0, cex = 0.6)
    text(worse[p] + 2, y - 0.16, sprintf("%.0f", worse[p]), adj = 0, cex = 0.6,
         font = if (worse[p] < 50) 2 else 1)
  }
  axis(1, at = c(0, 50, 100), labels = c("0", "50", "100%"), lwd = 0, lwd.ticks = 0.8)
  mtext("Profiles in which Bh is...", 1, line = 2.0, cex = 0.8)
  legend("top", bty = "n", cex = 0.6, horiz = TRUE, lwd = 4, seg.len = 1.2,
         col = c("grey30", "grey65"), legend = c("drier than its E", "larger error"))
  box(lwd = 0.9)
  panel("(b)", adj = 0.04)

  op <- par(fig = c(0,1,0,1), oma = c(0,0,0,0), mar = c(0,0,0,0), new = TRUE)
  plot(0, 0, type = "n", axes = FALSE); legend("top", ncol = 6, bty = "n", cex = 0.63,
    xpd = TRUE, legend = PR, col = COL[names(PR)], pch = PCH[names(PR)],
    pt.bg = "white", pt.cex = 0.8, lwd = 1.5, lty = NA)
  par(op)
})

## ===================================================== FIGURE 4  the money figure
bootci <- function(x, y, f, B = 2000) {
  set.seed(20260728); n <- length(x)
  quantile(replicate(B, { i <- sample.int(n, n, TRUE); f(x[i], y[i]) }), c(.025, .975), na.rm = TRUE)
}
render("fig4_discrimination", 7.2, 5.1, oma = c(2.7, 3.0, 1.0, 0.6), draw = function() {
  par(mfrow = c(2, 3), mar = c(0.7, 0.7, 0.7, 0.7), pty = "s")
  LIM <- c(4, 96)
  for (i in seq_along(PR)) {
    p <- names(PR)[i]
    ok <- is.finite(R$raw_log) & is.finite(R[[p]])
    x <- R$raw_log[ok]; y <- R[[p]][ok]
    plot(NA, xlim = LIM, ylim = LIM, axes = FALSE, xlab = "", ylab = "")
    if (p == "cogtf") rect(LIM[1], LIM[1], LIM[2], LIM[2], col = "#F1F8F3", border = NA)
    axgrid(v = seq(20, 80, 20), h = seq(20, 80, 20))
    abline(0, 1, col = "grey45", lwd = 1.1)
    ## marginal strips: the observed spread on the abscissa, the predicted on the
    ## ordinate. The visual asymmetry between them IS the result.
    dx <- density(x); dy <- density(y)
    polygon(dx$x, LIM[1] + 9*dx$y/max(dx$y), col = "grey88", border = NA)
    polygon(LIM[1] + 9*dy$y/max(dy$y), dy$x, col = blend(COL[p], 0.28), border = NA)
    points(x, y, pch = 16, cex = 0.38, col = blend(COL[p], 0.55))
    cf <- coef(lm(y ~ x)); abline(cf, col = COL[p], lty = 2, lwd = 1.8)
    axis(1, labels = i > 3, lwd = 0, lwd.ticks = 0.8, cex.axis = 0.9)
    axis(2, labels = i %in% c(1, 4), lwd = 0, lwd.ticks = 0.8, cex.axis = 0.9)
    box(lwd = if (p == "cogtf") 1.9 else 0.9)
    ci <- bootci(x, y, function(a,b) cor(a,b))
    mtext(PR[[p]], 3, line = -1.15, adj = 0.055, font = 2, cex = 0.76)
    mtext(FAM[p], 3, line = -2.05, adj = 0.055, cex = 0.6, col = "grey35", font = 3)
    ## Stats sit in the upper left, under the panel title. The lower right is
    ## occupied by the fitted line in every flat-prediction panel, and the upper
    ## left triangle carries no data in any of the six.
    legend("topleft", bty = "n", cex = 0.62, adj = 0, y.intersp = 1.14,
           inset = c(0.015, 0.155),
           legend = c(sprintf("r = %.2f (%.2f, %.2f)", cor(x,y), ci[1], ci[2]),
                      sprintf("slope = %.2f", cf[2]),
                      sprintf("SD ratio = %.2f", sd(y)/sd(x)),
                      sprintf("n = %d", length(x))))
    if (p == "cogtf") text(LIM[2] - 2, LIM[1] + 3.5, "in-domain benchmark",
                           adj = 1, cex = 0.6, font = 3, col = "#009E73")
  }
  mtext(expression("Observed "*italic(D)[1]*" (cm)"), 1, outer = TRUE, line = 1.3, cex = 0.95)
  mtext(expression("Predicted "*italic(D)[1]*" (cm)"), 2, outer = TRUE, line = 1.2, las = 0, cex = 0.95)
})

## ===================================================== FIGURE 5  three axes
lin <- function(x, y) { n <- length(x)
  s1 <- sd(x)*sqrt((n-1)/n); s2 <- sd(y)*sqrt((n-1)/n)
  r <- mean((x-mean(x))*(y-mean(y)))/(s1*s2); v <- s2/s1; u <- (mean(y)-mean(x))/sqrt(s1*s2)
  c(r*2/(v+1/v+u^2), r) }
tsd <- function(v) { q <- quantile(v, c(.05,.95)); sd(v[v >= q[1] & v <= q[2]]) }
nse_db <- function(o, p) { p <- p - (mean(p) - mean(o)); 1 - sum((p-o)^2)/sum((o-mean(o))^2) }
MET <- t(vapply(names(PR), function(p) {
  ok <- is.finite(R$raw_log) & is.finite(R[[p]]); x <- R$raw_log[ok]; y <- R[[p]][ok]
  cl <- R[[paste0(p, ".c")]][ok]
  c(err = median(cl) - median(x), sdr = sd(y)/sd(x), sdt = tsd(y)/tsd(x),
    rho = suppressWarnings(cor(x, y, method = "spearman")),
    lo = unname(bootci(x,y,function(a,b) suppressWarnings(cor(a,b,method="spearman")))[1]),
    hi = unname(bootci(x,y,function(a,b) suppressWarnings(cor(a,b,method="spearman")))[2]),
    nse = nse_db(x, y))
}, numeric(7)))

render("fig5_four_axes", 7.6, 4.0, oma = c(0, 0, 0.2, 0), draw = function() {
  par(mfrow = c(1, 4), mar = c(4.8, 6.2, 2.9, 1.2))
  ord <- rev(names(PR)); yy <- seq_along(ord)
  lab <- function() { axis(2, at = yy, labels = PR[ord], lwd = 0, cex.axis = 0.78, hadj = 1) }

  plot(NA, xlim = c(-20.5, 7.5), ylim = c(0.4, 6.6), axes = FALSE, xlab = "", ylab = "")
  axgrid(v = seq(-15, 5, 5)); abline(v = 0, lwd = 1.2)
  for (i in yy) { p <- ord[i]
    segments(0, i, MET[p,"err"], i, col = COL[p], lwd = 7, lend = 1)
    text(MET[p,"err"] + ifelse(MET[p,"err"] < 0, -0.8, 0.8), i, sprintf("%+.1f", MET[p,"err"]),
         adj = ifelse(MET[p,"err"] < 0, 1, 0), cex = 0.66, xpd = NA) }
  axis(1, at = seq(-20, 5, 5), lwd = 0, lwd.ticks = 0.8); lab(); box(lwd = 0.9)
  mtext(expression("Median error in "*italic(D)[1]*" (cm)"), 1, line = 2.2, cex = 0.72)
  mtext("closer to zero is better", 1, line = 3.2, cex = 0.62, col = "grey35")
  mtext("1. Accuracy", 3, line = 1.35, font = 2, cex = 0.9)
  mtext("what a conventional evaluation reports", 3, line = 0.35, cex = 0.6,
        col = "grey35", font = 3)

  plot(NA, xlim = c(0, 1.25), ylim = c(0.4, 6.6), axes = FALSE, xlab = "", ylab = "")
  axgrid(v = seq(0.25, 1.25, 0.25)); abline(v = 1, lwd = 1.2, col = "grey30")
  for (i in yy) { p <- ord[i]
    segments(0, i + 0.14, MET[p,"sdr"], i + 0.14, col = blend(COL[p], 0.35), lwd = 5.5, lend = 1)
    segments(0, i - 0.16, MET[p,"sdt"], i - 0.16, col = COL[p], lwd = 5.5, lend = 1)
    text(MET[p,"sdt"] + 0.03, i - 0.16, sprintf("%.2f", MET[p,"sdt"]), adj = 0, cex = 0.62, font = 2) }
  axis(1, lwd = 0, lwd.ticks = 0.8); lab(); box(lwd = 0.9)
  mtext("SD ratio, predicted / observed", 1, line = 2.2, cex = 0.72)
  mtext("1.0 = observed spread reproduced", 1, line = 3.2, cex = 0.62, col = "grey35")
  mtext("2. Dispersion", 3, line = 1.35, font = 2, cex = 0.9)
  mtext("pale, raw; solid, 5% trimmed", 3, line = 0.35, cex = 0.6, col = "grey35", font = 3)

  plot(NA, xlim = c(-0.5, 0.9), ylim = c(0.4, 6.6), axes = FALSE, xlab = "", ylab = "")
  axgrid(v = seq(-0.5, 0.75, 0.25)); abline(v = 0, lwd = 1.2)
  for (i in yy) { p <- ord[i]
    segments(MET[p,"lo"], i, MET[p,"hi"], i, col = COL[p], lwd = 1.6)
    segments(c(MET[p,"lo"],MET[p,"hi"]), i-0.13, c(MET[p,"lo"],MET[p,"hi"]), i+0.13, col = COL[p], lwd = 1.6)
    points(MET[p,"rho"], i, pch = PCH[p], col = COL[p], bg = "white", cex = 1.05, lwd = 1.3) }
  axis(1, lwd = 0, lwd.ticks = 0.8); lab(); box(lwd = 0.9)
  mtext("Spearman rank correlation", 1, line = 2.2, cex = 0.72)
  mtext("0 = no information on which site is which", 1, line = 3.2, cex = 0.62, col = "grey35")
  mtext("3. Discrimination", 3, line = 1.35, font = 2, cex = 0.9)
  mtext("95% bootstrap over profiles", 3, line = 0.35, cex = 0.6, col = "grey35", font = 3)

  ## The decisive panel. Debiased Nash-Sutcliffe against a constant prediction of
  ## the population mean. Zero means the product is worth exactly as much as
  ## predicting the mean everywhere; below zero means it is worth less.
  plot(NA, xlim = c(-1.55, 0.75), ylim = c(0.4, 6.6), axes = FALSE, xlab = "", ylab = "")
  rect(-1.6, 0.2, 0, 6.8, col = "#FBEEEE", border = NA)
  axgrid(v = seq(-1.5, 0.5, 0.5)); abline(v = 0, lwd = 1.4)
  for (i in yy) { p <- ord[i]
    segments(0, i, MET[p,"nse"], i, col = COL[p], lwd = 7, lend = 1)
    text(MET[p,"nse"] + ifelse(MET[p,"nse"] < 0, -0.05, 0.05), i,
         sprintf("%+.2f", MET[p,"nse"]), adj = ifelse(MET[p,"nse"] < 0, 1, 0),
         cex = 0.66, xpd = NA) }
  axis(1, at = seq(-1.5, 0.5, 0.5), lwd = 0, lwd.ticks = 0.8); lab(); box(lwd = 0.9)
  mtext("Debiased Nash-Sutcliffe", 1, line = 2.2, cex = 0.72)
  mtext("below 0: worse than predicting the mean", 1, line = 3.2, cex = 0.62, col = "grey35")
  mtext("4. Beats a constant?", 3, line = 1.35, font = 2, cex = 0.9)
  mtext("shaded: no better than a constant", 3, line = 0.35, cex = 0.6, col = "grey35", font = 3)
})

## ===================================================== FIGURE 6  filter sweep
## The disclosure figure. If restricting the population to a narrow texture class
## mechanically compressed predictions, every line would fall together. The
## covariate-driven control does not move.
render("fig6_filter_sweep", 7.2, 4.2, oma = c(0, 0, 2.1, 0), draw = function() {
  par(mar = c(3.6, 3.9, 0.8, 8.8))
  sw <- as.data.frame(SW); sw <- sw[sw$f == 0.7 | sw$t == 0, ]
  sw <- sw[order(sw$t), ]
  xs <- ifelse(sw$t == 0, 50, sw$t)
  plot(NA, xlim = c(48, 92), ylim = c(0, 0.80), axes = FALSE,
       xlab = "Sand threshold defining the population (%)",
       ylab = "Trimmed SD ratio, predicted / observed")
  axgrid(v = seq(50, 90, 10), h = seq(0.1, 0.7, 0.1))
  for (p in names(PR)) {
    lines(xs, sw[[p]], col = COL[p], lty = LTY[p], lwd = 2)
    points(xs, sw[[p]], col = COL[p], bg = "white", pch = PCH[p], cex = 0.7, lwd = 1.1)
    ## nudge the two arms that end within 0.02 of each other apart
    yend <- sw[[p]][nrow(sw)] + switch(p, rosetta = -0.018, solus_rosetta = 0.018, 0)
    text(92.6, yend, PR[[p]], adj = 0, cex = 0.62, col = COL[p], xpd = NA)
  }
  axis(1, at = c(50, 60, 70, 80, 90), labels = c("none", "60", "70", "80", "90"),
       lwd = 0, lwd.ticks = 0.8)
  axis(2, lwd = 0, lwd.ticks = 0.8); box(lwd = 0.9)
  text(51, 0.76, "no filter", cex = 0.58, col = "grey35", font = 3, adj = 0)
  mtext("Restricting the population does not compress predictions mechanically",
        3, line = 1.15, cex = 0.8, font = 2)
  mtext("the covariate-driven benchmark is flat across every setting; the texture-only arms collapse",
        3, line = 0.25, cex = 0.62, font = 3, col = "grey35")
})

## ===================================================== GRAPHICAL ABSTRACT
## The text sits in the top margin, not over the plot, so nothing can collide
## with the densities. The needle against the hill is the whole argument.
render("graphical_abstract", 5.9, 3.4, oma = c(0, 0, 0, 0), dpi = 500, draw = function() {
  par(mar = c(3.4, 0.7, 5.0, 0.7))
  o <- R$raw_log[is.finite(R$raw_log)]
  r3 <- R$rosetta[is.finite(R$rosetta)]
  plot(NA, xlim = c(5, 63), ylim = c(0, 1.30), axes = FALSE, xlab = "", ylab = "")
  do <- density(o); dr <- density(r3)
  polygon(do$x, do$y/max(do$y)*0.56 + 0.05, col = "grey85", border = "grey15", lwd = 1.5)
  polygon(dr$x, dr$y/max(dr$y)*0.52 + 0.70, col = blend("#0072B2", 0.32),
          border = "#0072B2", lwd = 1.5)
  qo <- quantile(o, c(.01,.99)); qr <- quantile(r3, c(.01,.99))
  arrows(qo[1], 0.032, qo[2], 0.032, code = 3, length = 0.05, lwd = 1.7, col = "grey10")
  arrows(qr[1], 0.672, qr[2], 0.672, code = 3, length = 0.045, lwd = 1.7, col = "#0072B2")
  text(mean(qo), 0.115, "42.0 cm measured spread", cex = 0.78, font = 2, col = "grey10")
  text(qr[2] + 1.6, 0.672, "3.7 cm", cex = 0.8, font = 2, col = "#0072B2", adj = 0)
  text(61.5, 1.16, "ROSETTA 3\npredicted", adj = 1, cex = 0.74, font = 2, col = "#0072B2")
  text(61.5, 0.40, "measured", adj = 1, cex = 0.74, font = 2, col = "grey20")
  axis(1, lwd = 0, lwd.ticks = 0.9)
  mtext(expression(italic(D)[1]*", water-table depth releasing 1 cm of water (cm)"),
        1, line = 2.1, cex = 0.78)
  mtext("Accurate on average, blind between fields", 3, line = 3.35, font = 2, cex = 1.02)
  mtext("On 555 paired profiles the measurements span 42.0 cm of water-release depth.", 3,
        line = 2.15, cex = 0.76)
  mtext("A neural-network hydraulic product places 98% of them within 3.7 cm.", 3,
        line = 1.25, cex = 0.76, col = "#0072B2", font = 2)
  mtext("Median error 2.5 cm, rank correlation 0.06, and no better than predicting the mean.",
        3, line = 0.30, cex = 0.68, col = "grey30", font = 3)
  box(lwd = 0.9)
})

## convert the high-resolution PNGs to LZW-compressed TIFF at the same dpi
for (f in list.files(FIG, "_hires\\.png$", full.names = TRUE)) {
  out <- sub("_hires\\.png$", ".tif", f)
  system2("python3", c("-c", shQuote(sprintf(
    "from PIL import Image; im=Image.open(%s).convert('RGB'); im.save(%s, compression='tiff_lzw', dpi=(500,500))",
    shQuote(f, type = "cmd"), shQuote(out, type = "cmd")))))
  unlink(f)
}
cat("figures written to", FIG, "\n")
print(round(MET, 3))
