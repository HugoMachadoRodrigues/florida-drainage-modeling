## Is the result a property of the 1 cm release threshold?
##
## D1 = min{d : V(d) >= 1 cm} fixes one level set of V(d). Section 3.6 already
## varies the target in the other direction, holding d fixed and reading V. This
## script varies the threshold itself, q = 0.5, 1, 2 and 5 cm, so that the two
## sensitivities together cover both arguments of the relation.
##
## The integrator is unchanged. Only the level set moves. Everything is on the
## clamped, like-for-like saturation reference, which is the reporting default of
## docs/14: the measurement and every product referenced to 3.5 cm suction.
##
## Two censoring rules are enforced and reported, because a larger threshold
## pushes D_q deeper and eventually out of the measured column:
##   1. D_q must fall inside the integration grid, 1 to 200 cm
##   2. D_q must fall inside the profile's own maximum measured depth, so that no
##      value rests on extrapolating the deepest horizon downward
##
## Those rules bind harder at larger q, so applying them per threshold gives four
## different samples per product and the four columns are then not comparable
## with one another, only each with itself. Corrected at revision 4: for each
## product the reported sample is the INTERSECTION over all four thresholds, so
## one fixed set of profiles is followed as q rises. The per-threshold samples
## are computed too and printed beside it, because the intersection costs
## profiles and a reader should see how many.

suppressWarnings(suppressMessages(library(stats)))
set.seed(20260728)
D <- Sys.getenv("FDM_ROOT", unset = ".")
m <- readRDS(file.path(D, "data/final_sandy_set.rds"))
num <- function(x) suppressWarnings(as.numeric(x))
for (k in c("alpha","npar","theta_r","theta_s","hzn_top","hzn_bot","sand"))
  m[[k]] <- num(m[[k]])

DG <- 1:200; HG <- seq(0.5, 199.5, 1); HD <- c(3.5,20,30,45,60,80,100,150,200,345)
QS <- c(0.5, 1, 2, 5)
PR <- c(polaris = "POLARIS", ssurgo = "gSSURGO", rosetta = "ROSETTA 3",
        solus_rosetta = "SOLUS100 + R3", schaap = "Schaap et al.", cogtf = "CoGTF")
vg <- function(h,a,n,tr,ts) tr + (ts - tr)/(1 + (a*h)^n)^(1 - 1/n)
gp <- function(p,w) num(m[[paste0(p,"_",w)]])

ALPHA_LO <- 1e-4; ALPHA_HI <- 0.5; TS_LO <- 0.15; TS_HI <- 0.80
admissible <- function(p) {
  a <- gp(p,"alpha"); n <- gp(p,"npar"); tr <- gp(p,"theta_r"); ts <- gp(p,"theta_s")
  ok <- is.finite(a) & is.finite(n) & is.finite(tr) & is.finite(ts) &
        a >= ALPHA_LO & a <= ALPHA_HI & n > 1 & ts > tr & ts >= TS_LO & ts <= TS_HI
  if (p == "schaap") ok <- ok & !(a == 1 | n == 1 | ts == 0)
  ok
}
ADM <- lapply(setNames(names(PR), names(PR)), admissible)

Vd <- function(TS, TH) vapply(DG, function(dd) sum(TS[1:dd] - TH[cbind(1:dd, dd:1)]), numeric(1))
dq <- function(v, q) if (!any(is.finite(v)) || max(v, na.rm = TRUE) < q) NA_real_ else
  approx(v, DG, xout = q, ties = "ordered")$y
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
  out <- list(profile_id = q, maxdepth = max(m$hzn_bot[ix], na.rm = TRUE))
  out$obs <- Vd(W[rows, 1], raw_rows(rows))
  for (p in names(PR)) {
    if (!all(ADM[[p]][ix])) { out[[p]] <- rep(NA_real_, length(DG)); next }
    A <- gp(p,"alpha")[rows]; N <- gp(p,"npar")[rows]
    TR <- gp(p,"theta_r")[rows]; TS <- gp(p,"theta_s")[rows]
    TS35 <- vg(HD[1], A, N, TR, TS)
    TH35 <- TR + (TS - TR)/(1 + outer(A, pmax(HG, HD[1]))^N)^(1 - 1/N)
    out[[p]] <- Vd(TS35, TH35)
  }
  out
}

cat("=== integrating V(d) to", max(DG), "cm on", length(elig), "eligible profiles ===\n")
t0 <- proc.time()[3]
L <- lapply(elig, one); L <- L[!vapply(L, is.null, logical(1))]
cat(sprintf("  done in %.0f s, %d profiles\n", proc.time()[3] - t0, length(L)))

