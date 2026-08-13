## The disclosure runs the refutation round made mandatory.
##
## The objection is that the dispersion result is manufactured by restricting the
## population to a nearly constant texture class, which is the only input the
## texture-only products have. The objection is answerable, but only by showing
## the work:
##
##   A  the same code on every profile with at least two layers, no textural filter
##   B  a sweep across 19 filter settings, which separates a mechanical
##      consequence of restriction from a property of the covariate set
##   C  whether the wider spread that de-restriction buys is skill or noise
##   D  whether the pooled rank correlation survives removing the between-stratum
##      contrast that pooling two different populations creates
##
## The decisive comparison is CoGTF against the texture-only arms. If restriction
## mechanically compressed predictions, it would compress every product.

suppressWarnings(suppressMessages(library(stats)))
set.seed(20260728)
D <- Sys.getenv("FDM_ROOT", unset = ".")
m <- readRDS(file.path(D, "data/final_sandy_set.rds"))
num <- function(x) suppressWarnings(as.numeric(x))
for (k in c("alpha","npar","theta_r","theta_s","hzn_top","hzn_bot","sand"))
  m[[k]] <- num(m[[k]])
DG <- 1:150; HG <- seq(0.5,149.5,1); HD <- c(3.5,20,30,45,60,80,100,150,200,345)
PR <- c(polaris="POLARIS", ssurgo="gSSURGO", rosetta="ROSETTA 3",
        solus_rosetta="SOLUS100 + R3", schaap="Schaap et al.", cogtf="CoGTF")
gp <- function(p,w) num(m[[paste0(p,"_",w)]])
ALPHA_LO <- 1e-4; ALPHA_HI <- 0.5; TS_LO <- 0.15; TS_HI <- 0.80
ADM <- lapply(names(PR), function(p) {
  a <- gp(p,"alpha"); n <- gp(p,"npar"); tr <- gp(p,"theta_r"); ts <- gp(p,"theta_s")
  ok <- is.finite(a)&is.finite(n)&is.finite(tr)&is.finite(ts)&a>=ALPHA_LO&a<=ALPHA_HI&
        n>1&ts>tr&ts>=TS_LO&ts<=TS_HI
  if (p=="schaap") ok <- ok & !(a==1 | n==1 | ts==0); ok })
names(ADM) <- names(PR)

Vd <- function(TS,TH) vapply(DG, function(dd) sum(TS[1:dd]-TH[cbind(1:dd,dd:1)]), numeric(1))
d1 <- function(v) if (!any(is.finite(v))||max(v,na.rm=TRUE)<1) NA_real_ else
  approx(v, DG, xout=1, ties="ordered")$y
W <- as.matrix(m[, paste0("w.", HD)])
one <- function(q) {
  ix <- which(m$profile_id==q); ix <- ix[order(m$hzn_top[ix])]
  ## A horizon with bot <= top describes no soil, so it can never contain a grid
  ## point and would only ever be reached by the nearest-horizon fallback below.
  ## Dropping it keeps that fallback for genuine gaps instead of letting it build
  ## a column out of nothing. Florida_dataset110 has four such horizons and no
  ## others, so its whole column was synthetic.
  ix <- ix[is.finite(m$hzn_top[ix]) & is.finite(m$hzn_bot[ix]) &
           m$hzn_bot[ix] > m$hzn_top[ix]]
  if (length(ix) < 2) return(NULL)
  if (any(!is.finite(m$hzn_top[ix])|!is.finite(m$hzn_bot[ix]))) return(NULL)
  li <- vapply(HG, function(z){ j <- which(m$hzn_top[ix]<=z & m$hzn_bot[ix]>z)
    if(length(j)) j[1] else which.min(ifelse(z<m$hzn_top[ix], m$hzn_top[ix]-z, z-m$hzn_bot[ix]))},1L)
  rows <- ix[li]
  th <- t(vapply(rows, function(i){ y <- W[i,]; ok <- is.finite(y)
    if (sum(ok)<4) return(rep(NA_real_,length(HG)))
    approx(log10(HD[ok]), y[ok], xout=log10(pmax(HG,HD[1])), rule=2)$y }, numeric(length(HG))))
  r <- data.frame(profile_id=q, obs=d1(Vd(W[rows,1], th)), stringsAsFactors=FALSE)
  for (p in names(PR)) {
    if (!all(ADM[[p]][ix])) { r[[p]] <- NA_real_; r[[paste0(p,".c")]] <- NA_real_; next }
    A <- gp(p,"alpha")[rows]; N <- gp(p,"npar")[rows]
    TR <- gp(p,"theta_r")[rows]; TS <- gp(p,"theta_s")[rows]
    r[[p]] <- d1(Vd(TS, TR+(TS-TR)/(1+outer(A,HG)^N)^(1-1/N)))     # native saturation
    TS35 <- TR+(TS-TR)/(1+(A*HD[1])^N)^(1-1/N)                     # clamped at 3.5 cm
    r[[paste0(p,".c")]] <- d1(Vd(TS35, TR+(TS-TR)/(1+outer(A,pmax(HG,HD[1]))^N)^(1-1/N)))
  }
  r
}
## Everything below reports the CLAMPED reference, which is the reporting default
## of the manuscript. An earlier version of this script reported the native one
## while the rest of the paper reported clamped, so the supplement quoted a
## trimmed ratio of 0.07 for ROSETTA 3 against Table 3's 0.08 for the same
## profiles. Both are computed; only the clamped is reported.
cc <- function(p) paste0(p, ".c")

