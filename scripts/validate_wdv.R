## Can the layered drained-volume relation DRAINMOD ships be reproduced in R
## from the per-layer retention curves it also ships? Same soil, both files.
setwd("/Users/rodrigues.h/Desktop")

mis <- readLines("Example_soilwater.mis")
nl  <- as.integer(trimws(mis[1]))
tb  <- grep("TOP AND BOTTOM", mis)
np  <- grep("NUMBER OF POINTS", mis)
lay <- lapply(seq_len(nl), function(i) {
  b <- as.numeric(strsplit(trimws(mis[tb[i] + 1]), "[[:space:]]+")[[1]])
  n <- as.integer(trimws(mis[np[i] + 1]))
  d <- read.table(text = paste(mis[(np[i] + 2):(np[i] + 1 + n)], collapse = "\n"))
  list(top = b[1], bot = b[2], theta = d$V1, h = d$V2)   # h is POSITIVE suction here
})
cat("=========== camadas no .MIS ===========\n")
for (l in lay) cat(sprintf("  %6.1f - %6.1f cm   theta_s = %.3f   %d pontos\n",
                           l$top, l$bot, l$theta[1], length(l$theta)))

wdv <- readLines("Example_voldrained.wdv")
bn  <- grep("TLAYER", wdv); wt <- grep("WATER TABLE", wdv)
ref <- lapply(seq_along(wt), function(i) {
  end <- if (i < length(wt)) bn[i + 1] - 1 else length(wdv)
  d <- read.table(text = paste(wdv[(wt[i] + 1):end], collapse = "\n"))
  names(d) <- c("d", "v"); d
})

tops <- vapply(lay, `[[`, numeric(1), "top")
bots <- vapply(lay, `[[`, numeric(1), "bot")
ths  <- vapply(lay, function(l) l$theta[1], numeric(1))
tf   <- lapply(lay, function(l) stats::approxfun(l$h, l$theta, rule = 2))

layer_of <- function(z) {
  k <- which(z >= tops & z < bots)
  if (length(k)) k[1] else length(lay)
}

## Water table d cm below the top of layer `from`. A point u cm above the water
## table sits at suction u and at absolute depth top+(d-u); use that layer's curve.
vol_from <- function(from, d, n = 3000) {
  if (d <= 0) return(0)
  u  <- seq(0, d, length.out = n)
  z  <- tops[from] + (d - u)
  li <- vapply(z, layer_of, integer(1))
  th <- vapply(seq_along(u), function(j) tf[[li[j]]](u[j]), numeric(1))
  df <- ths[li] - th
  sum(diff(u) * (head(df, -1) + tail(df, -1)) / 2)
}

cat("\n=========== reproducao ===========\n")
for (i in seq_len(nl)) {
  probe <- c(5, 10, 25, 50, 100, 150, 200)
  probe <- probe[probe <= max(ref[[i]]$d)]
  p <- vapply(probe, function(dd) vol_from(i, dd), numeric(1))
  o <- stats::approx(ref[[i]]$d, ref[[i]]$v, probe)$y
  cat(sprintf("\n  --- bloco %d, topo em %.1f cm ---\n", i, tops[i]))
  print(data.frame(wt = probe, drainmod = round(o, 4), R = round(p, 4),
                   diff = round(p - o, 4)), row.names = FALSE)
  k <- o > 1e-6
  cat(sprintf("     erro relativo mediano: %.2f%%   max abs: %.4f cm\n",
              100 * stats::median(abs((p[k] - o[k]) / o[k])), max(abs(p - o))))
}
