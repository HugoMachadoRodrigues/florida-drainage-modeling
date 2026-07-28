## Figures for the reframed paper, drawn to the conventions of classical soil
## physics and vadose-zone hydrology:
##
##   * water content against |h| on a logarithmic abscissa
##   * measured drawn heavy black with a white halo; products as coloured lines
##     whose line types also separate them in greyscale
##   * panels lettered bold inside the upper left
##   * serif type throughout, ticks inward, closed box
##   * colour-blind-safe palette (Okabe-Ito)
##
## CoGTF is drawn dashed and set apart everywhere: its Florida records are inside
## its own training block, so it is a benchmark on the outcome variable and not a
## product under test.
##
## Rendered to PDF for submission and to PNG at 300 dpi for screen. The PNG is
## drawn by R rather than converted, because converting the PDF loses the page
## background.

suppressWarnings(suppressMessages(library(stats)))
set.seed(20260728)
D <- "~/Documents/florida-drainage-modeling"
FIG <- file.path(D, "figures"); dir.create(FIG, showWarnings = FALSE, recursive = TRUE)

m  <- readRDS(file.path(D, "data/final_sandy_set.rds"))
R  <- readRDS(file.path(D, "data/d1_all_eligible.rds"))
BC <- readRDS(file.path(D, "data/band_contributions.rds"))
num <- function(v) suppressWarnings(as.numeric(v))
for (k in c("alpha","npar","theta_r","theta_s","hzn_top","hzn_bot","sand"))
  m[[k]] <- num(m[[k]])

HD  <- c(3.5, 20, 30, 45, 60, 80, 100, 150, 200, 345)
EXT <- c(polaris = "POLARIS", ssurgo = "gSSURGO", rosetta = "ROSETTA 3",
         solus_rosetta = "SOLUS100 + ROSETTA 3", schaap = "Schaap et al.")
ALL <- c(EXT, cogtf = "CoGTF")
COL <- c(polaris = "#D55E00", ssurgo = "#E69F00", rosetta = "#0072B2",
         solus_rosetta = "#56B4E9", schaap = "#CC79A7", cogtf = "#009E73")
LTY <- c(polaris = 1, ssurgo = 2, rosetta = 1, solus_rosetta = 2,
         schaap = 4, cogtf = 5)
vg <- function(h, a, n, tr, ts) tr + (ts - tr) / (1 + (a * h)^n)^(1 - 1 / n)

render <- function(name, w, h, draw, oma = c(0, 0, 0, 0)) {
  for (i in 1:2) {
    if (i == 1) pdf(file.path(FIG, paste0(name, ".pdf")), width = w, height = h,
                    pointsize = 10, bg = "white")
    else png(file.path(FIG, paste0(name, ".png")), width = w, height = h,
             units = "in", res = 300, bg = "white", pointsize = 10)
    par(family = "serif", mgp = c(2.3, 0.6, 0), tcl = 0.35, las = 1, oma = oma)
    draw(); dev.off()
  }
}
meas <- function(x, y) { lines(x, y, col = "white", lwd = 5); lines(x, y, lwd = 2.4) }
panel <- function(lab, line = -1.3) mtext(lab, 3, adj = 0.035, line = line,
                                          font = 2, cex = 0.95)
logax <- function(side, at, lab = at) {
  axis(side, at = at, labels = lab)
  mm <- as.vector(outer(2:9, 10^(floor(log10(min(at))):ceiling(log10(max(at))))))
  axis(side, at = mm[mm >= min(at) & mm <= max(at)], labels = FALSE, tcl = 0.2)
}
toplegend <- function(ncol = 3, measured = TRUE) {
  op <- par(fig = c(0, 1, 0, 1), oma = c(0, 0, 0, 0), mar = c(0, 0, 0, 0), new = TRUE)
  plot(0, 0, type = "n", axes = FALSE, xlab = "", ylab = "")
  lg <- if (measured) c("Measured", ALL) else ALL
  legend("top", ncol = ncol, bty = "n", cex = 0.68, seg.len = 2.2, xpd = TRUE,
         legend = lg,
         col = if (measured) c("black", COL[names(ALL)]) else COL[names(ALL)],
         lty = if (measured) c(1, LTY[names(ALL)]) else LTY[names(ALL)],
         lwd = if (measured) c(2.4, rep(1.6, 6)) else rep(1.6, 6))
  par(op)
}

S <- m[which(m$sand >= 85), ]           # 4,077 layers, the layer-scale population
gp <- function(s, p, w) num(s[[paste0(p, "_", w)]])

