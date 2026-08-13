## Why gSSURGO's SD ratio is 1.07 while its IQR ratio is 0.30.
##
## Calling that "the right dispersion" was wrong. A standard deviation can match
## while the distribution does not: it is a second moment and a few extreme
## values carry it. This checks three specific mechanisms, so the manuscript
## states what is measured rather than what is plausible.
##
##   (a) tails - how much of each SD survives trimming 5% from each end
##   (b) discreteness - how many distinct values the product actually emits,
##       which is what a map-unit product with a finite legend would show
##   (c) the full quantile ladder, so "collapsed toward a constant" is a number

suppressWarnings(suppressMessages(library(stats)))
## The object of record from 02_screen_and_d1.R. This script used to read
## data/d1_all_eligible.rds, written by a superseded script that still holds
## the 579-profile population. raw_log is that object's name for the
## reference D1, so it is mapped here rather than renamed throughout.
R <- readRDS("data/d1_corrected.rds")
R$raw_log <- R$obs
PRD <- c(polaris = "POLARIS", ssurgo = "gSSURGO", rosetta = "ROSETTA 3",
         solus_rosetta = "SOLUS100+R3", schaap = "Schaap", cogtf = "CoGTF")
COL <- c(raw_log = "MEASURED", PRD)
QQ <- c(.01, .05, .10, .25, .50, .75, .90, .95, .99)

cat("=== QUANTILE LADDER OF D1, cm ===\n")
cat("each product on its own coverage; the MEASURED row is the marginal\n")
cat("distribution over all evaluated profiles, NOT paired to any product, so\n")
cat("read a product against MEASURED as a shape comparison and not as a\n")
cat("difference. The trimmed-SD block below is paired.\n\n")
cat(sprintf("%-14s %5s", "", "n")); for (q in QQ) cat(sprintf("%7s", paste0("p", 100*q)))
cat(sprintf("%8s\n", "p99-p1"))
for (p in names(COL)) {
  v <- R[[p]][is.finite(R[[p]])]
  qs <- quantile(v, QQ)
  cat(sprintf("%-14s %5d", COL[[p]], length(v)))
  for (x in qs) cat(sprintf("%7.1f", x))
  cat(sprintf("%8.1f%s\n", qs[9] - qs[1], if (p == "cogtf") "  *" else ""))
}

cat("\n\n=== IS THE SD CARRIED BY THE TAILS? ===\n")
cat("SD, and SD recomputed after discarding the extreme 5% at each end. If a\n")
cat("product's SD collapses under trimming, the SD was tail-driven and does not\n")
cat("describe the body of the distribution.\n\n")
tsd <- function(v) { q <- quantile(v, c(.05, .95)); sd(v[v >= q[1] & v <= q[2]]) }
o <- R$raw_log[is.finite(R$raw_log)]
cat(sprintf("%-14s %8s %10s %10s | %10s %10s\n", "", "SD", "trimmed", "kept %",
            "SD ratio", "trim ratio"))
cat(sprintf("%-14s %8.2f %10.2f %10s | %10s %10s\n", "MEASURED", sd(o), tsd(o), "", "", ""))
for (p in names(PRD)) {
  v <- R[[p]][is.finite(R[[p]])]
  ov <- R$raw_log[is.finite(R[[p]]) & is.finite(R$raw_log)]
  vv <- R[[p]][is.finite(R[[p]]) & is.finite(R$raw_log)]
  cat(sprintf("%-14s %8.2f %10.2f %9.0f%% | %10.2f %10.2f%s\n", PRD[[p]],
              sd(vv), tsd(vv), 100 * tsd(vv) / sd(vv),
              sd(vv) / sd(ov), tsd(vv) / tsd(ov), if (p == "cogtf") "  *" else ""))
}

cat("\n\n=== HOW MANY DISTINCT DEPTHS DOES EACH PRODUCT ACTUALLY EMIT? ===\n")
cat("D1 rounded to 0.1 cm. A product drawing on a finite map-unit legend can\n")
cat("only emit a finite set; a near-constant prediction emits very few. The\n")
cat("last columns are the share of profiles falling in the single most common\n")
cat("value and in the top five.\n\n")
cat(sprintf("%-14s %6s %10s %10s %10s %10s\n", "", "n", "distinct",
            "per 100", "top value", "top 5"))
for (p in names(COL)) {
  v <- round(R[[p]][is.finite(R[[p]])], 1)
  tb <- sort(table(v), decreasing = TRUE)
  cat(sprintf("%-14s %6d %10d %10.1f %9.0f%% %9.0f%%%s\n", COL[[p]], length(v),
              length(tb), 100 * length(tb) / length(v),
              100 * tb[1] / length(v), 100 * sum(tb[1:min(5, length(tb))]) / length(v),
              if (p == "cogtf") "  *" else ""))
}

cat("\n\n=== gSSURGO IN DETAIL ===\n")
v <- R$ssurgo[is.finite(R$ssurgo)]
cat(sprintf("  n = %d, median %.1f, SD %.2f, IQR %.2f, MAD %.2f\n",
            length(v), median(v), sd(v), IQR(v), mad(v)))
for (t in c(40, 50, 60, 80, 100)) cat(sprintf("  above %3d cm: %3d profiles (%.1f%%)\n",
                                              t, sum(v > t), 100 * mean(v > t)))
cat(sprintf("  the %d profiles above 40 cm contribute %.0f%% of the total variance\n",
            sum(v > 40), 100 * sum((v[v > 40] - mean(v))^2) / sum((v - mean(v))^2)))
cat(sprintf("  SD with those removed: %.2f  (measured SD on the same profiles: %.2f)\n",
            sd(v[v <= 40]),
            sd(R$raw_log[is.finite(R$ssurgo) & R$ssurgo <= 40 & is.finite(R$raw_log)])))
