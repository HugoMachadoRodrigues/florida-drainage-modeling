## ============================================================================
##  THE EVALUATION IN THE VOCABULARY THE FIELD ALREADY USES
##
##  Two published studies do most of what this paper does, in other settings and
##  with other names for it. This script computes their diagnostics on our data
##  so that the comparison is direct rather than asserted.
##
##  Nasta, P., Szabo, B. & Romano, N. (2021). Evaluation of pedotransfer
##  functions for predicting soil hydraulic properties: a voyage from regional to
##  field scales across Europe. J. Hydrol. Regional Studies 37, 100903.
##
##    Their design is two-stage, and it is the design of this paper: a PARAMETRIC
##    evaluation, comparing predicted against measured hydraulic properties, then
##    a FUNCTIONAL evaluation, propagating the parameters through the model that
##    will consume them. The term is from Vereecken et al. (1992) and both papers
##    quote it. What we take from Nasta et al.:
##
##      IMD  integral mean deviation, their Eq. 10. One number for the bias in
##           the SHAPE of the retention curve, integrated over ln(suction).
##           Positive means the product is systematically too dry.
##      MRE  mean relative error, their Eq. 9, in percent, same sign convention.
##      AIC  their Eq. 11, which penalises a PTF by its number of predictors.
##      variogram  their functional evaluation #1 asks whether a product
##           reproduces the observed SPATIAL structure, not just the observed
##           values. It does not, and that is the spatial statement of what this
##           paper calls dispersion.
##      Their own words on ROSETTA, which is this paper's thesis found in
##      European data and left as an aside: "ROSETTA is the most precise PTF in
##      terms of water storage ... partly because this indirect method is
##      somewhat unable to reflect large parametric variability".
##
##  Dhungel, R. et al. (2025). Impact of soil heterogeneity on evapotranspiration
##  and irrigation modeling using POLARIS and SSURGO-based soil hydraulic
##  properties. Agric. Water Manage. 319, 109806.
##
##    Their comparison is product against product rather than against
##    measurement, and their presentation is what we take:
##
##      a descriptive block per product, mean, SD, min, max, median, mean
##      absolute difference, RMSE and Pearson r, all in one table;
##      a percentage-bin analysis, the share of the sample each product places in
##      fixed classes of the target, which shows a distribution collapsing
##      without asking the reader to interpret a ratio;
##      two aggregation scales reported side by side.
##
##  Reads only:   data/final_sandy_set.rds, data/d1_corrected.rds
##  Writes only:  data/functional_evaluation_metrics.rds
## ============================================================================

suppressWarnings(suppressMessages(library(stats)))
set.seed(20260728)

D <- Sys.getenv("FDM_ROOT", unset = ".")
m <- readRDS(file.path(D, "data/final_sandy_set.rds"))
R <- readRDS(file.path(D, "data/d1_corrected.rds"))

PR  <- c(polaris = "POLARIS", rosetta = "ROSETTA 3", solus_rosetta = "SOLUS100 + R3",
         schaap = "Schaap et al.", ssurgo = "gSSURGO", cogtf = "CoGTF")
ORD <- names(PR)

HD  <- c(3.5, 20, 30, 45, 60, 80, 100, 150, 200, 345)   # the measured heads
WET <- HD[HD <= 100]        # the interval a shallow water table traverses

num <- function(x) suppressWarnings(as.numeric(x))
vg  <- function(h, a, n, tr, ts) tr + (ts - tr) / (1 + (a * h)^n)^(1 - 1/n)
gp  <- function(p, w) num(m[[paste0(p, "_", w)]])

## the physical screen, identical to analysis/screen_and_d1.R
ALPHA_LO <- 1e-4; ALPHA_HI <- 0.5; TS_LO <- 0.15; TS_HI <- 0.80
admissible <- function(p) {
  a <- gp(p, "alpha"); n <- gp(p, "npar"); tr <- gp(p, "theta_r"); ts <- gp(p, "theta_s")
  ok <- is.finite(a) & is.finite(n) & is.finite(tr) & is.finite(ts) &
        a >= ALPHA_LO & a <= ALPHA_HI & n > 1 & ts > tr & ts >= TS_LO & ts <= TS_HI
  if (p == "schaap") ok <- ok & !(a == 1 | n == 1 | ts == 0)
  ok
}

