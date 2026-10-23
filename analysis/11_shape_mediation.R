## Does curve shape explain the paired Bh-E difference, or only mark it?
##
## The mediation is asserted, not shown, by the earlier work. Three problems with
## testing it through the fitted n: n comes from the same curve that defines the
## error; it is a van Genuchten quantity, so the answer would depend on that
## model; and it is correlated with alpha.
##
## So shape is represented non-parametrically from the raw measured points, as
## the fraction of the 20-100 cm drainage that has occurred by 60 cm:
##
##     P60 = (theta_20 - theta_60) / (theta_20 - theta_100)
##
## This is positional, not a magnitude, so it is not the denominator of the
## relative error and cannot mediate by construction.

suppressWarnings(suppressMessages(library(splines)))
set.seed(20260728)
source(file.path(Sys.getenv("FDM_ROOT", unset = "."), "analysis/_shared.R"))
m <- readRDS("data/final_sandy_set.rds"); num <- function(x) suppressWarnings(as.numeric(x))
vg <- function(h,a,n,tr,ts) tr+(ts-tr)/(1+(a*h)^n)^(1-1/n)
for (k in c("alpha","npar","theta_r","theta_s","sand")) m[[k]] <- num(m[[k]])
s <- m[m$sand >= 85 & !is.na(m$sand), ]
h <- s$hzn_desgn
s$hz <- ifelse(s$is_spodic,"Bh", ifelse(grepl("^A",h),"A", ifelse(grepl("^E",h),"E",
        ifelse(grepl("^Bt",h),"Bt", ifelse(grepl("^B",h),"Bw/other B",
        ifelse(grepl("^C",h),"C","other"))))))
s$rng <- s$w.20 - s$w.100
s$P60 <- (s$w.20 - s$w.60) / s$rng                 # non-parametric shape
s <- s[is.finite(s$rng) & s$rng >= 0.05 & is.finite(s$P60) & s$P60 >= 0 & s$P60 <= 1, ]

PR <- c(polaris="POLARIS", ssurgo="gSSURGO", rosetta="ROSETTA 3",
        solus_rosetta="SOLUS100+R3", schaap="Schaap", cogtf="CoGTF*")
## The physical parameter screen of Section 2.5, at layer level, which is the
## form 10_verify_bh_vs_e.R uses and the form a layer-level regression needs.
## Without it this script was the one place in the chain that evaluated
## inadmissible parameters: 26% of the Schaap rows carrying a Bh designation
## were n == 1 nodata sentinels, evaluated where the exponent is 0.
admissible <- function(p, df) fdm_admissible(df, p)

bias <- function(p, df) {
  a<-num(df[[paste0(p,"_alpha")]]); n<-num(df[[paste0(p,"_npar")]])
  tr<-num(df[[paste0(p,"_theta_r")]]); ts<-num(df[[paste0(p,"_theta_s")]])
  b <- rowMeans(sapply(c(30,45,60), function(hh) vg(hh,a,n,tr,ts)-df[[paste0("w.",hh)]]))
  b[!admissible(p, df)] <- NA_real_
  b
}

cat("=== 0. THE INTUITIVE NUMBER: how often is Bh worse than its own E? ===\n\n")
pr <- intersect(unique(s$profile_id[s$hz=="Bh"]), unique(s$profile_id[s$hz=="E"]))
cat(sprintf("%-14s %8s %26s %14s\n","product","profiles","Bh worse than paired E","median diff"))
for (p in names(PR)) {
  b <- bias(p, s)
  d1 <- tapply(b[s$hz=="Bh" & s$profile_id %in% pr], s$profile_id[s$hz=="Bh" & s$profile_id %in% pr], median)
  d2 <- tapply(b[s$hz=="E"  & s$profile_id %in% pr], s$profile_id[s$hz=="E"  & s$profile_id %in% pr], median)
  cm <- intersect(names(d1),names(d2)); x <- d1[cm]-d2[cm]; x <- x[is.finite(x)]
  cat(sprintf("%-14s %8d %19.0f%% of them %14.3f\n", PR[[p]], length(x), 100*mean(x<0), median(x)))
}

cat("\n\n=== 1. IS THE U-SHAPE THERE WITH A NON-PARAMETRIC SHAPE MEASURE? ===\n")
cat("P60 = fraction of the 20-100 cm drainage completed by 60 cm.\n")
cat("Low P60 = drainage spread out / flat curve. High = abrupt / steep.\n\n")
q <- cut(s$P60, quantile(s$P60, seq(0,1,.2), na.rm=TRUE), include.lowest=TRUE)
cat(sprintf("%-16s %7s %9s %10s %10s %9s\n","P60 quintile","layers","median","POLARIS","ROSETTA 3","share Bh"))
for (lv in levels(q)) { k <- which(q==lv)
  cat(sprintf("%-16s %7d %9.2f %10.3f %10.3f %8.0f%%\n", lv, length(k), median(s$P60[k]),
      median(bias("polaris",s)[k], na.rm=TRUE), median(bias("rosetta",s)[k], na.rm=TRUE), 100*mean(s$hz[k]=="Bh"))) }

