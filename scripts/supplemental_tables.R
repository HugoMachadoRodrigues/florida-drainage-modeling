## Supplemental Tables S2, S3 and S4, emitted as markdown ready to paste.
##
##   S2  retention bias at each measured head under five population definitions,
##       which is what backs the sensitivity claim in Section 3.1
##   S3  the discrimination statistics recomputed on the 84 profiles for which
##       all six products supply complete parameters, so the cross-product
##       comparison is not confounded by differing coverage
##   S4  the three-way orthogonal partition of the drained-porosity error into
##       amplitude, depth displacement and irreducible shape
##
## S4 is recomputed here on the ELIGIBLE SANDY POPULATION. The earlier version in
## paper2_allprofiles.R ran on every profile with at least two measured layers,
## with no textural filter, which is not the population this manuscript defines.

suppressWarnings(suppressMessages(library(stats)))
set.seed(20260728)
D <- "~/Documents/florida-drainage-modeling"
OUT <- file.path(D, "manuscript/supplemental_material.md")
TAX <- file.path(D, "data/series_taxonomy.csv")
m <- readRDS(file.path(D, "data/final_sandy_set.rds"))
R <- readRDS(file.path(D, "data/d1_all_eligible.rds"))
num <- function(x) suppressWarnings(as.numeric(x))
vg <- function(h,a,n,tr,ts) tr + (ts - tr) / (1 + (a*h)^n)^(1 - 1/n)
for (k in c("alpha","npar","theta_r","theta_s","hzn_top","hzn_bot","sand","silt","clay"))
  m[[k]] <- num(m[[k]])
m$compound <- grepl("/", m$hzn_desgn)
m$usda <- ifelse(m$sand >= 85 & (m$silt + 1.5*m$clay) < 15, "sand",
          ifelse(m$sand >= 70 & m$sand < 91 & (m$silt + 1.5*m$clay) >= 15 &
                 (m$silt + 2*m$clay) < 30, "loamy sand", "other"))

HD  <- c(3.5, 20, 30, 45, 60, 80, 100, 150, 200, 345)
HDL <- c(4, 20, 30, 45, 60, 80, 100, 150, 200, 345)          # as printed
DG  <- 1:150; HG <- seq(0.5, 149.5, 1)
PR  <- c(polaris = "POLARIS", ssurgo = "gSSURGO", rosetta = "ROSETTA 3",
         solus_rosetta = "SOLUS100 + ROSETTA 3", schaap = "Schaap et al.",
         cogtf = "CoGTF")
gp <- function(s, p, w) num(s[[paste0(p, "_", w)]])
con <- file(OUT, "w"); wr <- function(...) cat(..., "\n", sep = "", file = con)

## ==================================================================== front
wr("# Supplemental Material")
wr("")
wr("**Soil hydraulic products reproduce median water-release depth but not its ",
   "variation among Florida sandy profiles**")
wr("")
wr("H. R. Machado and G. Golmohammadi")
wr("")
wr("Contents: 4 tables, 0 figures.")
wr("")
wr("*Supplemental material undergoes peer review at Vadose Zone Journal but is ",
   "**not** copy-edited — Wiley states that supporting information \"will not be ",
   "copyedited, checked, or changed from its original format\" and it is not seen ",
   "at proof stage. Proofread this file before submission.*")
wr("")
wr("---")
wr("")

## ==================================================================== S1
tx <- read.csv(TAX, stringsAsFactors = FALSE)
m$ort <- tx$ortstein[match(m$ssurgo_compname, tx$series)]
sp <- m[which(m$is_spodic & m$sand >= 85), ]
tb <- sort(table(sp$ssurgo_compname), decreasing = TRUE)
wr("## Supplemental Table S1")
wr("")
wr("USDA soil series occurring at the sampled coordinates, from the gSSURGO ",
   "map-unit component, with the taxonomic class read verbatim from each series' ",
   "Official Series Description (USDA-NRCS, retrieved 27 July 2026). *n* is the ",
   "number of spodic (Bh) horizons **within the evaluated population**, that is ",
   "among the ", nrow(sp), " spodic layers containing at least 85% sand. Series ",
   "carrying the `ortstein` family modifier are marked; that modifier is applied ",
   "when the spodic horizon is at least 25 mm thick and at least 50% cemented ",
   "(Soil Survey Staff, 2022). They account for ",
   sum(sp$ort == "yes", na.rm = TRUE), " layers, ",
   sprintf("%.1f%%", 100*mean(sp$ort == "yes", na.rm = TRUE)), " of the spodic ",
   "stratum, which is the basis for the statement in Section 3.5 that cementation ",
   "is documented for only a small part of the material.")
