## Paper 2 figures, drawn to the conventions of classical soil physics and
## vadose-zone hydrology:
##
##   * water content against |h| on a logarithmic abscissa
##   * depth on the ordinate, increasing downward
##   * measured drawn heavy black with a white halo; products as coloured lines
##     whose line types also separate them in greyscale
##   * panels lettered bold inside the upper left
##   * serif type throughout, ticks inward, closed box
##   * colour-blind-safe palette (Okabe-Ito)
##
## Rendered to PDF for submission and to PNG at 300 dpi for screen. The PNG is
## drawn by R rather than converted, because converting the PDF loses the page
## background.

suppressWarnings(suppressMessages(library(stats)))
set.seed(20260727)
D <- "~/Documents/florida-drainage-modeling"
FIG <- file.path(D, "figures")
dir.create(FIG, showWarnings = FALSE, recursive = TRUE)

x <- readRDS(file.path(D, "data/paper2_results.rds"))
TB <- readRDS(file.path(D, "data/paper2_tables.rds"))
R <- x$R; CV <- x$curves; dd <- x$dd
REP <- "Florida_dataset787"

PROD <- c(polaris = "POLARIS", ssurgo = "gSSURGO", rosetta = "ROSETTA 3",
          solus_rosetta = "SOLUS100 + ROSETTA 3", cogtf = "CoGTF",
          schaap = "Schaap et al.")
ORD <- names(PROD)
COL <- c(polaris = "#D55E00", ssurgo = "#E69F00", rosetta = "#0072B2",
         solus_rosetta = "#56B4E9", cogtf = "#009E73", schaap = "#CC79A7")
LTY <- c(polaris = 1, ssurgo = 2, rosetta = 1, solus_rosetta = 2,
         cogtf = 1, schaap = 4)
DGRID <- seq(1, 150, by = 1)
WT <- c(0, 30)                # seasonal high water table, NRCS G156BC141FL

vg <- function(h, a, n, tr, ts) tr + (ts - tr) / (1 + (a * h)^n)^(1 - 1 / n)
num <- function(v) suppressWarnings(as.numeric(v))
med <- function(v) median(v[is.finite(v)])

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
  m <- as.vector(outer(2:9, 10^(floor(log10(min(at))):ceiling(log10(max(at))))))
  axis(side, at = m[m >= min(at) & m <= max(at)], labels = FALSE, tcl = 0.2)
}
toplegend <- function() {
  op <- par(fig = c(0, 1, 0, 1), oma = c(0, 0, 0, 0), mar = c(0, 0, 0, 0),
            new = TRUE)
  plot(0, 0, type = "n", axes = FALSE, xlab = "", ylab = "")
  legend("top", ncol = 4, bty = "n", cex = 0.68, seg.len = 2.0, xpd = TRUE,
         legend = c("Measured", PROD), col = c("black", COL[ORD]),
         lty = c(1, LTY[ORD]), lwd = c(2.4, rep(1.6, 6)))
  par(op)
}

## ============================================================ FIGURE 1
sp <- dd[dd$is_spodic & dd$profile_id %in% x$keep, ]
MP <- list(measured = c(med(sp$alpha), med(sp$npar), med(sp$theta_r), med(sp$theta_s)))
for (pr in ORD) {
  g <- function(k) num(sp[[paste0(pr, "_", k)]])
  MP[[pr]] <- c(med(g("alpha")), med(g("npar")), med(g("theta_r")), med(g("theta_s")))
}

