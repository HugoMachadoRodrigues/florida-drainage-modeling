## Corrections established by the two audit rounds, applied in the order the
## refutation round set out.
##
## STEP 1  Physical guards before the integral. The old guard tested only
##         alpha > 0 and n > 1, which admitted 33 gSSURGO layers with alpha up to
##         4.09e10 cm-1, and left the Schaap nodata sentinels (n exactly 1,
##         theta_s 0, all flagged "ok") to be removed only by accident.
##
## STEP 2  The saturation reference. The measurement is referenced to theta at
##         3.5 cm suction with heads clamped by pmax(h, 3.5); each product was
##         referenced to its own theta_s at h = 0 with no clamp. Products are now
##         also computed clamped to their own vg(3.5), which is the like-for-like
##         reference, and both are reported.
##
## STEP 3  Debiased Nash-Sutcliffe against the population mean, because "does the
##         product beat a constant" is the question a rank correlation alone does
##         not answer.
##
## Everything is computed on both references so the manuscript can state the
## number and its band rather than pick one silently.

suppressWarnings(suppressMessages(library(stats)))
set.seed(20260728)
D <- Sys.getenv("FDM_ROOT", unset = ".")
m <- readRDS(file.path(D, "data/final_sandy_set.rds"))
num <- function(x) suppressWarnings(as.numeric(x))
for (k in c("alpha","npar","theta_r","theta_s","hzn_top","hzn_bot","sand"))
  m[[k]] <- num(m[[k]])

DG <- 1:150; HG <- seq(0.5, 149.5, 1); HD <- c(3.5,20,30,45,60,80,100,150,200,345)
PR <- c(polaris = "POLARIS", ssurgo = "gSSURGO", rosetta = "ROSETTA 3",
        solus_rosetta = "SOLUS100 + R3", schaap = "Schaap et al.", cogtf = "CoGTF")
vg <- function(h,a,n,tr,ts) tr + (ts - tr)/(1 + (a*h)^n)^(1 - 1/n)
gp <- function(p,w) num(m[[paste0(p,"_",w)]])

## ------------------------------------------------------------------- STEP 1
## Physical admissibility. Bounds are stated, not tuned: alpha between 1e-4 and
## 0.5 cm-1 spans every published sandy value with room to spare; theta_s must
## exceed theta_r and lie inside a possible porosity.
ALPHA_LO <- 1e-4; ALPHA_HI <- 0.5; TS_LO <- 0.15; TS_HI <- 0.80
admissible <- function(p) {
  a <- gp(p,"alpha"); n <- gp(p,"npar"); tr <- gp(p,"theta_r"); ts <- gp(p,"theta_s")
  ok <- is.finite(a) & is.finite(n) & is.finite(tr) & is.finite(ts) &
        a >= ALPHA_LO & a <= ALPHA_HI & n > 1 & ts > tr & ts >= TS_LO & ts <= TS_HI
  ## Schaap nodata sentinels carry schaap_status "ok", so the flag cannot filter
  ## them. Detect the pattern itself.
  if (p == "schaap") ok <- ok & !(a == 1 | n == 1 | ts == 0)
  ok
}
cat("=== STEP 1: what the physical guard removes, over all 6,008 layers ===\n\n")
cat(sprintf("%-16s %8s %8s %10s %10s   %s\n", "product", "finite", "admissible",
            "dropped", "% dropped", "reason for the largest group"))
ADM <- list()
for (p in names(PR)) {
  a <- gp(p,"alpha"); n <- gp(p,"npar"); ts <- gp(p,"theta_s")
  fin <- is.finite(a) & is.finite(n)
  ok <- admissible(p); ADM[[p]] <- ok
  why <- if (p == "schaap") sprintf("%d nodata sentinels (n==1)", sum(fin & n == 1, na.rm = TRUE))
         else if (p == "ssurgo") sprintf("%d with alpha > %.1f cm-1", sum(fin & a > ALPHA_HI, na.rm = TRUE), ALPHA_HI)
         else "-"
  cat(sprintf("%-16s %8d %10d %10d %9.1f%%   %s\n", PR[[p]], sum(fin), sum(ok),
              sum(fin) - sum(ok), 100*(sum(fin)-sum(ok))/max(1,sum(fin)), why))
}

