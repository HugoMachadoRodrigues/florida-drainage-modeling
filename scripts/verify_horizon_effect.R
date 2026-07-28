suppressWarnings(suppressMessages(library(stats)))
set.seed(20260728)
m <- readRDS("data/final_sandy_set.rds"); num <- function(x) suppressWarnings(as.numeric(x))
vg <- function(h,a,n,tr,ts) tr+(ts-tr)/(1+(a*h)^n)^(1-1/n)
for (k in c("alpha","npar","theta_r","theta_s","sand","clay")) m[[k]] <- num(m[[k]])
s <- m[m$sand>=85 & !is.na(m$sand), ]
h <- s$hzn_desgn
s$hz <- ifelse(s$is_spodic,"Bh", ifelse(grepl("^A",h),"A", ifelse(grepl("^E",h),"E",
        ifelse(grepl("^Bt",h),"Bt", ifelse(grepl("^B",h),"Bw/other B",
        ifelse(grepl("^C",h),"C","other"))))))
s$rng <- s$w.20 - s$w.100
PR <- c(polaris="POLARIS", ssurgo="gSSURGO", rosetta="ROSETTA 3",
        solus_rosetta="SOLUS100+R3", schaap="Schaap", cogtf="CoGTF*")
GG <- c("A","E","Bh","Bw/other B","Bt","C")

cat("=== 1. THE DENOMINATOR: is it ever near zero? ===\n")
cat("drainable range 20-100 cm, cm3 cm-3, by horizon\n\n")
cat(sprintf("%-13s %6s %8s %8s %8s %10s\n","stratum","n","min","median","max","n < 0.05"))
for (g in GG) { x <- s$rng[s$hz==g]; x <- x[is.finite(x)]
  cat(sprintf("%-13s %6d %8.3f %8.3f %8.3f %10d\n", g, length(x), min(x), median(x), max(x), sum(x<0.05))) }

cat("\n=== 2. RATIO OF MEDIANS vs MEDIAN OF RATIOS, with a profile bootstrap ===\n")
cat("mean bias at 30/45/60 cm relative to the 20-100 cm range; layers with\n")
cat("range < 0.05 excluded from the ratio-of-medians column\n\n")
bootp <- function(df, fun, B=1000) {
  pid <- unique(df$profile_id); n <- length(pid)
  idx <- split(seq_len(nrow(df)), df$profile_id)
  stopifnot(!anyNA(df$profile_id), sum(lengths(idx))==nrow(df))
  v <- replicate(B, { i <- unlist(idx[sample.int(n,n,TRUE)], use.names=FALSE); fun(df[i,,drop=FALSE]) })
  quantile(v, c(.025,.975), na.rm=TRUE)
}
for (p in names(PR)) {
  cat(sprintf("\n  %s\n", PR[[p]]))
  cat(sprintf("  %-13s %10s %26s %14s\n","stratum","abs bias","ratio of medians (95%)","median ratio"))
  for (g in GG) {
    x <- s[which(s$hz==g), ]
    if (nrow(x) < 20) next
    a<-num(x[[paste0(p,"_alpha")]]);n<-num(x[[paste0(p,"_npar")]])
    tr<-num(x[[paste0(p,"_theta_r")]]);ts<-num(x[[paste0(p,"_theta_s")]])
    x$b <- rowMeans(sapply(c(30,45,60), function(hh) vg(hh,a,n,tr,ts)-x[[paste0("w.",hh)]]))
    ok <- is.finite(x$b) & is.finite(x$rng) & x$rng >= 0.05
    rm_ <- function(df){ k <- is.finite(df$b)&is.finite(df$rng)&df$rng>=0.05
                         median(df$b[k])/median(df$rng[k]) }
    ci <- bootp(x[ok,], rm_)
    cat(sprintf("  %-13s %10.3f %10.2f (%.2f, %.2f)%s %14.2f\n", g,
        median(x$b, na.rm=TRUE), rm_(x), ci[1], ci[2], "",
        median(x$b[ok]/x$rng[ok], na.rm=TRUE)))
  }
}

cat("\n\n=== 3. MECHANISM TEST: does the error track the observed curve shape n? ===\n")
cat("POLARIS bias at 30-60 cm by quintile of MEASURED n, within sandy layers\n\n")
a<-num(s$polaris_alpha);n<-num(s$polaris_npar);tr<-num(s$polaris_theta_r);ts<-num(s$polaris_theta_s)
s$b <- rowMeans(sapply(c(30,45,60), function(hh) vg(hh,a,n,tr,ts)-s[[paste0("w.",hh)]]))
q <- cut(s$npar, quantile(s$npar, seq(0,1,.2), na.rm=TRUE), include.lowest=TRUE)
cat(sprintf("%-16s %6s %10s %10s %10s\n","measured n quintile","n","median n","bias","%% Bh"))
for (lv in levels(q)) { k <- which(q==lv)
  cat(sprintf("%-16s %6d %10.2f %10.3f %9.0f%%\n", lv, length(k), median(s$npar[k],na.rm=TRUE),
      median(s$b[k],na.rm=TRUE), 100*mean(s$hz[k]=="Bh"))) }

cat("\n=== 4. WITHIN-PROFILE PAIRED Bh vs E: removes all profile-level confounding ===\n\n")
pr <- intersect(unique(s$profile_id[s$hz=="Bh"]), unique(s$profile_id[s$hz=="E"]))
cat("profiles containing both a Bh and an E:", length(pr), "\n\n")
cat(sprintf("%-14s %10s %10s %12s %s\n","product","Bh","E","difference","paired p"))
for (p in names(PR)) {
  a<-num(s[[paste0(p,"_alpha")]]);n<-num(s[[paste0(p,"_npar")]])
  tr<-num(s[[paste0(p,"_theta_r")]]);ts<-num(s[[paste0(p,"_theta_s")]])
  bb <- rowMeans(sapply(c(30,45,60), function(hh) vg(hh,a,n,tr,ts)-s[[paste0("w.",hh)]]))
  d1 <- tapply(bb[s$hz=="Bh" & s$profile_id %in% pr], s$profile_id[s$hz=="Bh" & s$profile_id %in% pr], median)
  d2 <- tapply(bb[s$hz=="E"  & s$profile_id %in% pr], s$profile_id[s$hz=="E"  & s$profile_id %in% pr], median)
  cm <- intersect(names(d1), names(d2)); x1 <- d1[cm]; x2 <- d2[cm]
  k <- is.finite(x1)&is.finite(x2)
  w <- suppressWarnings(wilcox.test(x1[k], x2[k], paired=TRUE))$p.value
  cat(sprintf("%-14s %10.3f %10.3f %12.3f %.2g  (n=%d)\n", PR[[p]],
      median(x1[k]), median(x2[k]), median(x1[k]-x2[k]), w, sum(k)))
}
