## The identity linking the three evaluation criteria, and the ceiling it implies.
##
## Write the debiased Nash-Sutcliffe efficiency of a prediction p against an
## observation o, that is the efficiency computed after removing the mean offset
## so that only dispersion and correlation remain:
##
##   NSE_db = 1 - sum((p_i - pbar) - (o_i - obar))^2 / sum((o_i - obar))^2
##
## Expanding the numerator gives n s_p^2 - 2 n r s_p s_o + n s_o^2, and dividing
## by the denominator n s_o^2 leaves
##
##   NSE_db = 2 a r - a^2 ,   a = s_p / s_o ,  r = Pearson correlation
##
## an algebraic identity, not an approximation. Two consequences.
##
## 1. CEILING. d/da (2ar - a^2) = 2r - 2a, so the unconstrained maximum is at
##    a = r with value r^2. But a is a ratio of standard deviations and cannot be
##    negative. For r < 0 the maximum over a >= 0 is therefore at a = 0, where the
##    efficiency is 0. So:
##
##       ceiling = r^2 if r >= 0, attained at a = r
##       ceiling = 0   if r <  0, attained at a = 0, that is by predicting the
##                     population mean everywhere and emitting no variation at all
##
##    No choice of dispersion rescues a product whose correlation is zero or
##    negative. This is why the ceiling matters: it separates what a product could
##    achieve if perfectly recalibrated from what it does achieve.
##
## 2. CALIBRATION REFERENCE. For the population-optimal squared-error predictor
##    f*(X) = E[Y|X], the tower property gives Cov(f*, Y) = Var(f*), so
##
##       r = Var(f*) / (s_{f*} s_Y) = s_{f*} / s_Y = a
##
##    A conditional-mean predictor therefore satisfies a = r. That is a
##    calibration condition, not a guarantee for a fitted model evaluated out of
##    sample, so a - r is reported as a diagnostic rather than as a defect:
##    a > r means the product emits dispersion its covariates do not justify.
##
## Both r and a are Pearson-scale quantities. The discrimination column of the
## manuscript reports Spearman, which is the ordering statistic; the two are
## reported separately and never substituted for one another.

suppressWarnings(suppressMessages(library(stats)))
set.seed(20260728)
D <- "~/Documents/florida-drainage-modeling"
R <- readRDS(file.path(D, "data/d1_corrected.rds"))
PR <- c(polaris = "POLARIS", ssurgo = "gSSURGO", rosetta = "ROSETTA 3",
        solus_rosetta = "SOLUS100 + R3", schaap = "Schaap et al.", cogtf = "CoGTF")

nse_db <- function(o, p) { p <- p - (mean(p) - mean(o))
  1 - sum((p - o)^2) / sum((o - mean(o))^2) }
bootci <- function(x, y, f, B = 2000) { set.seed(20260728); n <- length(x)
  unname(quantile(replicate(B, { i <- sample.int(n, n, TRUE); f(x[i], y[i]) }),
                  c(.025, .975), na.rm = TRUE)) }

OUT <- NULL
for (p in names(PR)) {
  ## clamped reference throughout: both sides referenced to 3.5 cm suction
  cp <- paste0(p, ".c")
  ok <- is.finite(R$obs) & is.finite(R[[cp]])
  x <- R$obs[ok]; y <- R[[cp]][ok]
  a <- sd(y) / sd(x); r <- cor(x, y)
  emp <- nse_db(x, y); ana <- 2 * a * r - a^2
  ceil <- if (r >= 0) r^2 else 0
  ci <- bootci(x, y, function(u, v) { rr <- cor(u, v); if (rr >= 0) rr^2 else 0 })
  OUT <- rbind(OUT, data.frame(product = PR[[p]], n = length(x), alpha = a, r = r,
    nse_emp = emp, nse_ana = ana, resid = abs(emp - ana), ceiling = ceil,
    ceil_lo = ci[1], ceil_hi = ci[2], unearned = a - max(r, 0),
    alpha_star = max(r, 0), stringsAsFactors = FALSE))
}

cat("=== THE IDENTITY HOLDS EXACTLY ===\n\n")
cat(sprintf("%-16s %7s %7s | %10s %10s %9s\n", "product", "alpha", "r",
            "NSE_db obs", "2ar - a^2", "|diff|"))
for (i in seq_len(nrow(OUT))) with(OUT[i,],
  cat(sprintf("%-16s %7.3f %7.3f | %10.4f %10.4f %9.1e\n", product, alpha, r, nse_emp, nse_ana, resid)))