## ---------------------------------------------------------------- A: no filter
tb <- table(m$profile_id)
allp <- names(tb)[tb >= 2]
cat("=== A: D1 on every profile with at least two measured layers ===\n")
t0 <- proc.time()[3]
RA <- do.call(rbind, lapply(allp, one))
cat(sprintf("  %d profiles, %.0f s\n", nrow(RA), proc.time()[3]-t0))
saveRDS(RA, file.path(D, "data/d1_all992.rds"))

ps <- tapply(m$sand, m$profile_id, function(v) mean(v>=85, na.rm=TRUE))
pmed <- tapply(m$sand, m$profile_id, median, na.rm=TRUE)
RA$frac85 <- unname(ps[as.character(RA$profile_id)])
RA$sand   <- unname(pmed[as.character(RA$profile_id)])
RA$elig   <- is.finite(RA$frac85) & RA$frac85 >= 0.7

tsd <- function(v){ q <- quantile(v,c(.05,.95)); sd(v[v>=q[1]&v<=q[2]]) }
nse_db <- function(o,p){ p <- p-(mean(p)-mean(o)); 1-sum((p-o)^2)/sum((o-mean(o))^2) }
stat <- function(d, col) { ok <- is.finite(d$obs)&is.finite(d[[col]])
  if (sum(ok)<25) return(rep(NA_real_,6))
  x <- d$obs[ok]; y <- d[[col]][ok]
  c(n=sum(ok), sdt=tsd(y)/tsd(x), rho=suppressWarnings(cor(x,y,method="spearman")),
    rmse=sqrt(mean((y-x)^2)), nse=nse_db(x,y), span=diff(unname(quantile(y,c(.01,.99))))) }

cat("\n=== the unrestricted run against the published population ===\n\n")
cat(sprintf("%-16s %26s %26s\n","", sprintf("eligible %d", sum(RA$elig)), "all profiles"))
cat(sprintf("%-16s %7s %7s %7s %7s  %7s %7s %7s %7s\n","product",
            "n","trimSD","rho","dbNSE","n","trimSD","rho","dbNSE"))
E <- RA[RA$elig, ]
for (p in names(PR)) { a <- stat(E,cc(p)); b <- stat(RA,cc(p))
  cat(sprintf("%-16s %7.0f %7.3f %+7.3f %7.2f  %7.0f %7.3f %+7.3f %7.2f\n", PR[[p]],
      a[1],a[2],a[3],a[5], b[1],b[2],b[3],b[5])) }
cat(sprintf("\n  measured D1: SD %.2f cm on the eligible %d, %.2f cm on all %d\n",
    sd(E$obs,na.rm=TRUE), nrow(E), sd(RA$obs,na.rm=TRUE), nrow(RA)))
cat(sprintf("  measured p1-p99 span: %.1f cm eligible, %.1f cm unrestricted\n",
    diff(quantile(E$obs,c(.01,.99),na.rm=TRUE)), diff(quantile(RA$obs,c(.01,.99),na.rm=TRUE))))
cat(sprintf("  profile-median sand: SD %.2f points eligible, %.2f unrestricted\n",
    sd(E$sand,na.rm=TRUE), sd(RA$sand,na.rm=TRUE)))

