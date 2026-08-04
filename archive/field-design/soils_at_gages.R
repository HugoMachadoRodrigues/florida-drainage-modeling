suppressMessages(devtools::load_all("~/Documents/hydroPed", quiet = TRUE))
s <- c("02298495","02298492","02298530","02298527","02300075","02300017",
       "02300082","02300210","02294330","02300018","02295163")
u <- sprintf("https://waterservices.usgs.gov/nwis/site/?format=rdb&siteOutput=expanded&sites=%s",
             paste(s, collapse = ","))
tx <- readLines(u, warn = FALSE); b <- tx[!startsWith(tx, "#")]
h <- strsplit(b[1], "\t")[[1]]
r <- strsplit(b[-(1:2)], "\t"); r <- r[vapply(r, length, 1L) == length(h)]
d <- as.data.frame(do.call(rbind, r), stringsAsFactors = FALSE); names(d) <- h
d$lon <- as.numeric(d$dec_long_va); d$lat <- as.numeric(d$dec_lat_va)
d$da  <- as.numeric(d$drain_area_va)

mk <- ssurgo_mukey_points(d$lon, d$lat, quiet = TRUE)
d$mukey <- mk$mukey
ids <- unique(stats::na.omit(d$mukey))
q <- paste0("SELECT c.mukey, c.compname, c.comppct_r, c.taxorder, c.taxsubgrp, ",
            "c.drainagecl FROM component c WHERE c.mukey IN ('",
            paste(ids, collapse = "','"), "')")
co <- sda_query(q)
co$comppct_r <- suppressWarnings(as.numeric(co$comppct_r))
dom <- do.call(rbind, lapply(split(co, co$mukey), function(x) x[which.max(x$comppct_r), ]))
d <- merge(d, dom[, c("mukey","compname","taxorder","taxsubgrp","drainagecl")],
           by = "mukey", all.x = TRUE)
cat("=== solo dominante no ponto de cada estacao ===\n\n")
for (i in order(d$da)) with(d[i, ],
  cat(sprintf("%-9s %5.2f mi2  %s\n   %-11s %-22s %s\n   %s\n\n",
      site_no, da, substr(station_nm, 1, 40),
      ifelse(is.na(taxorder), "?", taxorder), compname, drainagecl, taxsubgrp)))
cat(sprintf("Spodosols: %d de %d\n", sum(d$taxorder %in% "Spodosols"), nrow(d)))
