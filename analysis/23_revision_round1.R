## Analyses requested in the first round of review at Hydrology (manuscript
## hydrology-4696923, decision of November 2026: major revision).
##
## Every number the response letters and the revised manuscript quote about
## these requests is computed here and stored in data/revision_round1.rds. The
## section letters follow the requests:
##
##   A  Editor 2, Reviewer 1.4   Bh horizons above the reference D1, and whether
##                               the per-profile E-to-Bh shortfall relates to the
##                               D1 and V(d) errors
##   B  Reviewer 1.3             monotonicity of the measured curves before
##                               interpolation, and a monotone-repaired reference
##   C  Reviewer 1.2             the evaluation without the 45 profiles in which
##                               the nearest-horizon rule acts above the reference D1
##   D  Reviewer 1.1             sandy upper 30 and 60 cm, and organic horizons
##   E  Reviewer 1.5             what the parameter screen does to spatial and
##                               textural representativeness, and looser bounds
##   F  Reviewer 1.6             reference variograms on each product's profiles
##   G  Reviewer 1.8             spatially clustered (block) bootstrap
##   H  Reviewer 1.9             kriging benchmark with larger exclusion radii and
##                               spatial-block cross-validation
##   I  Reviewer 1.10            representativeness of the 78 common profiles
##   J  Reviewer 1.11            rank-based and nonlinear texture controls
##   K  Editor 1                 sand-size distribution, through the only sand
##                               subfractions linked to these profiles (SOLUS100,
##                               predicted, not measured)
##
## Reads:   data/final_sandy_set.rds, data/d1_corrected.rds,
##          data/target_family.rds, data/release_threshold.rds,
##          data/out_of_sample_benchmarks.rds, data/spatial_structure.rds,
##          data/study_area.rds
## Writes:  data/revision_round1.rds

suppressWarnings(suppressMessages({ library(stats); library(splines) }))
set.seed(20260728)
D  <- Sys.getenv("FDM_ROOT", unset = ".")
source(file.path(D, "analysis/_shared.R"))
m  <- readRDS(file.path(D, "data/final_sandy_set.rds"))
R  <- readRDS(file.path(D, "data/d1_corrected.rds"))
TF <- readRDS(file.path(D, "data/target_family.rds"))
RT <- readRDS(file.path(D, "data/release_threshold.rds"))
OOS <- readRDS(file.path(D, "data/out_of_sample_benchmarks.rds"))
SS <- readRDS(file.path(D, "data/spatial_structure.rds"))
SA <- readRDS(file.path(D, "data/study_area.rds"))
num <- fdm_num
for (k in c("alpha","npar","theta_r","theta_s","hzn_top","hzn_bot","sand","clay","silt",
            "lon","lat")) m[[k]] <- num(m[[k]])

G  <- fdm_grid(150L); DG <- G$DG; HG <- G$HG; HD <- FDM_HD
W  <- as.matrix(m[, paste0("w.", HD)])
PR <- c(polaris = "POLARIS", rosetta = "ROSETTA 3", solus_rosetta = "SOLUS100 + R3",
        schaap = "Schaap et al.", ssurgo = "gSSURGO", cogtf = "CoGTF")
TEST <- c("polaris", "rosetta", "solus_rosetta", "schaap")
ADM <- lapply(setNames(names(PR), names(PR)), function(p) fdm_admissible(m, p))
gp  <- function(p, w) num(m[[paste0(p, "_", w)]])
OUT <- list()

tsd    <- function(v) { q <- quantile(v, c(.05, .95)); sd(v[v >= q[1] & v <= q[2]]) }
nse_db <- function(o, p) { p <- p - (mean(p) - mean(o)); 1 - sum((p - o)^2)/sum((o - mean(o))^2) }
sp     <- function(x, y) suppressWarnings(cor(x, y, method = "spearman"))
bootci <- function(x, y, B = 2000) { set.seed(20260728); n <- length(x)
  unname(quantile(replicate(B, { i <- sample.int(n, n, TRUE); sp(x[i], y[i]) }),
                  c(.025, .975), na.rm = TRUE)) }
