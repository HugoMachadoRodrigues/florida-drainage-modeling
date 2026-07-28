## Where in the profile does the error that moves D1 actually sit?
##
## The previous version of this table was not additive and should not have been
## called a decomposition: the band columns were medians across profiles while
## the total was the median of the per-profile sums, and median(A)+median(B) is
## not median(A+B). It also let rowSums treat an unreached band as zero, so the
## columns and the total were computed on different profile subsets.
##
## Fixed three ways: means, which are additive; a single common subset of
## profiles in which every reported band is fully inside 0..D1_obs; and n stated.

suppressWarnings(suppressMessages(library(stats)))
set.seed(20260728)
m <- readRDS("data/final_sandy_set.rds"); D1 <- readRDS("data/d1_all_eligible.rds")
num <- function(x) suppressWarnings(as.numeric(x))
vg <- function(h,a,n,tr,ts) tr+(ts-tr)/(1+(a*h)^n)^(1-1/n)
for (k in c("alpha","npar","theta_r","theta_s","hzn_top","hzn_bot")) m[[k]] <- num(m[[k]])
HD <- c(3.5,20,30,45,60,80,100,150,200,345)
PR <- c(polaris="POLARIS", ssurgo="gSSURGO", rosetta="ROSETTA 3",
        solus_rosetta="SOLUS100+R3", schaap="Schaap", cogtf="CoGTF*")
BANDS <- list("0-10 cm"=c(0,10), "10-20"=c(10,20), "20-30"=c(20,30))
DMIN <- 30          # common subset: profiles whose observed D1 reaches 30 cm,
                    # which is about the median, so roughly half are kept

th_raw <- function(i, hh) {
  y <- as.numeric(m[i, paste0("w.", HD)]); ok <- is.finite(y)
  if (sum(ok) < 4) return(NA_real_)
  approx(log10(HD[ok]), y[ok], xout = log10(max(hh, HD[1])), rule = 2)$y
}
sel <- which(is.finite(D1$raw_log) & D1$raw_log >= DMIN)
cat(sprintf("=== profiles whose observed D1 reaches %d cm: %d of %d ===\n\n",
            DMIN, length(sel), nrow(D1)))
cat("Excess water already released by the product at each profile's OBSERVED D1,\n")
cat("by the depth band it came from. cm of water. MEANS, so the bands add to the\n")
cat("total exactly; same profiles in every cell.\n\n")
cat(sprintf("%-14s"," "))
for (b in names(BANDS)) cat(sprintf("%12s", b)); cat(sprintf("%12s %8s\n","total","share 0-10"))
BAND_OUT <- list()
for (p in names(PR)) {
  acc <- matrix(NA_real_, nrow=length(sel), ncol=length(BANDS))
  a<-num(m[[paste0(p,"_alpha")]]);n<-num(m[[paste0(p,"_npar")]])
  tr<-num(m[[paste0(p,"_theta_r")]]);ts<-num(m[[paste0(p,"_theta_s")]])
  for (r in seq_along(sel)) {
    i0 <- sel[r]; q <- D1$profile_id[i0]; d0 <- D1$raw_log[i0]
    x <- which(m$profile_id == q); if (!length(x)) next
    yy <- seq(0.5, min(d0,150)-0.5, 1)
    li <- vapply(yy, function(z){ j <- x[m$hzn_top[x]<=z & m$hzn_bot[x]>z]
      if(length(j)) j[1] else x[which.min(ifelse(z<m$hzn_top[x], m$hzn_top[x]-z, z-m$hzn_bot[x]))]}, 1L)
    if (any(!is.finite(a[li])|a[li]<=0|!is.finite(n[li])|n[li]<=1)) next
    dv <- vapply(seq_along(yy), function(k){ i2 <- li[k]; hh <- d0-yy[k]
      (ts[i2]-vg(hh,a[i2],n[i2],tr[i2],ts[i2])) - (m$w.3.5[i2]-th_raw(i2,hh)) }, numeric(1))
    for (b in seq_along(BANDS)) { kk <- yy>=BANDS[[b]][1] & yy<BANDS[[b]][2]
      acc[r,b] <- if (any(kk)) sum(dv[kk], na.rm=TRUE) else NA_real_ }
  }
  ok <- complete.cases(acc)
  if (sum(ok) < 30) next
  mu <- colMeans(acc[ok,,drop=FALSE]); tot <- sum(mu)
  BAND_OUT[[p]] <- c(mu, total = tot, n = sum(ok))
  cat(sprintf("%-14s", PR[[p]]))
  for (v in mu) cat(sprintf("%12.3f", v))
  cat(sprintf("%12.3f %7.0f%%  (n=%d)\n", tot, 100*mu[1]/tot, sum(ok)))
}
saveRDS(do.call(rbind, BAND_OUT),
        "~/Documents/florida-drainage-modeling/data/band_contributions.rds")
cat("\nCheck: the band means sum to the total by construction. The 'share 0-10'\n")
cat("column is the top band as a fraction of the total excess.\n")