## ============================================================ FIGURE 1
## Measured retention and product bias at the ten standardised heads.
render("fig1_retention_bias", 6.9, 3.8, oma = c(0, 0, 2.1, 0), draw = function() {
  par(mfrow = c(1, 2), mar = c(3.4, 3.6, 0.6, 0.8))
  hs <- exp(seq(log(3.5), log(345), length.out = 200))

  plot(NA, xlim = c(3.5, 345), ylim = c(0, 0.45), log = "x", axes = FALSE,
       xlab = "Suction |h| (cm)", ylab = expression("Water content "*theta*" (cm"^3*" cm"^-3*")"))
  logax(1, c(5, 10, 30, 100, 300)); axis(2); box()
  for (p in names(ALL)) {
    a <- median(gp(S, p, "alpha"), na.rm = TRUE); n <- median(gp(S, p, "npar"), na.rm = TRUE)
    tr <- median(gp(S, p, "theta_r"), na.rm = TRUE); ts <- median(gp(S, p, "theta_s"), na.rm = TRUE)
    lines(hs, vg(hs, a, n, tr, ts), col = COL[p], lty = LTY[p], lwd = 1.6)
  }
  th <- vapply(HD, function(h) median(S[[paste0("w.", h)]], na.rm = TRUE), numeric(1))
  meas(HD, th); points(HD, th, pch = 21, bg = "white", cex = 0.8, lwd = 1.6)
  panel("(a)")

  plot(NA, xlim = c(3.5, 345), ylim = c(-0.13, 0.13), log = "x", axes = FALSE,
       xlab = "Suction |h| (cm)",
       ylab = expression("Bias, product "-" measured (cm"^3*" cm"^-3*")"))
  rect(30, -1, 60, 1, col = "grey92", border = NA)
  logax(1, c(5, 10, 30, 100, 300)); axis(2); box()
  abline(h = 0, lwd = 1.1)
  for (p in names(ALL)) {
    b <- vapply(HD, function(h) median(vg(h, gp(S,p,"alpha"), gp(S,p,"npar"),
                gp(S,p,"theta_r"), gp(S,p,"theta_s")) - S[[paste0("w.", h)]],
                na.rm = TRUE), numeric(1))
    lines(HD, b, col = COL[p], lty = LTY[p], lwd = 1.6)
    points(HD, b, col = COL[p], pch = 19, cex = 0.45)
  }
  text(42, 0.122, "30-60 cm", cex = 0.62, col = "grey35")
  panel("(b)")
  toplegend()
})

## ============================================================ FIGURE 2
## Bias at 30-60 cm by horizon designation, with the within-profile Bh-E result.
h <- m$hzn_desgn
m$hz <- ifelse(m$is_spodic, "Bh",
        ifelse(grepl("^A", h), "A", ifelse(grepl("^E", h), "E",
        ifelse(grepl("^Bt", h), "Bt", ifelse(grepl("^B", h), "other B",
        ifelse(grepl("^C", h), "C", "other"))))))
S$hz <- m$hz[which(m$sand >= 85)]
GG <- c("A", "E", "Bh", "other B", "Bt", "C")
b3 <- function(s, p) rowMeans(vapply(c(30, 45, 60), function(hh)
  vg(hh, gp(s,p,"alpha"), gp(s,p,"npar"), gp(s,p,"theta_r"), gp(s,p,"theta_s")) -
    s[[paste0("w.", hh)]], numeric(nrow(s))))

## profile-clustered bootstrap of the stratum median
BOOT <- array(NA_real_, c(length(ALL), length(GG), 3),
              dimnames = list(names(ALL), GG, c("est","lo","hi")))
for (p in names(ALL)) {
  S$b <- b3(S, p)
  for (g in GG) {
    x <- S[S$hz == g & is.finite(S$b), ]
    if (nrow(x) < 20) next
    idx <- split(seq_len(nrow(x)), x$profile_id); np <- length(idx)
    bb <- replicate(500, median(x$b[unlist(idx[sample.int(np, np, TRUE)], use.names = FALSE)]))
    BOOT[p, g, ] <- c(median(x$b), quantile(bb, .025), quantile(bb, .975))
  }
}
## Paired Bh against E within profile. TWO quantities, because they are not the
## same claim: whether the product places Bh DRIER than its own E (direction),
## and whether the Bh error is LARGER (magnitude). They diverge for the two
## wet-biased products, where extra dryness at Bh moves the estimate toward the
## measurement. Aggregation is the median per horizon type per profile, matching
## verify_bh_vs_e.R.
drier <- worse <- pairn <- setNames(numeric(length(ALL)), names(ALL))
for (p in names(ALL)) {
  b <- b3(S, p); k <- is.finite(b)
  d1 <- tapply(b[S$hz == "Bh" & k], S$profile_id[S$hz == "Bh" & k], median)
  d2 <- tapply(b[S$hz == "E"  & k], S$profile_id[S$hz == "E"  & k], median)
  cm <- intersect(names(d1), names(d2))
  a <- as.numeric(d1[cm]); e <- as.numeric(d2[cm])
  ok <- is.finite(a) & is.finite(e); a <- a[ok]; e <- e[ok]
  pairn[p] <- length(a); drier[p] <- 100 * mean(a < e); worse[p] <- 100 * mean(abs(a) > abs(e))
}