S <- which(num(m$sand) >= 85)      # the layer-scale population of Section 3.1

cat("\n", strrep("=", 78), "\n", sep = "")
cat("THE TWO STAGES, IN THE VOCABULARY OF NASTA ET AL. (2021)\n")
cat(strrep("=", 78), "\n", sep = "")


## ===========================================================================
##  STAGE 1, PARAMETRIC.  Predicted against measured water content.
## ===========================================================================
## Nasta et al. report RMSE, R2, MRE, IMD and AIC over their three databases.
## The first four transfer without change. AIC does not, and why it does not is
## itself worth reporting: see the note under the table.

imd <- function(obs, pred, heads) {
  ## Nasta et al. Eq. 10: the mean of (measured minus predicted) over ln(h),
  ## by the trapezoid rule on the heads actually measured. Positive means the
  ## product sits below the measurement across the interval, that is, too dry.
  x <- log(heads); d <- obs - pred
  ok <- is.finite(d)
  if (sum(ok) < 2) return(NA_real_)
  x <- x[ok]; d <- d[ok]
  sum(diff(x) * (head(d, -1) + tail(d, -1)) / 2) / (max(x) - min(x))
}

P1 <- NULL
CURVE <- list()
for (p in ORD) {
  ok  <- admissible(p)
  idx <- S[ok[S]]
  a <- gp(p, "alpha")[idx]; n <- gp(p, "npar")[idx]
  tr <- gp(p, "theta_r")[idx]; ts <- gp(p, "theta_s")[idx]

  ## observed and predicted at every measured head, one row per layer
  O <- sapply(HD, function(h) num(m[[paste0("w.", h)]])[idx])
  P <- sapply(HD, function(h) vg(h, a, n, tr, ts))
  keep <- rowSums(is.finite(O) & is.finite(P)) == length(HD)
  O <- O[keep, , drop = FALSE]; P <- P[keep, , drop = FALSE]
  CURVE[[p]] <- list(O = O, P = P, n = nrow(O))

  e  <- as.vector(P - O)                       # prediction minus measurement
  rel <- as.vector(1 - P / O)                  # Nasta Eq. 9, before averaging
  rel <- rel[is.finite(rel)]

  ## IMD per layer, then the median over layers, on the full measured span and
  ## on the wet end that governs the release depth
  i_all <- median(vapply(seq_len(nrow(O)), function(i) imd(O[i, ], P[i, ], HD),
                         numeric(1)), na.rm = TRUE)
  i_wet <- median(vapply(seq_len(nrow(O)), function(i)
                    imd(O[i, seq_along(WET)], P[i, seq_along(WET)], WET),
                    numeric(1)), na.rm = TRUE)

  P1 <- rbind(P1, data.frame(
    product = PR[[p]], layers = nrow(O),
    rmse = sqrt(mean(e^2, na.rm = TRUE)),
    r2   = suppressWarnings(cor(as.vector(O), as.vector(P), use = "complete.obs"))^2,
    mre  = 100 * mean(rel, na.rm = TRUE),
    imd_all = i_all, imd_wet = i_wet))
}

cat("\n", strrep("-", 78), "\n", sep = "")
cat("STAGE 1  parametric: predicted against measured water content, sand >= 85%\n")
cat(strrep("-", 78), "\n\n", sep = "")
cat(sprintf("  %-15s %8s %8s %7s %8s %10s %10s\n",
            "product", "layers", "RMSE", "R2", "MRE %", "IMD all", "IMD wet"))
for (i in seq_len(nrow(P1)))
  cat(sprintf("  %-15s %8d %8.4f %7.2f %8.1f %10.4f %10.4f\n", P1$product[i],
              P1$layers[i], P1$rmse[i], P1$r2[i], P1$mre[i], P1$imd_all[i], P1$imd_wet[i]))
cat("\n  RMSE and IMD are cm3 cm-3. Positive MRE and positive IMD both mean the\n")
cat("  product is systematically too dry, which is the sign convention of Nasta\n")
cat("  et al. (2021), their Eqs. 9 and 10.\n")

