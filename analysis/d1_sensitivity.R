## SUPERSEDED. This script belongs to an earlier generation of the analysis and
## its output describes a population the paper no longer evaluates.
##
## Two defects that the numbered chain fixed and this file still carries:
##   1. the column assembler extends the nearest horizon below the profile and
##      through zero-thickness horizons, which 02_screen_and_d1.R now refuses
##   2. it works on the 579-profile population; the evaluated population is 578
##
## It is kept because it documents how the analysis got here, and because the
## equivalence check it performs against the pre-vectorised integrator is worth
## reading. It must not write an object any numbered script consumes.

if (!nzchar(Sys.getenv("FDM_ALLOW_LEGACY")))
  stop("Superseded script. Nothing in the manuscript comes from it.\n",
       "  The current D1 is analysis/02_screen_and_d1.R -> data/d1_corrected.rds.\n",
       "  To run it anyway, for the historical record: FDM_ALLOW_LEGACY=1 Rscript ",
       "analysis/", "d1_sensitivity.R\n")

suppressWarnings(suppressMessages(library(stats)))
set.seed(20260728)
m <- readRDS("data/final_sandy_set.rds")
num <- function(x) suppressWarnings(as.numeric(x))
vg <- function(h,a,n,tr,ts) tr+(ts-tr)/(1+(a*h)^n)^(1-1/n)
HD <- c(3.5,20,30,45,60,80,100,150,200,345); DG <- seq(1,150,1)
EXT <- c(polaris="POLARIS", ssurgo="gSSURGO", rosetta="ROSETTA 3",
         solus_rosetta="SOLUS100+R3", schaap="Schaap et al."); BENCH <- c(cogtf="CoGTF")

## profiles whose measured layers are predominantly sandy
ps <- tapply(m$sand, m$profile_id, function(v) mean(v >= 85, na.rm = TRUE))
tb <- table(m$profile_id)
keep <- names(tb)[tb >= 2 & ps[names(tb)] >= 0.7]
keep <- keep[!is.na(keep)]
set.seed(7); keep <- sample(keep, min(500, length(keep)))
cat("sandy profiles used:", length(keep), "\n\n")

W <- as.matrix(m[, paste0("w.", HD)])
th_i <- function(i, h, mode) {
  y <- W[i, ]; ok <- is.finite(y); if (sum(ok) < 4) return(rep(NA_real_, length(h)))
  xx <- if (mode == "log") log10(HD[ok]) else HD[ok]
  xo <- if (mode == "log") log10(pmax(h, HD[1])) else pmax(h, HD[1])
  approx(xx, y[ok], xout = xo, rule = 2)$y
}
d1 <- function(v) if (!any(is.finite(v)) || max(v, na.rm=TRUE) < 1) NA_real_ else
  approx(v, DG, xout = 1, ties = "ordered")$y
Vprof <- function(ix, li, fun) {
  y <- seq(0.5, 149.5, 1)
  vapply(DG, function(dd){ k <- y < dd; if (!any(k)) return(0)
    sum(vapply(which(k), function(q) fun(ix[li[q]], dd - y[q]), numeric(1))) }, numeric(1))
}
out <- list()
for (p0 in keep) {
  ix <- which(m$profile_id == p0); ix <- ix[order(m$hzn_top[ix])]
  if (any(!is.finite(m$hzn_top[ix]) | !is.finite(m$hzn_bot[ix]))) next
  y <- seq(0.5,149.5,1)
  li <- vapply(y, function(yy){ j <- which(m$hzn_top[ix]<=yy & m$hzn_bot[ix]>yy)
    if(length(j)) j[1] else which.min(ifelse(yy<m$hzn_top[ix], m$hzn_top[ix]-yy, yy-m$hzn_bot[ix]))}, 1L)
  ts0 <- W[ix[li], 1]
  r <- data.frame(profile_id = p0)
  for (md in c("log","lin")) {
    v <- vapply(DG, function(dd){ k <- y<dd; if(!any(k)) return(0)
      sum(vapply(which(k), function(q) ts0[q]-th_i(ix[li[q]], dd-y[q], md), numeric(1))) }, numeric(1))
    r[[paste0("raw_",md)]] <- d1(v)
  }
  r$fitted <- d1(Vprof(ix, li, function(i,hh)
    m$theta_s[i] - vg(hh, m$alpha[i], m$npar[i], m$theta_r[i], m$theta_s[i])) )
  for (p in c(names(EXT), names(BENCH))) {
    a<-num(m[[paste0(p,"_alpha")]]); n<-num(m[[paste0(p,"_npar")]])
    tr<-num(m[[paste0(p,"_theta_r")]]); ts<-num(m[[paste0(p,"_theta_s")]])
    if (any(!is.finite(a[ix])|a[ix]<=0|!is.finite(n[ix])|n[ix]<=1)) { r[[p]] <- NA_real_; next }
    r[[p]] <- d1(Vprof(ix, li, function(i,hh) ts[i]-vg(hh,a[i],n[i],tr[i],ts[i])))
  }
  out[[length(out)+1]] <- r
}
R <- do.call(rbind, out)
bm <- function(v,B=2000){v<-v[is.finite(v)]; b<-replicate(B,median(sample(v,length(v),TRUE)))
  sprintf("%5.1f (%.1f-%.1f)", median(v), quantile(b,.025), quantile(b,.975))}
cat("=== D1: water-table depth releasing 1 cm of water, cm ===\n")
cat("median (95% bootstrap over profiles), n =", nrow(R), "sandy profiles\n\n")
cat(sprintf("  %-34s %s\n", "MEASURED, raw pts, linear in log h", bm(R$raw_log)))
cat(sprintf("  %-34s %s\n", "MEASURED, raw pts, linear in h",     bm(R$raw_lin)))
cat(sprintf("  %-34s %s\n", "MEASURED, van Genuchten fit",        bm(R$fitted)))
cat("  ", strrep("-",50), "\n")
for (p in names(EXT))  cat(sprintf("  %-34s %s\n", EXT[[p]], bm(R[[p]])))
cat("  ", strrep("-",50), "\n")
for (p in names(BENCH)) cat(sprintf("  %-34s %s   * benchmark\n", BENCH[[p]], bm(R[[p]])))
mo <- median(R$raw_log, na.rm=TRUE)
cat("\n=== effect size against the raw-point reference ===\n\n")
for (p in c(names(EXT), names(BENCH))) {
  v <- median(R[[p]], na.rm=TRUE)
  cat(sprintf("  %-16s %5.1f cm | %+5.1f cm | %+4.0f%% of the observed depth | ratio %.2f\n",
      if (p %in% names(EXT)) EXT[[p]] else paste0(BENCH[[p]]," *"), v, v-mo, 100*(v-mo)/mo, mo/v))
}
saveRDS(R, "data/d1_sensitivity.rds")