render("fig2_horizon_bias", 6.9, 4.6, oma = c(0, 0, 1.8, 0), draw = function() {
  par(mar = c(3.4, 3.8, 0.6, 0.8))
  plot(NA, xlim = c(0.6, length(GG) + 0.4), ylim = c(-0.275, 0.115), axes = FALSE,
       xlab = "USDA horizon designation",
       ylab = expression("Bias at 30-60 cm suction (cm"^3*" cm"^-3*")"))
  axis(1, at = seq_along(GG), labels = GG); axis(2); box(); abline(h = 0, lwd = 1.1)
  off <- seq(-0.26, 0.26, length.out = length(ALL))
  for (i in seq_along(ALL)) {
    p <- names(ALL)[i]
    xx <- seq_along(GG) + off[i]
    segments(xx, BOOT[p,,"lo"], xx, BOOT[p,,"hi"], col = COL[p], lwd = 1.4)
    points(xx, BOOT[p,,"est"], col = COL[p], pch = if (p == "cogtf") 24 else 19,
           bg = "white", cex = 0.75)
  }
  rect(0.62, -0.274, 3.30, -0.171, col = "white", border = "grey55")
  text(0.74, -0.182, "Bh against the E above it, same profile", adj = 0, cex = 0.62, font = 3)
  text(c(2.56, 3.08), -0.200, c("drier", "larger\nerror"), cex = 0.55, font = 3)
  for (i in seq_along(ALL)) {
    p <- names(ALL)[i]
    yy <- -0.218 - (i - 1) * 0.0098
    text(0.76, yy, ALL[[p]], adj = 0, cex = 0.56, col = COL[p])
    text(2.56, yy, sprintf("%2.0f%%", drier[p]), cex = 0.56, col = COL[p])
    text(3.08, yy, sprintf("%2.0f%%", worse[p]), cex = 0.56, col = COL[p],
         font = if (worse[p] < 50) 2 else 1)
  }
  toplegend(measured = FALSE)
})

## ============================================================ FIGURE 3
## Where the excess release accumulates, at each profile's own observed D1.
render("fig3_band_contributions", 6.9, 3.8, oma = c(0, 0, 0.4, 0), draw = function() {
  par(mar = c(6.0, 3.8, 0.6, 0.8))
  ord <- c("polaris","ssurgo","solus_rosetta","rosetta","cogtf","schaap")
  ord <- ord[ord %in% rownames(BC)]
  M <- t(BC[ord, 1:3, drop = FALSE])
  sh <- c("grey25", "grey55", "grey82")
  bp <- barplot(M, beside = FALSE, col = sh, border = "white", axes = FALSE,
                names.arg = rep("", length(ord)), ylim = c(0, 4.75),
                ylab = "Excess water already released (cm)")
  axis(2); box()
  text(bp, par("usr")[3] - 0.45, labels = ALL[ord], srt = 30, adj = 1, xpd = TRUE, cex = 0.75)
  for (i in seq_along(ord))
    text(bp[i], BC[ord[i], "total"] + 0.14,
         sprintf("%.2f\n(n=%d)", BC[ord[i], "total"], BC[ord[i], "n"]), cex = 0.6)
  abline(h = 0)
  segments(par("usr")[1], 1, par("usr")[2], 1, lty = 2, lwd = 1.2, col = "grey30")
  text(par("usr")[2] - 0.15, 1.13, "measured release at this depth = 1.0 cm",
       adj = 1, cex = 0.62, font = 3, col = "grey30")
  legend("topright", bty = "n", cex = 0.72, fill = sh, border = "white",
         legend = c("0-10 cm", "10-20 cm", "20-30 cm"),
         title = "depth band the water came from", title.adj = 0)
  mtext("Excess released by the product at each profile's own observed D1, so the measured release is 1.0 cm in every bar",
        1, line = 4.4, adj = 0, cex = 0.6, font = 3)
})

