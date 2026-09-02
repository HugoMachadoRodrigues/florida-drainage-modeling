## Two things the review asked to verify before the wording can stand.
##
## 1. The C index: the table reported a median. With 29-42% of profiles carrying
##    both signs, four exact zeros deserve the full distribution.
## 2. "Horizon error does not predict profile error" is asserted from six product
##    means. The test is per profile: Spearman between horizon-scale error and
##    the error in D1, within product.

suppressWarnings(suppressMessages(library(stats)))
set.seed(20260728)
## Until 2 September 2026 this read data/d1_sensitivity.rds, the retired
## 500-profile object, and its section 2 was the source of the two ranges in
## Section 3.3. Those are now produced by analysis/12_where_the_error_sits.R on
## the object of record; this check reads the same object so the two agree.
m <- readRDS("data/final_sandy_set.rds"); D1 <- readRDS("data/d1_corrected.rds")
D1$raw_log <- D1$obs
num <- function(x) suppressWarnings(as.numeric(x))
vg <- function(h,a,n,tr,ts) tr+(ts-tr)/(1+(a*h)^n)^(1-1/n)
for (k in c("alpha","npar","theta_r","theta_s","sand","hzn_top","hzn_bot")) m[[k]] <- num(m[[k]])
m <- m[is.finite(m$hzn_top) & is.finite(m$hzn_bot) & m$hzn_bot > m$hzn_top, ]
m$w <- pmax(0, pmin(m$hzn_bot,150) - pmin(m$hzn_top,150))
PR <- c(polaris="POLARIS", ssurgo="gSSURGO", rosetta="ROSETTA 3",
        solus_rosetta="SOLUS100+R3", schaap="Schaap", cogtf="CoGTF*")
bias <- function(p, df) {
  a<-num(df[[paste0(p,"_alpha")]]); n<-num(df[[paste0(p,"_npar")]])
  tr<-num(df[[paste0(p,"_theta_r")]]); ts<-num(df[[paste0(p,"_theta_s")]])
  rowMeans(sapply(c(30,45,60), function(hh) vg(hh,a,n,tr,ts)-df[[paste0("w.",hh)]]))
}

cat("=== 1. THE FULL DISTRIBUTION OF C, NOT JUST ITS MEDIAN ===\n")
cat("C_i = 1 - |sum w_j e_j| / sum w_j|e_j|, per profile, 0 <= C <= 1\n\n")
cat(sprintf("%-14s %7s %7s %7s %16s %9s %9s %9s\n","product","n","mean","median",
            "IQR","C>0.25","C>0.50","C>0.75"))
CC <- list()
for (p in names(PR)) {
  m$e <- bias(p, m)
  pid <- unique(m$profile_id[m$w > 0])
  v <- vapply(pid, function(q) {
    x <- m[m$profile_id==q & m$w>0 & is.finite(m$e), ]
    if (nrow(x) < 3) return(NA_real_)
    den <- sum(x$w*abs(x$e)); if (den <= 0) return(NA_real_)
    1 - abs(sum(x$w*x$e))/den
  }, numeric(1))
  v <- v[is.finite(v)]; CC[[p]] <- setNames(v, pid[is.finite(vapply(pid, function(q){
    x <- m[m$profile_id==q & m$w>0 & is.finite(m$e),]; if(nrow(x)<3) NA_real_ else
    { den<-sum(x$w*abs(x$e)); if(den<=0) NA_real_ else 1-abs(sum(x$w*x$e))/den }}, numeric(1)))])
  cat(sprintf("%-14s %7d %7.3f %7.3f %16s %8.0f%% %8.0f%% %8.0f%%\n", PR[[p]], length(v),
      mean(v), median(v), sprintf("%.3f-%.3f", quantile(v,.25), quantile(v,.75)),
      100*mean(v>0.25), 100*mean(v>0.50), 100*mean(v>0.75)))
}

cat("\n\n=== 2. DOES HORIZON-SCALE ERROR PREDICT PROFILE-SCALE D1 ERROR? ===\n")
cat("per profile, within product; Spearman, because the relation need not be linear\n\n")
cat(sprintf("%-14s %7s %22s %22s %20s\n","product","n",
            "rho(MAE_hz, |dD1|)","rho(net e, dD1)","rho(C, |dD1|)"))
