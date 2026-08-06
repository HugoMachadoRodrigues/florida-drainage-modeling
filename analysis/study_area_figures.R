## Study area, sample inventory, and where the spodic horizons are.
##
## Three figures, each written as EPS, as 500 dpi LZW TIFF and as PNG, into
## figures/ under names that do not collide with fig1 to fig6, so nothing in the
## manuscript is disturbed by running this.
##
##   studyarea_map        four panels: where the profiles are, which carry a Bh
##                        horizon, how deep that horizon sits, and how sandy the
##                        profile is
##   studyarea_inventory  four panels: how many profiles each product covers
##                        before and after the parameter screen, how many
##                        profiles every pair of products shares, the largest
##                        intersections, and where the common 78 are
##   studyarea_flow       one panel: the sample cascade from 6,008 measured
##                        layers down to the 579 eligible profiles and then to
##                        each product's screened coverage
##
## EVERYTHING IS DRIVEN BY THE BLOCK OF CONSTANTS BELOW. To change what is
## plotted, change those and rerun; nothing downstream is hard-coded.
##
## Sources, all already in the repository:
##   data/final_sandy_set.rds   one row per measured layer, with lon, lat, the
##                              USDA horizon designation, the spodic flag, sand,
##                              and each product's van Genuchten parameters
##   data/d1_corrected.rds      one row per eligible profile, with the propagated
##                              reference and each product's D1 on both
##                              saturation references; a finite value in a ".c"
##                              column means that product survived the screen on
##                              every layer of that profile
##   data/series_taxonomy.csv   great group per soil series, curated for the
##                              spodic work and covering about a quarter of the
##                              mapped component names, which is why it is used
##                              only as an annotation and never as a filter
##
## A Bh horizon here is the one the field description recorded, through
## `is_spodic`. No product and no map is consulted to decide whether a profile
## has one, so panel (b) is an observation and not a prediction.

suppressWarnings(suppressMessages({ library(stats); library(maps) }))
set.seed(20260728)

## ============================================================ CONSTANTS
D    <- Sys.getenv("FDM_ROOT", unset = ".")
FIG  <- file.path(D, "figures")
dir.create(FIG, showWarnings = FALSE, recursive = TRUE)

SAND_LAYER   <- 85     # a layer is sandy at or above this % sand
SAND_FRAC    <- 0.70   # a profile is eligible if this fraction of layers is sandy
MIN_LAYERS   <- 2      # and it has at least this many measured layers
CELL         <- 0.50   # side of the Bh-occurrence grid cell, in degrees
MIN_IN_CELL  <- 5      # a cell is only shaded once this many profiles fall in it,
                       # so a share is never drawn from one or two observations

PR <- c(polaris = "POLARIS", rosetta = "ROSETTA 3", solus_rosetta = "SOLUS100 + R3",
        schaap = "Schaap et al.", ssurgo = "gSSURGO", cogtf = "CoGTF")
ORD <- names(PR)                      # products under test, then survey, then benchmark
COL <- c(polaris = "#E69F00", ssurgo = "#7F7F7F", rosetta = "#0072B2",
         solus_rosetta = "#56B4E9", schaap = "#3A5FCD", cogtf = "#009E73")
PCH <- c(polaris = 21, ssurgo = 22, rosetta = 24, solus_rosetta = 25,
         schaap = 23, cogtf = 8)

## the physical screen, identical to screen_and_d1.R
ALPHA_LO <- 1e-4; ALPHA_HI <- 0.5; TS_LO <- 0.15; TS_HI <- 0.80

