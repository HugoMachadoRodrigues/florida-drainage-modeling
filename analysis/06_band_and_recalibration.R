## Two things the review panel asked for, and why each is the right instrument.
##
## 1. A SIMULTANEOUS, COMPONENT-CLUSTERED BAND FOR THE TARGET FAMILY.
##
##    The family reports a correlation at five targets. Two problems follow.
##    Profiles are not independent: many share a mapped soil component, and a
##    profile-level resample treats them as if they were, which understates the
##    uncertainty. And a pointwise interval at five targets is not a statement
##    about the curve; reading a rising curve off five pointwise intervals is a
##    multiplicity error.
##
##    Both are handled by resampling COMPONENTS with replacement, taking every
##    profile in each drawn component, and building a sup-t band: standardise the
##    deviation at every target by its own bootstrap standard error, take the
##    maximum over targets within each replicate, and use the 95th percentile of
##    that maximum as the common multiplier. The band then covers the whole curve
##    with 95% probability, not each point separately.
##
## 2. CROSS-VALIDATED RECALIBRATION, WHICH REPLACES AN ALGEBRAIC ARGUMENT.
##
##    The ceiling argument says no rescaling can lift a product above r^2, and
##    zero where r < 0. The second half holds only because a dispersion ratio
##    cannot be negative, that is, only under affine recalibration with
##    non-negative slope. A reviewer is entitled to say the restriction is a
##    property of the parameterisation rather than of the class of admissible
##    repairs: allowing a free slope, gSSURGO's ceiling is r^2 and not 0.
##
##    Rather than defend the restriction, we test the claim the restriction was
##    standing in for. Fit the recalibration out of sample: K folds formed by
##    COMPONENT so no series appears in both train and test, fit obs ~ pred on the
##    training folds, apply to the held-out fold, and score the pooled
##    out-of-fold predictions. Free slope, so the objection is conceded in
##    advance. If every external product still fails to beat a constant, the
##    conclusion no longer rests on any algebraic restriction.

suppressWarnings(suppressMessages(library(stats)))
set.seed(20260728)
D  <- Sys.getenv("FDM_ROOT", unset = ".")
m  <- readRDS(file.path(D, "data/final_sandy_set.rds"))
R  <- readRDS(file.path(D, "data/d1_corrected.rds"))
TF <- readRDS(file.path(D, "data/target_family.rds"))
PR <- c(polaris="POLARIS", ssurgo="gSSURGO", rosetta="ROSETTA 3",
        solus_rosetta="SOLUS100 + R3", schaap="Schaap et al.", cogtf="CoGTF")
TGT <- c(30, 60, 90, 120)
NB  <- 2000
K   <- 10

## dominant mapped component per profile, the clustering unit
cn <- as.character(unlist(lapply(m$ssurgo_compname,
        function(z) if (length(z)) as.character(z)[1] else NA)))
comp <- vapply(split(cn, m$profile_id), function(v) { v <- v[!is.na(v)]
  if (!length(v)) NA_character_ else names(sort(table(v), decreasing = TRUE))[1] },
  character(1))
TF$comp <- unname(comp[as.character(TF$profile_id)])
TF$comp[is.na(TF$comp)] <- paste0("_unresolved_", seq_len(sum(is.na(TF$comp))))
cl <- split(seq_len(nrow(TF)), TF$comp)

cat("=== CLUSTERING UNIT ===\n\n")
cat(sprintf("  %d profiles in %d mapped components\n", nrow(TF), length(cl)))
cat(sprintf("  profiles per component: median %.0f, max %d, singletons %d\n",
            median(lengths(cl)), max(lengths(cl)), sum(lengths(cl) == 1)))
cat(sprintf("  largest component holds %.1f%% of profiles\n",
            100 * max(lengths(cl)) / nrow(TF)))