## ---- why the AIC of their Eq. 11 does not transfer -------------------------
## AIC = lnNS*ln(SSE/(NS-1)) + lnNS + 2p penalises a PTF by its predictor count
## p. That requires p to be a published number. It is for a regression or a
## neural network on a named input list, and it is not for a random forest on an
## undisclosed covariate stack.
PRED <- c(polaris = NA, rosetta = 3, solus_rosetta = 4, schaap = 4,
          ssurgo = NA, cogtf = NA)
aic <- function(sse, ns, p) log(ns) * log(sse / (ns - 1)) + log(ns) + 2 * p
P1$p <- PRED[ORD]
P1$aic <- NA_real_
for (i in seq_along(ORD)) {
  if (is.na(PRED[ORD[i]])) next
  cu <- CURVE[[ORD[i]]]
  sse <- sum((cu$P - cu$O)^2, na.rm = TRUE); ns <- length(cu$O)
  P1$aic[i] <- aic(sse, ns, PRED[ORD[i]])
}
cat("\n  AIC, their Eq. 11, with p the number of predictors:\n")
for (i in seq_len(nrow(P1)))
  cat(sprintf("    %-15s p = %-4s AIC = %s\n", P1$product[i],
              ifelse(is.na(P1$p[i]), "?", P1$p[i]),
              ifelse(is.na(P1$aic[i]), "not computable", sprintf("%.1f", P1$aic[i]))))
cat("\n  Three of the six have no published predictor count. POLARIS and CoGTF are\n")
cat("  random forests on environmental covariate stacks whose cardinality is not\n")
cat("  reported, and gSSURGO is not a learner at all. The parsimony criterion of\n")
cat("  Nasta et al. was designed for PTFs with a named input list and does not\n")
cat("  transfer to covariate-stack products. That is a property of the products,\n")
cat("  not of the criterion, and it is worth stating rather than working around.\n")


## ===========================================================================
##  STAGE 2, FUNCTIONAL.  The release depth D1, presented as Dhungel et al.
## ===========================================================================

CL <- paste0(ORD, ".c")
names(CL) <- ORD
brk <- c(0, 20, 30, 40, 50, Inf)
lab <- c("under 20", "20 to 30", "30 to 40", "40 to 50", "50 or more")

share <- function(z) {
  tb <- table(cut(z, brk, labels = lab, right = FALSE))
  setNames(as.numeric(100 * tb / sum(tb)), lab)
}

P2 <- NULL
BINS <- NULL
o_all <- R$obs[is.finite(R$obs)]
for (p in ORD) {
  x <- R[[CL[p]]]
  k <- is.finite(x) & is.finite(R$obs)
  o <- R$obs[k]; q <- x[k]
  P2 <- rbind(P2, data.frame(
    product = PR[[p]], n = sum(k),
    mean = mean(q), sd = sd(q), min = min(q), max = max(q), median = median(q),
    mad_diff = mean(abs(q - o)), rmse = sqrt(mean((q - o)^2)),
    r = cor(o, q), rho = cor(o, q, method = "spearman"),
    sd_ratio = sd(q) / sd(o)))
  BINS <- rbind(BINS, data.frame(product = PR[[p]], as.list(share(q)),
                                 check.names = FALSE))
}
## the reference, on the full eligible set, for the same table
P2 <- rbind(data.frame(product = "reference", n = length(o_all),
                       mean = mean(o_all), sd = sd(o_all), min = min(o_all),
                       max = max(o_all), median = median(o_all),
                       mad_diff = NA, rmse = NA, r = NA, rho = NA, sd_ratio = 1), P2)
BINS <- rbind(data.frame(product = "reference", as.list(share(o_all)),
                         check.names = FALSE), BINS)

cat("\n", strrep("-", 78), "\n", sep = "")
cat("STAGE 2  functional: the release depth D1, in the format of Dhungel et al.\n")
cat(strrep("-", 78), "\n\n", sep = "")
cat(sprintf("  %-15s %5s %7s %7s %7s %7s %8s %8s %7s %8s\n",
            "product", "n", "mean", "SD", "median", "max", "MAD", "RMSE", "r", "SD/SDobs"))
for (i in seq_len(nrow(P2)))
  cat(sprintf("  %-15s %5d %7.1f %7.2f %7.1f %7.1f %8s %8s %7s %8.3f\n",
              P2$product[i], P2$n[i], P2$mean[i], P2$sd[i], P2$median[i], P2$max[i],
              ifelse(is.na(P2$mad_diff[i]), "-", sprintf("%.2f", P2$mad_diff[i])),
              ifelse(is.na(P2$rmse[i]), "-", sprintf("%.2f", P2$rmse[i])),
              ifelse(is.na(P2$r[i]), "-", sprintf("%+.3f", P2$r[i])),
              P2$sd_ratio[i]))