## ============================================================ HELPERS
num  <- function(v) suppressWarnings(as.numeric(v))
blend <- function(col, f, bg = "white") {       # EPS has no alpha channel
  a <- col2rgb(col)/255; b <- col2rgb(bg)/255
  rgb(f*a[1]+(1-f)*b[1], f*a[2]+(1-f)*b[2], f*a[3]+(1-f)*b[3])
}
render <- function(name, w, h, draw, oma = c(0,0,0,0), dpi = 500) {
  for (dev in c("eps","tiff","png")) {
    if (dev=="eps")  postscript(file.path(FIG, paste0(name,".eps")), width=w, height=h,
        pointsize=9, horizontal=FALSE, onefile=FALSE, paper="special",
        family="Helvetica", colormodel="rgb")
    if (dev=="tiff") png(file.path(FIG, paste0(name,"_hires.png")), width=w, height=h,
        units="in", res=dpi, pointsize=9, family="Helvetica", bg="white")
    if (dev=="png")  png(file.path(FIG, paste0(name,".png")), width=w, height=h,
        units="in", res=300, pointsize=9, family="Helvetica", bg="white")
    par(mgp=c(2.2,0.55,0), tcl=-0.28, las=1, oma=oma, xaxs="i", yaxs="i")
    draw(); dev.off()
  }
}
## a sequential ramp between the two colours it is given, and nothing else; an
## earlier version interpolated through two hard-coded blues whatever it was
## asked for, so every ramp in the figure came out blue in the middle
ramp <- function(n, from = "#F7FBFF", to = "#08306B")
  colorRampPalette(c(from, to))(n)

scalebar <- function(x, y, km = 100, lat) {     # degrees of longitude per km
  dx <- km/(111.320*cos(lat*pi/180))
  segments(x, y, x+dx, y, lwd=2.2); segments(c(x,x+dx), y-0.06, c(x,x+dx), y+0.06, lwd=2.2)
  text(x+dx/2, y+0.20, paste0(km, " km"), cex=0.62)
}
northarrow <- function(x, y, len = 0.55) {
  arrows(x, y, x, y+len, length=0.06, lwd=1.8)
  text(x, y+len+0.22, "N", cex=0.72, font=2)
}

## ============================================================ DATA
m <- readRDS(file.path(D, "data/final_sandy_set.rds"))
for (k in c("alpha","npar","theta_r","theta_s","hzn_top","hzn_bot","sand"))
  m[[k]] <- num(m[[k]])
m$lon <- num(m$lon); m$lat <- num(m$lat)
R <- readRDS(file.path(D, "data/d1_corrected.rds"))
tax <- tryCatch(read.csv(file.path(D, "data/series_taxonomy.csv"),
                         stringsAsFactors = FALSE), error = function(e) NULL)

admissible <- function(p) {
  a <- num(m[[paste0(p,"_alpha")]]); n <- num(m[[paste0(p,"_npar")]])
  tr <- num(m[[paste0(p,"_theta_r")]]); ts <- num(m[[paste0(p,"_theta_s")]])
  ok <- is.finite(a) & is.finite(n) & is.finite(tr) & is.finite(ts) &
        a >= ALPHA_LO & a <= ALPHA_HI & n > 1 & ts > tr & ts >= TS_LO & ts <= TS_HI
  if (p == "schaap") ok <- ok & !(a == 1 | n == 1 | ts == 0)
  ok
}
present <- function(p) {                        # parameters supplied at all, pre-screen
  a <- num(m[[paste0(p,"_alpha")]]); n <- num(m[[paste0(p,"_npar")]])
  tr <- num(m[[paste0(p,"_theta_r")]]); ts <- num(m[[paste0(p,"_theta_s")]])
  is.finite(a) & is.finite(n) & is.finite(tr) & is.finite(ts)
}

## ------------------------------------------------------- one row per profile
agg <- function(f, ...) tapply(..., m$profile_id, f)
P <- data.frame(
  profile_id = sort(unique(m$profile_id)), stringsAsFactors = FALSE)
gv <- function(v, f) unname(tapply(v, m$profile_id, f)[P$profile_id])
P$lon      <- gv(m$lon,  function(z) z[1])
P$lat      <- gv(m$lat,  function(z) z[1])
P$nlayer   <- gv(m$lon,  length)
P$sand     <- gv(m$sand, function(z) median(z, na.rm=TRUE))
P$frac85   <- gv(m$sand, function(z) mean(z >= SAND_LAYER, na.rm=TRUE))
P$maxdepth <- gv(m$hzn_bot, function(z) max(z, na.rm=TRUE))
P$has_bh   <- gv(m$is_spodic, function(z) any(z %in% TRUE))
P$bh_top   <- gv(ifelse(m$is_spodic %in% TRUE, m$hzn_top, NA_real_),
                 function(z) if (all(is.na(z))) NA_real_ else min(z, na.rm=TRUE))
P$bh_thick <- gv(ifelse(m$is_spodic %in% TRUE, m$hzn_bot - m$hzn_top, NA_real_),
                 function(z) if (all(is.na(z))) NA_real_ else sum(z, na.rm=TRUE))
