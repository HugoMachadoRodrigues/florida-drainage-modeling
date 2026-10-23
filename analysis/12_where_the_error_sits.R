## Where in the profile does the error that moves D1 actually sit?
##
## The previous version of this table was not additive and should not have been
## called a decomposition: the band columns were medians across profiles while
## the total was the median of the per-profile sums, and median(A)+median(B) is
## not median(A+B). It also let rowSums treat an unreached band as zero, so the
## columns and the total were computed on different profile subsets.
##
## Fixed three ways: means, which are additive; a single common subset of
## profiles in which every reported band is fully inside 0..D1_obs; and n stated.
##
## Corrected again at revision 4. The product side integrated from its own
## theta_s at h = 0 while the measured side started at the 3.5 cm suction where
## the measurements begin, so every cell mixed the two saturation references
## inside one number. Both sides are now clamped at 3.5 cm, which is the
## reporting default of the paper, and the native-reference column is printed
## beside it so the size of the change is visible. The full physical parameter
## screen is applied, where before only alpha > 0 and n > 1 were tested.
##
## Since 2 September 2026 this script also produces the first paragraph of
## Section 3.3, the within-product Spearman coupling between signed net horizon
## error and the D1 error. Those two ranges were read from
## analysis/checks/scale_coupling.R, which ran on the retired 500-profile object
## with the native reference; they are now computed here on data/d1_corrected.rds
## with the clamped reference, and stored in data/scale_coupling.rds.

suppressWarnings(suppressMessages(library(stats)))
set.seed(20260728)
## The reference D1 comes from the object of record written by step 02, not from
## data/d1_all_eligible.rds. That object is written by an unnumbered script that
## run_all() does not run, so it drifts: after the zero-thickness guard it still
## held 579 profiles while every other step held 578. Its raw_log column is the
## same quantity as obs here, agreeing to 0 on every profile except the one the
## guard corrected.
source(file.path(Sys.getenv("FDM_ROOT", unset = "."), "analysis/_shared.R"))
m <- readRDS("data/final_sandy_set.rds"); D1 <- readRDS("data/d1_corrected.rds")
D1$raw_log <- D1$obs
num <- function(x) suppressWarnings(as.numeric(x))
vg <- function(h,a,n,tr,ts) tr+(ts-tr)/(1+(a*h)^n)^(1-1/n)
for (k in c("alpha","npar","theta_r","theta_s","hzn_top","hzn_bot")) m[[k]] <- num(m[[k]])
HD <- c(3.5,20,30,45,60,80,100,150,200,345)
PR <- c(polaris="POLARIS", ssurgo="gSSURGO", rosetta="ROSETTA 3",
        solus_rosetta="SOLUS100+R3", schaap="Schaap", cogtf="CoGTF*")
BANDS <- list("0-10 cm"=c(0,10), "10-20"=c(10,20), "20-30"=c(20,30))
ADM <- lapply(setNames(names(PR), names(PR)), function(p) fdm_admissible(m, p))
DMIN <- 30          # common subset: profiles whose observed D1 reaches 30 cm,
                    # which is about the median, so roughly half are kept

th_raw <- function(i, hh) {
  y <- as.numeric(m[i, paste0("w.", HD)]); ok <- is.finite(y)
  if (sum(ok) < 4) return(NA_real_)
  approx(log10(HD[ok]), y[ok], xout = log10(max(hh, HD[1])), rule = 2)$y
}
sel <- which(is.finite(D1$raw_log) & D1$raw_log >= DMIN)
cat(sprintf("=== profiles whose observed D1 reaches %d cm: %d of %d ===\n\n",
            DMIN, length(sel), nrow(D1)))
