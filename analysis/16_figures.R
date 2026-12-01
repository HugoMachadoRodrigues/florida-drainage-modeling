## Figures for the Vadose Zone Journal submission.
##
## Format: PNG at 600 dpi and nothing else, which meets the 600 dpi MDPI asks
## for and the 500 dpi the ACSESS template required. Fonts are limited to Arial, Courier, Times
## and Symbol, so Helvetica throughout. Transparency is avoided anywhere it would
## change the printed colour, a habit kept from the EPS era that costs nothing
## and keeps every fill predictable.
##
## DESIGN RULE: every figure must show a RESULT and carry its own conclusion on
## the plot. A figure that plots numbers the reader could read from a table has
## not earned its place.
##
## The file stems are historical and the builder keys on them; the manuscript
## numbers, set by first mention, are:
##
##   fig1_  Figure 2  where on the curve each product goes wrong      (3.1)
##   fig2_  Figure 3  the Bh horizon, paired within profile           (3.2)
##   fig3_  Figure 4  regional agreement against discrimination       (3.4)
##   fig4_  Figure 5  predicted against reference                     (3.4)
##   fig5_  Figure 7  the target family and its texture control       (3.7)
##   fig6_  Figure 8  the population sweep and its control            (3.8)
##
## Two products are framed apart wherever panels allow it: CoGTF because it is an
## in-domain comparison, trained on these records, rather than a product under test, and gSSURGO because it
## supplies no retention parameters and its curve was reconstructed here from
## three anchors, none of them in the interval that determines D1.

suppressWarnings(suppressMessages(library(stats)))
set.seed(20260728)

## Every figure is written once, as PNG at 600 dpi, and in no other format. PNG
## is lossless, it is the one raster format a reader can open from the repository
## without a converter, and png() needs neither cairo nor XQuartz, so the probe
## and the hard stop that used to guard the TIFF device are gone with it.
D   <- Sys.getenv("FDM_ROOT", unset = ".")
source(file.path(D, "analysis/_shared.R"))
FIG <- file.path(D, "figures"); dir.create(FIG, showWarnings = FALSE, recursive = TRUE)

m  <- readRDS(file.path(D, "data/final_sandy_set.rds"))
R  <- readRDS(file.path(D, "data/d1_corrected.rds"))
SW <- as.data.frame(readRDS(file.path(D, "data/filter_sweep.rds")))
TF <- readRDS(file.path(D, "data/target_family.rds"))
## The out-of-sample benchmarks of analysis/22, added 23 October 2026: they take
## over from CoGTF the role of showing what a prediction can reach here, because
## CoGTF was trained on these records and its result is in sample.
BM <- readRDS(file.path(D, "data/out_of_sample_benchmarks.rds"))
num <- function(v) suppressWarnings(as.numeric(v))
for (k in c("alpha","npar","theta_r","theta_s","hzn_top","hzn_bot","sand")) m[[k]] <- num(m[[k]])

HD <- c(3.5, 20, 30, 45, 60, 80, 100, 150, 200, 345)
PR <- c(polaris = "POLARIS", ssurgo = "gSSURGO", rosetta = "ROSETTA 3",
        solus_rosetta = "SOLUS100 + R3", schaap = "Schaap et al.", cogtf = "CoGTF")
## panels and rows run: the four parameterised products under test, then the
## reconstructed survey comparison, then the in-domain benchmark
ORD <- c("polaris", "rosetta", "solus_rosetta", "schaap", "ssurgo", "cogtf")
COL <- c(polaris = "#E69F00", ssurgo = "#7F7F7F", rosetta = "#0072B2",
         solus_rosetta = "#56B4E9", schaap = "#3A5FCD", cogtf = "#009E73")
LTY <- c(polaris = 1, ssurgo = 3, rosetta = 1, solus_rosetta = 2, schaap = 4, cogtf = 5)
PCH <- c(polaris = 21, ssurgo = 22, rosetta = 24, solus_rosetta = 25, schaap = 23, cogtf = 8)
blend <- function(col, f, bg = "white") { a <- col2rgb(col)/255; b <- col2rgb(bg)/255
  rgb(f*a[1]+(1-f)*b[1], f*a[2]+(1-f)*b[2], f*a[3]+(1-f)*b[3]) }
vg <- function(h,a,n,tr,ts) tr + (ts-tr)/(1+(a*h)^n)^(1-1/n)
gp <- function(s,p,w) num(s[[paste0(p,"_",w)]])
S <- m[which(m$sand >= 85), ]

render <- function(name, w, h, draw, oma = c(0,0,0,0), dpi = 600) {
  png(file.path(FIG, paste0(name,".png")), width=w, height=h,
      units="in", res=dpi, pointsize=9, family="Helvetica", bg="white")
  par(mgp=c(2.2,0.55,0), tcl=-0.28, las=1, oma=oma, xaxs="i", yaxs="i")
  draw(); dev.off()
  ## the EPS and TIFF this figure used to be written as, so a stale copy in the
  ## working tree cannot be mistaken for a current one
  unlink(file.path(FIG, paste0(name, c(".eps", ".tif"))))
}
grid0 <- function(v=NULL,h=NULL,col="grey90"){ if(!is.null(v)) abline(v=v,col=col,lwd=0.6)
  if(!is.null(h)) abline(h=h,col=col,lwd=0.6) }
logax <- function(side, at){ axis(side, at=at, labels=at, lwd=0, lwd.ticks=0.8)
  mm <- as.vector(outer(2:9, 10^(-1:3)))
  axis(side, at=mm[mm>=min(at)&mm<=max(at)], labels=FALSE, tcl=-0.15, lwd=0, lwd.ticks=0.6) }