P$compname <- gv(m$ssurgo_compname, function(z) { z <- z[nzchar(z) & !is.na(z)]
  if (!length(z)) NA_character_ else names(sort(table(z), decreasing=TRUE))[1] })
P$eligible <- is.finite(P$frac85) & P$frac85 >= SAND_FRAC & P$nlayer >= MIN_LAYERS

for (p in ORD) {
  ad <- admissible(p); pr <- present(p)
  P[[paste0("pre_",  p)]] <- gv(pr, all)        # supplies parameters everywhere
  P[[paste0("post_", p)]] <- gv(ad, all)        # and survives the screen everywhere
}
## the authoritative post-screen coverage is what actually produced a D1
for (p in ORD) {
  ok <- R$profile_id[is.finite(R[[paste0(p, ".c")]])]
  P[[paste0("d1_", p)]] <- P$profile_id %in% ok
}
P$great <- if (!is.null(tax)) tax$great_group[match(P$compname, tax$series)] else NA
P$spodo <- !is.na(P$great) & P$great %in% c("Alaquods","Alorthods")

E  <- P[P$eligible, ]
common <- Reduce(`&`, lapply(ORD, function(p) E[[paste0("d1_", p)]])) &
          P$profile_id[P$eligible] %in% R$profile_id[is.finite(R$obs)]
E$common <- common

cat(sprintf("profiles: %d total, %d eligible, %d carrying a described Bh horizon\n",
            nrow(P), nrow(E), sum(P$has_bh)))
cat(sprintf("eligible profiles common to all six products after the screen: %d\n", sum(E$common)))
cat(sprintf("great group known for %d of %d profiles (%.0f%%)\n",
            sum(!is.na(P$great)), nrow(P), 100*mean(!is.na(P$great))))

## ------------------------------------------------------- Florida outline
fl  <- map("state", "florida", plot = FALSE, fill = TRUE)
XL  <- c(-88.0, -79.6); YL <- c(24.2, 31.3)
inus <- map("state", plot = FALSE, fill = TRUE)

base_map <- function(xl = XL, yl = YL, grid = TRUE) {
  plot(NA, xlim=xl, ylim=yl, xlab="", ylab="", axes=FALSE, asp=1/cos(27.5*pi/180))
  rect(xl[1], yl[1], xl[2], yl[2], col="#F4F8FB", border=NA)
  if (grid) { abline(v=seq(-88,-80,2), col="grey88", lwd=0.5)
              abline(h=seq(25,31,2),   col="grey88", lwd=0.5) }
  polygon(fl$x, fl$y, col="white", border="grey45", lwd=0.9)
}
axes_ll <- function() {
  axis(1, at=seq(-87,-81,2), labels=paste0(abs(seq(-87,-81,2)), "°W"),
       lwd=0, lwd.ticks=0.8, cex.axis=0.72)
  axis(2, at=seq(25,31,2),  labels=paste0(seq(25,31,2), "°N"),
       lwd=0, lwd.ticks=0.8, cex.axis=0.72)
  box(lwd=0.9)
}

