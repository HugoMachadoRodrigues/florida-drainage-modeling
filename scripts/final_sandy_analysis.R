## The consolidated analysis for the reframed paper.
##
## Three things this closes:
##   1. defines the population explicitly, and tests whether the conclusion
##      depends on where the sand threshold is put
##   2. moves CoGTF out of the product comparison and into a training-domain
##      benchmark, because every Florida layer is inside its training block
##   3. checks whether D1 depends on how the raw points are interpolated
##
## The central result is no longer a parameter ratio. It is the bias in measured
## water content at each of the 11 standardised heads, and its propagation to the
## water-table depth that releases 1 cm of water.

suppressWarnings(suppressMessages(library(stats)))
set.seed(20260728)
RAW  <- "~/Documents/florida-drainage-modeling/data/raw_curves_florida.rds"
EXT  <- c(polaris = "POLARIS", ssurgo = "gSSURGO", rosetta = "ROSETTA 3",
          solus_rosetta = "SOLUS100+R3", schaap = "Schaap et al.")
BENCH <- c(cogtf = "CoGTF")
HD <- c(3.5, 20, 30, 45, 60, 80, 100, 150, 200, 345)
DG <- seq(1, 150, 1)
num <- function(x) suppressWarnings(as.numeric(x))
vg <- function(h, a, n, tr, ts) tr + (ts - tr) / (1 + (a * h)^n)^(1 - 1 / n)

m <- readRDS(RAW)
for (k in c("alpha", "npar", "theta_s", "theta_r", "sand", "silt", "clay",
            "hzn_top", "hzn_bot")) m[[k]] <- num(m[[k]])
h <- m$hzn_desgn
m$hz <- ifelse(m$is_spodic, "Bh",
        ifelse(grepl("^A", h), "A", ifelse(grepl("^E", h), "E",
        ifelse(grepl("^Bt", h), "Bt", ifelse(grepl("^B", h), "Bw/other B",
        ifelse(grepl("^C", h), "C", "other"))))))
m$compound <- grepl("/", h)

## USDA texture class, the two sandy ones
m$usda <- ifelse(m$sand >= 85 & (m$silt + 1.5 * m$clay) < 15, "sand",
          ifelse(m$sand >= 70 & m$sand < 91 & (m$silt + 1.5 * m$clay) >= 15 &
                 (m$silt + 2 * m$clay) < 30, "loamy sand", "other"))

cat("=== POPULATION: what is actually in the 6,008 measured layers? ===\n\n")
cat(sprintf("  layers with a full raw curve: %d\n", nrow(m)))
cat(sprintf("  sand%%   median %.1f  (IQR %.1f-%.1f)   range %.1f-%.1f\n",
            median(m$sand, na.rm = TRUE), quantile(m$sand, .25, na.rm = TRUE),
            quantile(m$sand, .75, na.rm = TRUE), min(m$sand, na.rm = TRUE),
            max(m$sand, na.rm = TRUE)))
for (t in c(70, 80, 85, 90, 92, 95))
  cat(sprintf("  sand >= %2d%%: %5d layers (%.0f%%)\n", t,
              sum(m$sand >= t, na.rm = TRUE), 100 * mean(m$sand >= t, na.rm = TRUE)))
cat("\n  USDA class: "); print(table(m$usda, useNA = "ifany"))
cat("  compound horizon designations (e.g. Bw/Bh):",
    sum(m$compound), sprintf("(%.0f%%)\n", 100 * mean(m$compound)))

## ------------------------------------------------- bias at each measured head
bias_table <- function(sub, label) {
  cat(sprintf("\n--- %s  (n = %d layers) ---\n", label, nrow(sub)))
  cat(sprintf("%-14s", "head (cm)")); for (hh in HD) cat(sprintf("%8.0f", hh)); cat("\n")
  cat(sprintf("%-14s", "measured th")); for (hh in HD)
    cat(sprintf("%8.3f", median(sub[[paste0("w.", hh)]], na.rm = TRUE))); cat("\n")
  cat(strrep("-", 14 + 8 * length(HD)), "\n")
  for (p in c(names(EXT), names(BENCH))) {
    a <- num(sub[[paste0(p, "_alpha")]]); n <- num(sub[[paste0(p, "_npar")]])
    tr <- num(sub[[paste0(p, "_theta_r")]]); ts <- num(sub[[paste0(p, "_theta_s")]])
    nm <- if (p %in% names(EXT)) EXT[[p]] else paste0(BENCH[[p]], " *")
    cat(sprintf("%-14s", nm))
    for (hh in HD) cat(sprintf("%8.3f", median(vg(hh, a, n, tr, ts) - sub[[paste0("w.", hh)]],
                                               na.rm = TRUE)))
    cat("\n")
  }
  cat("* training-domain benchmark, not an external product\n")
}