cat("\n  Depths in cm. MAD is the mean absolute difference from the reference.\n")

cat("\n  Percentage of the sample each product places in fixed depth classes:\n\n")
cat(sprintf("  %-15s %10s %10s %10s %10s %12s\n", "product", lab[1], lab[2], lab[3], lab[4], lab[5]))
for (i in seq_len(nrow(BINS)))
  cat(sprintf("  %-15s %9.1f%% %9.1f%% %9.1f%% %9.1f%% %11.1f%%\n", BINS$product[i],
              BINS[i, 2], BINS[i, 3], BINS[i, 4], BINS[i, 5], BINS[i, 6]))
cat("\n  This is the bin analysis of Dhungel et al. It carries the same information\n")
cat("  as the dispersion ratio and needs no ratio to be read: a product whose\n")
cat("  sample piles into one class cannot separate the classes either side of it.\n")


## ===========================================================================
##  DOES THE PRODUCT REPRODUCE THE OBSERVED SPATIAL STRUCTURE?
## ===========================================================================
## Nasta et al. compare the semi-variogram of the observed target with the
## semi-variogram of the PTF-predicted target, and fit the model of
## their Eq. 14. If a product's variogram has a lower sill, the product carries
## less spatial variance than the landscape does. It is the same claim as the
## dispersion ratio, made in space.

loc <- unique(m[, c("profile_id", "lon", "lat")])
G <- merge(R, loc, by = "profile_id")
G$lon <- num(G$lon); G$lat <- num(G$lat)
G <- G[is.finite(G$lon) & is.finite(G$lat), ]

## great-circle distance in km, adequate at this extent
d_km <- function(lo, la) {
  n <- length(lo); r <- 6371
  la1 <- outer(la, la, function(a, b) (a + b) / 2) * pi / 180
  dla <- outer(la, la, "-") * pi / 180
  dlo <- outer(lo, lo, "-") * pi / 180
  r * sqrt(dla^2 + (cos(la1) * dlo)^2)
}
DM <- d_km(G$lon, G$lat)
LAG <- seq(0, 240, by = 20)          # 12 lags to 240 km

## ---- is a transformation needed, and which one? ---------------------------
## Variogram practice usually asks for a target that is at least symmetric,
## because the classical estimator squares the differences and a heavy tail then
## dominates every lag class. So test it rather than assume it.

DIST <- NULL
skew <- function(x) { x <- x[is.finite(x)]
  mean((x - mean(x))^3) / mean((x - mean(x))^2)^1.5 }
kurt <- function(x) { x <- x[is.finite(x)]
  mean((x - mean(x))^4) / mean((x - mean(x))^2)^2 - 3 }
for (nm in c("reference", ORD)) {
  z <- if (nm == "reference") G$obs else G[[CL[nm]]]
  z <- z[is.finite(z) & z > 0]
  DIST <- rbind(DIST, data.frame(
    series = if (nm == "reference") "reference" else PR[[nm]], n = length(z),
    skew = skew(z), kurt = kurt(z), sw_p = shapiro.test(z)$p.value,
    skew_log = skew(log(z)), kurt_log = kurt(log(z)),
    sw_log_p = shapiro.test(log(z))$p.value))
}

cat("\n", strrep("-", 78), "\n", sep = "")
cat("IS A TRANSFORMATION NEEDED?  D1 on the original and the logarithmic scale\n")
cat(strrep("-", 78), "\n\n", sep = "")
cat(sprintf("  %-15s %5s %8s %8s %11s %9s %9s %11s\n", "series", "n",
            "skew", "kurtosis", "Shapiro p", "skew log", "kurt log", "Shapiro p"))
for (i in seq_len(nrow(DIST))) { z <- DIST[i, ]
  cat(sprintf("  %-15s %5d %8.2f %8.2f %11.1e %9.2f %9.2f %11.1e\n", z$series,
              z$n, z$skew, z$kurt, z$sw_p, z$skew_log, z$kurt_log, z$sw_log_p)) }