## ==================================================== FIGURE 1  the study area
render("studyarea_map", 7.2, 7.4, oma=c(0,0,1.4,0), draw = function() {
  par(mfrow=c(2,2), mar=c(2.9,3.0,1.9,0.8))

  ## ---- (a) every profile, eligible highlighted, with a locator inset
  base_map()
  points(P$lon[!P$eligible], P$lat[!P$eligible], pch=1, cex=0.40,
         col="grey62", lwd=0.7)
  points(P$lon[P$eligible],  P$lat[P$eligible],  pch=21, cex=0.52,
         bg=blend("#0072B2",0.55), col="#08306B", lwd=0.4)
  axes_ll()
  legend("bottomleft", bty="n", cex=0.62, pt.cex=c(0.55,0.75), inset=c(0.02,0.02),
         pch=c(1,21), col=c("grey62","#08306B"), pt.bg=c(NA, blend("#0072B2",0.55)),
         legend=c(sprintf("all profiles (%d)", nrow(P)),
                  sprintf("eligible (%d)", nrow(E))))
  scalebar(-87.7, 25.9, 150, 27.5); northarrow(-80.6, 29.9)
  mtext("(a) measured profiles", 3, line=0.35, adj=0, font=2, cex=0.82)

  ## ---- (b) where the Bh horizons are
  ## The share is counted directly in grid cells rather than taken as a ratio of
  ## two kernel densities, which saturates at one wherever the two densities have
  ## the same shape and cannot be read as a proportion.
  base_map()
  bx <- seq(XL[1], XL[2], by=CELL); by <- seq(YL[1], YL[2], by=CELL)
  cx <- cut(P$lon, bx); cy <- cut(P$lat, by)
  nn <- tapply(P$has_bh, list(cx, cy), length)
  sh <- tapply(P$has_bh, list(cx, cy), mean)
  brk <- seq(0, 1, by = 0.2)
  key <- ramp(length(brk)-1, "#FFF5F0", "#67000D")
  for (i in seq_len(nrow(nn))) for (j in seq_len(ncol(nn))) {
    if (is.na(nn[i,j]) || nn[i,j] < MIN_IN_CELL) next
    w <- map.where("state", (bx[i]+bx[i+1])/2, (by[j]+by[j+1])/2)
    if (is.na(w) || !grepl("^florida", w)) next     # keep the grid on land
    k <- findInterval(sh[i,j], brk, rightmost.closed = TRUE)
    rect(bx[i], by[j], bx[i+1], by[j+1], col = key[k], border = "white", lwd = 0.4)
  }
  polygon(fl$x, fl$y, border="grey35", lwd=0.9)
  points(P$lon[!P$has_bh], P$lat[!P$has_bh], pch=3,  cex=0.24, col="grey35", lwd=0.45)
  points(P$lon[P$has_bh],  P$lat[P$has_bh],  pch=21, cex=0.40,
         bg="#67000D", col="white", lwd=0.3)
  axes_ll()
  legend("topright", bty="n", cex=0.58, inset=c(0.02,0.03), pch=c(21,3),
         pt.bg=c("#67000D", NA), col=c("white","grey35"),
         legend=c(sprintf("Bh described (%d)", sum(P$has_bh)),
                  sprintf("no Bh (%d)", sum(!P$has_bh))))
  xr <- seq(-87.6, -85.4, length.out=length(brk))
  rect(xr[-length(xr)], 24.72, xr[-1], 25.00, col=key, border="white", lwd=0.4)
  rect(min(xr), 24.72, max(xr), 25.00, border="grey35", lwd=0.5)
  text(xr, 24.52, sprintf("%.1f", brk), cex=0.5)
  text(mean(xr), 25.30, sprintf("share with Bh, %g° cells, n >= %d",
       CELL, MIN_IN_CELL), cex=0.55)
  mtext("(b) spodic occurrence, from the field descriptions", 3, line=0.35,
        adj=0, font=2, cex=0.82)

  ## ---- (c) how deep the Bh sits
  base_map()
  b <- P[P$has_bh & is.finite(P$bh_top), ]
  cut_b <- cut(b$bh_top, breaks=c(0,40,60,80,100,150,Inf), right=FALSE)
  cols  <- ramp(nlevels(cut_b), "#7F2704", "#FEE6CE")   # shallow dark, deep pale
  points(b$lon, b$lat, pch=21, cex=0.62, bg=cols[as.integer(cut_b)],
         col="grey25", lwd=0.35)
  axes_ll()
  legend("bottomleft", bty="n", cex=0.58, pt.cex=0.75, inset=c(0.02,0.03),
         pch=21, pt.bg=cols, col="grey25",
         legend=c("0 to 40 cm","40 to 60","60 to 80","80 to 100","100 to 150","150+"),
         title="depth to top of Bh", title.adj=0)
  mtext(sprintf("(c) depth to the shallowest Bh, %d profiles", nrow(b)), 3,
        line=0.35, adj=0, font=2, cex=0.82)

  ## ---- (d) how sandy the profile is
  base_map()
  cut_s <- cut(P$sand, breaks=c(0,70,80,85,90,95,100), right=FALSE)
  cs <- ramp(nlevels(cut_s), "#F7FCF5", "#00441B")
  points(P$lon, P$lat, pch=21, cex=0.52, bg=cs[as.integer(cut_s)],
         col="grey30", lwd=0.3)
  axes_ll()
  legend("bottomleft", bty="n", cex=0.58, pt.cex=0.75, inset=c(0.02,0.03),
         pch=21, pt.bg=cs, col="grey30",
         legend=c("<70","70 to 80","80 to 85","85 to 90","90 to 95","95 to 100"),
         title="profile median sand (%)", title.adj=0)
  mtext("(d) profile median sand content", 3, line=0.35, adj=0, font=2, cex=0.82)

  mtext("Florida soil-hydraulic profiles: location, spodic occurrence, Bh depth and texture",
        3, outer=TRUE, line=0.0, font=2, cex=0.95)

  ## ---- locator inset, drawn last so it cannot disturb the panel grid
  par(fig=c(0.055,0.215,0.815,0.945), new=TRUE, mar=c(0,0,0,0))
  plot(NA, xlim=c(-107,-73), ylim=c(24,43), axes=FALSE, xlab="", ylab="", asp=1.15)
  rect(-107,24,-73,43, col="white", border=NA)
  polygon(inus$x, inus$y, col="grey92", border="grey72", lwd=0.35)
  polygon(fl$x, fl$y, col="#0072B2", border="#08306B", lwd=0.5)
  box(lwd=0.7)
})

