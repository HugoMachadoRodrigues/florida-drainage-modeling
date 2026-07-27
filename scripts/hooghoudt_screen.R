## Analytic screen: at the drain spacings we actually derived, can the drainage
## system move any water at all?
##
## No DRAINMOD. Hooghoudt's steady-state equation is the drainage term DRAINMOD
## solves, so if the term is negligible under Hooghoudt it is negligible in the
## model, and 612 simulations would be a vertical water balance run 612 times.
##
##   q = (8 Ke de m + 4 Ke m^2) / S^2
##
##   q   drainage flux from the profile to the drains          cm/day
##   Ke  effective LATERAL saturated conductivity              cm/day
##   de  Hooghoudt equivalent depth, drain to impermeable      cm
##   m   midpoint water-table height above the drain           cm
##   S   drain spacing                                         cm
##
## q scales as 1/S^2, which is why the spacing column is not a detail.
##
## Ke is computed from the MEASURED Florida profiles, not from a textbook.
## Lateral flow runs parallel to the layering, so the effective conductivity of
## a layered profile is the thickness-weighted ARITHMETIC mean of the layer
## conductivities (the harmonic mean is the vertical case). hydroPed stores
## Ksat in cm/day; DRAINMOD wants cm/hour, and that factor of 24 is left to the
## writer, not applied here.

REPO <- "~/Documents/florida-drainage-modeling"
HYDROPED <- "~/Documents/hydroPed/inst/results/florida_evaluation_set.rds"

## Florida flatwoods reference climate, for scale only.
RAIN_MM_YR <- 1350

## ------------------------------------------------------------ Hooghoudt

## Moody's (1966) approximation to Hooghoudt's equivalent depth.
equiv_depth <- function(d, S, r) {
  ifelse(d / S <= 0.31,
         d / (1 + (d / S) * (8 / pi * log(d / r) - 3.4)),
         pi * S / (8 * (log(S / r) - 1.15)))
}

## S, m, db, d_imp, r all in cm; Ke in cm/day; returns cm/day.
q_hooghoudt <- function(S, Ke, m, db, d_imp, r = 10) {
  d  <- pmax(d_imp - db, 1)          # drain bottom to impermeable layer
  de <- equiv_depth(d, S, r)
  (8 * Ke * de * m + 4 * Ke * m^2) / S^2
}

## Spacing that would deliver a target flux. Solved numerically because de
## depends on S.
S_for_q <- function(q_target, Ke, m, db, d_imp, r = 10) {
  f <- function(S) q_hooghoudt(S, Ke, m, db, d_imp, r) - q_target
  if (f(200) < 0) return(NA_real_)                    # unattainable even at 2 m
  tryCatch(stats::uniroot(f, c(200, 5e6))$root, error = function(e) NA_real_)
}

## ------------------------------------------------- effective lateral Ke

d <- readRDS(HYDROPED)
d$ksat <- suppressWarnings(as.numeric(d$ksat))
d <- d[is.finite(d$ksat) & d$ksat > 0 &
       is.finite(d$hzn_top) & is.finite(d$hzn_bot) & d$hzn_bot > d$hzn_top, ]

## Thickness-weighted arithmetic mean over the profile down to the drain depth.
Ke_profile <- function(dat, to_cm) {
  s <- split(dat, dat$profile_id)
  v <- vapply(s, function(p) {
    top <- pmax(p$hzn_top, 0); bot <- pmin(p$hzn_bot, to_cm)
    t <- bot - top; ok <- t > 0
    if (!any(ok)) return(NA_real_)
    sum(p$ksat[ok] * t[ok]) / sum(t[ok])
  }, numeric(1))
  v[is.finite(v)]
}

cat("=== effective LATERAL Ke from measured Florida profiles (cm/day) ===\n")
cat("thickness-weighted arithmetic mean, surface to drain depth\n\n")
KE <- list()
for (db in c(75, 100, 150)) {
  v <- Ke_profile(d, db)
  sp <- Ke_profile(d[d$profile_id %in% unique(d$profile_id[d$is_spodic]), ], db)
  KE[[as.character(db)]] <- list(all = v, spodic = sp)
  cat(sprintf("to %3d cm  all profiles   n=%4d  q10=%7.1f  q25=%7.1f  median=%7.1f  q75=%7.1f\n",
              db, length(v), quantile(v, .1), quantile(v, .25), median(v), quantile(v, .75)))
  cat(sprintf("           spodic only    n=%4d  q10=%7.1f  q25=%7.1f  median=%7.1f  q75=%7.1f\n",
              length(sp), quantile(sp, .1), quantile(sp, .25), median(sp), quantile(sp, .75)))
}

## ------------------------------------------- the measured Ke is not credible
##
## The measured A and E horizons are 93 and 97 percent sand with theta_s 0.44
## and 0.38, and their median laboratory Ksat is 23 cm/day, which is 0.96 cm/hour.
## A fine sand of that texture does not conduct at 1 cm/hour. gSSURGO assigns the
## same layers a median 793 cm/day and POLARIS 454 cm/day, thirty and twenty
## times higher. `ksat_field` is empty for all 6,041 layers and `ksat_method` is
## unknown for all 6,008 Florida records, so what is stored is small-core
## laboratory Ksat, which is a different quantity from the field-effective
## LATERAL conductivity Hooghoudt needs and is known to underestimate it in
## structured sands by an order of magnitude or more.
##
## The screen is therefore run across a Ke range that brackets both, and the
## discrepancy is reported rather than resolved. It is itself a finding: the
## study's "measured" treatment arm and its "mapped" arms disagree by a factor
## of thirty on the parameter that governs lateral drainage.

