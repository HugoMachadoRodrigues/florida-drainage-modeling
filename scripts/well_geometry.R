## Re-derive the drainage geometry at each monitored well.
##
## This replaces the `spacing_m` column of data/florida_field_sites.csv, which
## was area-over-total-line-length in a 32 km2 box. That quantity is drainage
## DENSITY inverted. It is the correct identity for a set of parallel drains
## (A = S * L_total) but only if the lines in the box ARE the parallel drains,
## and in a 32 km2 NHD window they are not: the window mixes field ditches with
## regional canals and natural streams, and the smallest laterals are unmapped.
## The result was a median 1,369 m, which switches DRAINMOD's Hooghoudt term off.
##
## What is computed here instead, per well, at two window radii:
##
##   d_ditch_m       distance from the well to the nearest mapped ditch or canal
##   d_flowline_m    distance to the nearest NHD flowline of any type
##   spacing_m       spacing between adjacent roughly-parallel ditches, measured
##                   by projecting segment midpoints onto the normal of the
##                   length-weighted dominant direction and taking the median
##                   gap between distinct lines
##   n_lines         how many distinct parallel lines that spacing rests on
##   frac_parallel   fraction of ditch length within 30 deg of the dominant
##                   direction. Low values mean "parallel drains" does not
##                   describe this landscape and the spacing is not meaningful.
##   Rbar            circular concentration of the doubled orientation angles,
##                   0 = no preferred direction, 1 = perfectly parallel
##   density_spacing the OLD quantity, A/L, recomputed in the same window so the
##                   two can be compared directly on identical data
##
## Distances and spacings are in metres, computed in EPSG:5070 (Albers Equal
## Area CONUS), which is metric and near-conformal at this scale.

suppressMessages({library(sf); library(httr2); library(jsonlite)})
sf::sf_use_s2(FALSE)

REPO   <- "~/Documents/florida-drainage-modeling"
NHD    <- paste0("https://hydro.nationalmap.gov/arcgis/rest/services/nhd/",
                 "MapServer/6/query")
DITCH  <- "FCODE IN (33600,33601,33603)"   # canal/ditch, the artificial drains
RADII  <- c(1000, 2000)                    # metres
PAR_TOL <- 30 * pi / 180                   # dominant-direction half-window
CLUST_TOL <- 30                            # m; two lines closer than this are one
MIN_LEN <- 100                             # m; a line shorter than this in the
                                           # window is a stub, not a drain

## ---------------------------------------------------------------- NHD fetch

fetch_lines <- function(lon, lat, half_km, where) {
  dlat <- half_km / 110.57
  dlon <- half_km / (111.32 * cos(lat * pi / 180))
  out <- list(); offset <- 0
  repeat {
    req <- request(NHD) |>
      req_url_query(where = where,
                    geometry = sprintf("%f,%f,%f,%f",
                                       lon - dlon, lat - dlat,
                                       lon + dlon, lat + dlat),
                    geometryType = "esriGeometryEnvelope",
                    inSR = 4326, outSR = 4326,
                    spatialRel = "esriSpatialRelIntersects",
                    outFields = "fcode", returnGeometry = "true",
                    resultOffset = offset, resultRecordCount = 2000,
                    f = "json") |>
      req_timeout(180) |> req_retry(max_tries = 4)
    r <- tryCatch(req_perform(req), error = function(e) NULL)
    if (is.null(r)) return(NULL)
    d <- tryCatch(fromJSON(resp_body_string(r), simplifyVector = FALSE),
                  error = function(e) NULL)
    if (is.null(d) || !length(d$features)) break
    out <- c(out, d$features)
    if (!isTRUE(d$exceededTransferLimit)) break
    offset <- offset + 2000
    if (offset > 20000) break
  }
  if (!length(out)) return(NULL)
  gl <- lapply(out, function(f) {
    st_multilinestring(lapply(f$geometry$paths, function(p)
      do.call(rbind, lapply(p, function(xy) as.numeric(xy[1:2])))))
  })
  st_sf(fcode = vapply(out, function(f) as.integer(f$attributes$fcode), 1L),
        geometry = st_sfc(gl, crs = 4326))
}

## ------------------------------------------------------- segment decomposition

segments_of <- function(g) {
  cs <- st_coordinates(g)
  key <- interaction(cs[, "L1"], if ("L2" %in% colnames(cs)) cs[, "L2"] else 1,
                     drop = TRUE)
  do.call(rbind, lapply(split(seq_len(nrow(cs)), key), function(ix) {
    if (length(ix) < 2) return(NULL)
    a <- cs[ix[-length(ix)], c("X", "Y"), drop = FALSE]
    b <- cs[ix[-1],          c("X", "Y"), drop = FALSE]
    cbind(x0 = a[, 1], y0 = a[, 2], x1 = b[, 1], y1 = b[, 2])
  }))
}

## ------------------------------------------------------------ parallel spacing