wr("")
wr("The series is the soil map's component at the coordinate, not the sampled ",
   "pedon's own classification, and the two can disagree. \"Electra variant\" has ",
   "no Official Series Description; the class of ELECTRA is given for it, and a ",
   "variant is by definition outside the series range.")
wr("")
wr("| Series | *n* | Taxonomic class | ortstein |")
wr("|---|---|---|---|")
for (nm in names(tb)) {
  j <- match(nm, tx$series)
  wr("| ", nm, " | ", tb[[nm]], " | ", if (is.na(j)) "*not resolved*" else tx$taxonomic_class[j],
     " | ", if (!is.na(j) && tx$ortstein[j] == "yes") "yes" else "", " |")
}
wr("")
wr("Total ", sum(tb), " of the ", nrow(sp), " spodic layers in the evaluated ",
   "population, across ", length(tb), " series; the remaining ", nrow(sp) - sum(tb),
   " fall at coordinates for which no gSSURGO map-unit component name was ",
   "returned and are therefore unresolved to a series.")
wr("")
wr("---")
wr("")

## ==================================================================== S2
wr("## Supplemental Table S2")
wr("")
wr(" Median difference in volumetric water content, ",
   "product minus measured (cm³ cm⁻³), at ten standardised pressure heads, under ",
   "five definitions of the evaluated population. Positive values indicate the ",
   "product is too wet. The sign of every product, the ordering among products, ",
   "and the pressure head at which each product's bias peaks are unchanged across ",
   "all five. CoGTF is the training-domain benchmark, not a product under test.")
wr("")
POPS <- list(
  "(a) sand ≥ 85% — the population used in the main text" = which(m$sand >= 85),
  "(b) sand ≥ 92% and clay ≤ 6%" = which(m$sand >= 92 & m$clay <= 6),
  "(c) USDA texture class *sand*" = which(m$usda == "sand"),
  "(d) USDA texture class *loamy sand*" = which(m$usda == "loamy sand"),
  "(e) sand ≥ 85%, compound horizon designations excluded" =
    which(m$sand >= 85 & !m$compound))
for (nm in names(POPS)) {
  s <- m[POPS[[nm]], ]
  wr("*", nm, "* — ", format(nrow(s), big.mark = ","), " layers")
  wr("")
  wr("| Head (cm) | ", paste(HDL, collapse = " | "), " |")
  wr("|---|", paste(rep("---", length(HDL)), collapse = "|"), "|")
  wr("| Measured θ | ", paste(sprintf("%.3f", vapply(HD, function(h)
     median(s[[paste0("w.", h)]], na.rm = TRUE), numeric(1))), collapse = " | "), " |")
  for (p in names(PR)) {
    b <- vapply(HD, function(h) median(vg(h, gp(s,p,"alpha"), gp(s,p,"npar"),
         gp(s,p,"theta_r"), gp(s,p,"theta_s")) - s[[paste0("w.", h)]],
         na.rm = TRUE), numeric(1))
    wr("| ", PR[[p]], if (p == "cogtf") " \\*" else "", " | ",
       paste(sprintf("%+.3f", b), collapse = " | "), " |")
  }
  j <- vapply(names(PR), function(p) {
    b <- vapply(HD, function(h) median(vg(h, gp(s,p,"alpha"), gp(s,p,"npar"),
         gp(s,p,"theta_r"), gp(s,p,"theta_s")) - s[[paste0("w.", h)]],
         na.rm = TRUE), numeric(1)); HDL[which.max(abs(b))] }, numeric(1))
  wr("")
  wr("Peak absolute bias at: ",
     paste(sprintf("%s %g cm", PR, j), collapse = "; "), ".")
  wr("")
}