## Every axis that can reach below zero is labelled through this, so a negative
## number carries U+2212 and not a hyphen, as the journal asked at proof stage.
axisn <- function(side, at=axTicks(side), ...)
  axis(side, at=at, labels=sub("-", "\u2212", format(zapsmall(at), trim=TRUE), fixed=TRUE), ...)

tsd <- function(v){ q <- quantile(v,c(.05,.95)); sd(v[v>=q[1]&v<=q[2]]) }
nse_db <- function(o,p){ p <- p-(mean(p)-mean(o)); 1-sum((p-o)^2)/sum((o-mean(o))^2) }
bootci <- function(x,y,f,B=2000){ set.seed(20260728); n <- length(x)
  unname(quantile(replicate(B,{i<-sample.int(n,n,TRUE); f(x[i],y[i])}), c(.025,.975), na.rm=TRUE)) }

## Every panel is on the CLAMPED saturation reference, so the measurement and
## each product are both referenced to 3.5 cm suction. Mixing the two references
## within a row was a reporting defect in an earlier version.
MET <- t(vapply(names(PR), function(p){
  cp <- paste0(p, ".c")
  ok <- is.finite(R$obs)&is.finite(R[[cp]]); x <- R$obs[ok]; y <- R[[cp]][ok]
  ci <- bootci(x,y,function(a,b) suppressWarnings(cor(a,b,method="spearman")))
  c(err=median(y)-median(x), sdt=tsd(y)/tsd(x),
    rho=suppressWarnings(cor(x,y,method="spearman")), lo=ci[1], hi=ci[2],
    nse=nse_db(x,y), n=length(x))}, numeric(7)))

## The physical parameter screen of Section 2.5, on the sandy layer set. It is
## defined here, above the first figure that needs it, because every product
## curve drawn below is a screened curve. It was once defined lower down, and
## the two retention panels were drawn before it existed: that put the pre-screen
## Schaap row into a submitted figure, the row docs/14 lists as withdrawn.
ADMIS <- function(p) fdm_admissible(S, p)

## ======================================= MANUSCRIPT FIGURE 2  where on the curve
render("fig1_retention_bias", 6.9, 3.6, oma=c(0,0,1.9,0), draw=function(){
  par(mfrow=c(1,2), mar=c(3.4,4.2,0.6,0.8))
  hs <- exp(seq(log(3.5), log(345), length.out=300))
  plot(NA, xlim=c(3.3,360), ylim=c(0,0.46), log="x", axes=FALSE,
       xlab="Matric suction |h| (cm)",
       ylab=expression("Water content ("*cm^3~cm^-3*")"))
  rect(3.5,-1,60,1, col="#F4F4F4", border=NA); grid0(v=c(10,100), h=seq(0.1,0.4,0.1))
  for (p in names(PR)) {
    k <- ADMIS(p)
    a <- median(gp(S,p,"alpha")[k],na.rm=TRUE); n <- median(gp(S,p,"npar")[k],na.rm=TRUE)
    tr <- median(gp(S,p,"theta_r")[k],na.rm=TRUE); ts <- median(gp(S,p,"theta_s")[k],na.rm=TRUE)
    lines(hs, vg(hs,a,n,tr,ts), col=COL[p], lty=LTY[p], lwd=1.7) }
  th <- vapply(HD, function(h) median(S[[paste0("w.",h)]], na.rm=TRUE), numeric(1))
  lines(HD, th, col="white", lwd=4.5); lines(HD, th, lwd=2.4)
  points(HD, th, pch=21, bg="white", cex=0.85, lwd=1.5)
  logax(1, c(5,10,30,100,300)); axis(2, lwd=0, lwd.ticks=0.8); box(lwd=0.9)
  text(4.2, 0.03, "3.5 to 60 cm", adj=0, cex=0.58, col="grey30")
  mtext("(a)", 3, adj=0.03, line=-1.25, font=2)

  plot(NA, xlim=c(3.3,360), ylim=c(-0.135,0.135), log="x", axes=FALSE,
       xlab="Matric suction |h| (cm)", ylab="")
  title(ylab=expression("Prediction bias ("*cm^3~cm^-3*")"), line=2.95)
  rect(3.5,-1,60,1, col="#F4F4F4", border=NA); grid0(v=c(10,100), h=seq(-0.1,0.1,0.05))
  abline(h=0, lwd=1.2)
  for (p in names(PR)) {
    k <- ADMIS(p)
    b <- vapply(HD, function(h) median((vg(h, gp(S,p,"alpha"), gp(S,p,"npar"),
         gp(S,p,"theta_r"), gp(S,p,"theta_s")) - S[[paste0("w.",h)]])[k], na.rm=TRUE), numeric(1))
    lines(HD, b, col=COL[p], lty=LTY[p], lwd=1.7)
    points(HD, b, col=COL[p], bg="white", pch=PCH[p], cex=0.62, lwd=1.1) }
  logax(1, c(5,10,30,100,300)); axisn(2, lwd=0, lwd.ticks=0.8); box(lwd=0.9)
  text(300, -0.115, "too dry", adj=1, cex=0.62, font=3, col="grey30")
  text(300, 0.118, "too wet", adj=1, cex=0.62, font=3, col="grey30")
  mtext("(b)", 3, adj=0.03, line=-1.25, font=2)

  op <- par(fig=c(0,1,0,1), oma=c(0,0,0,0), mar=c(0,0,0,0), new=TRUE)
  plot(0,0,type="n",axes=FALSE); legend("top", ncol=4, bty="n", cex=0.66, seg.len=2.4, text.width=0.30,
    xpd=TRUE, legend=c("Measured", PR[ORD]), col=c("black", COL[ORD]),
    lty=c(1,LTY[ORD]), lwd=c(2.4,rep(1.7,6)), pch=c(21,PCH[ORD]),
    pt.bg="white", pt.cex=0.7); par(op)
})