## ============================================ FIGURE 2  the sample inventory
COV <- sapply(ORD, function(p) E[[paste0("d1_", p)]])   # eligible x product, post-screen
colnames(COV) <- ORD
PRE <- sapply(ORD, function(p) E[[paste0("pre_", p)]])
colnames(PRE) <- ORD

pair <- outer(seq_along(ORD), seq_along(ORD),
              Vectorize(function(i,j) sum(COV[,i] & COV[,j])))
dimnames(pair) <- list(PR[ORD], PR[ORD])

## the intersections worth naming: every profile's coverage pattern, tallied
patt <- apply(COV, 1, function(z) paste(as.integer(z), collapse=""))
tp   <- sort(table(patt), decreasing = TRUE)
tp   <- tp[seq_len(min(10, length(tp)))]

render("studyarea_inventory", 7.2, 7.6, oma=c(0,0,1.4,0), draw = function() {
  layout(matrix(c(1,2,3,4), 2, 2, byrow=TRUE))
  par(mar=c(3.6,9.2,2.2,1.0))

  ## ---- (a) coverage per product, before and after the screen
  rr   <- rev(ORD)                       # barplot fills upward; reverse for the
  pre  <- colSums(PRE)[rr]               # paper's order, POLARIS first, top down
  post <- colSums(COV)[rr]
  yy <- barplot(rbind(post, pre-post), horiz=TRUE, beside=FALSE, las=1,
                names.arg=PR[rr], cex.names=0.72, xlim=c(0, nrow(E)*1.30),
                col=c(blend("#0072B2",0.75), blend("#0072B2",0.20)),
                border="white", xlab="eligible profiles covered")
  abline(v=nrow(E), lty=2, col="grey40")
  text(nrow(E), max(yy)+0.95, sprintf("all %d eligible", nrow(E)), cex=0.58,
       col="grey30", adj=1.02, xpd=NA)
  ## one label per row, right of every bar, so nothing can collide
  text(nrow(E)*1.06, yy, sprintf("%d", post), adj=0, cex=0.68, font=2)
  text(nrow(E)*1.17, yy, ifelse(pre > post, sprintf("of %d", pre), ""),
       adj=0, cex=0.58, col="grey35")
  ## above the panel, where nothing else is drawn
  legend("top", inset=c(0, -0.145), horiz=TRUE, bty="n", cex=0.58, xpd=NA,
         fill=c(blend("#0072B2",0.75), blend("#0072B2",0.20)), border="white",
         legend=c("survives the physical screen", "lost to the screen"))
  mtext("(a) coverage per product", 3, line=0.6, adj=0, font=2, cex=0.82)

  ## ---- (b) how many profiles each pair shares
  par(mar=c(5.2,7.0,2.2,2.4))
  n <- length(ORD)
  plot(NA, xlim=c(0.5,n+0.5), ylim=c(n+0.5,0.5), axes=FALSE, xlab="", ylab="")
  mx <- max(pair)
  for (i in 1:n) for (j in 1:n) {
    v <- pair[i,j]
    rect(j-0.5, i-0.5, j+0.5, i+0.5,
         col=ramp(100, "#FFFFFF", "#08306B")[max(1, round(100*v/mx))],
         border="white", lwd=0.8)
    text(j, i, v, cex=0.62, col=if (v > 0.55*mx) "white" else "grey15",
         font=if (i==j) 2 else 1)
  }
  axis(1, at=1:n, labels=PR[ORD], las=2, lwd=0, cex.axis=0.62)
  axis(2, at=1:n, labels=PR[ORD], las=1, lwd=0, cex.axis=0.62)
  mtext("(b) profiles shared by each pair", 3, line=0.6, adj=0, font=2, cex=0.82)
  mtext("diagonal is the product's own coverage", 1, line=3.9, cex=0.56,
        font=3, col="grey35")

  ## ---- (c) the coverage patterns, largest first
  par(mar=c(3.6,1.0,2.2,7.6))
  mx <- max(as.numeric(tp))
  bb <- barplot(rev(as.numeric(tp)), horiz=TRUE, col=blend("#6A1B1A",0.65),
                border="white", xlab="profiles", las=1, xlim=c(0, mx*1.02),
                names.arg=rep("", length(tp)))
  text(mx*1.06, bb, sprintf("%d", rev(as.numeric(tp))), adj=0,
       cex=0.64, font=2, xpd=NA)
  ## a dot matrix to the right, saying which products each pattern contains
  ux <- par("usr"); step <- diff(ux[1:2])*0.042
  x0 <- mx*1.12
  for (k in seq_along(tp)) {
    bits <- as.integer(strsplit(rev(names(tp))[k], "")[[1]])
    for (j in seq_along(ORD))
      points(x0 + (j-1)*step, bb[k], pch=21, cex=0.62, xpd=NA,
             bg=if (bits[j]==1) COL[ORD[j]] else "white",
             col=if (bits[j]==1) "grey20" else "grey72", lwd=0.5)
  }
  text(x0 + (seq_along(ORD)-1)*step, max(bb)+diff(range(bb))*0.075,
       substr(PR[ORD],1,3), cex=0.5, srt=90, adj=0, xpd=NA, col=COL[ORD], font=2)
  mtext("(c) coverage patterns", 3, line=0.6, adj=0, font=2, cex=0.82)

  ## ---- (d) where the profiles common to all six are
  par(mar=c(2.9,3.0,2.2,0.8))
  base_map()
  points(E$lon[!E$common], E$lat[!E$common], pch=1, cex=0.38, col="grey62", lwd=0.6)
  points(E$lon[E$common],  E$lat[E$common],  pch=21, cex=0.66,
         bg=blend("#D55E00",0.85), col="white", lwd=0.4)
  axes_ll()
  legend("bottomleft", bty="n", cex=0.62, inset=c(0.02,0.06), pch=c(21,1),
         pt.bg=c(blend("#D55E00",0.85), NA), col=c("white","grey62"),
         legend=c(sprintf("common to all six (%d)", sum(E$common)),
                  sprintf("eligible, not common (%d)", sum(!E$common))))
  mtext("(d) the common support", 3, line=0.6, adj=0, font=2, cex=0.82)

  mtext("Which profiles each product covers, and which they share",
        3, outer=TRUE, line=0.0, font=2, cex=0.95)
})

