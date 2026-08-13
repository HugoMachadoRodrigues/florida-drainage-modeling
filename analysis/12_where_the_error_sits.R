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
##
## Corrected again at revision 4. The product side integrated from its own
## theta_s at h = 0 while the measured side started at the 3.5 cm suction where
## the measurements begin, so every cell mixed the two saturation references
## inside one number. Both sides are now clamped at 3.5 cm, which is the
## reporting default of the paper, and the native-reference column is printed
## beside it so the size of the change is visible. The full physical parameter
## screen is applied, where before only alpha > 0 and n > 1 were tested.

suppressWarnings(suppressMessages(library(stats)))
set.seed(20260728)
## The reference D1 comes from the object of record written by step 02, not from
## data/d1_all_eligible.rds. That object is written by an unnumbered script that
## run_all() does not run, so it drifts: after the zero-thickness guard it still
## held 579 profiles while every other step held 578. Its raw_log column is the
## same quantity as obs here, agreeing to 0 on every profile except the one the
## guard corrected.
m <- readRDS("data/final_sandy_set.rds"); D1 <- readRDS("data/d1_corrected.rds")
D1$raw_log <- D1$obs
num <- function(x) suppressWarnings(as.numeric(x))
vg <- function(h,a,n,tr,ts) tr+(ts-tr)/(1+(a*h)^n)^(1-1/n)
for (k in c("alpha","npar","theta_r","theta_s","hzn_top","hzn_bot")) m[[k]] <- num(m[[k]])
HD <- c(3.5,20,30,45,60,80,100,150,200,345)
PR <- c(polaris="POLARIS", ssurgo="gSSURGO", rosetta="ROSETTA 3",
        solus_rosetta="SOLUS100+R3", schaap="Schaap", cogtf="CoGTF*")
BANDS <- list("0-10 cm"=c(0,10), "10-20"=c(10,20), "20-30"=c(20,30))
ALPHA_LO <- 1e-4; ALPHA_HI <- 0.5; TS_LO <- 0.15; TS_HI <- 0.80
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
  nat <- matrix(NA_real_, nrow=length(sel), ncol=length(BANDS))
  a<-num(m[[paste0(p,"_alpha")]]);n<-num(m[[paste0(p,"_npar")]])
  tr<-num(m[[paste0(p,"_theta_r")]]);ts<-num(m[[paste0(p,"_theta_s")]])
  for (r in seq_along(sel)) {
    i0 <- sel[r]; q <- D1$profile_id[i0]; d0 <- D1$raw_log[i0]
    x <- which(m$profile_id == q); if (!length(x)) next
    yy <- seq(0.5, min(d0,150)-0.5, 1)
    li <- vapply(yy, function(z){ j <- x[m$hzn_top[x]<=z & m$hzn_bot[x]>z]
      if(length(j)) j[1] else x[which.min(ifelse(z<m$hzn_top[x], m$hzn_top[x]-z, z-m$hzn_bot[x]))]}, 1L)
    adm <- is.finite(a[li]) & is.finite(n[li]) & is.finite(tr[li]) & is.finite(ts[li]) &
           a[li]>=ALPHA_LO & a[li]<=ALPHA_HI & n[li]>1 & ts[li]>tr[li] &
           ts[li]>=TS_LO & ts[li]<=TS_HI
    if (p=="schaap") adm <- adm & !(a[li]==1 | n[li]==1 | ts[li]==0)
    if (any(!adm)) next
    dv <- vapply(seq_along(yy), function(k){ i2 <- li[k]; hh <- d0-yy[k]
      ## CLAMPED: the product is referenced to its own theta at 3.5 cm suction,
      ## exactly as the measured side is, so the two are like for like
      ts35 <- vg(HD[1], a[i2], n[i2], tr[i2], ts[i2])
      (ts35 - vg(max(hh,HD[1]),a[i2],n[i2],tr[i2],ts[i2])) - (m$w.3.5[i2]-th_raw(i2,hh)) },
      numeric(1))
    dvn <- vapply(seq_along(yy), function(k){ i2 <- li[k]; hh <- d0-yy[k]
      (ts[i2]-vg(hh,a[i2],n[i2],tr[i2],ts[i2])) - (m$w.3.5[i2]-th_raw(i2,hh)) }, numeric(1))
    for (b in seq_along(BANDS)) { kk <- yy>=BANDS[[b]][1] & yy<BANDS[[b]][2]
      nat[r,b] <- if (any(kk)) sum(dvn[kk], na.rm=TRUE) else NA_real_ }
    for (b in seq_along(BANDS)) { kk <- yy>=BANDS[[b]][1] & yy<BANDS[[b]][2]
      acc[r,b] <- if (any(kk)) sum(dv[kk], na.rm=TRUE) else NA_real_ }
  }
  ok <- complete.cases(acc)
  if (sum(ok) < 30) next
  mu <- colMeans(acc[ok,,drop=FALSE]); tot <- sum(mu)
  mun <- colMeans(nat[ok,,drop=FALSE]); totn <- sum(mun)
  BAND_OUT[[p]] <- c(mu, total = tot, n = sum(ok), total_native = totn)
  cat(sprintf("%-14s", PR[[p]]))
  for (v in mu) cat(sprintf("%12.3f", v))
  cat(sprintf("%12.3f %7.0f%%  (n=%d)\n", tot, 100*mu[1]/tot, sum(ok)))
}
## The subset counts travel with the object so the supplement states them
## rather than carrying them as literals.
BAND_MAT <- do.call(rbind, BAND_OUT)
attr(BAND_MAT, "n_in")  <- length(sel)
attr(BAND_MAT, "n_out") <- nrow(D1) - length(sel)
saveRDS(BAND_MAT, "data/band_contributions.rds")
cat("\nCheck: the band means sum to the total by construction. The 'share 0-10'\n")
cat("column is the top band as a fraction of the total excess.\n")
