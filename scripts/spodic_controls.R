## Point-5 controls: is there a spodic effect once the groups are made comparable?
##
## The raw spodic-versus-non-spodic table is not enough. The two groups may
## differ in sand content, depth, saturated water content, curve steepness and
## laboratory protocol, and a difference in the displacement could reflect any of
## those rather than the horizon. And the 589 curves are not independent: they
## come from 1,013 profiles, so a layer-level test overstates its own precision.
##
## Design:
##   outcome    displacement = log10(alpha_product / alpha_measured), per layer
##   interest   is_spodic
##   controls   sand, clay, depth to horizon top, measured theta_s, measured n
##   clustering profile, by bootstrap; no layer-level p-values
##   strata     horizon type A / E / Bw / Bh / Bt / C, reported separately
##
## Also reports the ortstein contrast with its power stated, since 48 layers
## cannot support a claim of no effect.

suppressWarnings(suppressMessages(library(stats)))
set.seed(20260728)
EVAL <- "~/Documents/hydroPed/inst/results/florida_evaluation_set.rds"
TAX  <- "~/Documents/florida-drainage-modeling/data/series_taxonomy.csv"
NB <- 2000
PROD <- c(polaris = "POLARIS", ssurgo = "gSSURGO", rosetta = "ROSETTA 3",
          solus_rosetta = "SOLUS+R3", cogtf = "CoGTF", schaap = "Schaap")

num <- function(x) suppressWarnings(as.numeric(x))
d <- readRDS(EVAL)
for (k in c("alpha", "npar", "theta_s", "sand", "silt", "clay", "hzn_top", "hzn_bot"))
  d[[k]] <- num(d[[k]])
tx <- read.csv(TAX, stringsAsFactors = FALSE)
d$ortstein <- tx$ortstein[match(d$ssurgo_compname, tx$series)]

h <- d$hzn_desgn
d$hz <- ifelse(d$is_spodic, "Bh",
        ifelse(grepl("^A", h), "A",
        ifelse(grepl("^E", h), "E",
        ifelse(grepl("^Bt", h), "Bt",
        ifelse(grepl("^B", h), "Bw/other B",
        ifelse(grepl("^C", h), "C", "other"))))))

## sandy population, fixed before looking at any outcome
d$sandy <- is.finite(d$sand) & is.finite(d$clay) & d$sand >= 85 & d$clay <= 10

cat("=== ARE THE GROUPS COMPARABLE? sandy layers with a measured curve ===\n\n")
base <- d[d$sandy & is.finite(d$alpha) & d$alpha > 0, ]
cat(sprintf("%-14s %6s %8s %8s %8s %9s %8s\n", "group", "n", "sand%", "clay%",
            "top cm", "theta_s", "n (vG)"))
for (g in c("Bh", "A", "E", "Bw/other B", "Bt", "C")) {
  x <- base[base$hz == g, ]
  if (!nrow(x)) next
  cat(sprintf("%-14s %6d %8.1f %8.1f %8.0f %9.3f %8.2f\n", g, nrow(x),
              median(x$sand, na.rm = TRUE), median(x$clay, na.rm = TRUE),
              median(x$hzn_top), median(x$theta_s), median(x$npar)))
}

## ---------------------------------------------------------------- the model
## Cluster bootstrap over profiles. Resampling by index rather than rebuilding
## the frame, and solving the normal equations directly, because the naive
## version is O(profiles) row-binds per replicate and does not finish.
boot_coef <- function(dat, form, B = NB) {
  ## Positional grouping. rownames(model.frame) are the data frame's own row
  ## LABELS, not positions, so coercing them to integer scrambles the clusters -
  ## which is what an audit of the gSSURGO interval turned up.
  keepr <- complete.cases(dat[, all.vars(form), drop = FALSE])
  dat <- dat[keepr, , drop = FALSE]
  mf <- model.frame(form, data = dat)
  X <- model.matrix(form, mf); y <- model.response(mf)
  cf <- qr.solve(X, y)
  ## Guards, because the earlier version of this function silently scrambled
  ## the clusters and every interval it produced was invalid.
  stopifnot(nrow(X) == nrow(dat),
            !anyNA(dat$profile_id),
            identical(rownames(mf), rownames(dat)))
  idx <- split(seq_len(nrow(X)), dat$profile_id)
  stopifnot(sum(lengths(idx)) == nrow(dat),
            all(lengths(idx) > 0),
            !anyDuplicated(unlist(idx)))
  np <- length(idx)
  bb <- vapply(seq_len(B), function(b) {
    i <- unlist(idx[sample.int(np, np, replace = TRUE)], use.names = FALSE)
    tryCatch(qr.solve(X[i, , drop = FALSE], y[i]), error = function(e) rep(NA_real_, ncol(X)))
  }, numeric(ncol(X)))
  list(est = setNames(cf, colnames(X)),
       lo = apply(bb, 1, quantile, .025, na.rm = TRUE),
       hi = apply(bb, 1, quantile, .975, na.rm = TRUE))
}