ids <- vapply(L, function(z) z$profile_id, character(1))
mx  <- vapply(L, function(z) z$maxdepth, numeric(1))
CURVE <- lapply(c("obs", names(PR)), function(k) t(vapply(L, function(z) z[[k]], numeric(length(DG)))))
names(CURVE) <- c("obs", names(PR))

## ---------------------------------------------------------------- D_q and its censoring
Dq <- lapply(setNames(as.character(QS), as.character(QS)), function(qq) {
  q <- as.numeric(qq)
  M <- vapply(CURVE, function(V) apply(V, 1, dq, q = q), numeric(length(L)))
  M[!is.finite(M)] <- NA_real_
  M[M > mx] <- NA_real_          # outside the profile's own measured column
  as.data.frame(M)
})

cat("\n=== censoring: profiles retaining a defined D_q inside their own measured depth ===\n\n")
cat(sprintf("%-16s %s\n", "series", paste(sprintf("%9s", paste0("q=", QS)), collapse = "")))
for (k in c("obs", names(PR)))
  cat(sprintf("%-16s %s\n", if (k == "obs") "MEASURED" else PR[[k]],
      paste(vapply(as.character(QS), function(qq) sprintf("%9d", sum(is.finite(Dq[[qq]][[k]]))),
                   character(1)), collapse = "")))

## ---------------------------------------------------------------- the four criteria at each q
tsd <- function(v) { qq <- quantile(v, c(.05,.95)); sd(v[v >= qq[1] & v <= qq[2]]) }
nse_db <- function(o, p) { p <- p - (mean(p) - mean(o)); 1 - sum((p-o)^2)/sum((o-mean(o))^2) }
bootci <- function(x, y, f, B = 2000) { set.seed(20260728); n <- length(x)
  unname(quantile(replicate(B, { i <- sample.int(n,n,TRUE); f(x[i], y[i]) }), c(.025,.975), na.rm = TRUE)) }

metrics <- function(x, y) {
  ci <- bootci(x, y, function(a,b) suppressWarnings(cor(a,b,method="spearman")))
  c(n = length(x), err = median(y) - median(x), sdt = tsd(y)/tsd(x),
    rho = suppressWarnings(cor(x,y,method="spearman")), lo = ci[1], hi = ci[2],
    nse = nse_db(x, y), r = suppressWarnings(cor(x, y)),
    ospan = diff(unname(quantile(x, c(.01,.99)))),
    pspan = diff(unname(quantile(y, c(.01,.99)))))
}

## the fixed sample: profiles defined at EVERY threshold, per product
COMMON <- lapply(setNames(names(PR), names(PR)), function(p)
  Reduce(`&`, lapply(as.character(QS), function(qq)
    is.finite(Dq[[qq]]$obs) & is.finite(Dq[[qq]][[p]]))))
cat("\n=== fixed sample per product, defined at all four thresholds ===\n\n")
for (p in names(PR))
  cat(sprintf("  %-16s %4d of the %d profiles defined at q = 1 alone\n", PR[[p]],
      sum(COMMON[[p]]), sum(is.finite(Dq[["1"]]$obs) & is.finite(Dq[["1"]][[p]]))))

RES <- list(); RES_PT <- list()
for (qq in as.character(QS)) {
  d <- Dq[[qq]]
  o <- d$obs[is.finite(d$obs)]
  cat(sprintf("\n\n=== q = %s cm released.  measured D_q: n=%d, median %.1f cm, p1-p99 span %.1f cm ===\n\n",
              qq, length(o), median(o), diff(quantile(o, c(.01,.99)))))
  cat(sprintf("%-16s %5s %9s %9s %22s %8s %9s %9s\n", "product", "n", "median",
              "trimSD", "Spearman (95% CI)", "dbNSE", "obs span", "pred span"))
  ## Labels are accumulated with the rows, never assigned positionally afterwards.
  ## M and MP are filled under two independent guards, so a product can be absent
  ## from one and present in the other; naming them by position would then slide
  ## every later row onto the wrong product and every v[p, ] lookup would read a
  ## neighbour's numbers without failing.
  M <- NULL; MP <- NULL; MN <- character(0); MPN <- character(0)
  for (p in names(PR)) {
    ok <- COMMON[[p]]
    okp <- is.finite(d$obs) & is.finite(d[[p]])
    if (sum(ok) < 30) next
    if (sum(okp) >= 30) { MP <- rbind(MP, metrics(d$obs[okp], d[[p]][okp])); MPN <- c(MPN, p) }
    v <- metrics(d$obs[ok], d[[p]][ok]); M <- rbind(M, v); MN <- c(MN, p)
    cat(sprintf("%-16s %5.0f %9.1f %9.3f  %+.3f (%+.2f, %+.2f) %8.3f %9.1f %9.1f\n",
        PR[[p]], v["n"], v["err"], v["sdt"], v["rho"], v["lo"], v["hi"],
        v["nse"], v["ospan"], v["pspan"]))
  }
  rownames(M) <- MN
  if (!is.null(MP)) rownames(MP) <- MPN
  RES[[qq]] <- M; RES_PT[[qq]] <- MP
}