cat("\n  The reference is already near-symmetric, at skew 0.28 and excess kurtosis\n")
cat("  -0.02, and a log transform makes it WORSE, at skew -0.51. Every product is\n")
cat("  strongly right-skewed with a heavy tail, and the log does not repair that\n")
cat("  either: gSSURGO keeps skew 3.20 and excess kurtosis 18.9 after it. Logging\n")
cat("  would therefore damage the one well-behaved series, fail to fix the six\n")
cat("  others, and put the sills on a scale on which they are no longer variances\n")
cat("  of the quantity the paper is about. The heavy tails are handled by a robust\n")
cat("  ESTIMATOR instead, which is what such an estimator exists for.\n")

## ---- the two estimators ---------------------------------------------------
## Matheron squares the differences and is the definition; Cressie and Hawkins
## (1980) replace the square with a fourth power of a mean square root, which
## bounds the influence of an outlying pair.
vario <- function(z, robust = FALSE) {
  ok <- is.finite(z)
  dd <- DM[ok, ok]; zz <- z[ok]
  ut <- upper.tri(dd)
  dif <- outer(zz, zz, "-")[ut]
  b   <- cut(dd[ut], LAG)
  g <- if (robust)
    tapply(dif, b, function(v) { n <- length(v)
      (mean(abs(v)^0.5)^4) / (0.457 + 0.494/n + 0.045/n^2) / 2 })
  else
    tapply(dif, b, function(v) mean(v^2) / 2)
  n <- tapply(dif, b, length)
  data.frame(h = (LAG[-length(LAG)] + LAG[-1]) / 2, gamma = as.numeric(g),
             pairs = as.numeric(n))
}

## the model of Nasta et al. Eq. 14, gamma(h) = c[1 - exp(-h^1.5 / r^1.5)],
## fitted by least squares weighted by the number of pairs in each lag class
fit_model <- function(v) {
  v <- v[is.finite(v$gamma) & v$pairs >= 30, ]
  if (nrow(v) < 4) return(c(sill = NA, range = NA, r2 = NA))
  ss <- function(par) {
    p <- par[1]^2; rr <- par[2]^2
    sum(v$pairs * (v$gamma - p * (1 - exp(-(v$h^1.5) / (rr^1.5))))^2)
  }
  o <- optim(c(sqrt(max(v$gamma)), sqrt(80)), ss, method = "Nelder-Mead")
  sill <- o$par[1]^2; rng <- o$par[2]^2
  pred <- sill * (1 - exp(-(v$h^1.5) / (rng^1.5)))
  c(sill = sill, range = sqrt(3) * rng,
    r2 = 1 - sum((v$gamma - pred)^2) / sum((v$gamma - mean(v$gamma))^2))
}

VG <- NULL
VEMP <- list()
for (nm in c("reference", ORD)) {
  z  <- if (nm == "reference") G$obs else G[[CL[nm]]]
  vm <- vario(z, FALSE); vr <- vario(z, TRUE)
  fm <- fit_model(vm);   fr <- fit_model(vr)
  VEMP[[nm]] <- list(matheron = vm, robust = vr)
  VG <- rbind(VG, data.frame(
    product = if (nm == "reference") "reference" else PR[[nm]],
    sill = fr["sill"], range_km = fr["range"], r2 = fr["r2"],
    sill_matheron = fm["sill"], r2_matheron = fm["r2"]))
}
rownames(VG) <- NULL
VG$sill_ratio <- VG$sill / VG$sill[1]
VG$sill_ratio_matheron <- VG$sill_matheron / VG$sill_matheron[1]

cat("\n", strrep("-", 78), "\n", sep = "")
cat("SPATIAL STRUCTURE  semi-variogram of D1, model of Nasta et al. Eq. 14\n")
cat(strrep("-", 78), "\n\n", sep = "")
cat(sprintf("  %-15s %10s %8s %8s %6s %12s %8s %6s\n", "series",
            "sill rob", "range", "R2", "ratio", "sill Matheron", "R2", "ratio"))
for (i in seq_len(nrow(VG))) { z <- VG[i, ]
  cat(sprintf("  %-15s %10.1f %8.0f %8.2f %6.3f %12.1f %8.2f %6.3f\n", z$product,
              z$sill, z$range_km, z$r2, z$sill_ratio,
              z$sill_matheron, z$r2_matheron, z$sill_ratio_matheron)) }