## ======================================= MANUSCRIPT FIGURE 3  the Bh horizon
h <- m$hzn_desgn
m$hz <- ifelse(m$is_spodic, "Bh", ifelse(grepl("^E",h), "E", "other"))
S$hz <- m$hz[which(m$sand >= 85)]
## Aggregated exactly as analysis/10_verify_bh_vs_e.R aggregates: the per-profile
## median prediction and median measurement are taken separately and then
## differenced. Taking the median of the layer-level differences instead put
## 87, 68 and 87% on the figure where Section 3.2 reports 86, 67 and 86%.
p3 <- function(s,p) rowMeans(vapply(c(30,45,60), function(hh)
  vg(hh, gp(s,p,"alpha"), gp(s,p,"npar"), gp(s,p,"theta_r"), gp(s,p,"theta_s")),
  numeric(nrow(s))))
m3 <- rowMeans(vapply(c(30,45,60), function(hh) S[[paste0("w.",hh)]], numeric(nrow(S))))
PAIR <- lapply(names(PR), function(p){
  pr <- p3(S,p); k <- is.finite(pr) & is.finite(m3) & ADMIS(p)
  per <- function(hz, v) tapply(v[S$hz==hz&k], S$profile_id[S$hz==hz&k], median)
  pb <- per("Bh", pr); pe <- per("E", pr); mb <- per("Bh", m3); me <- per("E", m3)
  cm <- Reduce(intersect, list(names(pb), names(pe), names(mb), names(me)))
  list(bh = as.numeric(pb[cm]) - as.numeric(mb[cm]),
       e  = as.numeric(pe[cm]) - as.numeric(me[cm])) })
names(PAIR) <- names(PR)

render("fig2_bh_horizon", 6.9, 4.0, oma=c(0,0,0.3,0), draw=function(){
  par(mar=c(4.4,4.4,2.6,7.4))
  plot(NA, xlim=c(0.4, length(ORD)+0.6), ylim=c(-0.20,0.12), axes=FALSE, xlab="", ylab="")
  rect(0,-0.5,9,0, col="#FBF3E8", border=NA); grid0(h=seq(-0.15,0.10,0.05))
  abline(h=0, lwd=1.2)
  for (i in seq_along(ORD)) { p <- ORD[i]
    e <- PAIR[[p]]$e; b <- PAIR[[p]]$bh
    segments(i-0.16, median(e), i+0.16, median(e), col=COL[p], lwd=2.4)
    segments(i-0.16, median(b), i+0.16, median(b), col=COL[p], lwd=2.4)
    arrows(i, median(e), i, median(b), length=0.07, lwd=2.0, col=COL[p])
    text(i, median(e)+0.010, "E", cex=0.7, col=COL[p], font=2)
    text(i, median(b)-0.012, "Bh", cex=0.7, col=COL[p], font=2)
    text(i, 0.105, sprintf("%.0f%%", 100*mean(b < e)), cex=0.72, font=2, col=COL[p]) }
  axis(1, at=seq_along(ORD), labels=PR[ORD], lwd=0, cex.axis=0.68)
  axisn(2, lwd=0, lwd.ticks=0.9); box(lwd=0.9)
  mtext(expression("Prediction bias at 30 to 60 cm suction ("*cm^3~cm^-3*")"), 2, line=3.0, las=0, cex=0.95)
  mtext("Every product under-predicts the rise in retention from E to Bh",
        3, line=1.25, font=2, cex=1.0)
  mtext("arrows run from the eluvial E horizon to the Bh of the same profile; the percentage is how often the product under-predicts the rise from E to Bh",
        3, line=0.3, cex=0.6, font=3, col="grey35")
  text(length(ORD)+0.75, -0.06, "too dry", adj=0, cex=0.66, font=3, col="grey35", xpd=NA)
  text(length(ORD)+0.75, 0.06, "too wet", adj=0, cex=0.66, font=3, col="grey35", xpd=NA)
})