## ------------------------------------------------------------------- STEP 2
Vd <- function(TS, TH) vapply(DG, function(dd) sum(TS[1:dd] - TH[cbind(1:dd, dd:1)]), numeric(1))
d1 <- function(v) if (!any(is.finite(v)) || max(v, na.rm = TRUE) < 1) NA_real_ else
  approx(v, DG, xout = 1, ties = "ordered")$y
W <- as.matrix(m[, paste0("w.", HD)])
raw_rows <- function(rows) t(vapply(rows, function(i) {
  y <- W[i, ]; ok <- is.finite(y)
  if (sum(ok) < 4) return(rep(NA_real_, length(HG)))
  approx(log10(HD[ok]), y[ok], xout = log10(pmax(HG, HD[1])), rule = 2)$y
}, numeric(length(HG))))

tb <- table(m$profile_id)
ps <- tapply(m$sand, m$profile_id, function(v) mean(v >= 85, na.rm = TRUE))
elig <- names(tb)[tb >= 2 & ps[names(tb)] >= 0.7]; elig <- elig[!is.na(elig)]

one <- function(q) {
  ix <- which(m$profile_id == q); ix <- ix[order(m$hzn_top[ix])]
  ## A horizon with bot <= top describes no soil, so it can never contain a grid
  ## point and would only ever be reached by the nearest-horizon fallback below.
  ## Dropping it keeps that fallback for genuine gaps instead of letting it build
  ## a column out of nothing. Florida_dataset110 has four such horizons and no
  ## others, so its whole column was synthetic.
  ix <- ix[is.finite(m$hzn_top[ix]) & is.finite(m$hzn_bot[ix]) &
           m$hzn_bot[ix] > m$hzn_top[ix]]
  if (length(ix) < 2) return(NULL)
  li <- vapply(HG, function(z) { j <- which(m$hzn_top[ix] <= z & m$hzn_bot[ix] > z)
    if (length(j)) j[1] else which.min(ifelse(z < m$hzn_top[ix], m$hzn_top[ix]-z, z-m$hzn_bot[ix]))}, 1L)
  rows <- ix[li]
  r <- data.frame(profile_id = q, stringsAsFactors = FALSE)
  r$obs <- d1(Vd(W[rows, 1], raw_rows(rows)))
  for (p in names(PR)) {
    if (!all(ADM[[p]][ix])) { r[[p]] <- NA_real_; r[[paste0(p,".c")]] <- NA_real_; next }
    A <- gp(p,"alpha")[rows]; N <- gp(p,"npar")[rows]
    TR <- gp(p,"theta_r")[rows]; TS <- gp(p,"theta_s")[rows]
    TH <- TR + (TS - TR)/(1 + outer(A, HG)^N)^(1 - 1/N)
    r[[p]] <- d1(Vd(TS, TH))                                   # free, theta_s at h=0
    TS35 <- vg(HD[1], A, N, TR, TS)                            # clamped, like-for-like
    TH35 <- TR + (TS - TR)/(1 + outer(A, pmax(HG, HD[1]))^N)^(1 - 1/N)
    r[[paste0(p,".c")]] <- d1(Vd(TS35, TH35))
  }
  r
}
cat("\n=== STEP 2: recomputing D1 on", length(elig), "eligible profiles, both references ===\n")
t0 <- proc.time()[3]
R <- do.call(rbind, lapply(elig, one))
cat(sprintf("  done in %.0f s\n", proc.time()[3] - t0))
saveRDS(R, file.path(D, "data/d1_corrected.rds"))

## ------------------------------------------------------------------- STEP 3
tsd <- function(v) { q <- quantile(v, c(.05,.95)); sd(v[v >= q[1] & v <= q[2]]) }
nse_db <- function(o, p) { p <- p - (mean(p) - mean(o)); 1 - sum((p-o)^2)/sum((o-mean(o))^2) }
bootci <- function(x, y, f, B = 2000) { set.seed(20260728); n <- length(x)
  unname(quantile(replicate(B, { i <- sample.int(n,n,TRUE); f(x[i], y[i]) }), c(.025,.975), na.rm = TRUE)) }

metrics <- function(col) {
  ok <- is.finite(R$obs) & is.finite(R[[col]])
  x <- R$obs[ok]; y <- R[[col]][ok]
  ci <- bootci(x, y, function(a,b) suppressWarnings(cor(a,b,method="spearman")))
  c(n = length(x), err = median(y) - median(x), perr = median(y - x),
    sdr = sd(y)/sd(x), sdt = tsd(y)/tsd(x), iqr = IQR(y)/IQR(x),
    rho = suppressWarnings(cor(x,y,method="spearman")), lo = ci[1], hi = ci[2],
    slope = unname(coef(lm(y ~ x))[2]), nse = nse_db(x, y),
    span = diff(unname(quantile(y, c(.01,.99)))),
    ospan = diff(unname(quantile(x, c(.01,.99)))))
}
MF <- t(vapply(names(PR), function(p) metrics(p), numeric(13)))
MC <- t(vapply(names(PR), function(p) metrics(paste0(p,".c")), numeric(13)))