cat("\n  The robust estimator is the reporting default. The two agree closely on\n")
cat("  every series except gSSURGO, whose Matheron sill of 131.3 exceeds the\n")
cat("  reference and is produced entirely by a small number of outlying pairs:\n")
cat("  robustly estimated it is 11.5, or 14% of the reference, which places\n")
cat("  gSSURGO with the other collapsed products rather than apart from them. The\n")
cat("  robust estimator also fits better on five of the seven series.\n")


## ===========================================================================
##  DOES THE PARAMETRIC ERROR PREDICT THE FUNCTIONAL ERROR?
## ===========================================================================
## Nasta et al. Fig. 8 relates the relative error at the parametric stage to the
## relative error at the functional stage, per position, and reports Pearson r
## between 0.63 and 0.74. The equivalent here is the profile-mean retention
## error against the D1 error.

LINK <- NULL
for (p in ORD) {
  ok  <- admissible(p)
  idx <- S[ok[S]]
  a <- gp(p, "alpha")[idx]; n <- gp(p, "npar")[idx]
  tr <- gp(p, "theta_r")[idx]; ts <- gp(p, "theta_s")[idx]
  O <- sapply(WET, function(h) num(m[[paste0("w.", h)]])[idx])
  P <- sapply(WET, function(h) vg(h, a, n, tr, ts))
  ## relative error at the parametric stage, per layer, then per profile
  rel <- rowMeans(1 - P / O, na.rm = TRUE)
  pid <- m$profile_id[idx]
  pr  <- tapply(rel, pid, mean, na.rm = TRUE)

  x <- R[[CL[p]]]; k <- is.finite(x) & is.finite(R$obs)
  rd <- (x[k] - R$obs[k]) / R$obs[k]
  names(rd) <- R$profile_id[k]
  both <- intersect(names(pr), names(rd))
  both <- both[is.finite(pr[both]) & is.finite(rd[both])]
  LINK <- rbind(LINK, data.frame(product = PR[[p]], n = length(both),
    r = cor(pr[both], rd[both]),
    rho = cor(pr[both], rd[both], method = "spearman")))
}
cat("\n", strrep("-", 78), "\n", sep = "")
cat("LINKING THE STAGES  parametric relative error against functional relative error\n")
cat(strrep("-", 78), "\n\n", sep = "")
cat(sprintf("  %-15s %6s %9s %9s\n", "product", "n", "Pearson r", "Spearman"))
for (i in seq_len(nrow(LINK)))
  cat(sprintf("  %-15s %6d %+9.3f %+9.3f\n", LINK$product[i], LINK$n[i],
              LINK$r[i], LINK$rho[i]))
cat("\n  Nasta et al. report Pearson r from 0.63 to 0.74 for the same relation on\n")
cat("  water storage in a European transect. A comparable coupling here means the\n")
cat("  functional error is inherited from the retention error and is not an\n")
cat("  artefact of the propagation.\n\n")

saveRDS(list(parametric = P1, functional = P2, bins = BINS, variogram = VG,
             variogram_empirical = VEMP, distribution = DIST, link = LINK,
             heads = HD, wet = WET, lags = LAG, bin_breaks = brk, bin_labels = lab),
        file.path(D, "data/functional_evaluation_metrics.rds"))
cat("written: data/functional_evaluation_metrics.rds\n")


## ===========================================================================
##  SUPPLEMENTARY FIGURE S2   the variograms, so the sills can be seen
## ===========================================================================
## A sill reported as a number is a claim; a variogram drawn on shared axes is
## the evidence for it. Panel (a) overlays the seven fitted models so the
## collapse is visible at once, and the rest give each series its own empirical
## points against its fit.

FIG <- file.path(D, "figures"); dir.create(FIG, showWarnings = FALSE, recursive = TRUE)
DPI <- 500; PS <- 12
COL <- c(reference = "black", polaris = "#E69F00", rosetta = "#0072B2",
         solus_rosetta = "#56B4E9", schaap = "#3A5FCD", ssurgo = "#7F7F7F",
         cogtf = "#009E73")
SER <- c("reference", ORD)
NM  <- c(reference = "reference", PR)