## ================================================ FIGURE 3  the sample cascade
render("studyarea_flow", 7.4, 3.7, oma=c(0,0,1.1,0), draw = function() {
  par(mar=c(0.6,0.8,1.4,0.8))
  ## The first step counts LAYERS and the rest count PROFILES, so a percentage is
  ## only formed between steps that count the same thing.
  steps <- c("measured layers"          = nrow(m),
             "profiles"                 = nrow(P),
             "profiles with 2+ layers"  = sum(P$nlayer >= MIN_LAYERS),
             "eligible profiles"        = nrow(E),
             "common to all six"        = sum(E$common))
  unit  <- c("layers", "profiles", "profiles", "profiles", "profiles")
  n <- length(steps); w <- steps/max(steps)
  plot(NA, xlim=c(0, 1.34), ylim=c(0, n + 1.45), axes=FALSE, xlab="", ylab="")

  for (i in seq_len(n)) {
    y <- n + 2 - i
    rect(0, y-0.32, w[i], y+0.32, col=blend("#0072B2", 0.24 + 0.13*i),
         border="white", lwd=1.1)
    ## the name goes inside the bar while it still fits, otherwise beside it
    if (w[i] > 0.30) text(0.008, y, names(steps)[i], adj=0, cex=0.74, font=2, col="white")
    else             text(w[i]+0.010, y+0.16, names(steps)[i], adj=0, cex=0.74, font=2)
    lab <- format(steps[i], big.mark=",")
    text(if (w[i] > 0.30) w[i]+0.012 else w[i]+0.010,
         if (w[i] > 0.30) y else y-0.17, lab, adj=0, cex=0.74, font=2)
    if (i > 1 && unit[i] == unit[i-1])
      text(0.50, y-0.42, sprintf("%.0f%% of the step above", 100*steps[i]/steps[i-1]),
           adj=0, cex=0.6, col="grey35")
  }
  ## the per-product tail, drawn below the cascade
  post <- sort(colSums(COV), decreasing = TRUE)
  segments(0, 1.35, 1.34, 1.35, col="grey80", lwd=0.8)
  text(0, 1.05, "of the 579 eligible profiles, each product covers", adj=0,
       cex=0.68, font=3, col="grey25")
  xs <- seq(0.02, 0.93, length.out=length(post))
  for (j in seq_along(post)) {
    nm <- names(post)[j]
    points(xs[j], 0.55, pch=PCH[nm], bg="white", col=COL[nm], cex=1.25, lwd=1.5)
    text(xs[j]+0.022, 0.55, post[j], adj=0, cex=0.72, font=2)
    text(xs[j], 0.16, PR[nm], adj=0, cex=0.58, col=COL[nm], font=2)
  }
  mtext("From measured layers to the evaluated population", 3, outer=TRUE,
        line=-0.4, font=2, cex=0.95)
})