for (p in names(PR)) {
  m$e <- bias(p, m)
  pid <- D1$profile_id
  H <- t(vapply(pid, function(q) {
    x <- m[m$profile_id==q & m$w>0 & is.finite(m$e), ]
    if (nrow(x) < 3 || sum(x$w) <= 0) return(c(NA,NA,NA))
    den <- sum(x$w*abs(x$e))
    c(sum(x$w*abs(x$e))/sum(x$w), sum(x$w*x$e)/sum(x$w),
      if (den>0) 1-abs(sum(x$w*x$e))/den else NA)
  }, numeric(3)))
  dd <- D1[[paste0(p, ".c")]] - D1$raw_log
  ok <- is.finite(H[,1]) & is.finite(dd)
  if (sum(ok) < 30) next
  ct <- function(a,b) { r <- suppressWarnings(cor.test(a,b,method="spearman"))
    sprintf("%+.2f (p=%.1g)", r$estimate, r$p.value) }
  cat(sprintf("%-14s %7d %22s %22s %20s\n", PR[[p]], sum(ok),
      ct(H[ok,1], abs(dd[ok])), ct(H[ok,2], dd[ok]), ct(H[ok,3], abs(dd[ok]))))
}

cat("\n\n=== 3. WHERE DOES THE ERROR THAT MOVES D1 ACTUALLY SIT? ===\n")
cat("At the OBSERVED D1 of each profile, the product's excess released volume,\n")
cat("split by the depth band the water came from. Positive = product released\n")
cat("more than measured by that depth.\n\n")
BANDS <- list("0-20 cm"=c(0,20), "20-40"=c(20,40), "40-70"=c(40,70), "70-150"=c(70,150))
cat(sprintf("%-14s"," ")); for (b in names(BANDS)) cat(sprintf("%12s", b)); cat(sprintf("%12s\n","total"))
for (p in c("polaris","rosetta")) {
  m$e <- bias(p, m)
  acc <- matrix(NA_real_, nrow=length(D1$profile_id), ncol=length(BANDS))
  for (i in seq_along(D1$profile_id)) {
    q <- D1$profile_id[i]; d0 <- D1$raw_log[i]
    if (!is.finite(d0)) next
    x <- m[m$profile_id==q, ]; if (!nrow(x)) next
    yy <- seq(0.5, min(d0,150)-0.5, 1); if (!length(yy)) next
    li <- vapply(yy, function(z){ j <- which(x$hzn_top<=z & x$hzn_bot>z)
      if(length(j)) j[1] else which.min(ifelse(z<x$hzn_top, x$hzn_top-z, z-x$hzn_bot))}, 1L)
    a<-num(x[[paste0(p,"_alpha")]]);n<-num(x[[paste0(p,"_npar")]])
    tr<-num(x[[paste0(p,"_theta_r")]]);ts<-num(x[[paste0(p,"_theta_s")]])
    sfun <- function(z,hh){ i2<-li[match(z,yy)]
      (ts[i2]-vg(hh,a[i2],n[i2],tr[i2],ts[i2])) -
      (x$w.3.5[i2]-approx(log10(c(3.5,20,30,45,60,80,100,150,200,345)),
        as.numeric(x[i2, paste0("w.",c(3.5,20,30,45,60,80,100,150,200,345))]),
        xout=log10(max(hh,3.5)), rule=2)$y) }
    dv <- vapply(seq_along(yy), function(k) tryCatch(sfun(yy[k], d0-yy[k]), error=function(e) NA_real_), numeric(1))
    for (b in seq_along(BANDS)) {
      kk <- yy >= BANDS[[b]][1] & yy < BANDS[[b]][2]
      acc[i,b] <- if (any(kk)) sum(dv[kk], na.rm=TRUE) else NA_real_
    }
  }
  cat(sprintf("%-14s", PR[[p]]))
  for (b in seq_along(BANDS)) cat(sprintf("%12.3f", median(acc[,b], na.rm=TRUE)))
  cat(sprintf("%12.3f\n", median(rowSums(acc, na.rm=TRUE), na.rm=TRUE)))
}