parallel_spacing <- function(lines_proj, well_proj, R) {
  na <- list(spacing_m = NA_real_, n_lines = NA_integer_,
             frac_parallel = NA_real_, Rbar = NA_real_,
             ditch_m = NA_real_, density_spacing = NA_real_,
             gap_min = NA_real_, gap_max = NA_real_)
  if (is.null(lines_proj) || !nrow(lines_proj)) return(na)
  buf <- st_buffer(well_proj, R)
  clip <- suppressWarnings(st_intersection(lines_proj, buf))
  if (!nrow(clip)) return(na)

  ## Clipping a line at a circle can return points where it only grazes the
  ## boundary, so the result is a mixed collection. Keep the linear part only,
  ## then cast to one type: st_coordinates cannot walk a heterogeneous sfc.
  g <- st_geometry(clip)
  if (any(st_geometry_type(g) == "GEOMETRYCOLLECTION"))
    g <- suppressWarnings(st_collection_extract(g, "LINESTRING"))
  g <- g[st_geometry_type(g) %in% c("LINESTRING", "MULTILINESTRING")]
  if (!length(g)) return(na)
  g <- suppressWarnings(st_cast(g, "MULTILINESTRING"))

  sg <- segments_of(g)
  if (is.null(sg) || nrow(sg) < 1) return(na)
  len <- sqrt((sg[, "x1"] - sg[, "x0"])^2 + (sg[, "y1"] - sg[, "y0"])^2)
  ok <- len > 0
  sg <- sg[ok, , drop = FALSE]; len <- len[ok]
  if (!length(len)) return(na)
  th <- atan2(sg[, "y1"] - sg[, "y0"], sg[, "x1"] - sg[, "x0"])

  ## Doubled-angle vector mean: orientation is mod 180, not mod 360.
  C <- sum(len * cos(2 * th)); S <- sum(len * sin(2 * th))
  Rbar <- sqrt(C^2 + S^2) / sum(len)
  th_star <- 0.5 * atan2(S, C)

  dev <- abs(((th - th_star + pi / 2) %% pi) - pi / 2)
  keep <- dev <= PAR_TOL
  frac_parallel <- sum(len[keep]) / sum(len)

  ## Old quantity, same window, for a like-for-like comparison.
  density_spacing <- as.numeric(st_area(buf)) / sum(len)

  if (sum(keep) < 2) return(utils::modifyList(na, list(
    frac_parallel = frac_parallel, Rbar = Rbar,
    density_spacing = density_spacing)))

  ## Project midpoints onto the normal of the dominant direction.
  nx <- -sin(th_star); ny <- cos(th_star)
  mx <- (sg[keep, "x0"] + sg[keep, "x1"]) / 2
  my <- (sg[keep, "y0"] + sg[keep, "y1"]) / 2
  s <- mx * nx + my * ny
  w <- len[keep]

  o <- order(s); s <- s[o]; w <- w[o]
  cl <- cumsum(c(0, diff(s) > CLUST_TOL)) + 1
  ctr <- tapply(s * w, cl, sum) / tapply(w, cl, sum)
  tot <- tapply(w, cl, sum)
  ctr <- ctr[tot >= MIN_LEN]                # drop stubs
  if (length(ctr) < 2) return(utils::modifyList(na, list(
    n_lines = length(ctr), frac_parallel = frac_parallel, Rbar = Rbar,
    density_spacing = density_spacing)))

  gaps <- diff(sort(as.numeric(ctr)))
  list(spacing_m = stats::median(gaps), n_lines = length(ctr),
       frac_parallel = frac_parallel, Rbar = Rbar,
       ditch_m = sum(len), density_spacing = density_spacing,
       gap_min = min(gaps), gap_max = max(gaps))
}

## ------------------------------------------------------------------- per well

w <- read.csv(file.path(REPO, "data/florida_field_sites.csv"),
              colClasses = c(site_no = "character"))
message(sprintf("wells: %d", nrow(w)))

res <- vector("list", nrow(w))
for (i in seq_len(nrow(w))) {
  lon <- w$lon[i]; lat <- w$lat[i]
  pt  <- st_transform(st_sfc(st_point(c(lon, lat)), crs = 4326), 5070)

  ditch <- fetch_lines(lon, lat, max(RADII) / 1000 * 1.6, DITCH)
  anyfl <- fetch_lines(lon, lat, 3.2, "1=1")

  dp <- if (!is.null(ditch)) st_transform(ditch, 5070) else NULL
  ap <- if (!is.null(anyfl)) st_transform(anyfl, 5070) else NULL

  d_ditch <- if (!is.null(dp) && nrow(dp))
    min(as.numeric(st_distance(pt, dp))) else NA_real_
  d_flow  <- if (!is.null(ap) && nrow(ap))
    min(as.numeric(st_distance(pt, ap))) else NA_real_

  row <- data.frame(site_no = w$site_no[i], d_ditch_m = d_ditch,
                    d_flowline_m = d_flow)
  for (R in RADII) {
    p <- parallel_spacing(dp, pt, R)
    sfx <- sprintf("_%dm", R)
    row[[paste0("spacing", sfx)]]   <- p$spacing_m
    row[[paste0("n_lines", sfx)]]   <- p$n_lines
    row[[paste0("frac_par", sfx)]]  <- p$frac_parallel
    row[[paste0("Rbar", sfx)]]      <- p$Rbar
    row[[paste0("density_sp", sfx)]] <- p$density_spacing
    row[[paste0("gap_min", sfx)]]   <- p$gap_min
    row[[paste0("gap_max", sfx)]]   <- p$gap_max
  }
  res[[i]] <- row
  message(sprintf("  %2d/%d %s  d_ditch=%s  S1km=%s  S2km=%s", i, nrow(w),
                  w$site_no[i], round(d_ditch), round(row$spacing_1000m),
                  round(row$spacing_2000m)))
}

g <- do.call(rbind, res)
out <- merge(w[, c("site_no", "station_nm", "lon", "lat", "depth_ft", "yrs",
                   "taxorder", "is_spodosol", "spacing_m")], g, by = "site_no")
names(out)[names(out) == "spacing_m"] <- "spacing_m_OLD"
write.csv(out, file.path(REPO, "data/florida_well_geometry.csv"),
          row.names = FALSE)
message(sprintf("\nwritten: %d rows -> data/florida_well_geometry.csv", nrow(out)))