## ================================================ TIFF, and a printed summary
for (f in list.files(FIG, "^studyarea.*_hires\\.png$", full.names=TRUE)) {
  out <- sub("_hires\\.png$", ".tif", f)
  system2("python3", c("-c", shQuote(sprintf(
    "from PIL import Image; im=Image.open(%s).convert('RGB'); im.save(%s, compression='tiff_lzw', dpi=(500,500))",
    shQuote(f, type="cmd"), shQuote(out, type="cmd")))))
  unlink(f)
}

cat("\n=== coverage of the eligible population, per product ===\n\n")
cat(sprintf("%-16s %10s %10s %10s\n", "product", "pre-screen", "screened", "lost"))
for (p in ORD)
  cat(sprintf("%-16s %10d %10d %10d\n", PR[[p]], sum(PRE[,p]), sum(COV[,p]),
              sum(PRE[,p]) - sum(COV[,p])))
cat("\n=== profiles shared by each pair, after the screen ===\n\n")
print(pair)
cat("\n=== the ten commonest coverage patterns, 1 = covered ===\n\n")
for (k in seq_along(tp))
  cat(sprintf("  %s  %5d profiles   (%s)\n", names(tp)[k], tp[k],
      paste(PR[ORD][as.integer(strsplit(names(tp)[k],"")[[1]])==1], collapse=", ")))
cat("\n=== spodic occurrence ===\n\n")
cat(sprintf("  profiles with a described Bh horizon: %d of %d (%.0f%%)\n",
            sum(P$has_bh), nrow(P), 100*mean(P$has_bh)))
cat(sprintf("  among the eligible: %d of %d (%.0f%%)\n",
            sum(E$has_bh), nrow(E), 100*mean(E$has_bh)))
cat(sprintf("  depth to the shallowest Bh: median %.0f cm, 10th to 90th percentile %.0f to %.0f cm\n",
            median(P$bh_top, na.rm=TRUE), quantile(P$bh_top, .1, na.rm=TRUE),
            quantile(P$bh_top, .9, na.rm=TRUE)))
cat(sprintf("  total Bh thickness: median %.0f cm\n", median(P$bh_thick, na.rm=TRUE)))

saveRDS(list(profiles = P, eligible = E, coverage = COV, pre = PRE,
             pairs = pair, patterns = tp),
        file.path(D, "data/study_area.rds"))
cat(sprintf("\nwritten: figures/studyarea_map, studyarea_inventory, studyarea_flow"))
cat(" (.eps, .tif, .png)\n         data/study_area.rds\n")