## ==================================================================== S3
lin <- function(x, y) {
  n <- length(x); m1 <- mean(x); m2 <- mean(y)
  s1 <- sd(x)*sqrt((n-1)/n); s2 <- sd(y)*sqrt((n-1)/n)
  r <- mean((x-m1)*(y-m2))/(s1*s2); v <- s2/s1; u <- (m2-m1)/sqrt(s1*s2)
  c(rho_c = r*2/(v+1/v+u^2), r = r, Cb = 2/(v+1/v+u^2), v = v, u = u)
}
common <- Reduce(`&`, lapply(c("raw_log", names(PR)), function(p) is.finite(R[[p]])))
wr("## Supplemental Table S3")
wr("")
wr("Agreement, dispersion and discrimination for ",
   "*D*₁ recomputed on the ", sum(common), " profiles for which all six products ",
   "supply a complete parameter set for every layer. Coverage differs among ",
   "products in the main analysis (229 to 578 profiles), so this table removes any ",
   "possibility that the differences among products reflect different populations. ",
   "It is a sensitivity analysis and not the primary result, because restricting to ",
   "the common set discards most of the data. Every conclusion in Section 3.4 holds: ",
   "the external products remain uncorrelated with the observations or weakly ",
   "inverse, and only the training-domain benchmark tracks them.")
wr("")
wr("| Product | *n* | Median (cm) | *r* | Spearman ρ | Slope | SD ratio | IQR ratio | ρ~c~ |")
wr("|---|---|---|---|---|---|---|---|---|")
x0 <- R$raw_log[common]
wr("| Measured | ", sum(common), " | ", sprintf("%.1f", median(x0)),
   " | — | — | — | — | — | — |")
for (p in names(PR)) {
  y <- R[[p]][common]; L <- lin(x0, y)
  wr("| ", PR[[p]], if (p == "cogtf") " \\*" else "", " | ", length(y), " | ",
     sprintf("%.1f | %+.2f | %+.2f | %+.2f | %.2f | %.2f | %+.3f |",
             median(y), L[["r"]], cor(x0, y, method = "spearman"),
             unname(coef(lm(y ~ x0))[2]), sd(y)/sd(x0), IQR(y)/IQR(x0), L[["rho_c"]]))
}
wr("")
wr("\\* Training-domain benchmark, not a product under test. SD, standard ",
   "deviation; IQR, interquartile range; ρ~c~, Lin's concordance correlation ",
   "coefficient.")
wr("")

## ==================================================================== S4
LAM <- exp(seq(log(0.05), log(20), length.out = 161))
Vd <- function(TS, TH) vapply(DG, function(dd) sum(TS[1:dd] - TH[cbind(1:dd, dd:1)]), numeric(1))
partition <- function(vp, vm) {
  nrm2 <- sum(vm^2); if (!is.finite(nrm2) || nrm2 <= 0) return(rep(NA_real_, 4))
  c1 <- sum(vp*vm)/nrm2
  s_c <- sqrt(sum((vp - c1*vm)^2)/nrm2)
  best <- c(Inf, NA)
  for (lam in LAM) {
    dd <- DG/lam; k <- dd >= 1 & dd <= 150; if (sum(k) < 40) next
    vmr <- approx(DG, vm, xout = dd[k])$y
    y <- vp[k]; ok <- is.finite(vmr) & is.finite(y)
    if (sum(ok) < 40 || sum(vmr[ok]^2) <= 0) next
    ch <- sum(y[ok]*vmr[ok])/sum(vmr[ok]^2)
    rss <- sum((y[ok] - ch*vmr[ok])^2)/sum(ok)*length(vm)
    if (rss < best[1]) best <- c(rss, lam)
  }
  irr <- sqrt(best[1]/nrm2)
  c(abs(c1 - 1), sqrt(max(s_c^2 - irr^2, 0)), irr, best[2])
}
elig <- R$profile_id
rows <- list()
for (i in seq_along(elig)) {
  q <- elig[i]
  ix <- which(m$profile_id == q); ix <- ix[order(m$hzn_top[ix])]
  if (any(!is.finite(m$hzn_top[ix]) | !is.finite(m$hzn_bot[ix]))) next
  li <- vapply(HG, function(z) {
    j <- which(m$hzn_top[ix] <= z & m$hzn_bot[ix] > z)
    if (length(j)) j[1] else
      which.min(ifelse(z < m$hzn_top[ix], m$hzn_top[ix]-z, z-m$hzn_bot[ix]))}, 1L)
  rw <- ix[li]
  ## Guard over ALL layers of the profile, matching d1_full_and_dispersion.R, so
  ## S4 reports the same population as Tables 1 and 5. Guarding only the layers
  ## that reach into the top 150 cm would admit 7 more profiles and make the
  ## supplemental disagree with the main text on n.
  mk <- function(a, n, tr, ts, guard = TRUE) {
    if (guard) { A0 <- a[ix]; N0 <- n[ix]
      if (any(!is.finite(A0)|A0<=0|!is.finite(N0)|N0<=1)) return(NULL) }
    A <- a[rw]; N <- n[rw]; TR <- tr[rw]; TS <- ts[rw]
    if (any(!is.finite(A)|A<=0|!is.finite(N)|N<=1|!is.finite(TR)|!is.finite(TS))) return(NULL)
    Vd(TS, TR + (TS-TR)/(1 + outer(A, HG)^N)^(1-1/N))
  }
  vm <- mk(m$alpha, m$npar, m$theta_r, m$theta_s, guard = FALSE); if (is.null(vm)) next
  sm <- diff(c(0, vm))
  for (p in names(PR)) {
    vp <- mk(gp(m,p,"alpha"), gp(m,p,"npar"), gp(m,p,"theta_r"), gp(m,p,"theta_s"))
    if (is.null(vp)) next
    ps <- partition(diff(c(0, vp)), sm)
    rows[[length(rows)+1]] <- data.frame(product = p, amp = ps[1], disp = ps[2],
                                         irr = ps[3], lam = ps[4])
  }
  if (i %% 100 == 0) message(sprintf("  S4 %d/%d", i, length(elig)))
}
P <- do.call(rbind, rows)
saveRDS(P, file.path(D, "data/partition_eligible.rds"))

