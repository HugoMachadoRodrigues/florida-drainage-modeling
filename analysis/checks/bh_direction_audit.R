## Does a product place the Bh horizon drier than its own E, or does it
## under-predict the wetting from E to Bh? These are different claims and the
## manuscript has been making the first while computing the second.
##
## bias = predicted - measured. The stored count is mean(bias_Bh < bias_E), and
##
##     bias_Bh < bias_E   <=>   pred_Bh - pred_E  <  meas_Bh - meas_E
##
## which says the predicted Bh-minus-E contrast falls short of the measured one.
## It says nothing about the sign of pred_Bh - pred_E. If these soils hold MORE
## water in Bh than in E, as illuviation of organic matter and aluminium would
## give, then a product can place Bh wetter than E and still satisfy the
## inequality, simply by not placing it wetter enough.
##
## Four quantities are computed here on identical profiles, and the second is
## the one the manuscript has been quoting:
##
##   A  mean(pred_Bh < pred_E)              "places Bh drier than its own E"
##   B  mean(bias_Bh < bias_E)              "under-predicts the E to Bh increase"
##   C  mean(meas_Bh > meas_E)              what the measurements actually do
##   D  mean(|bias_Bh| > |bias_E|)          "the Bh error is larger"
##
## Everything is run twice, once on all layers as the stored script does and once
## after the physical parameter screen the rest of the paper applies, because the
## Bh analysis is the one place that screen was never applied.

suppressWarnings(suppressMessages(library(stats)))
set.seed(20260728)
D <- "~/Documents/florida-drainage-modeling"
m <- readRDS(file.path(D, "data/final_sandy_set.rds"))
num <- function(x) suppressWarnings(as.numeric(x))
vg <- function(h,a,n,tr,ts) tr + (ts-tr)/(1+(a*h)^n)^(1-1/n)
for (k in c("alpha","npar","theta_r","theta_s","sand")) m[[k]] <- num(m[[k]])

PR <- c(polaris="POLARIS", ssurgo="gSSURGO", rosetta="ROSETTA 3",
        solus_rosetta="SOLUS100+R3", schaap="Schaap", cogtf="CoGTF*")
HH <- c(30, 45, 60)
ALPHA_LO <- 1e-4; ALPHA_HI <- 0.5; TS_LO <- 0.15; TS_HI <- 0.80
admissible <- function(p, df) {
  g <- function(w) num(df[[paste0(p,"_",w)]])
  a <- g("alpha"); n <- g("npar"); tr <- g("theta_r"); ts <- g("theta_s")
  ok <- is.finite(a) & is.finite(n) & is.finite(tr) & is.finite(ts) &
        a >= ALPHA_LO & a <= ALPHA_HI & n > 1 & ts > tr & ts >= TS_LO & ts <= TS_HI
  if (p == "schaap") ok <- ok & !(a == 1 | n == 1 | ts == 0)
  ok
}

s <- m[which(m$sand >= 85), ]
hd <- s$hzn_desgn
s$hz <- ifelse(s$is_spodic, "Bh", ifelse(grepl("^E", hd), "E", "other"))
meas3 <- rowMeans(sapply(HH, function(h) s[[paste0("w.", h)]]))

pairs_for <- function(p, screen) {
  g <- function(w) num(s[[paste0(p,"_",w)]])
  pred3 <- rowMeans(sapply(HH, function(h) vg(h, g("alpha"), g("npar"), g("theta_r"), g("theta_s"))))
  keep <- is.finite(pred3) & is.finite(meas3)
  if (screen) keep <- keep & admissible(p, s)
  per <- function(hz, v) tapply(v[s$hz == hz & keep], s$profile_id[s$hz == hz & keep], median)
  pb <- per("Bh", pred3); pe <- per("E", pred3)
  mb <- per("Bh", meas3); me <- per("E", meas3)
  cm <- Reduce(intersect, list(names(pb), names(pe), names(mb), names(me)))
  data.frame(profile_id = cm,
             pred_bh = as.numeric(pb[cm]), pred_e = as.numeric(pe[cm]),
             meas_bh = as.numeric(mb[cm]), meas_e = as.numeric(me[cm]))
}

ci <- function(v, B = 2000) { b <- replicate(B, mean(sample(v, length(v), TRUE)))
  100 * unname(quantile(b, c(.025, .975))) }

run <- function(screen) {
  cat(sprintf("\n=== %s the physical parameter screen ===\n\n",
              if (screen) "AFTER" else "WITHOUT"))
  cat(sprintf("%-13s %6s | %22s | %22s | %22s | %10s\n", "product", "pairs",
              "A pred_Bh < pred_E", "B bias_Bh < bias_E", "C meas_Bh > meas_E",
              "D |bias| up"))
  R <- NULL
  for (p in names(PR)) {
    x <- pairs_for(p, screen)
    bb <- x$pred_bh - x$meas_bh; be <- x$pred_e - x$meas_e
    A <- x$pred_bh < x$pred_e
    B <- bb < be
    C <- x$meas_bh > x$meas_e
    Dd <- abs(bb) > abs(be)
    a <- ci(A); b <- ci(B); d <- ci(Dd)
    R <- rbind(R, data.frame(product = PR[[p]], n = nrow(x),
                             A = 100*mean(A), A_lo = a[1], A_hi = a[2],
                             B = 100*mean(B), B_lo = b[1], B_hi = b[2],
                             C = 100*mean(C),
                             D = 100*mean(Dd), D_lo = d[1], D_hi = d[2]))
    cat(sprintf("%-13s %6d | %6.0f%% (%3.0f-%3.0f) of them | %6.0f%% (%3.0f-%3.0f) of them | %13.0f%% | %6.0f%%\n",
                PR[[p]], nrow(x), 100*mean(A), a[1], a[2], 100*mean(B), b[1], b[2],
                100*mean(C), 100*mean(Dd)))
  }
  R
}

cat("A = the claim the manuscript makes.  B = the number the manuscript quotes.\n")
cat("C = what the measurements do.  D = the magnitude claim, unaffected.\n")
NOSCREEN <- run(FALSE)
SCREEN   <- run(TRUE)

cat("\n\n=== the measured contrast, which decides how B must be read ===\n\n")
x <- pairs_for("rosetta", TRUE)
cat(sprintf("  measured Bh minus E over %d paired profiles: median %+.3f cm3 cm-3\n",
            nrow(x), median(x$meas_bh - x$meas_e)))
cat(sprintf("  the measurements place Bh WETTER than E in %.0f%% of them\n",
            100*mean(x$meas_bh > x$meas_e)))
cat("\n  So B counts profiles in which the product fails to reproduce an increase\n")
cat("  in retention from E to Bh, not profiles in which it inverts the order.\n")

cat("\n\n=== what the screen costs, pair by pair ===\n\n")
cat(sprintf("%-13s %10s %10s %10s\n", "product", "no screen", "screened", "lost"))
for (i in seq_len(nrow(SCREEN)))
  cat(sprintf("%-13s %10d %10d %10d\n", SCREEN$product[i], NOSCREEN$n[i], SCREEN$n[i],
              NOSCREEN$n[i] - SCREEN$n[i]))

saveRDS(list(noscreen = NOSCREEN, screened = SCREEN),
        file.path(D, "data/bh_direction_audit.rds"))
cat(sprintf("\nwritten: data/bh_direction_audit.rds\n"))