## ============================================================ FIGURE 4
## The discrimination figure: predicted against observed D1, one panel each.
bootr <- function(x, y, B = 2000) {
  set.seed(20260728)          # matches boot_ci() in d1_full_and_dispersion.R
  n <- length(x); b <- replicate(B, { i <- sample.int(n, n, TRUE); cor(x[i], y[i]) })
  quantile(b, c(.025, .975))
}
render("fig4_discrimination", 6.9, 4.8, oma = c(2.6, 2.8, 0.4, 0.4), draw = function() {
  par(mfrow = c(2, 3), mar = c(0.6, 0.6, 0.6, 0.6), pty = "s")
  LIM <- c(5, 95)
  for (i in seq_along(ALL)) {
    p <- names(ALL)[i]
    ok <- is.finite(R$raw_log) & is.finite(R[[p]])
    x <- R$raw_log[ok]; y <- R[[p]][ok]
    plot(NA, xlim = LIM, ylim = LIM, axes = FALSE, xlab = "", ylab = "")
    if (p == "cogtf") rect(LIM[1], LIM[1], LIM[2], LIM[2], col = "grey96", border = NA)
    abline(0, 1, col = "grey55", lwd = 1.1)
    points(x, y, pch = 16, cex = 0.42, col = adjustcolor(COL[p], alpha.f = 0.5))
    cf <- coef(lm(y ~ x)); abline(cf, col = COL[p], lty = 2, lwd = 1.6)
    axis(1, labels = i > 3); axis(2, labels = i %in% c(1, 4))
    box(lwd = if (p == "cogtf") 2.0 else 1)
    ci <- bootr(x, y)
    mtext(ALL[[p]], 3, line = -1.25, adj = 0.06, font = 2, cex = 0.72)
    legend("bottomright", bty = "n", cex = 0.6, adj = 0,
           legend = c(sprintf("r = %.2f (%.2f, %.2f)", cor(x, y), ci[1], ci[2]),
                      sprintf("SD ratio = %.2f", sd(y) / sd(x)),
                      sprintf("slope = %.2f", cf[2]),
                      sprintf("n = %d", length(x))))
    if (p == "cogtf") mtext("training-domain benchmark", 3, line = -2.2, adj = 0.06,
                            cex = 0.58, font = 3)
  }
  mtext(expression("Observed "*italic(D)[1]*" (cm)"), 1, outer = TRUE, line = 1.2)
  mtext(expression("Predicted "*italic(D)[1]*" (cm)"), 2, outer = TRUE, line = 1.2, las = 0)
})

## ============================================================ FIGURE 5
## The dispersion figure: how wide is each product's distribution of D1?
render("fig5_dispersion", 6.9, 3.9, oma = c(0, 0, 0.4, 0), draw = function() {
  par(mar = c(4.4, 9.4, 1.4, 5.2))
  rows <- c("raw_log", "cogtf", "schaap", "ssurgo", "polaris", "solus_rosetta", "rosetta")
  labs <- c("MEASURED", ALL[rows[-1]])
  plot(NA, xlim = c(0, 95), ylim = c(0.4, length(rows) + 0.6), axes = FALSE,
       xlab = expression(italic(D)[1]*", water-table depth releasing 1 cm (cm)"), ylab = "")
  q <- quantile(R$raw_log, c(.01, .99), na.rm = TRUE)
  rect(q[1], 0.2, q[2], length(rows) + 0.8, col = "grey94", border = NA)
  axis(1); box()
  for (i in seq_along(rows)) {
    v <- R[[rows[i]]]; v <- v[is.finite(v)]; yy <- length(rows) - i + 1
    qq <- quantile(v, c(.01, .25, .5, .75, .99))
    cl <- if (rows[i] == "raw_log") "black" else COL[rows[i]]
    segments(qq[1], yy, qq[5], yy, col = cl, lwd = 1.1)
    segments(c(qq[1], qq[5]), yy - 0.11, c(qq[1], qq[5]), yy + 0.11, col = cl, lwd = 1.1)
    rect(qq[2], yy - 0.20, qq[4], yy + 0.20, col = adjustcolor(cl, alpha.f = 0.35),
         border = cl, lwd = 1.2)
    segments(qq[3], yy - 0.20, qq[3], yy + 0.20, col = cl, lwd = 2.2)
    if (rows[i] == "ssurgo") points(v[v > 40], rep(yy, sum(v > 40)), pch = 1, cex = 0.7, col = cl)
    text(104, yy, sprintf("%.1f", qq[5] - qq[1]), adj = 1, cex = 0.72, col = cl, xpd = NA)
    axis(2, at = yy, labels = labs[i], tick = FALSE, cex.axis = 0.78)
  }
  text(104, length(rows) + 0.95, "p99 - p1\n(cm)", adj = 1, cex = 0.62, font = 3, xpd = NA)
  mtext("box: interquartile range   whiskers: 1st to 99th percentile   open circles: the six gSSURGO profiles carrying 75% of its variance",
        1, line = 3.2, adj = 0, cex = 0.6, font = 3)
  mtext("grey band: 1st to 99th percentile of the measurements", 3, line = 0.1,
        adj = 0.02, cex = 0.6, font = 3)
})

cat("figures written to", FIG, "\n")
cat(sprintf("  Bh drier than paired E: %s
", paste(sprintf("%s %.0f%%", ALL, drier), collapse="; ")))
cat(sprintf("  Bh larger error:        %s
", paste(sprintf("%s %.0f%%", ALL, worse), collapse="; ")))