render("fig1_retention", 7.1, 4.4, oma = c(0, 0, 3.0, 0), draw = function() {
  par(mfrow = c(1, 2), mar = c(3.6, 4.0, 0.8, 0.8))
  h <- 10^seq(0, 4.2, length.out = 500)
  plot(NA, xlim = c(1, 10^4.2), ylim = c(0, 0.50), log = "x", axes = FALSE,
       xlab = "", ylab = "", xaxs = "i", yaxs = "i")
  ae <- 1 / MP$measured[1]
  abline(v = ae, col = "grey55", lty = 3)
  for (pr in ORD) lines(h, vg(h, MP[[pr]][1], MP[[pr]][2], MP[[pr]][3], MP[[pr]][4]),
                        col = COL[[pr]], lty = LTY[[pr]], lwd = 1.6)
  meas(h, vg(h, MP$measured[1], MP$measured[2], MP$measured[3], MP$measured[4]))
  points(ae, vg(ae, MP$measured[1], MP$measured[2], MP$measured[3], MP$measured[4]),
         pch = 21, bg = "black", cex = 1.15)
  box(); logax(1, 10^(0:4), parse(text = paste0("10^", 0:4)))
  axis(2, at = seq(0, 0.5, 0.1))
  title(xlab = expression("Pressure head, |" * italic(h) * "| (cm)"),
        ylab = expression("Water content, " * theta * " (cm"^3 * " cm"^-3 * ")"))
  panel("(a)")
  text(ae * 1.3, 0.035, expression(1 / alpha), cex = 0.82, col = "grey35", adj = 0)

  par(mar = c(6.8, 4.0, 0.8, 0.8))
  L <- c(list(1 / sp$alpha), lapply(ORD, function(pr) {
    a <- num(sp[[paste0(pr, "_alpha")]]); 1 / a[is.finite(a) & a > 0] }))
  names(L) <- c("Measured", PROD)
  boxplot(L, log = "y", axes = FALSE, outline = FALSE, boxwex = 0.55,
          col = c("grey85", COL[ORD]), border = "grey25", ylim = c(4, 260))
  box(); logax(2, c(5, 10, 20, 50, 100, 200))
  abline(h = med(1 / sp$alpha), lty = 3, col = "grey45")
  axis(1, at = seq_along(L), labels = FALSE)
  text(seq_along(L), 3.2, names(L), srt = 38, adj = 1, xpd = TRUE, cex = 0.76)
  title(ylab = expression("Air-entry scale, 1/" * alpha * " (cm)"))
  panel("(b)")
  toplegend()
})

## ============================================================ FIGURE 2
DP <- 100; kk <- DGRID <= DP
sym <- CV[[REP]]$sym; vm <- CV[[REP]]$vm
spt <- CV[[REP]]$spt; spb <- CV[[REP]]$spb

render("fig2_depth_profiles", 7.1, 5.0, oma = c(0, 0, 3.0, 0), draw = function() {
  par(mfrow = c(1, 2), mar = c(3.7, 4.0, 0.8, 0.8))
  plot(NA, xlim = c(0, 0.30), ylim = c(DP, 0), axes = FALSE, xlab = "", ylab = "",
       xaxs = "i", yaxs = "i")
  rect(0, WT[1], 0.30, WT[2], col = "grey93", border = NA)
  rect(0, spt, 0.30, spb, col = "#F4F4F4", border = "grey55", lty = 5, lwd = 0.9)
  for (pr in ORD) if (!is.null(CV[[REP]][[pr]]))
    lines(CV[[REP]][[pr]]$syp[kk], DGRID[kk], col = COL[[pr]], lty = LTY[[pr]],
          lwd = 1.6)
  meas(sym[kk], DGRID[kk])
  box(); axis(1, at = seq(0, 0.30, 0.05)); axis(2, at = seq(0, DP, 20))
  title(xlab = expression("Drainable porosity, " * italic(S)[y] *
                          " (cm"^3 * " cm"^-3 * ")"),
        ylab = "Water-table depth (cm)")
  panel("(a)")
  text(0.013, mean(WT), "seasonal high\nwater table", adj = 0, cex = 0.66,
       col = "grey30")
  text(0.295, mean(c(spt, spb)), "Bh", adj = 1, cex = 0.85, col = "grey20", font = 3)

  plot(NA, xlim = c(0, 22), ylim = c(DP, 0), axes = FALSE, xlab = "", ylab = "",
       xaxs = "i", yaxs = "i")
  rect(0, WT[1], 22, WT[2], col = "grey93", border = NA)
  rect(0, spt, 22, spb, col = "#F4F4F4", border = "grey55", lty = 5, lwd = 0.9)
  for (pr in ORD) if (!is.null(CV[[REP]][[pr]]))
    lines(CV[[REP]][[pr]]$vp[kk], DGRID[kk], col = COL[[pr]], lty = LTY[[pr]],
          lwd = 1.6)
  meas(vm[kk], DGRID[kk])
  d1m <- approx(vm, DGRID, xout = 1)$y
  d1p <- approx(CV[[REP]]$polaris$vp, DGRID, xout = 1)$y
  segments(1, 0, 1, max(d1m, d1p), col = "grey40", lty = 3)
  arrows(1, d1p, 1, d1m, length = 0.045, code = 3, lwd = 1.3)
  box(); axis(1, at = seq(0, 22, 4)); axis(2, at = seq(0, DP, 20))
  title(xlab = expression("Drained volume, " * italic(V) * " (cm)"),
        ylab = "Water-table depth (cm)")
  panel("(b)")
  text(1.8, mean(c(d1m, d1p)),
       sprintf("1 cm released at\n%.0f cm vs %.0f cm", d1p, d1m), adj = 0,
       cex = 0.68)
  toplegend()
})

