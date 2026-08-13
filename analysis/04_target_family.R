## The target family, and the control that interprets it.
##
## The paper varied the population nineteen ways and never varied the target. All
## reported statistics are for D1, the water-table depth releasing 1 cm of water.
## D1 is a level set of V(d) at a single value, so it discards the whole relation
## and keeps one crossing. This script keeps V(d) and evaluates every product at
## drained volumes taken at 30, 60, 90 and 120 cm, which spans the range over
## which drains are actually set, alongside D1.
##
## The result is not that the products improve with depth. The control below
## shows the target becomes resolvable from measured texture with depth, and each
## texture-driven product delivers that textural component and nothing else at
## every target. Reporting the rise without the control would invert the reading.
##
## Everything is on the CLAMPED saturation reference, so products and measurement
## are both referenced to 3.5 cm suction.

suppressWarnings(suppressMessages(library(stats)))
set.seed(20260728)
D <- Sys.getenv("FDM_ROOT", unset = ".")
m <- readRDS(file.path(D, "data/final_sandy_set.rds"))
R <- readRDS(file.path(D, "data/d1_corrected.rds"))
num <- function(x) suppressWarnings(as.numeric(x))
for (k in c("alpha","npar","theta_r","theta_s","hzn_top","hzn_bot","sand","clay"))
  m[[k]] <- num(m[[k]])

DG <- 1:150; HG <- seq(0.5,149.5,1); HD <- c(3.5,20,30,45,60,80,100,150,200,345)
TG <- c(30, 60, 90, 120)
PR <- c(polaris="POLARIS", ssurgo="gSSURGO", rosetta="ROSETTA 3",
        solus_rosetta="SOLUS100 + R3", schaap="Schaap et al.", cogtf="CoGTF")
gp <- function(p,w) num(m[[paste0(p,"_",w)]])
ADM <- lapply(names(PR), function(p){
  a <- gp(p,"alpha"); n <- gp(p,"npar"); tr <- gp(p,"theta_r"); ts <- gp(p,"theta_s")
  ok <- is.finite(a)&is.finite(n)&is.finite(tr)&is.finite(ts)&a>=1e-4&a<=0.5&n>1&ts>tr&ts>=.15&ts<=.80
  if (p=="schaap") ok <- ok & !(a==1|n==1|ts==0); ok })
names(ADM) <- names(PR)
Vd <- function(TS,TH) vapply(DG, function(dd) sum(TS[1:dd]-TH[cbind(1:dd,dd:1)]), numeric(1))
W <- as.matrix(m[, paste0("w.",HD)])