score <- function(x, y, ci = TRUE) {
  ok <- is.finite(x) & is.finite(y); x <- x[ok]; y <- y[ok]
  c(n = length(x), err = median(y) - median(x), sdt = tsd(y)/tsd(x), rho = sp(x, y),
    lo = if (ci) bootci(x, y)[1] else NA, hi = if (ci) bootci(x, y)[2] else NA,
    nse = nse_db(x, y))
}
pscore <- function(lab, M) {
  cat(sprintf("\n  %s\n", lab))
  for (p in rownames(M)) { v <- M[p, ]
    cat(sprintf("    %-14s n %3.0f  median error %+5.1f  trimmed gamma %.2f  rho %+.2f (%+.2f, %+.2f)  dbNSE %+.2f\n",
        PR[[p]], v["n"], v["err"], v["sdt"], v["rho"], v["lo"], v["hi"], v["nse"])) }
}
table7_on <- function(obs, ids = R$profile_id, keep = rep(TRUE, length(ids))) {
  t(vapply(names(PR), function(p) {
    y <- R[[paste0(p, ".c")]][match(ids, R$profile_id)]
    score(obs[keep], y[keep]) }, numeric(7)))
}
BASE <- table7_on(R$obs)

## the reference D1 of a profile from a matrix of measured water contents
d1_ref <- function(q, Wm) {
  col <- fdm_column(m, q, HG); if (is.null(col)) return(NA_real_)
  rows <- col$rows
  fdm_dq(fdm_vd(Wm[rows, 1], fdm_raw_rows(Wm, rows, HG, HD), DG), 1, DG)
}
stopifnot(isTRUE(all.equal(unname(vapply(R$profile_id[1:25], d1_ref, 0, Wm = W)), R$obs[1:25])))

## per-profile descriptors used by several sections
bh_top <- tapply(ifelse(m$is_spodic %in% TRUE, m$hzn_top, NA), m$profile_id,
                 function(v) if (all(is.na(v))) NA_real_ else min(v, na.rm = TRUE))
psand  <- tapply(m$sand, m$profile_id, median, na.rm = TRUE)
pclay  <- tapply(m$clay, m$profile_id, median, na.rm = TRUE)
isO    <- grepl("^O", m$hzn_desgn) | grepl("^[0-9]*O", m$hzn_desgn)
hasO   <- tapply(isO, m$profile_id, any)
loc    <- unique(m[, c("profile_id", "lon", "lat")])
loc    <- loc[match(R$profile_id, loc$profile_id), ]
region <- ifelse(loc$lon < -83.5, "panhandle", "peninsula")

## ======================================================================== A
cat("=== A. Bh HORIZONS AND THE REFERENCE D1 ===\n\n")
bt <- unname(bh_top[R$profile_id])
A_cnt <- c(n = length(bt), with_bh = sum(is.finite(bt)),
           above_d1 = sum(is.finite(bt) & bt < R$obs),
           above60 = sum(is.finite(bt) & bt < 60), above90 = sum(is.finite(bt) & bt < 90),
           above120 = sum(is.finite(bt) & bt < 120))
cat(sprintf("  of %d eligible profiles, %d carry a described Bh; its top lies above the\n",
            A_cnt["n"], A_cnt["with_bh"]))
cat(sprintf("  reference D1 in %d, above 60 cm in %d, above 90 cm in %d, above 120 cm in %d\n",
            A_cnt["above_d1"], A_cnt["above60"], A_cnt["above90"], A_cnt["above120"]))
cat(sprintf("  median depth to the shallowest Bh %.0f cm (IQR %.0f to %.0f)\n",
            median(bt, na.rm = TRUE), quantile(bt, .25, na.rm = TRUE), quantile(bt, .75, na.rm = TRUE)))