## ---------------------------------------------------------------- the summary the manuscript quotes
cat("\n\n=== summary across thresholds: does any external product order the profiles? ===\n\n")
cat(sprintf("%-16s %s\n", "product",
    paste(vapply(as.character(QS), function(qq) sprintf("%18s", paste0("q=", qq, " cm")),
                 character(1)), collapse = "")))
for (p in names(PR)) {
  cells <- vapply(as.character(QS), function(qq) {
    v <- RES[[qq]]; if (!p %in% rownames(v)) return(sprintf("%18s", "-"))
    sprintf("%18s", sprintf("%+.2f / %+.2f", v[p, "rho"], v[p, "nse"]))
  }, character(1))
  cat(sprintf("%-16s %s\n", PR[[p]], paste(cells, collapse = "")))
}
cat("\n  cells are Spearman rho / debiased Nash-Sutcliffe efficiency\n")

cat("\n  trimmed dispersion ratio across thresholds:\n\n")
cat(sprintf("%-16s %s\n", "product",
    paste(vapply(as.character(QS), function(qq) sprintf("%10s", paste0("q=", qq)),
                 character(1)), collapse = "")))
for (p in names(PR))
  cat(sprintf("%-16s %s\n", PR[[p]],
      paste(vapply(as.character(QS), function(qq) { v <- RES[[qq]]
        if (!p %in% rownames(v)) "         -" else sprintf("%10.3f", v[p, "sdt"]) },
        character(1)), collapse = "")))

## ---------------------------------------------------------------- the texture control
## A larger threshold pushes D_q deeper, and Section 3.6 established that the
## deeper target is the more texture-resolvable one. The same control is applied
## here so that any rise with threshold is read the same way as the rise with
## depth: partial out depth-weighted measured sand and clay over 0 to 120 cm and
## maximum measured depth, all taken from the measurements.
TF <- readRDS(file.path(D, "data/target_family.rds"))
CTL <- TF[, c("profile_id","sand120","clay120","maxdep")]

cat("\n\n=== THE CONTROL: is the rise with threshold the product, or the target? ===\n")
cat("Pearson r before and after partialling out measured texture and column depth.\n\n")
cat(sprintf("%-16s %s\n", "product",
    paste(vapply(as.character(QS), function(qq) sprintf("%18s", paste0("q=", qq, " cm")),
                 character(1)), collapse = "")))
cat(sprintf("%-16s %s\n", "",
    paste(rep(sprintf("%8s %9s", "raw", "partial"), length(QS)), collapse = "")))
PART <- NULL
for (p in c(names(PR), "obs")) {
  if (p == "obs") next
  cells <- character(0)
  for (qq in as.character(QS)) {
    d <- data.frame(profile_id = ids, x = Dq[[qq]]$obs, y = Dq[[qq]][[p]])
    d <- merge(d, CTL, by = "profile_id")
    k <- is.finite(d$x) & is.finite(d$y) & is.finite(d$sand120) &
         is.finite(d$clay120) & is.finite(d$maxdep)
    d <- d[k, ]
    raw <- cor(d$x, d$y)
    pr  <- cor(resid(lm(x ~ sand120 + clay120 + maxdep, d)),
               resid(lm(y ~ sand120 + clay120 + maxdep, d)))
    cells <- c(cells, sprintf("%8.3f %9.3f", raw, pr))
    PART <- rbind(PART, data.frame(product = PR[[p]], q = as.numeric(qq),
                                   n = nrow(d), raw = raw, partial = pr))
  }
  cat(sprintf("%-16s %s\n", PR[[p]], paste(cells, collapse = "")))
}

cat("\n  ceiling set by measured texture alone, r of the observed D_q on sand, clay:\n\n")
for (qq in as.character(QS)) {
  d <- merge(data.frame(profile_id = ids, x = Dq[[qq]]$obs), CTL, by = "profile_id")
  k <- is.finite(d$x) & is.finite(d$sand120) & is.finite(d$clay120)
  f <- lm(x ~ sand120 + clay120, d[k, ])
  cat(sprintf("    q = %-5s n = %3d   r = %.3f\n", qq, sum(k), sqrt(summary(f)$r.squared)))
}

saveRDS(list(threshold = RES, per_threshold = RES_PT, common = COMMON,
             control = PART, Dq = Dq, ids = ids,
             maxdepth = mx, grid = DG),
        file.path(D, "data/release_threshold.rds"))
cat(sprintf("\nwritten: data/release_threshold.rds\n"))