## ------------------------------------------------------------- B: filter sweep
cat("\n\n=== B: filter sweep. If restriction compressed mechanically, EVERY row would fall ===\n\n")
GR <- expand.grid(t = c(0,60,70,75,80,85,90), f = c(0.5,0.7,0.9))
GR <- rbind(data.frame(t=0,f=0), GR[GR$t>0,])
cat(sprintf("%-22s %6s","filter","n")); for (p in names(PR)) cat(sprintf("%9s", PR[[p]])); cat("\n")
SWEEP <- NULL
for (i in seq_len(nrow(GR))) {
  t <- GR$t[i]; f <- GR$f[i]
  fr <- tapply(m$sand, m$profile_id, function(v) mean(v >= t, na.rm=TRUE))
  keep <- if (t == 0) RA$profile_id else RA$profile_id[unname(fr[as.character(RA$profile_id)]) >= f]
  d <- RA[RA$profile_id %in% keep, ]
  if (sum(is.finite(d$obs)) < 60) next
  row <- vapply(names(PR), function(p) stat(d,cc(p))[2], numeric(1))
  rho <- vapply(names(PR), function(p) stat(d,cc(p))[3], numeric(1))
  names(rho) <- paste0("rho_", names(PR))
  SWEEP <- rbind(SWEEP, c(t=t, f=f, n=sum(is.finite(d$obs)), row, rho))
  cat(sprintf("%-22s %6d", if (t==0) "none" else sprintf("sand>=%d%% in >=%.0f%%", t, 100*f),
              sum(is.finite(d$obs))))
  for (p in names(PR)) cat(sprintf("%9.3f", row[p])); cat("\n")
}
cat("\n  trimmed SD ratio in every cell. CoGTF is the control: it uses environmental\n")
cat("  covariates, not texture, so if the restriction acted mechanically on any\n")
cat("  predictor its row would fall with the others.\n")

cat("\n\n=== B2: the same sweep on the RANK CORRELATION, which was asserted before ===\n")
cat("An earlier version claimed the benchmark held a rank correlation of 0.72 at\n")
cat("every setting. Only the dispersion ratio had been computed. Here it is.\n\n")
cat(sprintf("%-22s %6s","filter","n")); for (p in names(PR)) cat(sprintf("%9s", PR[[p]])); cat("\n")
for (i in seq_len(nrow(SWEEP))) { r <- SWEEP[i,]
  cat(sprintf("%-22s %6d", if (r[["t"]]==0) "none" else
      sprintf("sand>=%d%% in >=%.0f%%", r[["t"]], 100*r[["f"]]), as.integer(r[["n"]])))
  for (p in names(PR)) cat(sprintf("%+9.3f", r[[paste0("rho_",p)]])); cat("\n") }
for (p in names(PR)) cat(sprintf("\n  %-16s rank correlation spans %+.3f to %+.3f across the 19 settings",
    PR[[p]], min(SWEEP[,paste0("rho_",p)]), max(SWEEP[,paste0("rho_",p)])))
cat("\n\n  The n changes with the setting by construction, so these are not the same\n")
cat("  profiles at every row and must not be described as such.\n")
saveRDS(SWEEP, file.path(D, "data/filter_sweep.rds"))

## ---------------------------------------------- C and D: is the widening skill?
cat("\n\n=== C: does de-restriction buy accuracy, or only spread? ===\n\n")
cat(sprintf("%-16s %10s %10s %10s %10s\n","product","RMSE elig","RMSE all","dbNSE elig","dbNSE all"))
for (p in names(PR)) { a <- stat(E,cc(p)); b <- stat(RA,cc(p))
  cat(sprintf("%-16s %10.2f %10.2f %10.2f %10.2f\n", PR[[p]], a[4],b[4],a[5],b[5])) }

cat("\n\n=== D: is the pooled rank correlation a between-stratum artefact? ===\n\n")
dm <- function(v, g) { g <- as.character(g); v - unname(tapply(v,g,mean,na.rm=TRUE)[g]) }
RA$dec <- cut(RA$sand, quantile(RA$sand, seq(0,1,.1), na.rm=TRUE), include.lowest=TRUE)
cat(sprintf("%-16s %10s %12s %14s %14s\n","product","pooled","by stratum","sand-decile","partial on sand"))
for (p in names(PR)) {
  ok <- is.finite(RA$obs) & is.finite(RA[[cc(p)]]) & !is.na(RA$dec)
  d <- RA[ok,]
  pooled <- cor(d$obs, d[[cc(p)]], method="spearman")
  strat  <- cor(dm(d$obs, d$elig), dm(d[[cc(p)]], d$elig), method="spearman")
  decl   <- cor(dm(d$obs, d$dec),  dm(d[[cc(p)]], d$dec),  method="spearman")
  rx <- resid(lm(d$obs ~ d$sand)); ry <- resid(lm(d[[cc(p)]] ~ d$sand))
  part <- cor(rx, ry, method="spearman")
  cat(sprintf("%-16s %+10.3f %+12.3f %+14.3f %+14.3f\n", PR[[p]], pooled, strat, decl, part))
}
cat("\n  If the pooled gain were real information it would survive demeaning.\n")
cat(sprintf("\n  observed median D1: %.2f cm in the eligible stratum, %.2f cm outside it\n",
    median(E$obs,na.rm=TRUE), median(RA$obs[!RA$elig],na.rm=TRUE)))
cat(sprintf("  Wilcoxon p = %.3g\n",
    suppressWarnings(wilcox.test(RA$obs ~ RA$elig)$p.value)))
cat("\nwritten: data/d1_all992.rds, data/filter_sweep.rds\n")