## the per-profile shortfall, built exactly as in 10_verify_bh_vs_e.R
s <- m[which(m$sand >= 85), ]
s$hz <- ifelse(s$is_spodic, "Bh", ifelse(grepl("^E", s$hzn_desgn), "E", "other"))
HH <- c(30, 45, 60)
meas3 <- rowMeans(sapply(HH, function(h) s[[paste0("w.", h)]]))
short_for <- function(p) {
  g <- function(w) num(s[[paste0(p, "_", w)]])
  pred3 <- rowMeans(sapply(HH, function(h) fdm_vg(h, g("alpha"), g("npar"), g("theta_r"), g("theta_s"))))
  keep <- is.finite(pred3) & is.finite(meas3) & fdm_admissible(s, p)
  per <- function(hz, v) tapply(v[s$hz == hz & keep], s$profile_id[s$hz == hz & keep], median)
  pb <- per("Bh", pred3); pe <- per("E", pred3); mb <- per("Bh", meas3); me <- per("E", meas3)
  cm <- Reduce(intersect, list(names(pb), names(pe), names(mb), names(me)))
  data.frame(profile_id = cm, short = (pb[cm] - pe[cm]) - (mb[cm] - me[cm]))
}
VCOL <- c(D1 = "", V30 = "30", V60 = "60", V90 = "90", V120 = "120")
A_rel <- NULL
for (p in names(PR)) {
  x <- short_for(p)
  x$bh <- unname(bh_top[x$profile_id])
  x$obs <- R$obs[match(x$profile_id, R$profile_id)]
  x$err <- R[[paste0(p, ".c")]][match(x$profile_id, R$profile_id)] - x$obs
  for (g in c(30, 60, 90, 120)) {
    j <- match(x$profile_id, TF$profile_id)
    x[[paste0("ev", g)]] <- TF[[paste0(p, g)]][j] - TF[[paste0("obs", g)]][j]
  }
  for (sub in c("all", "bh_above_d1")) {
    k <- is.finite(x$short) & is.finite(x$err)
    if (sub == "bh_above_d1") k <- k & is.finite(x$bh) & x$bh < x$obs
    ct <- suppressWarnings(cor.test(x$short[k], x$err[k], method = "spearman", exact = FALSE))
    row <- data.frame(product = p, subset = sub, n = sum(k), rho_d1 = unname(ct$estimate),
                      p_d1 = ct$p.value)
    for (g in c(30, 60, 90, 120)) {
      kk <- is.finite(x$short) & is.finite(x[[paste0("ev", g)]])
      if (sub == "bh_above_d1") kk <- kk & is.finite(x$bh) & x$bh < g
      ct <- suppressWarnings(cor.test(x$short[kk], x[[paste0("ev", g)]][kk], method = "spearman", exact = FALSE))
      row[[paste0("n_v", g)]] <- sum(kk); row[[paste0("rho_v", g)]] <- unname(ct$estimate)
      row[[paste0("p_v", g)]] <- ct$p.value
    }
    A_rel <- rbind(A_rel, row)
  }
}
cat("\n  Spearman of the per-profile shortfall (predicted minus measured E-to-Bh rise)\n")
cat("  with the signed error in D1 and in V(d); the V(d) subset requires the Bh top above d\n\n")
for (i in seq_len(nrow(A_rel))) { z <- A_rel[i, ]
  cat(sprintf("    %-14s %-12s D1 n %3d rho %+.2f p %.3f | V30 %+.2f (n %d) V60 %+.2f (n %d) V90 %+.2f V120 %+.2f\n",
      PR[[z$product]], z$subset, z$n, z$rho_d1, z$p_d1, z$rho_v30, z$n_v30, z$rho_v60, z$n_v60,
      z$rho_v90, z$rho_v120)) }
OUT$A <- list(counts = A_cnt, bh_top = bt, relation = A_rel)

## ======================================================================== B
cat("\n\n=== B. MONOTONICITY OF THE MEASURED CURVES ===\n\n")
elig_layers <- which(m$profile_id %in% R$profile_id)
nonmono <- function(i, tol) { y <- W[i, ]; y <- y[is.finite(y)]
  length(y) >= 2 && any(diff(y) > tol) }
B_cnt <- c(layers = length(elig_layers),
           any = sum(vapply(elig_layers, nonmono, TRUE, tol = 0)),
           over001 = sum(vapply(elig_layers, nonmono, TRUE, tol = 0.01)),
           over002 = sum(vapply(elig_layers, nonmono, TRUE, tol = 0.02)))
B_rise <- vapply(elig_layers, function(i) { y <- W[i, ]; y <- y[is.finite(y)]
  if (length(y) < 2) 0 else max(c(0, diff(y))) }, 0)
prof_nm <- unique(m$profile_id[elig_layers][B_rise > 0])
cat(sprintf("  %d of %d layers of the eligible profiles rise somewhere with suction;\n",
            B_cnt["any"], B_cnt["layers"]))