## ---------------------------------------------------------------- 1. sup-t band
rho_at <- function(idx, oc, pc) {
  x <- TF[[oc]][idx]; y <- TF[[pc]][idx]
  k <- is.finite(x) & is.finite(y)
  if (sum(k) < 25) return(NA_real_)
  suppressWarnings(cor(x[k], y[k], method = "spearman"))
}
set.seed(20260728)
DRAW <- replicate(NB, unlist(cl[sample.int(length(cl), length(cl), TRUE)],
                             use.names = FALSE), simplify = FALSE)

cat("\n\n=== 1. SIMULTANEOUS BAND OVER THE TARGET FAMILY ===\n")
cat("components resampled with replacement, one draw reused at every target,\n")
cat("sup-t multiplier so the band covers the whole curve at 95%\n\n")
BAND <- list()
for (p in names(PR)) {
  cols <- c(paste0(p, ".c"), paste0(p, TGT))
  ocs  <- c("obs", paste0("obs", TGT))
  pt <- vapply(seq_along(cols), function(j) rho_at(seq_len(nrow(TF)), ocs[j], cols[j]), numeric(1))
  bs <- vapply(DRAW, function(i)
    vapply(seq_along(cols), function(j) rho_at(i, ocs[j], cols[j]), numeric(1)),
    numeric(length(cols)))
  se <- apply(bs, 1, sd, na.rm = TRUE)
  z  <- apply(abs(sweep(bs, 1, pt, "-")) / se, 2, max, na.rm = TRUE)
  cc <- quantile(z, 0.95, na.rm = TRUE)
  pw <- apply(bs, 1, quantile, c(.025, .975), na.rm = TRUE)
  BAND[[p]] <- data.frame(target = c("D1", paste0("V(", TGT, ")")), rho = pt,
    se = se, sim_lo = pt - cc*se, sim_hi = pt + cc*se,
    pw_lo = pw[1, ], pw_hi = pw[2, ], mult = as.numeric(cc))
  cat(sprintf("%-16s sup-t multiplier %.2f (pointwise normal would be 1.96)\n",
              PR[[p]], cc))
}
cat("\n")
cat(sprintf("%-16s %-13s %-22s %-22s\n", "product", "target", "simultaneous 95%", "pointwise 95%"))
for (p in names(PR)) { b <- BAND[[p]]
  for (i in seq_len(nrow(b))) cat(sprintf("%-16s %-13s %+8.3f (%+.2f,%+.2f) %+8s (%+.2f,%+.2f)\n",
      if (i == 1) PR[[p]] else "", b$target[i], b$rho[i], b$sim_lo[i], b$sim_hi[i],
      "", b$pw_lo[i], b$pw_hi[i])) }
## The clustering counts travel with the object, so the supplement can state them
## instead of carrying them as literals that go stale when the population moves.
attr(BAND, "n_profiles")   <- nrow(TF)
attr(BAND, "n_components") <- length(cl)
attr(BAND, "largest_share") <- max(lengths(cl)) / nrow(TF)
saveRDS(BAND, file.path(D, "data/target_family_band.rds"))

cat("\n  Does the rise survive a band that covers the whole curve?\n")
for (p in names(PR)) { b <- BAND[[p]]
  sep <- b$sim_lo[nrow(b)] > b$sim_hi[1]
  cat(sprintf("    %-16s V(120) lower limit %+.3f against D1 upper limit %+.3f  %s\n",
      PR[[p]], b$sim_lo[nrow(b)], b$sim_hi[1],
      if (sep) "separated" else "not separated")) }

## ------------------------------------------------- 2. cross-validated recalibration
cat("\n\n=== 2. CROSS-VALIDATED AFFINE RECALIBRATION, FREE SLOPE ===\n")
cat("K =", K, "folds formed by mapped component, so no component appears in both\n")
cat("train and test. The slope is unconstrained, which concedes the objection\n")
cat("that the zero ceiling depended on a non-negative dispersion ratio.\n\n")
nse_db <- function(o, p) { p <- p - (mean(p) - mean(o)); 1 - sum((p-o)^2)/sum((o-mean(o))^2) }
nse_raw <- function(o, p) 1 - sum((p-o)^2)/sum((o-mean(o))^2)