## ============================================================ FIGURE 3
## Shares are computed per profile, where they sum to one by construction, then
## averaged, so the stacked bars sum to one exactly.
share_mean <- function(pr, q = "Sy", B = 2000) {
  z <- R[R$product == pr, ]
  a <- z[[paste0(q, "_amp")]]; dsp <- z[[paste0(q, "_disp")]]
  irr <- z[[paste0(q, "_irr")]]
  ok <- is.finite(a) & is.finite(dsp) & is.finite(irr)
  a <- a[ok]; dsp <- dsp[ok]; irr <- irr[ok]; n <- length(a)
  t2 <- a^2 + dsp^2 + irr^2
  S <- cbind(a^2 / t2, dsp^2 / t2, irr^2 / t2)
  bb <- replicate(B, colMeans(S[sample(n, n, replace = TRUE), , drop = FALSE]))
  list(pt = colMeans(S), lo = apply(bb, 1, quantile, .025),
       hi = apply(bb, 1, quantile, .975), n = n)
}
SH <- lapply(ORD, share_mean); names(SH) <- ORD
SHV <- lapply(ORD, share_mean, q = "V"); names(SHV) <- ORD
saveRDS(list(Sy = SH, V = SHV), file.path(D, "data/paper2_shares.rds"))

render("fig3_partition", 6.4, 4.1, draw = function() {
  par(mar = c(4.0, 9.8, 2.6, 0.8))
  M <- t(sapply(rev(ORD), function(pr) SH[[pr]]$pt))
  g <- c("grey80", "grey42", "grey12")
  b <- barplot(t(M), horiz = TRUE, col = g, border = "white", axes = FALSE,
               names.arg = rev(PROD[ORD]), las = 1, xlim = c(0, 1),
               cex.names = 0.86, space = 0.42)
  for (i in seq_along(ORD)) {
    pr <- rev(ORD)[i]; s <- SH[[pr]]; x0 <- s$pt[1]
    segments(x0 + s$lo[2], b[i], x0 + s$hi[2], b[i], lwd = 1.5)
    segments(c(x0 + s$lo[2], x0 + s$hi[2]), b[i] - 0.15,
             c(x0 + s$lo[2], x0 + s$hi[2]), b[i] + 0.15, lwd = 1.5)
  }
  axis(1, at = seq(0, 1, 0.2)); box()
  mtext(expression("Share of total squared error in " * italic(S)[y] *
                   "(" * italic(d) * ")"), side = 1, line = 2.4)
  legend("top", inset = c(0, -0.17), horiz = TRUE, bty = "n", cex = 0.7,
         fill = g, border = "white", xpd = TRUE,
         legend = c("Amplitude", "Depth displacement", "Irreducible shape"))
})