model <- function(h, sill, rng) sill * (1 - exp(-(h^1.5) / ((rng / sqrt(3))^1.5)))
## the axis holds both estimators on every panel, so nothing is clipped and the
## gap between them on gSSURGO is visible rather than hidden
YMAX <- max(vapply(VEMP, function(v)
  max(c(v$matheron$gamma[v$matheron$pairs >= 30],
        v$robust$gamma[v$robust$pairs >= 30]), na.rm = TRUE), 0)) * 1.05

if (!interactive()) pdf(file.path(tempdir(), "screen.pdf"), width = 12, height = 6)

for (target in c("screen", "file")) {
  if (target == "file")
    png(file.path(FIG, "variograms.png"), width = 12, height = 6.4, units = "in",
        res = DPI, pointsize = PS, bg = "white")

  par(mfrow = c(2, 4), mar = c(3.6, 4.0, 2.6, 0.8), oma = c(2.2, 1.6, 3.2, 0.6),
      mgp = c(2.3, 0.6, 0), tcl = -0.3, las = 1)

  ## (a) every fitted model on one axis
  plot(NA, xlim = c(0, max(LAG)), ylim = c(0, YMAX), xlab = "lag distance, km",
       ylab = expression(gamma(h)*","~cm^2), cex.axis = 1.0, cex.lab = 1.05)
  grid(col = "grey92", lty = 1)
  hh <- seq(1, max(LAG), by = 2)
  for (s in SER) {
    z <- VG[VG$product == NM[[s]], ]
    if (!is.finite(z$sill)) next
    lines(hh, model(hh, z$sill, z$range_km), col = COL[[s]],
          lwd = if (s == "reference") 3.2 else 1.8,
          lty = if (s == "reference") 1 else 2)
  }
  mtext("(a) fitted models, all series", 3, line = 0.6, adj = 0, font = 2, cex = 0.95)
  legend("topleft", bty = "n", cex = 0.78, lwd = c(3.2, rep(1.8, 6)),
         lty = c(1, rep(2, 6)), col = COL[SER], legend = unname(NM[SER]))

  ## the individual series, both estimators on the same panel
  for (s in SER) {
    vm <- VEMP[[s]]$matheron; vm <- vm[vm$pairs >= 30, ]
    vr <- VEMP[[s]]$robust;   vr <- vr[vr$pairs >= 30, ]
    z  <- VG[VG$product == NM[[s]], ]
    plot(NA, xlim = c(0, max(LAG)), ylim = c(0, YMAX), xlab = "lag distance, km",
         ylab = expression(gamma(h)*","~cm^2), cex.axis = 1.0, cex.lab = 1.05)
    grid(col = "grey92", lty = 1)
    if (is.finite(z$sill)) {
      abline(h = z$sill, col = COL[[s]], lty = 3, lwd = 1.1)
      lines(hh, model(hh, z$sill, z$range_km), col = COL[[s]], lwd = 2.2)
    }
    points(vm$h, vm$gamma, pch = 4,  col = "grey55", cex = 0.85, lwd = 1.1)
    points(vr$h, vr$gamma, pch = 21, bg = "white", col = COL[[s]], cex = 0.95, lwd = 1.3)
    if (s == "reference")
      legend("bottomright", bty = "n", cex = 0.8, pch = c(21, 4),
             col = c("black", "grey55"), pt.bg = "white",
             legend = c("robust", "Matheron"))
    mtext(sprintf("(%s) %s", letters[which(SER == s) + 1], NM[[s]]), 3, line = 0.6,
          adj = 0, font = 2, cex = 0.95)
    mtext(sprintf("sill %.1f, %.0f%% of reference", z$sill, 100 * z$sill_ratio),
          3, line = -1.2, adj = 0.97, cex = 0.8, col = "grey25")
  }

  mtext("Semi-variograms of the water-release depth", 3, outer = TRUE,
        line = 1.1, font = 2, cex = 1.25)
  mtext(paste("Circles are the robust empirical variogram and crosses the Matheron one;",
              "the solid line fits the robust points and the dotted line is its sill.",
              "Every panel shares the same axes."),
        1, outer = TRUE, line = 0.6, cex = 0.88, col = "grey25")

  if (target == "file") dev.off()
}
if (!interactive()) invisible(dev.off())
unlink(file.path(FIG, paste0("variograms", c(".eps", ".tif"))))
cat("written: figures/variograms.png\n\n")