## ================================== FIGURE 4  agreement against discrimination
## Regional agreement on the abscissa, discrimination on the ordinate. The two
## black symbols are the out-of-sample benchmarks: a map kriged from the other
## profiles, which shows what a map can reach at a profile it has not seen, and
## measured texture fitted out of fold, which is the fair comparison for
## ROSETTA 3 because ROSETTA 3 runs on each profile's own measured texture.
render("fig3_agreement_vs_discrimination", 6.6, 4.6, oma=c(0,0,0,0), draw=function(){
  par(mar=c(4.3,4.3,2.6,1.2))
  plot(NA, xlim=c(-16.5,9.5), ylim=c(-0.42,0.88), axes=FALSE, xlab="", ylab="")
  ## one shaded band, not two: below 0.2 a rank correlation cannot order sites
  rect(-17,-0.5,10,0.20, col="#FBEFEF", border=NA)
  grid0(v=seq(-15,5,5), h=seq(-0.4,0.8,0.2))
  abline(h=0, lwd=1.2); abline(v=0, lwd=1.2, col="grey45", lty=2)
  text(9.2, 0.83, "useful for a site-specific decision", adj=1, cex=0.68, font=3, col="#1B6B37")
  text(9.2, -0.37, "cannot order one field against another",
       adj=1, cex=0.68, font=3, col="#9B2C2C")
  text(0.6, 0.44, "exact regional\nagreement", adj=0, cex=0.6, font=3, col="grey45")
  for (p in names(PR)) {
    segments(MET[p,"err"], MET[p,"lo"], MET[p,"err"], MET[p,"hi"], col=COL[p], lwd=1.6)
    points(MET[p,"err"], MET[p,"rho"], pch=PCH[p], col=COL[p], bg="white", cex=1.5, lwd=1.6)
  }
  lp <- list(polaris=c(0.9,0.075,4), ssurgo=c(0.9,-0.075,4), rosetta=c(-0.9,0.075,2),
             solus_rosetta=c(-0.9,-0.085,2), schaap=c(-0.9,0.075,2), cogtf=c(-0.9,0,2))
  ## CoGTF is labelled as in sample: it was trained on these records, so its
  ## position here is not evidence that the target can be ordered
  for (p in names(PR)) text(MET[p,"err"]+lp[[p]][1], MET[p,"rho"]+lp[[p]][2],
                            if (p == "cogtf") "CoGTF, in sample\n(trained on these records)" else PR[[p]],
                            adj=if(lp[[p]][3]==4) 0 else 1, cex=0.72, font=2, col=COL[p])
  bm <- rbind(map = BM$map["km1", ], texture = BM$texture)
  for (k in rownames(bm)) {
    segments(bm[k,"err"], bm[k,"lo"], bm[k,"err"], bm[k,"hi"], col="black", lwd=1.6)
    points(bm[k,"err"], bm[k,"rho"], pch=if (k=="map") 23 else 21, col="black",
           bg=if (k=="map") "black" else "white", cex=1.5, lwd=1.6) }
  text(bm["map","err"]-0.9, bm["map","rho"]+0.06, "map benchmark,\nout of sample",
       adj=1, cex=0.66, font=2)
  text(bm["texture","err"]+0.9, bm["texture","rho"]-0.13, "texture benchmark,\nout of sample",
       adj=0, cex=0.66, font=2)
  axisn(1, at=seq(-15,5,5), lwd=0, lwd.ticks=0.9)
  axisn(2, at=seq(-0.4,0.8,0.2), lwd=0, lwd.ticks=0.9); box(lwd=0.9)
  mtext(expression("Regional agreement: median error in "*italic(D)[1]*" (cm)"), 1, line=2.3, cex=0.95)
  mtext("Discrimination: rank correlation with the reference", 2, line=2.8, las=0, cex=0.95)
  mtext("Regional agreement does not imply discrimination", 3, line=1.25, font=2, cex=1.05)
  mtext("bars are 95% bootstrap intervals over profiles; black symbols are benchmarks tested on profiles they never saw",
        3, line=0.3, cex=0.62, font=3, col="grey35")
})

## ============================================ FIGURE 4  predicted vs reference
render("fig4_discrimination", 7.0, 5.0, oma=c(3.4,3.0,1.0,0.6), draw=function(){
  par(mfrow=c(2,3), mar=c(0.7,0.7,0.7,0.7), pty="s")
  LIM <- c(4,96)
  for (i in seq_along(ORD)) { p <- ORD[i]
    cp <- paste0(p,".c")
    ok <- is.finite(R$obs)&is.finite(R[[cp]]); x <- R$obs[ok]; y <- R[[cp]][ok]
    plot(NA, xlim=LIM, ylim=LIM, axes=FALSE, xlab="", ylab="")
    if (p=="cogtf") rect(LIM[1],LIM[1],LIM[2],LIM[2], col="#F1F8F3", border=NA)
    if (p=="ssurgo") rect(LIM[1],LIM[1],LIM[2],LIM[2], col="#F2F2F2", border=NA)
    grid0(v=seq(20,80,20), h=seq(20,80,20)); abline(0,1, col="grey45", lwd=1.1)
    dx <- density(x); dy <- density(y)
    polygon(dx$x, LIM[1]+9*dx$y/max(dx$y), col="grey88", border=NA)
    polygon(LIM[1]+9*dy$y/max(dy$y), dy$x, col=blend(COL[p],0.30), border=NA)
    points(x, y, pch=16, cex=0.38, col=blend(COL[p],0.55))
    cf <- coef(lm(y~x)); abline(cf, col=COL[p], lty=2, lwd=1.8)
    axis(1, labels=i>3, lwd=0, lwd.ticks=0.8, cex.axis=0.9)
    axis(2, labels=i%in%c(1,4), lwd=0, lwd.ticks=0.8, cex.axis=0.9)
    box(lwd=if(p=="cogtf") 1.9 else if(p=="ssurgo") 1.4 else 0.9,
        lty=if(p=="ssurgo") 2 else 1,
        col=if(p=="ssurgo") "grey40" else "black")
    mtext(PR[[p]], 3, line=-1.2, adj=0.055, font=2, cex=0.78)
    legend("topleft", bty="n", cex=0.62, adj=0, y.intersp=1.14, inset=c(0.015,0.24),
      ## negative values carry U+2212, as the journal asked at proof stage
      legend=sub("= -", "= \u2212", fixed=TRUE, c(
               sprintf("rho = %+.2f", MET[p,"rho"]),
               sprintf("trimmed ratio = %.2f", MET[p,"sdt"]),
               sprintf("efficiency = %+.2f", MET[p,"nse"]))))
    if (p=="cogtf") text(LIM[2]-2, LIM[1]+3.5, "in-domain, trained on these records", adj=1,
                         cex=0.6, font=3, col="#009E73")
    if (p=="ssurgo") text(LIM[2]-2, LIM[1]+3.5, "curve reconstructed from three anchors",
                          adj=1, cex=0.6, font=3, col="grey35")
    ## a value beyond the axes is said, not silently clipped
    nout <- sum(y > LIM[2] | y < LIM[1])
    if (nout) text(LIM[2]-8, LIM[2]-3, sprintf("%d profile%s beyond the axes, at %s cm", nout,
                   if (nout > 1) "s" else "", paste(sprintf("%.1f", y[y > LIM[2] | y < LIM[1]]), collapse = ", ")),
                   adj=1, cex=0.6, col="grey35") }
  mtext(expression("Reference "*italic(D)[1]*" (cm)"), 1, outer=TRUE, line=1.3, cex=0.95)
  mtext(expression("Predicted "*italic(D)[1]*" (cm)"), 2, outer=TRUE, line=1.2, las=0, cex=0.95)
  mtext("Grey density on the abscissa is the reference spread; the coloured density on the ordinate is what the product returns",
        1, outer=TRUE, line=2.3, cex=0.6, font=3, col="grey35")
})