cat(sprintf("  %d by more than 0.01 and %d by more than 0.02 cm3 cm-3; largest rise %.3f;\n",
            B_cnt["over001"], B_cnt["over002"], max(B_rise)))
cat(sprintf("  %d of %d profiles contain at least one such layer\n", length(prof_nm), nrow(R)))
## repair: the closest non-increasing sequence in least squares (pool adjacent violators)
Wmono <- W
for (i in elig_layers) { y <- W[i, ]; ok <- which(is.finite(y))
  if (length(ok) >= 2) Wmono[i, ok] <- -isoreg(-y[ok])$yf }
obs_mono <- unname(vapply(R$profile_id, d1_ref, 0, Wm = Wmono))
dd <- obs_mono - R$obs
cat(sprintf("  repaired reference D1 moves by a median of %.2f cm (largest %.1f cm, %d profiles move > 1 cm);\n",
            median(dd), max(abs(dd)), sum(abs(dd) > 1)))
cat(sprintf("  rank correlation with the reported reference %.4f\n", sp(obs_mono, R$obs)))
B_tab <- table7_on(obs_mono)
pscore("Table 7 against the monotone-repaired reference", B_tab)
OUT$B <- list(counts = B_cnt, max_rise = max(B_rise), profiles = length(prof_nm),
              shift = dd, rho_with_reported = sp(obs_mono, R$obs), table = B_tab)

## ======================================================================== C
cat("\n\n=== C. WITHOUT THE PROFILES WHERE THE NEAREST-HORIZON RULE ACTS ===\n\n")
gap_kind <- vapply(seq_len(nrow(R)), function(i) {
  q <- R$profile_id[i]; d <- R$obs[i]
  ix <- which(m$profile_id == q); ix <- ix[order(m$hzn_top[ix])]
  ix <- ix[is.finite(m$hzn_top[ix]) & is.finite(m$hzn_bot[ix]) & m$hzn_bot[ix] > m$hzn_top[ix]]
  z <- HG[HG < d]
  inside <- vapply(z, function(y) any(m$hzn_top[ix] <= y & m$hzn_bot[ix] > y), TRUE)
  if (all(inside)) return("none")
  if (min(m$hzn_top[ix]) > 0 && any(!inside & z < min(m$hzn_top[ix]))) return("top")
  if (any(!inside & z > max(m$hzn_bot[ix]))) return("bottom")
  "gap"
}, "")
C_cnt <- table(gap_kind)
print(C_cnt)
keepC <- gap_kind == "none"
C_tab <- table7_on(R$obs, keep = keepC)
pscore(sprintf("Table 7 on the %d profiles with no extrapolated cell above the reference D1", sum(keepC)), C_tab)
OUT$C <- list(counts = C_cnt, table = C_tab)

## ======================================================================== D
cat("\n\n=== D. SANDY UPPER PROFILE, AND ORGANIC HORIZONS ===\n\n")
upper_sandy <- function(depth) vapply(R$profile_id, function(q) {
  ix <- which(m$profile_id == q & is.finite(m$hzn_top) & m$hzn_top < depth & is.finite(m$sand))
  length(ix) > 0 && all(m$sand[ix] >= 85) }, TRUE)
u30 <- upper_sandy(30); u60 <- upper_sandy(60)
o_any <- unname(hasO[R$profile_id]) %in% TRUE
o_top <- vapply(R$profile_id, function(q) any(isO[m$profile_id == q] & m$hzn_top[m$profile_id == q] < 30), TRUE)
cat(sprintf("  upper 30 cm entirely >= 85%% sand: %d profiles; upper 60 cm: %d\n", sum(u30), sum(u60)))
cat(sprintf("  profiles with a described O horizon: %d (within 30 cm: %d)\n", sum(o_any), sum(o_top)))
D_tabs <- list(u30 = table7_on(R$obs, keep = u30), u60 = table7_on(R$obs, keep = u60),
               noO = table7_on(R$obs, keep = !o_any))