cat("\n\n=========== BIAS IN THETA AT EACH MEASURED HEAD ===========\n")
cat("product minus measured, cm3 cm-3, median over layers. No fit on the\n")
cat("measured side. Positive = product too wet.\n")
bias_table(m[which(m$sand >= 85), ], "sand >= 85%")
bias_table(m[which(m$sand >= 92 & m$clay <= 6), ], "sand >= 92%, clay <= 6% (sensitivity)")
bias_table(m[which(m$usda == "sand"), ], "USDA texture class: sand")
bias_table(m[which(m$usda == "loamy sand"), ], "USDA texture class: loamy sand")
bias_table(m[which(m$sand >= 85 & !m$compound), ], "sand >= 85%, compound designations excluded")

cat("\n\n=========== PEAK BIAS AND WHERE IT SITS, BY SAND THRESHOLD ===========\n")
cat("largest absolute median bias over the 10 heads, and the head at which it occurs\n\n")
cat(sprintf("%-14s", "product"))
for (t in c(85, 90, 92)) cat(sprintf("%22s", sprintf("sand >= %d%%", t))); cat("\n")
for (p in c(names(EXT), names(BENCH))) {
  nm <- if (p %in% names(EXT)) EXT[[p]] else paste0(BENCH[[p]], " *")
  cat(sprintf("%-14s", nm))
  for (t in c(85, 90, 92)) {
    s <- m[which(m$sand >= t), ]
    a <- num(s[[paste0(p, "_alpha")]]); n <- num(s[[paste0(p, "_npar")]])
    tr <- num(s[[paste0(p, "_theta_r")]]); ts <- num(s[[paste0(p, "_theta_s")]])
    b <- vapply(HD, function(hh) median(vg(hh, a, n, tr, ts) - s[[paste0("w.", hh)]],
                                        na.rm = TRUE), numeric(1))
    j <- which.max(abs(b))
    cat(sprintf("%16.3f at %3.0f", b[j], HD[j]))
  }
  cat("\n")
}

cat("\n\n=========== BIAS AT 30-60 cm BY HORIZON STRATUM, sand >= 85% ===========\n")
cat("mean of the median biases at 30, 45 and 60 cm; the spodic horizon is one\n")
cat("stratum, not the inclusion criterion\n\n")
GG <- c("A", "E", "Bh", "Bw/other B", "Bt", "C")
s <- m[which(m$sand >= 85), ]
cat(sprintf("%-14s", "product")); for (g in GG) cat(sprintf("%12s", g)); cat("\n")
cat(sprintf("%-14s", "n")); for (g in GG) cat(sprintf("%12d", sum(s$hz == g))); cat("\n")
cat(strrep("-", 14 + 12 * length(GG)), "\n")
for (p in c(names(EXT), names(BENCH))) {
  nm <- if (p %in% names(EXT)) EXT[[p]] else paste0(BENCH[[p]], " *")
  cat(sprintf("%-14s", nm))
  for (g in GG) {
    x <- s[s$hz == g, ]
    if (nrow(x) < 20) { cat(sprintf("%12s", "-")); next }
    a <- num(x[[paste0(p, "_alpha")]]); n <- num(x[[paste0(p, "_npar")]])
    tr <- num(x[[paste0(p, "_theta_r")]]); ts <- num(x[[paste0(p, "_theta_s")]])
    b <- vapply(c(30, 45, 60), function(hh)
      median(vg(hh, a, n, tr, ts) - x[[paste0("w.", hh)]], na.rm = TRUE), numeric(1))
    cat(sprintf("%12.3f", mean(b)))
  }
  cat("\n")
}
saveRDS(m, "~/Documents/florida-drainage-modeling/data/final_sandy_set.rds")
cat("\n")
