## Is good profile-scale performance built on accurate horizons, or on horizon
## errors of opposite sign cancelling out?
##
## Per profile and product, with e_j the mean bias at 30, 45 and 60 cm in
## horizon j and w_j its thickness inside the 0-150 cm window:
##
##     C = 1 - |sum_j w_j e_j| / sum_j |w_j e_j|
##
## C near 0: the horizon errors share a sign and add up.
## C near 1: they cancel, and the profile looks right for the wrong reason.

suppressWarnings(suppressMessages(library(stats)))
set.seed(20260728)
m <- readRDS("data/final_sandy_set.rds"); num <- function(x) suppressWarnings(as.numeric(x))
vg <- function(h,a,n,tr,ts) tr+(ts-tr)/(1+(a*h)^n)^(1-1/n)
for (k in c("alpha","npar","theta_r","theta_s","sand","hzn_top","hzn_bot")) m[[k]] <- num(m[[k]])
m <- m[is.finite(m$hzn_top) & is.finite(m$hzn_bot) & m$hzn_bot > m$hzn_top, ]
m$w <- pmax(0, pmin(m$hzn_bot, 150) - pmin(m$hzn_top, 150))
PR <- c(polaris="POLARIS", ssurgo="gSSURGO", rosetta="ROSETTA 3",
        solus_rosetta="SOLUS100+R3", schaap="Schaap", cogtf="CoGTF*")
bias <- function(p, df) {
  a<-num(df[[paste0(p,"_alpha")]]); n<-num(df[[paste0(p,"_npar")]])
  tr<-num(df[[paste0(p,"_theta_r")]]); ts<-num(df[[paste0(p,"_theta_s")]])
  rowMeans(sapply(c(30,45,60), function(hh) vg(hh,a,n,tr,ts)-df[[paste0("w.",hh)]]))
}
## profiles that are predominantly sandy and have at least three layers in range
ps <- tapply(m$sand, m$profile_id, function(v) mean(v >= 85, na.rm = TRUE))
tb <- table(m$profile_id[m$w > 0])
keep <- names(tb)[tb >= 3 & !is.na(ps[names(tb)]) & ps[names(tb)] >= 0.7]

cat("=== VERTICAL ERROR COMPENSATION AT THE PROFILE SCALE ===\n")
cat("profiles:", length(keep), "| horizons weighted by thickness within 0-150 cm\n\n")
cat(sprintf("%-14s %7s %14s %14s %14s %12s\n", "product", "n",
            "mean |e_j| ", "net profile e", "cancelled", "C median"))
res <- list()
for (p in names(PR)) {
  m$e <- bias(p, m)
  out <- t(vapply(keep, function(pid) {
    x <- m[m$profile_id == pid & m$w > 0 & is.finite(m$e), ]
    if (nrow(x) < 3 || sum(x$w) <= 0) return(c(NA, NA, NA))
    num_ <- abs(sum(x$w * x$e)); den <- sum(abs(x$w * x$e))
    c(sum(abs(x$w * x$e)) / sum(x$w), sum(x$w * x$e) / sum(x$w),
      if (den > 0) 1 - num_ / den else NA)
  }, numeric(3)))
  ok <- is.finite(out[, 3])
  res[[p]] <- out[ok, , drop = FALSE]
  cat(sprintf("%-14s %7d %14.4f %14.4f %13.0f%% %12.2f\n", PR[[p]], sum(ok),
              median(out[ok, 1]), median(out[ok, 2]),
              100 * median(out[ok, 3]), median(out[ok, 3])))
}
cat("\n  mean |e_j|     thickness-weighted MEAN ABSOLUTE horizon bias in the profile\n")
cat("  net profile e  thickness-weighted NET bias, signs allowed to cancel\n")
cat("  C              fraction of the absolute horizon error that cancels\n")

cat("\n=== how many profiles carry BOTH a positive and a negative horizon bias? ===\n\n")
for (p in names(PR)) {
  m$e <- bias(p, m)
  mixed <- vapply(keep, function(pid) {
    x <- m[m$profile_id == pid & m$w > 0 & is.finite(m$e), ]
    if (nrow(x) < 3) return(NA) else any(x$e > 0) && any(x$e < 0)
  }, logical(1))
  cat(sprintf("  %-14s %.0f%% of profiles\n", PR[[p]], 100 * mean(mixed, na.rm = TRUE)))
}
saveRDS(res, "data/vertical_compensation.rds")