pscore("upper 30 cm sandy", D_tabs$u30); pscore("upper 60 cm sandy", D_tabs$u60)
pscore("no organic horizon", D_tabs$noO)
cat(sprintf("\n  reference median D1: all %.1f, with O horizon %.1f, without %.1f\n",
            median(R$obs), median(R$obs[o_any]), median(R$obs[!o_any])))
OUT$D <- list(n_u30 = sum(u30), n_u60 = sum(u60), n_O = sum(o_any), n_Otop = sum(o_top),
              tables = D_tabs, med_O = median(R$obs[o_any]), med_noO = median(R$obs[!o_any]))

## ======================================================================== E
cat("\n\n=== E. WHAT THE PARAMETER SCREEN DOES TO REPRESENTATIVENESS ===\n\n")
pre  <- as.matrix(SA$eligible[match(R$profile_id, SA$eligible$profile_id), paste0("pre_", names(PR))])
cov  <- as.matrix(SA$eligible[match(R$profile_id, SA$eligible$profile_id), paste0("cov_", names(PR))])
colnames(pre) <- colnames(cov) <- names(PR)
E_tab <- NULL
for (p in names(PR)) {
  kept <- cov[, p] %in% TRUE; lost <- pre[, p] %in% TRUE & !kept
  w <- function(v) if (sum(lost) >= 5) wilcox.test(v[kept], v[lost])$p.value else NA
  E_tab <- rbind(E_tab, data.frame(product = p, pre = sum(pre[, p]), kept = sum(kept), lost = sum(lost),
    obs_kept = median(R$obs[kept]), obs_lost = if (sum(lost)) median(R$obs[lost]) else NA, p_obs = w(R$obs),
    sand_kept = median(psand[R$profile_id][kept]), sand_lost = if (sum(lost)) median(psand[R$profile_id][lost]) else NA,
    p_sand = w(unname(psand[R$profile_id])),
    pan_kept = mean(region[kept] == "panhandle"), pan_lost = if (sum(lost)) mean(region[lost] == "panhandle") else NA,
    bh_kept = mean(is.finite(bt[kept])), bh_lost = if (sum(lost)) mean(is.finite(bt[lost])) else NA))
}
print(E_tab, digits = 3, row.names = FALSE)
## how the Schaap losses arise, layer by layer, on the eligible profiles
el <- m$profile_id %in% R$profile_id
a <- gp("schaap", "alpha"); n <- gp("schaap", "npar"); ts <- gp("schaap", "theta_s"); tr <- gp("schaap", "theta_r")
fin <- el & is.finite(a) & is.finite(n) & is.finite(ts) & is.finite(tr)
sent <- fin & (a == 1 | n == 1 | ts == 0)
E_schaap <- c(layers = sum(fin), sentinel = sum(sent), bound_only = sum(fin & !sent & !ADM$schaap))
cat(sprintf("\n  Schaap et al. on eligible profiles: %d finite layer sets, %d nodata sentinels, %d failing a bound and not a sentinel\n",
            E_schaap["layers"], E_schaap["sentinel"], E_schaap["bound_only"]))
## looser bounds: alpha up to 1, theta_s in [0.10, 0.90]
loose <- function(p) { A <- gp(p, "alpha"); N <- gp(p, "npar"); TR <- gp(p, "theta_r"); TS <- gp(p, "theta_s")
  ok <- is.finite(A) & is.finite(N) & is.finite(TR) & is.finite(TS) & A >= 1e-4 & A <= 1 & N > 1 &
        TS > TR & TS >= 0.10 & TS <= 0.90
  if (p == "schaap") ok <- ok & !(A == 1 | N == 1 | TS == 0)
  ok }
E_loose <- vapply(names(PR), function(p) c(strict = sum(el & ADM[[p]]), loose = sum(el & loose(p))), numeric(2))
print(E_loose)
OUT$E <- list(table = E_tab, schaap = E_schaap, loose = E_loose)