cat("Excess water already released by the product at each profile's OBSERVED D1,\n")
cat("by the depth band it came from. cm of water. MEANS, so the bands add to the\n")
cat("total exactly; same profiles in every cell.\n\n")
cat(sprintf("%-14s"," "))
for (b in names(BANDS)) cat(sprintf("%12s", b)); cat(sprintf("%12s %8s\n","total","share 0-10"))
BAND_OUT <- list()
for (p in names(PR)) {
  acc <- matrix(NA_real_, nrow=length(sel), ncol=length(BANDS))
  nat <- matrix(NA_real_, nrow=length(sel), ncol=length(BANDS))
  a<-num(m[[paste0(p,"_alpha")]]);n<-num(m[[paste0(p,"_npar")]])
  tr<-num(m[[paste0(p,"_theta_r")]]);ts<-num(m[[paste0(p,"_theta_s")]])
  for (r in seq_along(sel)) {
    i0 <- sel[r]; q <- D1$profile_id[i0]; d0 <- D1$raw_log[i0]
    yy <- seq(0.5, min(d0,150)-0.5, 1)
    ## the column assembled by the shared rule, as for D1 itself: horizons
    ## sorted, zero-thickness ones dropped, the nearest horizon filling gaps.
    ## Until the pre-submission review of 23 October 2026 this script built its
    ## own column, unsorted and with zero-thickness horizons, which in one
    ## profile assigned 10 of 41 cells differently from the D1 integrator.
    col <- fdm_column(m, q, fdm_grid(150L)$HG); if (is.null(col)) next
    li <- col$rows[seq_along(yy)]
    adm <- ADM[[p]][li]        # the screen of Section 2.5, from analysis/_shared.R
    if (any(!adm)) next
    dv <- vapply(seq_along(yy), function(k){ i2 <- li[k]; hh <- d0-yy[k]
      ## CLAMPED: the product is referenced to its own theta at 3.5 cm suction,
      ## exactly as the measured side is, so the two are like for like
      ts35 <- vg(HD[1], a[i2], n[i2], tr[i2], ts[i2])
      (ts35 - vg(max(hh,HD[1]),a[i2],n[i2],tr[i2],ts[i2])) - (m$w.3.5[i2]-th_raw(i2,hh)) },
      numeric(1))
    dvn <- vapply(seq_along(yy), function(k){ i2 <- li[k]; hh <- d0-yy[k]
      (ts[i2]-vg(hh,a[i2],n[i2],tr[i2],ts[i2])) - (m$w.3.5[i2]-th_raw(i2,hh)) }, numeric(1))
    for (b in seq_along(BANDS)) { kk <- yy>=BANDS[[b]][1] & yy<BANDS[[b]][2]
      nat[r,b] <- if (any(kk)) sum(dvn[kk], na.rm=TRUE) else NA_real_ }
    for (b in seq_along(BANDS)) { kk <- yy>=BANDS[[b]][1] & yy<BANDS[[b]][2]
      acc[r,b] <- if (any(kk)) sum(dv[kk], na.rm=TRUE) else NA_real_ }
  }
  ok <- complete.cases(acc)
  if (sum(ok) < 30) next
  mu <- colMeans(acc[ok,,drop=FALSE]); tot <- sum(mu)
  mun <- colMeans(nat[ok,,drop=FALSE]); totn <- sum(mun)
  BAND_OUT[[p]] <- c(mu, total = tot, n = sum(ok), total_native = totn)
  cat(sprintf("%-14s", PR[[p]]))
  for (v in mu) cat(sprintf("%12.3f", v))
  cat(sprintf("%12.3f %7.0f%%  (n=%d)\n", tot, 100*mu[1]/tot, sum(ok)))
}
## The subset counts travel with the object so the supplement states them
## rather than carrying them as literals.
BAND_MAT <- do.call(rbind, BAND_OUT)
attr(BAND_MAT, "n_in")  <- length(sel)
attr(BAND_MAT, "n_out") <- nrow(D1) - length(sel)
saveRDS(BAND_MAT, "data/band_contributions.rds")
cat("\nCheck: the band means sum to the total by construction. The 'share 0-10'\n")
cat("column is the top band as a fraction of the total excess.\n")

## ------------------------------------------------------- horizon to profile
## Section 3.3, first paragraph. Horizon-scale error is the 30, 45 and 60 cm
## bias, prediction minus measurement, of each layer; the net and the absolute
## error are averaged over the column with thickness weights, capped at 150 cm,
## over the layers the screen admits; each is then correlated within product,
## across profiles, with the D1 error on the clamped reference.
cat("\n\n=== HORIZON ERROR AGAINST D1 ERROR, within product, Spearman ===\n\n")
HH3 <- c(30, 45, 60)
mt <- m[is.finite(m$hzn_top) & is.finite(m$hzn_bot) & m$hzn_bot > m$hzn_top, ]
mt$w <- pmax(0, pmin(mt$hzn_bot, 150) - pmin(mt$hzn_top, 150))
COUP <- NULL
for (p in names(PR)) {
  a<-num(mt[[paste0(p,"_alpha")]]); n<-num(mt[[paste0(p,"_npar")]])
  tr<-num(mt[[paste0(p,"_theta_r")]]); ts<-num(mt[[paste0(p,"_theta_s")]])
  e <- rowMeans(sapply(HH3, function(hh) vg(hh,a,n,tr,ts) - mt[[paste0("w.",hh)]]))
  e[!fdm_admissible(mt, p)] <- NA
  H <- t(vapply(D1$profile_id, function(q) {
    x <- which(mt$profile_id == q & mt$w > 0 & is.finite(e))
    if (length(x) < 3 || sum(mt$w[x]) <= 0) return(c(NA_real_, NA_real_))
    c(sum(mt$w[x]*abs(e[x]))/sum(mt$w[x]), sum(mt$w[x]*e[x])/sum(mt$w[x])) }, numeric(2)))
  dd <- D1[[paste0(p, ".c")]] - D1$obs
  ok <- is.finite(H[,1]) & is.finite(dd)
  rn <- suppressWarnings(cor.test(H[ok,2], dd[ok], method="spearman"))
  ra <- suppressWarnings(cor.test(H[ok,1], abs(dd[ok]), method="spearman"))
  COUP <- rbind(COUP, data.frame(product = PR[[p]], n = sum(ok),
    rho_net = unname(rn$estimate), p_net = rn$p.value,
    rho_abs = unname(ra$estimate), p_abs = ra$p.value))
  cat(sprintf("%-14s n=%3d   net error vs D1 error rho=%+.3f (p=%.1g)   |error| vs |D1 error| rho=%+.3f (p=%.1g)\n",
              PR[[p]], sum(ok), rn$estimate, rn$p.value, ra$estimate, ra$p.value))
}
saveRDS(COUP, "data/scale_coupling.rds")
ext <- COUP$product != PR[["cogtf"]]
cat(sprintf("\nfive external products: net %.2f to %.2f (largest p = %.1g); absolute %.2f to %.2f\n",
            min(COUP$rho_net[ext]), max(COUP$rho_net[ext]), max(COUP$p_net[ext]),
            min(COUP$rho_abs[ext]), max(COUP$rho_abs[ext])))