rows <- list()
for (q in R$profile_id) {
  ix <- which(m$profile_id==q); ix <- ix[order(m$hzn_top[ix])]
  ## A horizon with bot <= top describes no soil, so it can never contain a grid
  ## point and would only ever be reached by the nearest-horizon fallback below.
  ## Dropping it keeps that fallback for genuine gaps instead of letting it build
  ## a column out of nothing. Florida_dataset110 has four such horizons and no
  ## others, so its whole column was synthetic.
  ix <- ix[is.finite(m$hzn_top[ix]) & is.finite(m$hzn_bot[ix]) &
           m$hzn_bot[ix] > m$hzn_top[ix]]
  if (length(ix) < 2) return(NULL)
  if (any(!is.finite(m$hzn_top[ix])|!is.finite(m$hzn_bot[ix]))) next
  li <- vapply(HG, function(z){ j <- which(m$hzn_top[ix]<=z & m$hzn_bot[ix]>z)
    if(length(j)) j[1] else which.min(ifelse(z<m$hzn_top[ix], m$hzn_top[ix]-z, z-m$hzn_bot[ix]))},1L)
  rw <- ix[li]
  th <- t(vapply(rw, function(i){ y <- W[i,]; ok <- is.finite(y)
    if (sum(ok)<4) return(rep(NA_real_,length(HG)))
    approx(log10(HD[ok]), y[ok], xout=log10(pmax(HG,HD[1])), rule=2)$y }, numeric(length(HG))))
  vo <- Vd(W[rw,1], th)
  r0 <- data.frame(profile_id=q, stringsAsFactors=FALSE)
  for (g in TG) r0[[paste0("obs",g)]] <- vo[g]
  ## depth-weighted measured texture over 0 to 120 cm, the control covariates
  r0$sand120 <- mean(m$sand[rw[1:120]], na.rm=TRUE)
  r0$clay120 <- mean(m$clay[rw[1:120]], na.rm=TRUE)
  r0$maxdep  <- max(m$hzn_bot[ix], na.rm=TRUE)
  for (p in names(PR)) {
    if (!all(ADM[[p]][ix])) { for (g in TG) r0[[paste0(p,g)]] <- NA_real_; next }
    A<-gp(p,"alpha")[rw]; N<-gp(p,"npar")[rw]; TR<-gp(p,"theta_r")[rw]; TS<-gp(p,"theta_s")[rw]
    TS35 <- TR+(TS-TR)/(1+(A*HD[1])^N)^(1-1/N)
    vp <- Vd(TS35, TR+(TS-TR)/(1+outer(A,pmax(HG,HD[1]))^N)^(1-1/N))
    for (g in TG) r0[[paste0(p,g)]] <- vp[g]
  }
  rows[[length(rows)+1]] <- r0
}
TF <- do.call(rbind, rows)
TF <- merge(TF, R[, c("profile_id","obs", paste0(names(PR), ".c"))], by="profile_id")
saveRDS(TF, file.path(D, "data/target_family.rds"))

nse <- function(o,p){ p <- p-(mean(p)-mean(o)); 1-sum((p-o)^2)/sum((o-mean(o))^2) }
## one profile-level bootstrap, resampled ONCE and recomputed at every target, so
## a grid of targets cannot manufacture its own selection effect
NB <- 2000
set.seed(20260728)
IDX <- replicate(NB, sample.int(nrow(TF), nrow(TF), TRUE), simplify=FALSE)

stat_at <- function(ocol, pcol) {
  k <- is.finite(TF[[ocol]]) & is.finite(TF[[pcol]])
  x <- TF[[ocol]][k]; y <- TF[[pcol]][k]
  if (length(x) < 25) return(NULL)
  rho <- suppressWarnings(cor(x, y, method="spearman"))
  bs <- vapply(IDX, function(i){ ii <- i[k[i]]
    if (length(ii) < 25) return(NA_real_)
    suppressWarnings(cor(TF[[ocol]][ii], TF[[pcol]][ii], method="spearman")) }, numeric(1))
  list(n=length(x), rho=rho, lo=quantile(bs,.025,na.rm=TRUE), hi=quantile(bs,.975,na.rm=TRUE),
       nse=nse(x,y), rmse=sqrt(mean((y-x)^2)), sdo=sd(x))
}

cat("=== THE TARGET FAMILY, clamped reference, simultaneous profile bootstrap ===\n")
cat("D1 is a depth (cm); V(d) is a drained volume (cm) at water-table depth d\n\n")
cat(sprintf("%-16s %22s %22s %22s %22s %22s\n","product","D1","V(30)","V(60)","V(90)","V(120)"))
cat(sprintf("%-16s", "")); for (i in 1:5) cat(sprintf("%9s%7s%6s","rho","dbNSE","RMSE")); cat("\n")
for (p in names(PR)) {
  cat(sprintf("%-16s", PR[[p]]))
  s <- stat_at("obs", paste0(p,".c"))
  cat(sprintf("%+9.3f%7.2f%6.1f", s$rho, s$nse, s$rmse))
  for (g in TG) { s <- stat_at(paste0("obs",g), paste0(p,g))
    cat(sprintf("%+9.3f%7.2f%6.1f", s$rho, s$nse, s$rmse)) }
  cat("\n")
}
cat(sprintf("\n  observed SD: D1 %.2f cm", sd(TF$obs, na.rm=TRUE)))
for (g in TG) cat(sprintf(" | V(%d) %.2f cm", g, sd(TF[[paste0("obs",g)]], na.rm=TRUE)))
cat("\n  Part of the rise in efficiency is the target's own variance growing, which\n")
cat("  is why SD and RMSE are reported beside the correlation at every target.\n")