wr("## Supplemental Table S4")
wr("")
wr("Three-way orthogonal partition of the ",
   "drainable-porosity error over the eligible sandy profiles. Fitting a single ",
   "amplitude factor *c* by projection gives a residual orthogonal to the ",
   "measurements, so squared amplitude and squared residual add exactly. Because an ",
   "error in α rescales the pressure-head axis, and suction above a hydrostatic ",
   "water table equals height above it, part of that residual is a relocation along ",
   "the depth axis that no amplitude factor can absorb; refitting over ",
   "*V*~p~(*d*) ≈ *c*·*V*~m~(*d*/λ) separates it. Shares are computed per profile, ",
   "where they sum to unity by construction, then averaged; 95% intervals are 2,000 ",
   "bootstrap resamples of profiles. λ below unity means the product releases the ",
   "same volume at a shallower water table.")
wr("")
wr("| Product | *n* | Amplitude | Depth displacement | Irreducible shape | Median λ |")
wr("|---|---|---|---|---|---|")
for (p in names(PR)) {
  x <- P[P$product == p & is.finite(P$amp) & is.finite(P$disp) & is.finite(P$irr), ]
  if (nrow(x) < 10) next
  t2 <- x$amp^2 + x$disp^2 + x$irr^2
  S <- cbind(x$amp^2/t2, x$disp^2/t2, x$irr^2/t2)
  bb <- replicate(2000, colMeans(S[sample(nrow(S), nrow(S), TRUE), , drop = FALSE]))
  pt <- colMeans(S); lo <- apply(bb, 1, quantile, .025); hi <- apply(bb, 1, quantile, .975)
  wr("| ", PR[[p]], if (p == "cogtf") " \\*" else "", " | ", nrow(x), " | ",
     paste(sprintf("%.2f (%.2f–%.2f)", pt, lo, hi), collapse = " | "),
     sprintf(" | %.2f |", median(x$lam, na.rm = TRUE)))
}
wr("")
wr("\\* Training-domain benchmark, not a product under test.")
wr("")
wr("This partition is reported as a diagnostic, not as a new metric. It is the ",
   "diagnostic form of relaxed similar-media scaling (Miller & Miller, 1956; ",
   "Warrick et al., 1977), with Kosugi and Hopmans (1998) supplying the basis for ",
   "reading the post-scaling residual as a shape mismatch, since scaling succeeds ",
   "only when shape is common. The known limitations of similar-media theory applied ",
   "to natural soils (Sadeghi et al., 2016) apply: a single horizontal factor is a ",
   "strong restriction, and a depth-dependent warp would fit better and mean less.")
close(con)
cat("written:", OUT, "\n")
