suppressMessages({library(httr2); library(jsonlite)})
w <- read.csv("~/Documents/hydroPed/inst/results/wp0_well_census.csv",
              colClasses = c(site_no = "character"))
HALF <- 0.027
U <- "https://hydro.nationalmap.gov/arcgis/rest/services/nhd/MapServer/6/query"

ask <- function(b, stats) {
  p <- list(where = "FCODE IN (33600,33601,33603)",
            geometry = sprintf("%f,%f,%f,%f", b[1], b[2], b[3], b[4]),
            geometryType = "esriGeometryEnvelope", inSR = "4326",
            spatialRel = "esriSpatialRelIntersects", f = "json")
  p <- c(p, if (stats) list(outStatistics =
      '[{"statisticType":"sum","onStatisticField":"lengthkm","outStatisticFieldName":"L"}]')
      else list(returnCountOnly = "true"))
  r <- tryCatch(request(U) |> req_url_query(!!!p) |> req_timeout(120) |>
                  req_retry(max_tries = 3) |> req_perform() |> resp_body_json(),
                error = function(e) NULL)
  r
}

out <- vector("list", nrow(w))
for (i in seq_len(nrow(w))) {
  lon <- w$lon[i]; lat <- w$lat[i]
  b <- c(lon - HALF, lat - HALF, lon + HALF, lat + HALF)
  cn <- ask(b, FALSE); st <- ask(b, TRUE)
  n <- if (!is.null(cn$count)) cn$count else NA_integer_
  L <- tryCatch(st$features[[1]]$attributes$L, error = function(e) NULL)
  L <- if (is.null(L) || !is.numeric(L)) NA_real_ else L
  A <- (2*HALF*111.32*cos(lat*pi/180)) * (2*HALF*110.57)
  out[[i]] <- data.frame(site_no = w$site_no[i], n_ditch = n,
                         ditch_km = L, box_km2 = A,
                         spacing_m = if (is.finite(L) && L > 0) A/L*1000 else NA_real_)
  if (i %% 15 == 0) message(sprintf("  %d/%d", i, nrow(w)))
}
d <- merge(w, do.call(rbind, out), by = "site_no")
d$spacing_m <- round(d$spacing_m); d$ditch_km <- round(d$ditch_km, 1)

cat("\n====== drain spacing derived within 3 km of each well ======\n")
cat(sprintf("  wells with mapped ditches : %d of %d\n", sum(is.finite(d$spacing_m)), nrow(d)))
cat("\n  spacing, m:\n"); print(round(quantile(d$spacing_m, c(0,.1,.25,.5,.75,.9,1), na.rm=TRUE)))
cat("\n  median spacing by soil order, m:\n")
print(round(tapply(d$spacing_m, d$taxorder, median, na.rm=TRUE)))
cat("\n  ditch length in the 3 km box, km:\n")
print(round(tapply(d$ditch_km, d$taxorder, median, na.rm=TRUE), 1))
cat("\n  drained (spacing < 2000 m) versus sparse:\n")
print(table(d$taxorder, ifelse(is.finite(d$spacing_m) & d$spacing_m < 2000, "drained", "sparse/none")))
write.csv(d, "~/Documents/florida-drainage-modeling/data/florida_field_sites.csv", row.names=FALSE)
cat(sprintf("\nwritten: %d sites\n", nrow(d)))