set.seed(20260728)
folds <- sample(rep_len(seq_len(K), length(cl)))
fold_of <- setNames(folds, names(cl))
TF$fold <- fold_of[TF$comp]

cv_recal <- function(oc, pc) {
  k <- is.finite(TF[[oc]]) & is.finite(TF[[pc]]) & !is.na(TF$fold)
  d <- data.frame(o = TF[[oc]][k], p = TF[[pc]][k], f = TF$fold[k])
  if (nrow(d) < 60) return(NULL)
  d$oof <- NA_real_
  for (f in unique(d$f)) {
    tr <- d[d$f != f, ]; te <- which(d$f == f)
    if (nrow(tr) < 30 || length(te) < 3) next
    if (sd(tr$p) < 1e-9) { d$oof[te] <- mean(tr$o); next }
    fit <- lm(o ~ p, tr)
    d$oof[te] <- predict(fit, newdata = d[te, , drop = FALSE])
  }
  d <- d[is.finite(d$oof), ]
  ins <- lm(o ~ p, d)
  list(n = nrow(d), raw = nse_db(d$o, d$p), insample = nse_raw(d$o, fitted(ins)),
       oof = nse_raw(d$o, d$oof),
       slope = unname(coef(ins)[2]), r = cor(d$o, d$p))
}

cat(sprintf("%-16s %6s %9s %12s %12s %9s %9s\n", "product", "n", "as issued",
            "in-sample", "out-of-fold", "slope", "r"))
CV <- NULL
for (p in names(PR)) {
  z <- cv_recal("obs", paste0(p, ".c")); if (is.null(z)) next
  CV <- rbind(CV, data.frame(product = PR[[p]], target = "D1", z[c("n","raw","insample","oof","slope","r")]))
  cat(sprintf("%-16s %6d %9.3f %12.3f %12.3f %9.3f %9.3f\n",
              PR[[p]], z$n, z$raw, z$insample, z$oof, z$slope, z$r))
}
cat("\n  as issued: the product as published, mean offset removed\n")
cat("  in-sample: best affine recalibration fitted on all the data, an upper bound\n")
cat("  out-of-fold: the same recalibration fitted without the test component\n")

cat("\n\n=== the same at the deepest target, where the raw correlation is largest ===\n\n")
cat(sprintf("%-16s %6s %9s %12s %12s %9s %9s\n", "product", "n", "as issued",
            "in-sample", "out-of-fold", "slope", "r"))
for (p in names(PR)) {
  z <- cv_recal("obs120", paste0(p, "120")); if (is.null(z)) next
  CV <- rbind(CV, data.frame(product = PR[[p]], target = "V(120)", z[c("n","raw","insample","oof","slope","r")]))
  cat(sprintf("%-16s %6d %9.3f %12.3f %12.3f %9.3f %9.3f\n",
              PR[[p]], z$n, z$raw, z$insample, z$oof, z$slope, z$r))
}
saveRDS(CV, file.path(D, "data/cv_recalibration.rds"))

cat("\n\n=== WHAT THE RECALIBRATION SETTLES ===\n\n")
for (tg in c("D1","V(120)")) {
  x <- CV[CV$target == tg & CV$product != "CoGTF", ]
  b <- CV[CV$target == tg & CV$product == "CoGTF", ]
  cat(sprintf("  %-7s external products out-of-fold: max %+.3f (%s); benchmark %+.3f\n",
      tg, max(x$oof), x$product[which.max(x$oof)], if (nrow(b)) b$oof else NA))
}
cat("\n  A free-slope affine recalibration, fitted honestly out of sample, is the\n")
cat("  strongest repair available to a user of these products. Where it does not\n")
cat("  lift a product above zero, the conclusion does not depend on the algebra.\n")
cat(sprintf("\nwritten: data/target_family_band.rds, data/cv_recalibration.rds\n"))