## ======================================================================== F
cat("\n\n=== F. THE REFERENCE VARIOGRAM ON EACH PRODUCT'S OWN PROFILES ===\n\n")
DM <- fdm_gcd(loc$lon, loc$lat, loc$lon, loc$lat)
sill_of <- function(p) sum(p[c(1, 2, if (length(p) == 5) 4)])
VG <- SS$variogram
ref_all <- sill_of(fdm_fit_variogram(fdm_vario(R$obs, DM))$fit$p)
stopifnot(abs(ref_all - VG$sill[1]) < 1e-6)
F_tab <- NULL
for (p in names(PR)) {
  z <- R$obs; z[!is.finite(R[[paste0(p, ".c")]])] <- NA
  f <- fdm_fit_variogram(fdm_vario(z, DM))$fit
  ps <- VG$sill[VG$series == PR[[p]] | (p == "solus_rosetta" & VG$series == "SOLUS100 + R3")]
  F_tab <- rbind(F_tab, data.frame(product = p, n = sum(is.finite(z)), ref_sill = sill_of(f$p),
    ref_nugget = f$p[1], prod_sill = ps, ratio_own = ps / sill_of(f$p), ratio_all = ps / ref_all))
}
print(F_tab, digits = 3, row.names = FALSE)
OUT$F <- F_tab

## ======================================================================== G
cat("\n\n=== G. SPATIALLY CLUSTERED BOOTSTRAP ===\n\n")
G_tab <- NULL
for (cell in c(0.25, 0.5)) {
  blk <- paste(floor(loc$lon / cell), floor(loc$lat / cell))
  for (p in names(PR)) {
    y <- R[[paste0(p, ".c")]]; ok <- is.finite(R$obs) & is.finite(y)
    b <- blk[ok]; x <- R$obs[ok]; yy <- y[ok]; ub <- unique(b); idx <- split(seq_along(b), b)
    set.seed(20260728)
    BS <- t(replicate(2000, { i <- unlist(idx[sample(ub, length(ub), TRUE)], use.names = FALSE)
      c(rho = sp(x[i], yy[i]), sdt = tsd(yy[i]) / tsd(x[i]), nse = nse_db(x[i], yy[i]),
        err = median(yy[i]) - median(x[i])) }))
    q <- apply(BS, 2, quantile, c(.025, .975), na.rm = TRUE)
    G_tab <- rbind(G_tab, data.frame(cell = cell, product = p, blocks = length(ub),
      rho_lo = q[1, "rho"], rho_hi = q[2, "rho"], sdt_lo = q[1, "sdt"], sdt_hi = q[2, "sdt"],
      nse_lo = q[1, "nse"], nse_hi = q[2, "nse"], err_lo = q[1, "err"], err_hi = q[2, "err"]))
  }
}
print(G_tab, digits = 2, row.names = FALSE)
OUT$G <- G_tab

## ======================================================================== H
cat("\n\n=== H. KRIGING BENCHMARK: LARGER EXCLUSION RADII AND SPATIAL-BLOCK CV ===\n\n")
P <- data.frame(profile_id = R$profile_id, obs = R$obs, lon = loc$lon, lat = loc$lat)
P <- P[order(P$profile_id), ]
DMp <- fdm_gcd(P$lon, P$lat, P$lon, P$lat)
krige_cv <- function(fold, rex) {
  out <- matrix(NA_real_, nrow(P), length(rex))
  for (f in sort(unique(fold))) {
    tr <- which(fold != f); te <- which(fold == f)
    z <- P$obs; z[-tr] <- NA
    pp <- fdm_fit_variogram(fdm_vario(z, DMp))$fit$p
    for (i in te) for (j in seq_along(rex)) {
      use <- tr[DMp[i, tr] > rex[j]]
      out[i, j] <- fdm_krige_point(P$obs[use], DMp[use, use, drop = FALSE], DMp[i, use], pp)[["pred"]]
    }
  }
  out
}
REX <- c(1, 17, 25, 50)
fold_comp <- fdm_folds(fdm_component(m, P$profile_id), 10L)
K1 <- krige_cv(fold_comp, REX)
stopifnot(abs(sp(P$obs, K1[, 1]) - OOS$map["km1", "rho"]) < 1e-12)
H_tab <- t(vapply(seq_along(REX), function(j) score(P$obs, K1[, j]), numeric(7)))
rownames(H_tab) <- paste0("component folds, ", REX, " km")
## spatial blocks: 0.5 degree cells dealt into ten folds
for (cell in c(0.5, 1.0)) {
  blk <- paste(floor(P$lon / cell), floor(P$lat / cell))
  set.seed(20260728); ub <- unique(blk)
  fb <- setNames(sample(rep_len(1:10, length(ub))), ub)[blk]
  Kb <- krige_cv(unname(fb), 1)
  H_tab <- rbind(H_tab, score(P$obs, Kb[, 1]))
  rownames(H_tab)[nrow(H_tab)] <- sprintf("%.1f degree blocks, 1 km", cell)
}
for (i in seq_len(nrow(H_tab))) { v <- H_tab[i, ]
  cat(sprintf("  %-28s rho %+.2f (%+.2f, %+.2f)  trimmed gamma %.2f  dbNSE %+.2f\n",
      rownames(H_tab)[i], v["rho"], v["lo"], v["hi"], v["sdt"], v["nse"])) }