## ============================================ FIGURE 5  the target family
## The rank correlation rises with the depth at which the drained volume is
## taken, and the control shows why: the target becomes resolvable from measured
## texture, and each texture-driven product tracks that and nothing else.
render("fig5_target_family", 7.0, 4.4, oma=c(0,0,2.6,0), draw=function(){
  par(mfrow=c(1,2), mar=c(3.8,3.9,1.6,0.8))
  TGT <- c(30,60,90,120); xs <- TGT
  sp <- function(oc,pc){ k <- is.finite(TF[[oc]])&is.finite(TF[[pc]])
    suppressWarnings(cor(TF[[oc]][k], TF[[pc]][k], method="spearman")) }
  plot(NA, xlim=c(22,128), ylim=c(-0.35,0.88), axes=FALSE,
       xlab="", ylab="Correlation with the reference")
  rect(20,-0.5,130,0.20, col="#FBEFEF", border=NA)
  grid0(v=TGT, h=seq(-0.2,0.8,0.2)); abline(h=0, lwd=1.2)
  for (p in names(PR)) {
    y <- vapply(TGT, function(g) sp(paste0("obs",g), paste0(p,g)), numeric(1))
    lines(xs, y, col=COL[p], lty=LTY[p], lwd=2)
    points(xs, y, col=COL[p], bg="white", pch=PCH[p], cex=0.8, lwd=1.2) }
  axis(1, at=TGT, lwd=0, lwd.ticks=0.8); axisn(2, lwd=0, lwd.ticks=0.8); box(lwd=0.9)
  mtext("Water-table depth d (cm)", 1, line=2.2, cex=0.85)
  mtext("(a) Spearman, as computed", 3, adj=0.04, line=0.3, font=2, cex=0.85)
  legend("bottomright", bty="n", cex=0.6,
         legend=ifelse(ORD == "cogtf", "CoGTF (in sample)", PR[ORD]), col=COL[ORD],
         lty=LTY[ORD], lwd=1.8, seg.len=2)

  pr <- function(oc,pc){ k <- is.finite(TF[[oc]])&is.finite(TF[[pc]])&is.finite(TF$sand120)&
      is.finite(TF$clay120)&is.finite(TF$maxdep)
    d <- data.frame(x=TF[[oc]][k], y=TF[[pc]][k], s=TF$sand120[k], c=TF$clay120[k], z=TF$maxdep[k])
    cor(resid(lm(x~s+c+z,d)), resid(lm(y~s+c+z,d))) }
  plot(NA, xlim=c(22,128), ylim=c(-0.35,0.88), axes=FALSE,
       xlab="", ylab="")
  rect(20,-0.5,130,0.20, col="#FBEFEF", border=NA)
  grid0(v=TGT, h=seq(-0.2,0.8,0.2)); abline(h=0, lwd=1.2)
  for (p in names(PR)) {
    y <- vapply(TGT, function(g) pr(paste0("obs",g), paste0(p,g)), numeric(1))
    lines(xs, y, col=COL[p], lty=LTY[p], lwd=2)
    points(xs, y, col=COL[p], bg="white", pch=PCH[p], cex=0.8, lwd=1.2) }
  axis(1, at=TGT, lwd=0, lwd.ticks=0.8); axisn(2, lwd=0, lwd.ticks=0.8); box(lwd=0.9)
  mtext("Water-table depth d (cm)", 1, line=2.2, cex=0.85)
  mtext("(b) Pearson, measured texture partialled out", 3, adj=0.04, line=0.3, font=2, cex=0.85)
  mtext("Correlation rises with depth in (a); for the texture-driven arms it vanishes in (b)",
        3, outer=TRUE, line=1.3, cex=0.8, font=2)
  mtext("the control is linear, so (b) is a Pearson partial and the two panels are not the same statistic",
        3, outer=TRUE, line=0.4, cex=0.62, font=3, col="grey35")
})

## ============================================ FIGURE 6  the filter sweep
render("fig6_filter_sweep", 6.9, 4.2, oma=c(0,0,2.1,0), draw=function(){
  par(mar=c(3.6,4.0,0.8,8.8))
  sw <- SW[SW$f==0.7 | SW$t==0, ]; sw <- sw[order(sw$t), ]
  xs <- ifelse(sw$t==0, 50, sw$t)
  plot(NA, xlim=c(48,92), ylim=c(0,0.80), axes=FALSE,
       xlab="Sand threshold defining the evaluated population (%)",
       ylab="Trimmed dispersion ratio, predicted / reference")
  grid0(v=seq(50,90,10), h=seq(0.1,0.7,0.1))
  for (p in names(PR)) {
    lines(xs, sw[[p]], col=COL[p], lty=LTY[p], lwd=2)
    points(xs, sw[[p]], col=COL[p], bg="white", pch=PCH[p], cex=0.7, lwd=1.1)
    yend <- sw[[p]][nrow(sw)] + switch(p, rosetta=-0.018, solus_rosetta=0.018, schaap=0.035, 0)
    text(92.6, yend, PR[[p]], adj=0, cex=0.62, col=COL[p], xpd=NA) }
  ## the control: the out-of-sample map benchmark, cross-validated within each
  ## population, on the same settings
  bw <- BM$sweep[BM$sweep$f==0.7 | BM$sweep$t==0, ]; bw <- bw[order(bw$t), ]
  stopifnot(identical(as.numeric(bw$t), as.numeric(sw$t)))
  lines(xs, bw$sdt, col="black", lwd=2.4)
  points(xs, bw$sdt, col="black", bg="black", pch=23, cex=0.75)
  text(92.6, bw$sdt[nrow(bw)] - 0.035, "map benchmark,\nout of sample", adj=0, cex=0.62, font=2, xpd=NA)
  axis(1, at=c(50,60,70,80,90), labels=c("none","60","70","80","90"), lwd=0, lwd.ticks=0.8)
  axis(2, lwd=0, lwd.ticks=0.8); box(lwd=0.9)
  text(51, 0.76, "no filter", cex=0.58, col="grey35", font=3, adj=0)
  mtext("Restricting the population by texture does not compress predictions mechanically",
        3, line=1.15, cex=0.85, font=2)
  mtext("if it did, every line would fall together; the out-of-sample benchmark holds while the texture-driven arms collapse",
        3, line=0.25, cex=0.62, font=3, col="grey35")
})