## ============================================================ FIGURE 4
render("fig4_release_depth", 7.1, 3.3, draw = function() {
  par(mfrow = c(1, 3), mar = c(3.6, 3.7, 2.0, 0.6), pty = "s")
  for (j in 1:3) {
    tg <- c(1, 2, 5)[j]; km <- paste0("d", tg, "_m"); kp <- paste0("d", tg, "_p")
    hi <- quantile(c(R[[km]], R[[kp]]), 0.995, na.rm = TRUE)
    lim <- c(0, ceiling(hi / 10) * 10)
    plot(NA, xlim = lim, ylim = lim, axes = FALSE, xlab = "", ylab = "",
         xaxs = "i", yaxs = "i")
    abline(0, 1, col = "grey30")
    for (pr in ORD) {
      z <- R[R$product == pr, ]
      points(z[[km]], z[[kp]], pch = 16, cex = 0.3,
             col = grDevices::adjustcolor(COL[[pr]], alpha.f = 0.32))
    }
    for (pr in ORD) {
      z <- R[R$product == pr, ]
      points(med(z[[km]]), med(z[[kp]]), pch = 21, bg = COL[[pr]], col = "black",
             cex = 1.5, lwd = 1.1)
    }
    box(); axis(1); axis(2)
    mtext(bquote(italic(V) == .(tg) * " cm"), 3, line = 0.3, cex = 0.9, font = 2)
    title(xlab = "Measured depth (cm)",
          ylab = if (j == 1) "Predicted depth (cm)" else "")
    panel(sprintf("(%s)", letters[j]))
    if (j == 3) legend("bottomright", bty = "n", cex = 0.62, pch = 21, pt.cex = 1.0,
                       pt.bg = COL[ORD], col = "black", legend = PROD)
  }
})

## ============================================================ FIGURE 5
render("fig5_oneone_sy", 7.1, 5.0, draw = function() {
  par(mfrow = c(2, 3), mar = c(3.4, 3.8, 1.8, 0.6), pty = "s")
  lim <- c(0, max(c(R$sy_mid_m, R$sy_mid_p), na.rm = TRUE) * 1.03)
  for (pr in ORD) {
    z <- R[R$product == pr, ]
    plot(NA, xlim = lim, ylim = lim, axes = FALSE, xlab = "", ylab = "",
         xaxs = "i", yaxs = "i")
    abline(0, 1, col = "grey30")
    points(z$sy_mid_m, z$sy_mid_p, pch = 16, cex = 0.45,
           col = grDevices::adjustcolor(COL[[pr]], alpha.f = 0.45))
    box(); axis(1, at = seq(0, 0.4, 0.1)); axis(2, at = seq(0, 0.4, 0.1))
    L <- TB$ccc[[pr]]
    mtext(PROD[[pr]], 3, line = 0.25, cex = 0.82, font = 2)
    legend("topleft", bty = "n", cex = 0.66, y.intersp = 1.15,
           legend = c(bquote(rho[c] == .(sprintf("%.2f", L[1]))),
                      bquote(italic(r) == .(sprintf("%.2f", L[2]))),
                      bquote(italic(C)[b] == .(sprintf("%.2f", L[3]))),
                      bquote(italic(v) == .(sprintf("%.2f", L[4])))))
    if (pr %in% c("polaris", "solus_rosetta"))
      title(ylab = expression("Predicted " * italic(S)[y] * " (cm"^3 * " cm"^-3 * ")"))
    if (pr %in% c("solus_rosetta", "cogtf", "schaap"))
      title(xlab = expression("Measured " * italic(S)[y] * " (cm"^3 * " cm"^-3 * ")"))
  }
})

cat("\nTABLE 3 (revised): three-way partition, mean of per-profile shares\n")
for (q in c("Sy", "V")) {
  cat(sprintf("-- %s --\n", q))
  S <- if (q == "Sy") SH else SHV
  for (pr in ORD) {
    s <- S[[pr]]
    cat(sprintf("  %-22s n=%3d  amp %.2f (%.2f-%.2f)  disp %.2f (%.2f-%.2f)  irr %.2f (%.2f-%.2f)\n",
                PROD[[pr]], s$n, s$pt[1], s$lo[1], s$hi[1], s$pt[2], s$lo[2],
                s$hi[2], s$pt[3], s$lo[3], s$hi[3]))
  }
}
cat("\nfigures:\n"); print(list.files(FIG, pattern = "\\.pdf$"))