cat(sprintf("\n  largest absolute discrepancy over the six products: %.1e\n", max(OUT$resid)))
stopifnot(max(OUT$resid) < 1e-10)

cat("\n\n=== THE CEILING, AND WHAT EACH PRODUCT ACHIEVES ===\n")
cat("ceiling is r^2 where r >= 0, attained at alpha = r; it is 0 where r < 0,\n")
cat("attained at alpha = 0, that is by predicting the population mean everywhere\n\n")
cat(sprintf("%-16s %9s %9s %11s %11s %12s\n", "product", "achieved", "ceiling",
            "95% CI", "", "alpha* (best)"))
for (i in seq_len(nrow(OUT))) with(OUT[i,],
  cat(sprintf("%-16s %9.4f %9.4f %11.4f %11.4f %12.3f\n",
      product, nse_emp, ceiling, ceil_lo, ceil_hi, alpha_star)))

cat("\n\n=== CALIBRATION: does the product spread as much as its information allows? ===\n")
cat("a conditional-mean predictor satisfies alpha = r. alpha - r above zero means\n")
cat("the product emits dispersion its covariates do not justify.\n\n")
cat(sprintf("%-16s %8s %8s %12s   %s\n", "product", "alpha", "alpha*", "unearned", "reading"))
for (i in seq_len(nrow(OUT))) {
  o <- OUT[i, ]
  rd <- if (abs(o$unearned) < 0.06) "calibrated to its own information"
        else if (o$r < 0) "any dispersion is unearned, because r is negative"
        else "spreads more than its correlation justifies"
  cat(sprintf("%-16s %8.3f %8.3f %12.3f   %s\n", o$product, o$alpha, o$alpha_star,
              o$unearned, rd))
}
cat("\n\n=== HOW CLOSE IS EACH PRODUCT TO ITS OWN CEILING? ===\n\n")
for (i in seq_len(nrow(OUT))) {
  o <- OUT[i, ]
  gap <- o$ceiling - o$nse_emp
  cat(sprintf("  %-16s achieved %+8.4f, ceiling %+.4f, shortfall %.4f%s\n",
      o$product, o$nse_emp, o$ceiling, gap,
      if (gap < 0.01) "   (at its ceiling)" else ""))
}
cat("\n\n=== THE FULL TABLE 3, CLAMPED REFERENCE ===\n\n")
tsd <- function(v){ q <- quantile(v,c(.05,.95)); sd(v[v>=q[1]&v<=q[2]]) }
cat(sprintf("%-16s %5s %8s %8s %8s %8s %22s %8s %8s\n","product","n","err",
            "SD rat","trimSD","IQR rat","Spearman (95% CI)","dbNSE","ceiling"))
for (p in names(PR)) {
  cp <- paste0(p, ".c")
  ok <- is.finite(R$obs) & is.finite(R[[cp]]); x <- R$obs[ok]; y <- R[[cp]][ok]
  ci <- bootci(x, y, function(u,v) suppressWarnings(cor(u,v,method="spearman")))
  rr <- cor(x, y)
  cat(sprintf("%-16s %5d %8.2f %8.3f %8.3f %8.3f %+7.3f (%+.2f,%+.2f) %8.3f %8.4f\n",
      PR[[p]], length(x), median(y)-median(x), sd(y)/sd(x), tsd(y)/tsd(x),
      IQR(y)/IQR(x), suppressWarnings(cor(x,y,method="spearman")), ci[1], ci[2],
      nse_db(x,y), if (rr>=0) rr^2 else 0))
}
o <- R$obs[is.finite(R$obs)]
cat(sprintf("\n  measured: median %.1f cm, SD %.2f, trimmed SD %.2f, IQR %.1f, p1-p99 span %.1f cm\n",
    median(o), sd(o), tsd(o), IQR(o), diff(quantile(o,c(.01,.99)))))
cat("\n  paired p1-p99 spans on the clamped reference:\n")
for (p in names(PR)) { cp <- paste0(p,".c"); ok <- is.finite(R$obs)&is.finite(R[[cp]])
  cat(sprintf("    %-16s measured %.1f | predicted %.1f cm\n", PR[[p]],
      diff(quantile(R$obs[ok],c(.01,.99))), diff(quantile(R[[cp]][ok],c(.01,.99))))) }

saveRDS(OUT, file.path(D, "data/identity_ceiling.rds"))
cat(sprintf("\nwritten: data/identity_ceiling.rds\n"))
