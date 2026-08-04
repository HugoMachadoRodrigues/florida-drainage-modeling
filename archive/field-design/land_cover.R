## What is actually on the ground at each monitored well?
##
## A USGS groundwater well is sited to monitor an aquifer, not to observe a
## drained agricultural field. If a well sits in wetland, forest or a road
## verge, then no drainage geometry derived around it describes the land the
## well samples, and it cannot validate a field-scale drainage simulation.
##
## USDA CDL (CropScape), 30 m. A single pixel at the well is unreliable: the
## well pad and its access track are themselves mapped, and a test point in
## Indian River County returned "Developed/High Intensity" at the centre while
## both neighbours 150 m away were "Grass/Pasture". So a 3 x 3 grid at 150 m is
## queried and the composition reported alongside the centre class.

suppressMessages({library(sf); library(httr2)})
REPO <- "~/Documents/florida-drainage-modeling"
YEAR <- 2024
STEP <- 150   # m

cdl_at <- function(x, y) {
  r <- tryCatch(
    request("https://nassgeodata.gmu.edu/axis2/services/CDLService/GetCDLValue") |>
      req_url_query(year = YEAR, x = sprintf("%.1f", x), y = sprintf("%.1f", y)) |>
      req_timeout(60) |> req_retry(max_tries = 3) |> req_perform(),
    error = function(e) NULL)
  if (is.null(r)) return(c(NA_character_, NA_character_))
  s <- resp_body_string(r)
  v <- sub('.*value: ([0-9]+).*', '\\1', s)
  k <- sub('.*category: "([^"]*)".*', '\\1', s)
  if (identical(v, s)) return(c(NA_character_, NA_character_))
  c(v, k)
}

## CDL's own grouping, collapsed to what matters here: can a drained
## agricultural field plausibly be at this location?
bucket <- function(code) {
  n <- suppressWarnings(as.integer(code))
  ifelse(is.na(n), "unknown",
  ifelse(n %in% c(176), "pasture/grass",
  ifelse(n %in% c(37, 36, 58), "hay",
  ifelse(n %in% c(190, 195), "wetland",
  ifelse(n %in% c(63, 141, 142, 143), "forest",
  ifelse(n %in% c(82, 121, 122, 123, 124), "developed",
  ifelse(n %in% c(83, 111), "open water",
  ifelse(n %in% c(87), "wetland",
  ifelse(n %in% c(152), "shrubland",
  ifelse(n %in% c(131), "barren", "cropland"))))))))))
}

w <- read.csv(file.path(REPO, "data/florida_field_sites.csv"),
              colClasses = c(site_no = "character"))
p <- st_transform(st_as_sf(w, coords = c("lon", "lat"), crs = 4326), 5070)
xy <- st_coordinates(p)

res <- vector("list", nrow(w))
for (i in seq_len(nrow(w))) {
  codes <- character(0); cats <- character(0)
  for (dx in c(-STEP, 0, STEP)) for (dy in c(-STEP, 0, STEP)) {
    r <- cdl_at(xy[i, 1] + dx, xy[i, 2] + dy)
    codes <- c(codes, r[1]); cats <- c(cats, r[2])
    if (dx == 0 && dy == 0) { ctr_code <- r[1]; ctr_cat <- r[2] }
  }
  b <- bucket(codes)
  tb <- sort(table(b), decreasing = TRUE)
  ok <- sum(b %in% c("pasture/grass", "hay", "cropland")) / length(b)
  res[[i]] <- data.frame(
    site_no = w$site_no[i], cdl_centre = ctr_cat,
    cdl_mode = names(tb)[1], cdl_mode_frac = as.numeric(tb[1]) / length(b),
    frac_agricultural = ok,
    frac_wetland_water = sum(b %in% c("wetland", "open water")) / length(b),
    frac_forest = sum(b == "forest") / length(b),
    frac_developed = sum(b == "developed") / length(b))
  message(sprintf("  %2d/%d %s  centre=%-28s mode=%-14s ag=%.2f",
                  i, nrow(w), w$site_no[i], substr(ctr_cat, 1, 28),
                  names(tb)[1], ok))
}
out <- do.call(rbind, res)
write.csv(out, file.path(REPO, "data/florida_well_landcover.csv"), row.names = FALSE)

cat("\n=== land cover in a 300 m window at each well (CDL", YEAR, ") ===\n\n")
cat("dominant class across the 9-point grid:\n"); print(sort(table(out$cdl_mode), decreasing = TRUE))
cat("\nwells where a majority of the window is agricultural (pasture/hay/crop):",
    sum(out$frac_agricultural > 0.5), "of", nrow(out), "\n")
cat("wells with any wetland or open water in the window:",
    sum(out$frac_wetland_water > 0), "\n")
cat("wells with a majority wetland/water/forest window:",
    sum(out$frac_wetland_water + out$frac_forest > 0.5), "\n")