cat("\n\n=== CORRECTED TABLE. Free reference (product theta_s at h=0) ===\n")
cat("err = median(pred) - median(obs); perr = median of paired differences\n\n")
cat(sprintf("%-16s %5s %8s %8s %7s %7s %7s %8s %18s %7s\n", "product", "n",
            "err", "perr", "SDrat", "trimSD", "IQRrat", "slope", "Spearman (95% CI)", "dbNSE"))
pr <- function(M) for (p in names(PR)) { v <- M[p,]
  cat(sprintf("%-16s %5.0f %8.2f %8.2f %7.3f %7.3f %7.3f %8.3f  %+.3f (%+.2f,%+.2f) %7.2f\n",
      PR[[p]], v["n"], v["err"], v["perr"], v["sdr"], v["sdt"], v["iqr"],
      v["slope"], v["rho"], v["lo"], v["hi"], v["nse"])) }
pr(MF)
cat("\n=== Same, clamped reference (product vg(3.5), like-for-like) ===\n\n")
cat(sprintf("%-16s %5s %8s %8s %7s %7s %7s %8s %18s %7s\n", "product", "n",
            "err", "perr", "SDrat", "trimSD", "IQRrat", "slope", "Spearman (95% CI)", "dbNSE"))
pr(MC)

o <- R$obs[is.finite(R$obs)]
cat(sprintf("\n  measured: n=%d median %.1f cm, SD %.2f, trimmed SD %.2f, IQR %.1f, p1-p99 span %.1f cm\n",
            length(o), median(o), sd(o), tsd(o), IQR(o), diff(quantile(o, c(.01,.99)))))
cat("\n  paired p1-p99 spans, measured vs predicted on the same profiles:\n")
for (p in names(PR)) { ok <- is.finite(R$obs) & is.finite(R[[p]])
  cat(sprintf("    %-16s measured %.1f cm | predicted %.1f cm | ratio %.3f\n", PR[[p]],
      diff(quantile(R$obs[ok], c(.01,.99))), diff(quantile(R[[p]][ok], c(.01,.99))),
      diff(quantile(R[[p]][ok], c(.01,.99)))/diff(quantile(R$obs[ok], c(.01,.99))))) }

## ----------------------------------------------- the corrected Schaap bias row
cat("\n\n=== STEP 4: retention bias rows, guarded ===\n")
cat("the published Schaap row was computed with no guard, so 899 of 4,077 sandy\n")
cat("layers entered it through vg() at n = 1, where the exponent is 0 and vg\n")
cat("returns theta_s, which is 0 for the full sentinels\n\n")
s_idx <- which(m$sand >= 85)
cat(sprintf("%-16s | %s\n", "head (cm)", paste(sprintf("%6.0f", HD), collapse = " ")))
cat(sprintf("%-16s | %s\n", "measured", paste(sprintf("%6.3f",
    vapply(HD, function(h) median(m[[paste0("w.",h)]][s_idx], na.rm=TRUE), numeric(1))), collapse=" ")))
BIAS <- NULL
for (p in names(PR)) {
  k <- s_idx[ADM[[p]][s_idx]]
  b <- vapply(HD, function(h) median(vg(h, gp(p,"alpha")[k], gp(p,"npar")[k],
       gp(p,"theta_r")[k], gp(p,"theta_s")[k]) - m[[paste0("w.",h)]][k], na.rm=TRUE), numeric(1))
  BIAS <- rbind(BIAS, b)
  cat(sprintf("%-16s | %s  (n=%d)\n", PR[[p]], paste(sprintf("%+6.3f", b), collapse=" "), length(k)))
}
rownames(BIAS) <- names(PR); colnames(BIAS) <- HD
saveRDS(list(free = MF, clamped = MC, bias = BIAS, admissible = ADM),
        file.path(D, "data/corrected_metrics.rds"))
cat(sprintf("\nwritten: data/d1_corrected.rds and data/corrected_metrics.rds\n"))