cat("\n\n=== 2. PAIRED Bh vs E WITHIN BANDS OF THE SAME SHAPE ===\n")
cat("if shape explains the difference, it should shrink inside a band\n\n")
bands <- cut(s$P60, c(0,.4,.6,.8,1), include.lowest=TRUE)
for (p in c("polaris","rosetta")) {
  cat(sprintf("\n  %s\n", PR[[p]]))
  cat(sprintf("  %-12s %8s %10s %10s %12s\n","P60 band","n pairs","Bh","E","difference"))
  b <- bias(p, s)
  for (lv in levels(bands)) {
    k <- which(bands==lv)
    sub <- s[k,]; bb <- b[k]
    pp <- intersect(unique(sub$profile_id[sub$hz=="Bh"]), unique(sub$profile_id[sub$hz=="E"]))
    if (length(pp) < 15) { cat(sprintf("  %-12s %8s\n", lv, "too few")); next }
    d1 <- tapply(bb[sub$hz=="Bh" & sub$profile_id %in% pp], sub$profile_id[sub$hz=="Bh" & sub$profile_id %in% pp], median)
    d2 <- tapply(bb[sub$hz=="E"  & sub$profile_id %in% pp], sub$profile_id[sub$hz=="E"  & sub$profile_id %in% pp], median)
    cm <- intersect(names(d1),names(d2))
    cat(sprintf("  %-12s %8d %10.3f %10.3f %12.3f\n", lv, length(cm),
        median(d1[cm]), median(d2[cm]), median(d1[cm]-d2[cm])))
  }
}

cat("\n\n=== 3. DECOMPOSITION: how much of the Bh effect survives adjusting for shape? ===\n")
cat("outcome = SIGNED bias at 30-60 cm, which is what lm(b ~ Bh) fits; abs() is\n")
cat("not applied anywhere here, and the label read 'absolute bias' until\n")
cat("revision 5. Signed is the consistent choice: Section 3.2 reports the Bh\n")
cat("shortfall as a signed quantity. Bh coefficient against all other horizons;\n")
cat("95% intervals from 1000 bootstrap resamples of PROFILES\n\n")
x <- s[s$hz %in% c("A","E","Bh","Bw/other B"), ]
x$Bh <- as.numeric(x$hz == "Bh")
idx <- split(seq_len(nrow(x)), x$profile_id)
stopifnot(sum(lengths(idx)) == nrow(x), !anyNA(x$profile_id))
np <- length(idx)
SHAPE <- NULL
cat(sprintf("%-14s %24s %24s %10s\n","product","Bh effect, unadjusted","adjusted for shape","reduction"))
for (p in names(PR)) {
  x$b <- bias(p, x)
  ok <- is.finite(x$b); xx <- x[ok,]
  ii <- split(seq_len(nrow(xx)), xx$profile_id); nn <- length(ii)
  f <- function(df) {
    c(coef(lm(b ~ Bh, data=df))["Bh"],
      coef(lm(b ~ Bh + ns(P60, 4), data=df))["Bh"])
  }
  est <- f(xx)
  bb <- replicate(1000, { i <- unlist(ii[sample.int(nn,nn,TRUE)], use.names=FALSE)
    tryCatch(f(xx[i,,drop=FALSE]), error=function(e) c(NA,NA)) })
  ci <- apply(bb, 1, quantile, c(.025,.975), na.rm=TRUE)
  cat(sprintf("%-14s %9.3f (%6.3f,%6.3f) %9.3f (%6.3f,%6.3f) %9.0f%%\n", PR[[p]],
      est[1], ci[1,1], ci[2,1], est[2], ci[1,2], ci[2,2],
      100*(1 - est[2]/est[1])))
  SHAPE <- rbind(SHAPE, data.frame(product = PR[[p]], profiles = nn, layers = nrow(xx),
    unadjusted = est[1], unadj_lo = ci[1,1], unadj_hi = ci[2,1],
    adjusted = est[2], adj_lo = ci[1,2], adj_hi = ci[2,2], reduction = 1 - est[2]/est[1],
    row.names = NULL))
}
## Stored since the pre-submission review of 23 October 2026: the 33 to 87% and
## the five-of-six count in Section 3.2 had no stored object until then.
saveRDS(SHAPE, file.path(Sys.getenv("FDM_ROOT", unset = "."), "data/shape_adjustment.rds"))
cat("\nwritten: data/shape_adjustment.rds\n")