OUT$H <- H_tab

## ======================================================================== I
cat("\n\n=== I. THE 78 PROFILES COMMON TO ALL SIX ===\n\n")
common <- Reduce(`&`, lapply(names(PR), function(p) is.finite(R[[paste0(p, ".c")]])))
desc <- data.frame(obs = R$obs, sand = unname(psand[R$profile_id]), clay = unname(pclay[R$profile_id]),
                   lat = loc$lat, lon = loc$lon,
                   maxdep = TF$maxdep[match(R$profile_id, TF$profile_id)])
I_tab <- t(vapply(names(desc), function(v) {
  a <- desc[[v]][common]; b <- desc[[v]]
  c(med_common = median(a, na.rm = TRUE), med_all = median(b, na.rm = TRUE),
    iqr_common = IQR(a, na.rm = TRUE), iqr_all = IQR(b, na.rm = TRUE),
    ks_p = suppressWarnings(ks.test(a, desc[[v]][!common])$p.value)) }, numeric(5)))
print(round(I_tab, 3))
I_share <- c(bh_common = mean(is.finite(bt[common])), bh_all = mean(is.finite(bt)),
             pan_common = mean(region[common] == "panhandle"), pan_all = mean(region == "panhandle"))
print(round(I_share, 3))
OUT$I <- list(n = sum(common), table = I_tab, shares = I_share)

## ======================================================================== J
cat("\n\n=== J. TEXTURE CONTROL: LINEAR, RANK-BASED AND NONLINEAR ===\n\n")
d5 <- RT$Dq[["5"]]; d5$profile_id <- RT$ids
J_tab <- NULL
targets <- list(D1 = function(p) list(x = TF$obs, y = TF[[paste0(p, ".c")]], id = TF$profile_id),
                V120 = function(p) list(x = TF$obs120, y = TF[[paste0(p, "120")]], id = TF$profile_id),
                D5 = function(p) list(x = d5$obs, y = d5[[p]], id = d5$profile_id))
for (tg in names(targets)) for (p in names(PR)) {
  z <- targets[[tg]](p)
  j <- match(z$id, TF$profile_id)
  d <- data.frame(x = z$x, y = z$y, s = TF$sand120[j], c = TF$clay120[j], h = TF$maxdep[j])
  d <- d[complete.cases(d), ]
  lin <- cor(resid(lm(x ~ s + c + h, d)), resid(lm(y ~ s + c + h, d)))
  rk  <- with(lapply(d, rank), cor(resid(lm(x ~ s + c + h)), resid(lm(y ~ s + c + h))))
  nl  <- sp(resid(lm(x ~ ns(s, 3) + ns(c, 3) + ns(h, 3), d)), resid(lm(y ~ ns(s, 3) + ns(c, 3) + ns(h, 3), d)))
  set.seed(20260728)
  bs <- replicate(1000, { i <- sample.int(nrow(d), nrow(d), TRUE); dd <- d[i, ]
    sp(resid(lm(x ~ ns(s, 3) + ns(c, 3) + ns(h, 3), dd)), resid(lm(y ~ ns(s, 3) + ns(c, 3) + ns(h, 3), dd))) })
  J_tab <- rbind(J_tab, data.frame(target = tg, product = p, n = nrow(d), raw_rho = sp(d$x, d$y),
    raw_r = cor(d$x, d$y), partial_linear = lin, partial_rank = rk, partial_spline_rho = nl,
    spline_lo = quantile(bs, .025), spline_hi = quantile(bs, .975),
    r2_lin = summary(lm(x ~ s + c + h, d))$r.squared,
    r2_spline = summary(lm(x ~ ns(s, 3) + ns(c, 3) + ns(h, 3), d))$r.squared))
}
print(J_tab, digits = 2, row.names = FALSE)
OUT$J <- J_tab