cat("\n\n=== SPODIC EFFECT ON THE DISPLACEMENT, BEFORE AND AFTER CONTROLS ===\n")
cat("outcome: log10(alpha_product / alpha_measured). Positive = product drains too shallow.\n")
cat("95% intervals by bootstrap over PROFILES, not layers.\n\n")
cat(sprintf("%-12s %22s %26s\n", "product", "raw spodic effect", "adjusted for sand, clay,"))
cat(sprintf("%-12s %22s %26s\n", "", "", "depth, theta_s, n"))
for (p in names(PROD)) {
  a <- num(d[[paste0(p, "_alpha")]])
  x <- d[d$sandy & is.finite(d$alpha) & d$alpha > 0 & is.finite(a) & a > 0, ]
  x$disp <- log10(num(x[[paste0(p, "_alpha")]]) / x$alpha)
  x <- x[is.finite(x$disp) & is.finite(x$sand) & is.finite(x$clay) &
         is.finite(x$hzn_top) & is.finite(x$theta_s) & is.finite(x$npar), ]
  x$spodic <- as.numeric(x$is_spodic)
  if (sum(x$spodic) < 30) next
  r1 <- boot_coef(x, disp ~ spodic)
  r2 <- boot_coef(x, disp ~ spodic + sand + clay + hzn_top + theta_s + npar)
  f <- function(r) sprintf("%+.3f (%+.3f,%+.3f)", r$est["spodic"], r$lo[2], r$hi[2])
  cat(sprintf("%-12s %22s %26s   n=%d\n", PROD[[p]], f(r1), f(r2), nrow(x)))
}

cat("\n\n=== DISPLACEMENT BY HORIZON TYPE, sandy layers ===\n")
cat("median log10 ratio; the spodic column is one stratum among several\n\n")
GG <- c("A", "E", "Bh", "Bw/other B", "Bt", "C")
cat(sprintf("%-12s", "product")); for (g in GG) cat(sprintf("%12s", g)); cat("\n")
cat(sprintf("%-12s", "n")); for (g in GG) cat(sprintf("%12d", sum(base$hz == g))); cat("\n")
cat(strrep("-", 12 + 12 * length(GG)), "\n")
for (p in names(PROD)) {
  a <- num(d[[paste0(p, "_alpha")]])
  cat(sprintf("%-12s", PROD[[p]]))
  for (g in GG) {
    k <- d$sandy & d$hz == g & is.finite(d$alpha) & d$alpha > 0 & is.finite(a) & a > 0
    cat(sprintf("%12.3f", if (sum(k) >= 20) median(log10(a[k] / d$alpha[k])) else NA))
  }
  cat("\n")
}

cat("\n\n=== ORTSTEIN CONTRAST, WITH ITS POWER ===\n")
cat("spodic layers only; 48 layers cannot support a claim of no effect\n\n")
for (p in names(PROD)) {
  a <- num(d[[paste0(p, "_alpha")]])
  k <- d$is_spodic & is.finite(d$alpha) & d$alpha > 0 & is.finite(a) & a > 0 & !is.na(d$ortstein)
  x <- data.frame(disp = log10(a[k] / d$alpha[k]), o = d$ortstein[k])
  n1 <- sum(x$o == "yes"); n2 <- sum(x$o == "no")
  if (n1 < 10) { cat(sprintf("%-12s  no ortstein layers with this product\n", PROD[[p]])); next }
  dif <- median(x$disp[x$o == "yes"]) - median(x$disp[x$o == "no"])
  s <- sd(x$disp, na.rm = TRUE)
  mde <- 2.8 * s * sqrt(1 / n1 + 1 / n2)      # ~80% power, alpha 0.05
  cat(sprintf("%-12s  observed %+.3f | n %d vs %d | SD %.3f | smallest difference detectable %.3f\n",
              PROD[[p]], dif, n1, n2, s, mde))
}