## ============================================ GRAPHICAL ABSTRACT
## A schematic of the whole study rather than a figure from the body, which MDPI
## does not allow: what D1 is, what is tested against what, and the four
## verdicts. The profile is a drawing, not data; every number printed is
## computed here from the stored objects, as in the abstract.
GA_BH <- readRDS(file.path(D, "data/bh_vs_e.rds"))
GA_SA <- readRDS(file.path(D, "data/study_area.rds"))$eligible
render("graphical_abstract", 8, 4, dpi=600, draw=function(){
  par(mar=c(0,0,0,0), xaxs="i", yaxs="i")
  plot.new(); plot.window(xlim=c(0,100), ylim=c(0,50))   # 12.5 units per inch both ways
  NAVY <- "#1F3A5F"; WATER <- "#1F78C8"; PRED <- "#0072B2"; MEAS <- "grey35"
  OKC <- "#1A9850"; NOC <- "#D55E00"
  m1 <- function(v, d) sub("^-", "−", formatC(v, format="f", digits=d))
  rrect <- function(x0, y0, x1, y1, r=0.9, ...) { a <- seq(0, pi/2, length.out=12)
    cx <- c(x1-r, x0+r, x0+r, x1-r); cy <- c(y1-r, y1-r, y0+r, y0+r); xs <- ys <- NULL
    for (i in 1:4) { aa <- a + (i-1)*pi/2; xs <- c(xs, cx[i]+r*cos(aa)); ys <- c(ys, cy[i]+r*sin(aa)) }
    polygon(xs, ys, ...) }
  circ <- function(x, y, r, ...) { t <- seq(0, 2*pi, length.out=60); polygon(x+r*cos(t), y+r*sin(t), ...) }
  hdr <- function(x, y, k, s) { circ(x, y, 1.15, col=NAVY, border=NA)
    text(x, y, k, col="white", font=2, cex=0.95)
    text(x+1.9, y, s, adj=c(0, 0.5), font=2, cex=1.12, col=NAVY) }
  chev <- function(x, y) polygon(c(x-0.5, x+0.6, x-0.5), c(y+1.7, y, y-1.7), col="grey70", border=NA)

  ## the numbers, all from the stored objects
  TEST <- c("polaris", "rosetta", "solus_rosetta", "schaap")
  ok   <- is.finite(R$obs); nprof <- sum(ok); medo <- median(R$obs[ok])
  ae   <- sort(abs(MET[TEST, "err"]))
  sdr  <- round(100*range(MET[TEST, "sdt"]))
  rr   <- range(MET[TEST, "rho"])
  bmk  <- BM$map["km1", "rho"]
  und  <- round(range(GA_BH$under))
  stopifnot(nprof == nrow(GA_SA), all(MET[TEST, "nse"] <= 0))

  text(50, 47.2, "Do soil hydraulic products predict how Florida sands release water?",
       font=2, cex=1.38, col=NAVY)
  for (b in list(c(1, 27.7), c(30.4, 58.6), c(60.6, 99)))
    rrect(b[1], 8.0, b[2], 44.3, r=1.0, col="#F5F7FA", border="#DCE2E9", lwd=0.8)
  chev(29.05, 26); chev(59.6, 26)

  ## 1  the quantity: a flatwoods Spodosol as the water table falls to D1
  hdr(3.2, 42.1, "1", "The quantity")
  x0 <- 6.6; x1 <- 16.2; ys <- 36; kd <- 0.2; yd <- function(d) ys - kd*d
  D1 <- medo; xs <- seq(x0, x1, length.out=90)
  bnd <- list(rep(0, 90), 9 + 0.7*sin(xs*1.3), 62 + 3*sin(xs*0.9+1) + 1.4*sin(xs*2.3),
              92 + 1.5*sin(xs*1.1+2), rep(112, 90))
  HC  <- c("#4B433C", "#ECE6D8", "#5B3920", "#CDBB98")
  TF <- c(0.30, 0.30, 0.12, 0.22)
  HCs <- vapply(1:4, function(i) blend(WATER, TF[i], HC[i]), "")
  for (i in 1:4) polygon(c(xs, rev(xs)), c(yd(bnd[[i]]), rev(yd(bnd[[i+1]]))), col=HC[i], border=NA)
  clip(x0, x1, yd(112), yd(D1))
  for (i in 1:4) polygon(c(xs, rev(xs)), c(yd(bnd[[i]]), rev(yd(bnd[[i+1]]))), col=HCs[i], border=NA)
  do.call(clip, as.list(par("usr")))
  set.seed(11)
  sp <- data.frame(x=runif(260, x0+0.25, x1-0.25), d=c(runif(170, 12, 56), runif(90, 96, 110)))
  sp$c <- ifelse(sp$d < 60, "#CFC6B3", "#B29E78")
  sp$c[sp$d > D1] <- vapply(sp$c[sp$d > D1], function(cc) blend(WATER, 0.26, cc), "")
  points(sp$x, yd(sp$d), pch=16, cex=0.13, col=sp$c)
  rect(x0, yd(112), x1, ys, border="grey30", lwd=0.8)
  for (xi in seq(x0+0.5, x1-0.4, by=0.95))
    segments(xi, ys, xi + c(-0.35, 0, 0.35), ys + c(0.85, 1.25, 0.85), col="#4E7F35", lwd=1.1)
  segments(x0-0.9, yd(D1), x1+0.9, yd(D1), col=WATER, lwd=1.8)
  polygon(c(x1-1.9, x1-0.7, x1-1.3), c(yd(D1)+1.15, yd(D1)+1.15, yd(D1)+0.2), col=WATER, border=NA)
  arrows(11.4, ys-0.7, 11.4, yd(D1)+0.45, length=0.045, lwd=1.4, col=WATER)
  arrows(5.2, ys, 5.2, yd(D1), code=3, length=0.04, lwd=1.0, col="grey15")
  text(4.6, (ys+yd(D1))/2, expression(italic(D)[1]), adj=c(1, 0.5), cex=1.15, font=2)
  t <- seq(0, 2*pi, length.out=60); dx <- 19.9; dy <- 31.7
  arrows(x1+0.2, dy+0.4, dx-1.2, dy+0.4, length=0.035, lwd=1.0, col=WATER)
  polygon(dx + 1.0*sin(t)*sin(t/2), dy - 0.15 + 1.35*cos(t), col=WATER, border=NA)
  text(21.3, dy+0.2, "1 cm\nreleased", adj=c(0, 0.5), cex=0.8, col=WATER, font=2)
  text(x1+0.9, yd(42), "E, eluvial", adj=c(0, 0.5), cex=0.8, col="grey20")
  text(x1+0.9, yd(77), "Bh, spodic", adj=c(0, 0.5), cex=0.8, col="grey20")
  text(14.3, 11.0, expression(italic(D)[1]*": the water-table depth at which"), cex=0.78)
  text(14.3, 9.5, "the profile has released 1 cm of water", cex=0.78)

  ## 2  the test
  hdr(32.6, 42.1, "2", "The test")
  fl <- maps::map("state", "florida", plot=FALSE, fill=TRUE)
  ky <- 1.95; kx <- ky*cos(28*pi/180)
  mx <- function(lon) 31.6 + (lon + 87.7)*kx; my <- function(lat) 25.6 + (lat - 24.4)*ky
  polygon(mx(fl$x), my(fl$y), col="white", border="grey45", lwd=0.6)
  points(mx(GA_SA$lon), my(GA_SA$lat), pch=16, cex=0.2, col="grey15")
  text(46.3, 37.0, format(nprof, big.mark=","), adj=c(0, 0.5), font=2, cex=2.0, col=NAVY)
  text(46.3, 32.6, "sandy profiles\nwith measured\nretention curves", adj=c(0, 0.5), cex=0.8)
  ## a retention-curve icon, schematic
  vgi <- function(h, a, n, tr, ts) tr + (ts-tr)/(1+(a*h)^n)^(1-1/n)
  hx <- function(h) 32.4 + (log10(h) - log10(3.5))/2*6.6
  ty <- function(th) 13.6 + th/0.42*8.6
  segments(32.4, 13.6, 32.4, 22.6, col="grey30", lwd=0.8); segments(32.4, 13.6, 39.4, 13.6, col="grey30", lwd=0.8)
  hh <- exp(seq(log(3.5), log(345), length.out=80))
  PAR <- list(polaris=c(0.050, 3.0, 0.05, 0.37), rosetta=c(0.035, 3.3, 0.05, 0.38),
              solus_rosetta=c(0.042, 3.1, 0.06, 0.39), schaap=c(0.024, 2.6, 0.04, 0.36))
  for (p in names(PAR)) { q <- PAR[[p]]; lines(hx(hh), ty(vgi(hh, q[1], q[2], q[3], q[4])), col=COL[p], lwd=1.3) }
  HDi <- c(3.5, 10, 20, 30, 45, 60, 100, 200, 345)
  points(hx(HDi), ty(vgi(HDi, 0.036, 3.4, 0.05, 0.385)), pch=21, bg="white", col="grey10", cex=0.55, lwd=1)
  text(32.0, 18.1, "water", srt=90, cex=0.62, col="grey30")
  text(35.9, 12.8, "suction", cex=0.62, col="grey30")
  PL <- c(polaris="POLARIS", rosetta="ROSETTA 3", solus_rosetta="SOLUS100 + ROSETTA 3",
          schaap="Schaap et al. 2024", ssurgo="gSSURGO, survey-derived", cogtf="CoGTF, in-domain")
  text(41.2, 23.4, "Under test", adj=c(0, 0.5), cex=0.72, font=3, col="grey35")
  yy <- c(21.9, 20.5, 19.1, 17.7, 14.8, 13.4)
  text(41.2, 16.3, "For comparison", adj=c(0, 0.5), cex=0.72, font=3, col="grey35")
  for (i in seq_along(PL)) { p <- names(PL)[i]
    segments(41.3, yy[i], 42.6, yy[i], col=COL[p], lwd=3.2, lend=1)
    text(43.1, yy[i], PL[[p]], adj=c(0, 0.5), cex=0.76) }
  text(44.5, 10.9, expression("the same "*italic(D)[1]*" calculation on product"), cex=0.74)
  text(44.5, 9.4, "and measured curves, profile by profile", cex=0.74)

  ## 3  the result
  hdr(62.8, 42.1, "3", "The result")
  rect(84.6, 41.65, 85.5, 42.55, col="grey55", border=NA)
  text(85.9, 42.1, "measured", adj=c(0, 0.5), cex=0.7)
  rect(91.4, 41.65, 92.3, 42.55, col=PRED, border=NA)
  text(92.7, 42.1, "products", adj=c(0, 0.5), cex=0.7)
  ROW <- list(
    list(ok=TRUE,  t="Right on average",
         d=c(sprintf("two of four products within %.1f cm", ae[2]),
             sprintf("of the measured median, %.1f cm", medo))),
    list(ok=FALSE, t="Too uniform across sites",
         d=c("spread among sites predicted at",
             sprintf("%d to %d%% of the measured spread", sdr[1], sdr[2]))),
    list(ok=FALSE, t="Sites not told apart",
         d=c(sprintf("rank correlation %s to %s; a map kriged", m1(rr[1], 2), m1(rr[2], 2)),
             sprintf("from other profiles reaches %.2f", bmk))),
    list(ok=FALSE, t="Spodic Bh contrast too weak",
         d=c("every product under-predicts the E-to-Bh",
             sprintf("rise in retention, in %d to %d%% of profiles", und[1], und[2]))))
  for (i in seq_along(ROW)) {
    yt <- 40.2 - 7.75*(i-1); yc <- yt - 3.85; r <- ROW[[i]]
    if (i > 1) segments(61.6, yt, 98, yt, col="#DCE2E9", lwd=0.8)
    ic <- 65.3
    if (i == 1) { circ(ic, yc, 2.7, col="white", border="grey60", lwd=0.8)
      circ(ic, yc, 1.8, col="grey90", border="grey60", lwd=0.8)
      circ(ic, yc, 0.9, col="grey65", border=NA)
      circ(ic+0.45, yc+0.3, 0.42, col=PRED, border="white", lwd=0.8) }
    if (i == 2) { xg <- seq(-3.6, 3.6, length.out=120); b0 <- yc - 2.5
      polygon(ic+xg, b0 + 2.3*exp(-xg^2/(2*1.25^2)), col="grey85", border=MEAS, lwd=1)
      polygon(ic+xg, b0 + 4.9*exp(-xg^2/(2*0.22^2)), col=blend(PRED, 0.35), border=PRED, lwd=1)
      segments(ic-3.7, b0, ic+3.7, b0, col="grey30", lwd=0.8) }
    if (i == 3) { rect(ic-3.2, yc-2.7, ic+3.2, yc+2.7, col="white", border="grey60", lwd=0.8)
      segments(ic-3.2, yc-2.7, ic+3.2, yc+2.7, col="grey60", lty=2, lwd=0.8)
      set.seed(5); px <- runif(34, -2.9, 2.9); py <- rnorm(34, 0, 0.32)
      points(ic+px, yc+py, pch=16, cex=0.42, col=PRED) }
    if (i == 4) { b0 <- yc - 2.2
      rect(ic-3.0, b0, ic-2.0, b0+1.5, col="grey55", border=NA)
      rect(ic-1.9, b0, ic-0.9, b0+1.3, col=PRED, border=NA)
      rect(ic+0.9, b0, ic+1.9, b0+4.6, col="grey55", border=NA)
      rect(ic+2.0, b0, ic+3.0, b0+2.0, col=PRED, border=NA)
      segments(ic-3.4, b0, ic+3.4, b0, col="grey30", lwd=0.8)
      text(ic-1.95, b0-0.8, "E", cex=0.66); text(ic+1.95, b0-0.8, "Bh", cex=0.66) }
    mx3 <- 71.4
    circ(mx3, yc+0.2, 1.15, col=if (r$ok) OKC else NOC, border=NA)
    if (r$ok) lines(mx3 + c(-0.55, -0.12, 0.58), yc+0.2 + c(0.0, -0.45, 0.48), col="white", lwd=2.2)
    else { segments(mx3-0.42, yc+0.2-0.42, mx3+0.42, yc+0.2+0.42, col="white", lwd=2.2)
           segments(mx3-0.42, yc+0.2+0.42, mx3+0.42, yc+0.2-0.42, col="white", lwd=2.2) }
    text(73.4, yc+1.75, r$t, adj=c(0, 0.5), font=2, cex=0.95, col=if (r$ok) OKC else NOC)
    text(73.4, yc-0.05, r$d[1], adj=c(0, 0.5), cex=0.76)
    text(73.4, yc-1.5, r$d[2], adj=c(0, 0.5), cex=0.76)
  }

  ## the conclusion
  rrect(1, 0.9, 99, 6.7, r=1.0, col=NAVY, border=NA)
  text(50, 4.85, "Two of the four products under test match the regional average,",
       col="white", font=2, cex=0.98)
  text(50, 2.75, "but none tells one site from another or beats a constant prediction of the mean.", col="white", font=2, cex=0.98)
})

## names retired when the figures were renumbered to match first mention, and
## earlier abandoned panels
RETIRED <- c("fig1_accuracy_vs_discrimination", "fig1_workflow", "fig2_retention_bias",
             "fig3_bh_horizon", "fig3_horizon", "fig5_filter_sweep", "fig5_four_axes",
             "fig5_three_axes", "fig6_target_family")
unlink(file.path(FIG, outer(RETIRED, c(".eps",".png",".tif"), paste0)))
cat("figures written to", FIG, "\n"); print(round(MET[ORD, ], 3))