## ======================================================================== K
cat("\n\n=== K. SAND-SIZE DISTRIBUTION THROUGH THE SOLUS100 SUBFRACTIONS ===\n\n")
## The GSHP Florida block carries total sand, silt and clay only. The one set of
## sand subfractions attached to these profiles is SOLUS100's, which is
## predicted at 100 m and not measured; it is used here as a proxy and said so.
fine <- num(m$solus_sandfine) + num(m$solus_sandvf)
coarse <- num(m$solus_sandvc) + num(m$solus_sandco)
tot <- num(m$solus_sandtotal)
m$fine_share <- ifelse(is.finite(tot) & tot > 0, 100 * fine / tot, NA)
m$coarse_share <- ifelse(is.finite(tot) & tot > 0, 100 * coarse / tot, NA)
upper <- function(v) vapply(R$profile_id, function(q) {
  ix <- which(m$profile_id == q & is.finite(m$hzn_top) & m$hzn_top < 60)
  w <- pmin(m$hzn_bot[ix], 60) - m$hzn_top[ix]; ok <- is.finite(v[ix]) & w > 0
  if (!any(ok)) NA_real_ else sum(v[ix][ok] * w[ok]) / sum(w[ok]) }, 0)
fs60 <- upper(m$fine_share); cs60 <- upper(m$coarse_share)
j <- match(R$profile_id, TF$profile_id)
dk <- data.frame(profile_id = R$profile_id, obs = R$obs, fs = fs60, cs = cs60, s = TF$sand120[j],
                 c = TF$clay120[j], h = TF$maxdep[j], lon = loc$lon, lat = loc$lat)
dk <- dk[complete.cases(dk), ]
set.seed(20260728)
bk <- replicate(2000, { i <- sample.int(nrow(dk), nrow(dk), TRUE); sp(dk$obs[i], dk$fs[i]) })
K_res <- c(n = nrow(dk), rho_fine = sp(dk$obs, dk$fs), rho_fine_lo = unname(quantile(bk, .025)),
           rho_fine_hi = unname(quantile(bk, .975)), rho_coarse = sp(dk$obs, dk$cs),
           partial_fine = sp(resid(lm(obs ~ s + c + h, dk)), resid(lm(fs ~ s + c + h, dk))),
           partial_fine_xy = sp(resid(lm(obs ~ s + c + h + lon + lat, dk)), resid(lm(fs ~ s + c + h + lon + lat, dk))),
           med_fine = median(dk$fs), iqr_fine_lo = unname(quantile(dk$fs, .25)),
           iqr_fine_hi = unname(quantile(dk$fs, .75)),
           slope_fs = unname(coef(lm(obs ~ s + c + h + fs, dk))["fs"]))
## out of fold, by mapped component and by spatial blocks
oof <- function(fold) { p0 <- p1 <- rep(NA_real_, nrow(dk))
  for (f in sort(unique(fold))) { tr <- fold != f; te <- fold == f
    p0[te] <- predict(lm(obs ~ s + c + h, dk[tr, ]), dk[te, ])
    p1[te] <- predict(lm(obs ~ s + c + h + fs, dk[tr, ]), dk[te, ]) }
  c(rho0 = sp(dk$obs, p0), nse0 = nse_db(dk$obs, p0), rho1 = sp(dk$obs, p1), nse1 = nse_db(dk$obs, p1)) }
fc <- fdm_folds(fdm_component(m, dk$profile_id), 10L)
blk <- paste(floor(dk$lon / 0.5), floor(dk$lat / 0.5)); set.seed(20260728); ub <- unique(blk)
fbk <- unname(setNames(sample(rep_len(1:10, length(ub))), ub)[blk])
K_oof <- rbind(component = oof(fc), block05 = oof(fbk))
print(round(K_res, 3)); print(round(K_oof, 3))
OUT$K <- list(summary = K_res, oof = K_oof)

saveRDS(OUT, file.path(D, "data/revision_round1.rds"))
cat("\nwritten: data/revision_round1.rds\n")