KE_LAB <- median(KE[["100"]]$all)
KE_SPO <- median(KE[["100"]]$spodic)
KE_SET <- c(`lab core, measured` = KE_LAB,
            `lab core, spodic profiles` = KE_SPO,
            `POLARIS median` = 454,
            `gSSURGO median` = 793)

## --------------------------------------------- q across the spacing range

db    <- 100     # ditch depth, cm
m     <- 100     # water table AT THE SURFACE midway between drains: the maximum
D_SHAL <- 200    # impermeable layer: spodic / shallow restrictive
D_DEEP <- 600    # impermeable layer: below the surficial aquifer

cat(sprintf("\n\n=== maximum drainage flux, drain depth %d cm, water table AT THE SURFACE ===\n", db))
cat("Upper bound. Any real water table sits lower and drains less.\n")
cat(sprintf("Impermeable layer at %d cm. Units mm/day.\n\n", D_SHAL))
S_grid <- c(50, 100, 164, 200, 400, 800, 1369, 5000, 303106)   # m
cat(sprintf("%10s |", "spacing (m)"))
for (nm in names(KE_SET)) cat(sprintf(" %12s", substr(nm, 1, 12))); cat("\n")
cat(sprintf("%10s |", "Ke cm/day"))
for (Ke in KE_SET) cat(sprintf(" %12.0f", Ke)); cat("\n")
cat(strrep("-", 11 + 13 * length(KE_SET)), "\n")
for (S_m in S_grid) {
  cat(sprintf("%10s |", format(S_m, big.mark = ",")))
  for (Ke in KE_SET)
    cat(sprintf(" %12.3g", q_hooghoudt(S_m * 100, Ke, m, db, D_SHAL, 10) * 10))
  cat("\n")
}
cat(sprintf("\nFor scale: mean annual rainfall %d mm = %.1f mm/day averaged over the year.\n",
            RAIN_MM_YR, RAIN_MM_YR / 365))
cat("A conventional agricultural drainage coefficient is 10 to 25 mm/day.\n")
cat("The old spacing column had a median of 1,369 m; the re-derived one 164 m.\n")

## ---------------------------------------- spacing needed for a real system

cat("\n\n=== spacing that delivers a 10 mm/day drainage coefficient ===\n\n")
for (nm in names(KE_SET)) {
  Ke <- KE_SET[[nm]]
  s1 <- S_for_q(1.0, Ke, m, db, D_SHAL, 10)
  s2 <- S_for_q(1.0, Ke, m, db, D_DEEP, 10)
  cat(sprintf("  Ke = %6.0f cm/day (%-25s)  impermeable 200 cm: %8s   600 cm: %8s\n",
              Ke, nm,
              if (is.na(s1)) "none" else sprintf("%.0f m", s1 / 100),
              if (is.na(s2)) "none" else sprintf("%.0f m", s2 / 100)))
}

## --------------------------------------- applied to the actual well set

gf <- file.path(REPO, "data/florida_well_geometry.csv")
if (file.exists(gf)) {
  g <- read.csv(gf, colClasses = c(site_no = "character"))
  cat("\n\n=== applied to the wells, old spacing vs re-derived ===\n")
  cat("q_max in mm/day, water table at the surface, impermeable at 200 cm.\n\n")
  cat(sprintf("%-16s %-26s %8s %10s %10s %s\n", "spacing column",
              "Ke", "n", "median", "q75", "reach 10 mm/d"))
  for (col in c("spacing_m_OLD", "spacing_2000m")) {
    for (nm in c("lab core, measured", "gSSURGO median")) {
      S <- g[[col]] * 100
      q <- q_hooghoudt(S, KE_SET[[nm]], m, db, D_SHAL, 10) * 10
      ok <- is.finite(q)
      cat(sprintf("%-16s %-26s %8d %10.3g %10.3g %6d of %d\n", col, nm,
                  sum(ok), median(q[ok]), quantile(q[ok], .75),
                  sum(q[ok] >= 10), sum(ok)))
    }
  }
  if ("admissible" %in% names(g)) {
    a <- g[which(g$admissible), ]
    cat(sprintf("\nadmissible subset (n = %d), re-derived spacing:\n", nrow(a)))
    for (nm in names(KE_SET)) {
      q <- q_hooghoudt(a$spacing_2000m * 100, KE_SET[[nm]], m, db, D_SHAL, 10) * 10
      cat(sprintf("  %-26s q_max median %8.3g mm/day   reach 10 mm/d: %d of %d\n",
                  nm, median(q), sum(q >= 10), length(q)))
    }
  }
} else {
  cat("\n\n(data/florida_well_geometry.csv not present; run scripts/well_geometry.R first)\n")
}
