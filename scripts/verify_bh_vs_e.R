## Is the Bh horizon WORSE than its paired E, or DRIER than it? They are not the
## same claim, and the manuscript stated the second while quoting numbers for the
## first.
##
## shape_mediation.R counts mean(bias_Bh - bias_E < 0) on the SIGNED bias, which
## counts how often the product places Bh further in the dry direction than E.
## For POLARIS, gSSURGO, ROSETTA 3 and SOLUS - all dry-biased - that coincides
## with a larger absolute error. For Schaap et al. and CoGTF, which are wet-
## biased, a more negative bias is a bias CLOSER TO ZERO, so the same count
## reports "Bh worse" for horizons whose error is in fact smaller. Table 3 shows
## it directly: Schaap Bh +0.013 against E +0.065.
##
## Both quantities are computed here, on identical profiles and identical
## aggregation, so the only difference is signed versus absolute.

suppressWarnings(suppressMessages(library(stats)))
set.seed(20260728)
m <- readRDS("~/Documents/florida-drainage-modeling/data/final_sandy_set.rds")
num <- function(x) suppressWarnings(as.numeric(x))
vg <- function(h,a,n,tr,ts) tr+(ts-tr)/(1+(a*h)^n)^(1-1/n)
for (k in c("alpha","npar","theta_r","theta_s","sand")) m[[k]] <- num(m[[k]])
s <- m[which(m$sand >= 85), ]
h <- s$hzn_desgn
s$hz <- ifelse(s$is_spodic,"Bh", ifelse(grepl("^E",h),"E","other"))

PR <- c(polaris="POLARIS", ssurgo="gSSURGO", rosetta="ROSETTA 3",
        solus_rosetta="SOLUS100+R3", schaap="Schaap", cogtf="CoGTF*")
bias <- function(p, df) {
  g <- function(w) num(df[[paste0(p,"_",w)]])
  rowMeans(sapply(c(30,45,60), function(hh)
    vg(hh, g("alpha"), g("npar"), g("theta_r"), g("theta_s")) - df[[paste0("w.",hh)]]))
}
pairs_for <- function(p) {
  b <- bias(p, s)
  k <- is.finite(b)
  d1 <- tapply(b[s$hz=="Bh" & k], s$profile_id[s$hz=="Bh" & k], median)
  d2 <- tapply(b[s$hz=="E"  & k], s$profile_id[s$hz=="E"  & k], median)
  cm <- intersect(names(d1), names(d2))
  data.frame(profile_id = cm, bh = as.numeric(d1[cm]), e = as.numeric(d2[cm]))
}
bpc <- function(v, B = 2000) {
  b <- replicate(B, mean(sample(v, length(v), TRUE)))
  100 * quantile(b, c(.025, .975))
}

cat("=== SIGNED vs ABSOLUTE, same profiles, same aggregation ===\n\n")
cat(sprintf("%-14s %6s | %-24s | %-24s | %8s %8s\n", "product", "n",
            "Bh DRIER than its E", "Bh WORSE than its E", "Bh bias", "E bias"))
cat(strrep("-", 100), "\n")
OUT <- list()
for (p in names(PR)) {
  x <- pairs_for(p); x <- x[is.finite(x$bh) & is.finite(x$e), ]
  drier <- x$bh < x$e                       # what shape_mediation.R counted
  worse <- abs(x$bh) > abs(x$e)             # what the manuscript claimed
  cd <- bpc(drier); cw <- bpc(worse)
  OUT[[p]] <- c(n = nrow(x), drier = 100*mean(drier), worse = 100*mean(worse),
                bh = median(x$bh), e = median(x$e))
  cat(sprintf("%-14s %6d | %6.0f%% (%4.0f-%4.0f) of them | %6.0f%% (%4.0f-%4.0f) of them | %+8.3f %+8.3f\n",
              PR[[p]], nrow(x), 100*mean(drier), cd[1], cd[2],
              100*mean(worse), cw[1], cw[2], median(x$bh), median(x$e)))
}
cat("\n95% intervals are bootstrap over the paired profiles.\n")

cat("\n\n=== WHY THEY DIVERGE ===\n\n")
cat("A product biased dry overall compounds the extra Bh dryness into a larger\n")
cat("absolute error. A product biased wet has that dryness move it TOWARD the\n")
cat("measurement. Sign of the product's own bias at the E horizon:\n\n")
for (p in names(PR)) {
  o <- OUT[[p]]
  cat(sprintf("  %-14s E bias %+.3f (%s)  ->  drier %2.0f%%, worse %2.0f%%   %s\n",
              PR[[p]], o[["e"]], if (o[["e"]] < 0) "too dry " else "too wet ",
              o[["drier"]], o[["worse"]],
              if (abs(o[["drier"]] - o[["worse"]]) > 12) "<- diverge" else ""))
}

cat("\n\n=== WHICH SENTENCE IS SUPPORTED ===\n\n")
d <- vapply(OUT, function(o) o[["drier"]], 0); w <- vapply(OUT, function(o) o[["worse"]], 0)
cat(sprintf("  \"Bh placed drier than its own E\":  %.0f-%.0f%% of profiles, all six products\n",
            min(d), max(d)))
cat(sprintf("  \"Bh error larger than its own E\":  %.0f-%.0f%% overall; %.0f-%.0f%% for the four\n",
            min(w), max(w), min(w[c("polaris","ssurgo","rosetta","solus_rosetta")]),
            max(w[c("polaris","ssurgo","rosetta","solus_rosetta")])))
cat(sprintf("                                     but %.0f%% (Schaap) and %.0f%% (CoGTF)\n",
            w[["schaap"]], w[["cogtf"]]))