cat("\n\n=== THE CONTROL: is the rise the product, or the target becoming textural? ===\n")
cat("Pearson r before and after partialling out depth-weighted measured sand and\n")
cat("clay over 0 to 120 cm, plus maximum measured depth.\n\n")
cat(sprintf("%-16s %20s %20s\n","product","at D1","at V(120)"))
cat(sprintf("%-16s %9s %10s %9s %10s\n","","raw","partial","raw","partial"))
for (p in names(PR)) {
  cat(sprintf("%-16s", PR[[p]]))
  for (cc in list(c("obs", paste0(p,".c")), c("obs120", paste0(p,"120")))) {
    k <- is.finite(TF[[cc[1]]]) & is.finite(TF[[cc[2]]]) & is.finite(TF$sand120) &
         is.finite(TF$clay120) & is.finite(TF$maxdep)
    x <- TF[[cc[1]]][k]; y <- TF[[cc[2]]][k]
    d <- data.frame(x=x, y=y, s=TF$sand120[k], c=TF$clay120[k], z=TF$maxdep[k])
    raw <- cor(d$x, d$y)
    pr  <- cor(resid(lm(x ~ s + c + z, d)), resid(lm(y ~ s + c + z, d)))
    cat(sprintf(" %9.3f %10.3f", raw, pr)) }
  cat("\n")
}
cat("\n  A product whose skill survives the control carries soil information beyond\n")
cat("  texture. A product whose correlation collapses carries the textural\n")
cat("  component and nothing else.\n")

cat("\n\n=== HOW MUCH OF THE TARGET IS TEXTURE-RESOLVABLE AT ALL? ===\n\n")
for (cc in c("obs","obs30","obs60","obs90","obs120")) {
  k <- is.finite(TF[[cc]]) & is.finite(TF$sand120) & is.finite(TF$clay120)
  f <- lm(TF[[cc]][k] ~ TF$sand120[k] + TF$clay120[k])
  cat(sprintf("  %-8s measured-texture ceiling  r = %.3f   R2 = %.3f\n",
      cc, sqrt(max(summary(f)$r.squared,0)), summary(f)$r.squared))
}

cat("\n\n=== NON-OVERLAPPING DEPTH INCREMENTS ===\n")
cat("cumulative targets inherit their skill from the deep increments; the top\n")
cat("30 cm is where trafficability and seedling survival live\n\n")
inc <- list(c("0 to 30", NA, 30), c("30 to 60", 30, 60), c("60 to 90", 60, 90), c("90 to 120", 90, 120))
cat(sprintf("%-16s", "product")); for (z in inc) cat(sprintf("%12s", z[[1]])); cat("\n")
for (p in names(PR)) {
  cat(sprintf("%-16s", PR[[p]]))
  for (z in inc) {
    lo <- z[[2]]; hi <- z[[3]]
    o <- if (is.na(lo)) TF[[paste0("obs",hi)]] else TF[[paste0("obs",hi)]] - TF[[paste0("obs",lo)]]
    y <- if (is.na(lo)) TF[[paste0(p,hi)]]   else TF[[paste0(p,hi)]]   - TF[[paste0(p,lo)]]
    k <- is.finite(o) & is.finite(y)
    cat(sprintf("%12.3f", suppressWarnings(cor(o[k], y[k], method="spearman")))) }
  cat("\n")
}
cat(sprintf("\nwritten: data/target_family.rds  (%d profiles)\n", nrow(TF)))
