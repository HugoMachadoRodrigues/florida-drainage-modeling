suppressMessages(devtools::load_all("~/Documents/hydroPed", quiet = TRUE))

## ---- todas as estacoes de vazao da Florida, nao so os condados de flatwoods ----
u <- paste0("https://waterservices.usgs.gov/nwis/site/?format=rdb&siteOutput=expanded",
            "&stateCd=FL&siteType=ST,ST-CA,ST-DCH&hasDataTypeCd=dv&siteStatus=all")
tx <- readLines(u, warn = FALSE); b <- tx[!startsWith(tx, "#")]
h <- strsplit(b[1], "\t")[[1]]
r <- strsplit(b[-(1:2)], "\t"); r <- r[vapply(r, length, 1L) == length(h)]
d <- as.data.frame(do.call(rbind, r), stringsAsFactors = FALSE); names(d) <- h
d$da <- suppressWarnings(as.numeric(d$drain_area_va))
cat(sprintf("Florida, estacoes de agua superficial com dados diarios : %d\n", nrow(d)))
cat(sprintf("  com area de drenagem informada                       : %d\n", sum(is.finite(d$da))))

## quais tem descarga diaria longa e ativa
sites <- d$site_no[is.finite(d$da)]
out <- list()
for (i in seq(1, length(sites), by = 60)) {
  ss <- paste(sites[i:min(i + 59, length(sites))], collapse = ",")
  u2 <- sprintf("https://waterservices.usgs.gov/nwis/site/?format=rdb&sites=%s&seriesCatalogOutput=true&outputDataTypeCd=dv", ss)
  t2 <- tryCatch(readLines(u2, warn = FALSE), error = function(e) NULL); if (is.null(t2)) next
  b2 <- t2[!startsWith(t2, "#")]; if (length(b2) < 3) next
  h2 <- strsplit(b2[1], "\t")[[1]]
  r2 <- strsplit(b2[-(1:2)], "\t"); r2 <- r2[vapply(r2, length, 1L) == length(h2)]
  if (!length(r2)) next
  x <- as.data.frame(do.call(rbind, r2), stringsAsFactors = FALSE); names(x) <- h2
  out[[length(out) + 1]] <- x
}
s <- do.call(rbind, out)
q <- s[s$parm_cd == "00060" & s$stat_cd == "00003", c("site_no", "begin_date", "end_date")]
q$yrs <- as.numeric(as.Date(q$end_date) - as.Date(q$begin_date)) / 365.25
q$end_yr <- as.integer(substr(q$end_date, 1, 4))
q <- merge(q, d[, c("site_no", "station_nm", "da", "dec_long_va", "dec_lat_va")], by = "site_no")
act <- q[q$yrs >= 10 & q$end_yr >= 2024, ]
cat(sprintf("\ncom descarga diaria >= 10 anos e ativa hoje            : %d\n", nrow(act)))
for (l in c(500, 200, 100, 50, 25, 10)) cat(sprintf("     dessas, area < %3g mi2 : %d\n", l, sum(act$da < l, na.rm = TRUE)))

## ---- ordem de solo dominante em cada uma ----
act$lon <- as.numeric(act$dec_long_va); act$lat <- as.numeric(act$dec_lat_va)
mk <- ssurgo_mukey_points(act$lon, act$lat, quiet = TRUE)
act$mukey <- mk$mukey
ids <- unique(stats::na.omit(act$mukey))
co <- do.call(rbind, lapply(split(ids, ceiling(seq_along(ids) / 300)), function(g)
  sda_query(paste0("SELECT c.mukey, c.compname, c.comppct_r, c.taxorder FROM component c ",
                   "WHERE c.mukey IN ('", paste(g, collapse = "','"), "')"))))
co$comppct_r <- suppressWarnings(as.numeric(co$comppct_r))
dom <- do.call(rbind, lapply(split(co, co$mukey), function(x) x[which.max(x$comppct_r), ]))
act <- merge(act, dom[, c("mukey", "compname", "taxorder")], by = "mukey", all.x = TRUE)

cat("\n=== ordem de solo dominante nas bacias ativas com >=10 anos ===\n")
print(sort(table(ifelse(is.na(act$taxorder), "sem dado", act$taxorder)), decreasing = TRUE))
cat("\n=== por classe de tamanho ===\n")
act$cls <- cut(act$da, c(0, 25, 100, 500, Inf), labels = c("<25", "25-100", "100-500", ">500"))
print(table(act$cls, ifelse(is.na(act$taxorder), "?", act$taxorder)))
saveRDS(act, "/tmp/fl_gages.rds")
