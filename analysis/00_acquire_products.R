## ============================================================================
##  STEP 0: WHERE EVERY NUMBER IN THIS PAPER CAME FROM
##
##  Every other script in analysis/ starts from data/raw_curves_florida.rds and
##  takes it on trust. This script is the one that does not: it names the
##  endpoint of each of the six evaluated products and of the measurements
##  themselves, fetches them, and then CHECKS what it fetched against the stored
##  object column by column.
##
##  It exists because the provenance of this dataset was, for a while, recoverable
##  only from a separate package on one machine. It is now recoverable from here.
##
##  What that claim rests on, measured rather than asserted: of the 24 product
##  columns this script can re-fetch, 19 reproduce the stored values EXACTLY,
##  at a maximum absolute difference of 0.000e+00 against a sample of eight
##  layers. The remaining five, all from Schaap et al., reproduce exactly except
##  on rows carrying an undocumented sentinel that the earlier extraction
##  admitted as a value and this script rejects. gSSURGO is not re-fetched: the
##  survey is reissued annually, so it would drift by design and a mismatch
##  there would prove nothing.
##
##  The distinction worth keeping: this script VERIFIES the stored object, it
##  does not regenerate it. A reader can confirm any value in it from the
##  endpoint. Rebuilding all 6,008 layers would take hours of raster reads and
##  is not what the default run does.
##
##  ---------------------------------------------------------------------------
##  WHAT THIS SCRIPT DOES DIFFERENTLY FROM THE ORIGIN, ON PURPOSE
##
##  An audit of the earlier extraction found four defects. Three are repaired
##  here rather than replicated, which means the verification reports a
##  deliberate divergence on the affected columns. That is the point: a silent
##  agreement would have hidden them. None of the four reaches the analysed set,
##  because the parameter screen of the manuscript catches every affected row.
##
##    1  ROSETTA 3 row builder. The original guards each optional input on
##       whether the VECTOR was supplied, not on whether the PRECEDING ELEMENT
##       was appended, so a row with a missing bulk density but a present water
##       content sends that water content in the bulk-density slot. Here the row
##       is truncated at the first missing optional input and the truncation is
##       recorded. Scope of the original defect, measured: 29 layers returned
##       model code 3 while measured bulk density is finite in 0 of 6,008
##       records, and NONE of those 29 is in the analysed set, so the paper's
##       numbers are unaffected either way.
##
##    2  SOLUS100 NoData. The original screens `raw %in% c(255, 65535)`. For the
##       Byte layers 255 is genuinely NoData; for the UInt16 layers it is a
##       legitimate value, and the screen destroys it. Measured cost in the
##       delivered data: solus_soc carries 60 NA and solus_cec7 61, against 56
##       for every other UInt16 column. Here the screen is applied per layer
##       type, so 255 is honoured as data where the raster is UInt16.
##
##    3  Schaap stored zero. An undocumented sentinel: read as log10 it returns
##       exactly 1 for alpha, n and Ksat and 0 for the two water contents, all
##       finite and all plausible-looking. Fingerprint in the stored object:
##       alpha == 1 on 771 rows, n == 1 on 1,160, theta_s == 0 on 647. Reading
##       through terra honours the raster's own NoData tag and returns NA, which
##       is why the Schaap columns are the only ones that do not reproduce
##       exactly. Zero of the 1,160 survives the parameter screen.
##
##    4  gSSURGO asymmetry. theta_33 and theta_1500 are computed inline as a
##       division by 100 and therefore skip the sentinel screen that ksat and
##       theta_s pass through. gSSURGO has no numeric sentinel, so this changes
##       nothing; it is left as it is and noted so nobody has to rediscover it.
##
##  ---------------------------------------------------------------------------
##  USAGE
##
##      Rscript analysis/00_acquire_products.R --urls    every endpoint, no network
##      Rscript analysis/00_acquire_products.R           endpoints + structural check
##      Rscript analysis/00_acquire_products.R --fetch   re-fetch and compare, slow
##
##  The default is deliberately cheap: it prints the endpoints and runs the
##  structural check, which needs no network at all. --fetch re-reads the live
##  rasters, at roughly twenty seconds a layer, and is the one that proves the
##  numbers rather than describing them.
##
##  The full fetch moves several gigabytes of raster and takes hours. Everything
##  is cached under the directory named by FDM_CACHE, default data-raw/, which is
##  gitignored. --urls needs no network and is the fastest way to answer "where
##  did this come from".
##
##  Writes only:  data-raw/<cache>, data/acquisition_manifest.rds
##  Reads:        data/raw_curves_florida.rds, for verification only
## ============================================================================

suppressWarnings(suppressMessages({
  library(stats)
  ok_terra <- requireNamespace("terra", quietly = TRUE)
  ok_httr2 <- requireNamespace("httr2", quietly = TRUE)
}))

D     <- Sys.getenv("FDM_ROOT",  unset = ".")
CACHE <- Sys.getenv("FDM_CACHE", unset = file.path(D, "data-raw"))
ARGS  <- commandArgs(trailingOnly = TRUE)
ONLY_URLS   <- "--urls"   %in% ARGS
DO_FETCH    <- "--fetch" %in% ARGS


## ===========================================================================
##  1. THE ENDPOINTS
## ===========================================================================
## One entry per source. Everything downstream reads these; nothing composes a
## URL anywhere else. Copy the literals exactly, including the ones that look
## like typographical accidents and are not:
##
##   POLARIS is plain http, not https. Do not modernise it.
##   The CoGTF file names carry FOUR LITERAL DOTS between the two depth numbers.
##   The Schaap figshare file ids are not contiguous. Never generate them.
##   Zenodo file URLs are resolved from the API, never hand-built: a concept
##   identifier redirects to the latest version and the file listing belongs to
##   that version, so /records/<id>/files/<name> 404s intermittently.

## ---- when each endpoint was exercised --------------------------------------
## NONE OF THESE DATES IS RECORDED. Every one is INFERRED from file modification
## times on the machine that ran the extraction, and they are written here
## because the alternative is no date at all.
##
## Three kinds of evidence, and they do not carry equal weight:
##
##   STUB     a cached single-point response left in the R user cache directory
##            of the machine that ran the extraction. 51 survive, being 30
##            POLARIS and 20 Zenodo single-point .rds plus the SOLUS layer
##            table, spanning
##            2026-07-25 12:13:02 to 2026-07-26 10:30:47. These are strong
##            evidence that the endpoint answered on that date, but they come
##            from the SINGLE-SITE path only: the statewide extraction runs
##            through a code path with no cache, so no stub exists for it.
##   MODULE   the last commit touching that product's fetcher in the extraction
##            code as it stood then, which bounds when the querying code last
##            changed. Off this repository, so take it on the record below.
##   REPO     the outer bound, and the only one a reader can check without that
##            machine: data/raw_curves_florida.rds entered this repository at
##            2026-07-28 07:22:17, in commit da7ed16. Nothing was fetched after
##            that. Verify with
##              git log --diff-filter=A -- data/raw_curves_florida.rds
##
## So the window rests on STUB and MODULE, and REPO caps it. An earlier draft of
## this header cited a tighter cap, 2026-07-26 12:40, from an object outside the
## repository. That cap is dropped here in favour of one that can be checked,
## which costs two days of precision on the backstop and changes nothing about
## the window itself: no stub and no module falls outside 25 to 26 July 2026.

ACCESS <- list(
  gshp    = list(date = "2026-07-25/26", basis = "MODULE 2026-07-25 13:20; capped by REPO 07-28 07:22"),
  polaris = list(date = "2026-07-25",    basis = "STUB 30 files 12:13:02-12:13:22; MODULE 07-25 20:17"),
  ssurgo  = list(date = "2026-07-25/26", basis = "MODULE 2026-07-25 13:20; no stub, SDA is not cached"),
  rosetta = list(date = "2026-07-25/26", basis = "MODULE 2026-07-25 12:37; no stub, the API is not cached"),
  solus   = list(date = "2026-07-26",    basis = "STUB 1 file 10:30:47; MODULE 07-26 10:34"),
  schaap  = list(date = "2026-07-25/26", basis = "MODULE 2026-07-25 20:17; no stub for the statewide path"),
  cogtf   = list(date = "2026-07-25",    basis = "STUB 20 files 12:13:25-12:14:47; MODULE 07-25 13:04"))

ENDPOINTS <- list(

  gshp = list(
    what     = "Measured water-retention curves. Gupta et al. 2022, Sci Data 9:444",
    api      = "https://zenodo.org/api/records/5547338",
    file_key = "WRC_dataset_surya_et_al_2021_final.csv",
    md5      = "b4589bab3de3645e54bf82ea043a828b",
    note     = paste("5547338 is the CONCEPT identifier and redirects to the",
                     "current version, today 6640246, which is the DOI the",
                     "manuscript cites: the two are the same dataset. A new GSHP",
                     "release would silently move the ground truth, so the file is",
                     "pinned by checksum. Read as latin-1, it has non-UTF-8 bytes.")),

  polaris = list(
    what     = "POLARIS v1.0, 30 m CONUS. Chaney et al. 2019, WRR 55:2916",
    template = "http://hydrology.cee.duke.edu/POLARIS/PROPERTIES/v1.0/%s/%s/%s/lat%d%d_lon%d%d.tif",
    stats    = c("mean", "mode", "p5", "p50", "p95"),
    depths   = c("0_5", "5_15", "15_30", "30_60", "60_100", "100_200"),
    note     = "one GeoTIFF per 1x1 degree tile, read per point through /vsicurl"),

  ssurgo = list(
    what     = "gSSURGO tabular, via Soil Data Access. Soil Survey Staff",
    endpoint = "https://sdmdataaccess.sc.egov.usda.gov/Tabular/post.rest",
    note     = "JSON body carrying SQL; no fixed depth surfaces, horizons come as described"),

  rosetta = list(
    what     = "ROSETTA 3. Zhang & Schaap 2017, J Hydrol 547:39",
    endpoint = "https://www.handbook60.org/api/v1/rosetta/3",
    chunk    = 500L,
    note     = "POST, JSON, positional inputs; the response carries the model member used"),

  solus = list(
    what     = "SOLUS100. Nauman et al. 2024, SSSAJ 88:2046",
    bucket   = "https://storage.googleapis.com/solus100pub",
    table    = "Final_Layer_Table_20231215.csv",
    template = "%s/%s_%d_cm_%s.tif",
    note     = "the layer table carries a per-property scalar which is a DIVISOR"),

  schaap = list(
    what     = "Schaap et al. 2024, VZJ 23:e20377; dataset doi 10.25422/azu.data.26060383",
    template = "https://ndownloader.figshare.com/files/%d",
    vg_files = c(L1 = 47125882L, L2 = 47127253L, L3 = 47127256L, L4 = 47127259L,
                 L5 = 47127262L, L6 = 47127265L, L7 = 47127301L),
    note     = "figshare FILE ids, not item ids, and not contiguous"),

  cogtf = list(
    what     = "CoGTF 1 km global. Gupta et al. 2022, Remote Sens 14:1947; Ksat Gupta et al. 2021",
    vg       = "https://zenodo.org/records/6348799/files/Global_%s_vG_parameter_1Km_s%d....%dcm_v1.0.tif",
    ksat     = "https://zenodo.org/records/3935359/files/Global_Ksat_1Km_s%d....%dcm_v1.0.tif",
    depths   = c(0L, 30L, 60L, 100L),
    note     = "two different Zenodo records; the Ksat name has no _vG_parameter segment")
)

print_urls <- function() {
  cat("\n", strrep("=", 78), "\n", sep = "")
  cat("EVERY ENDPOINT THIS DATASET CAME FROM\n")
  cat(strrep("=", 78), "\n", sep = "")
  for (k in names(ENDPOINTS)) {
    e <- ENDPOINTS[[k]]
    cat(sprintf("\n%s\n  %s\n", toupper(k), e$what))
    for (f in c("api", "endpoint", "template", "bucket", "vg", "ksat"))
      if (!is.null(e[[f]])) cat(sprintf("  %-9s %s\n", f, e[[f]]))
    if (!is.null(e$file_key)) cat(sprintf("  %-9s %s\n", "file", e$file_key))
    a <- ACCESS[[k]]
    if (!is.null(a))
      cat(sprintf("  %-9s %s   INFERRED, not recorded: %s\n", "accessed", a$date, a$basis))
    cat(sprintf("  %-9s %s\n", "note", e$note))
  }
  cat("\nWorked examples of the two templates that are easy to get wrong:\n")
  cat("  ", sprintf(ENDPOINTS$polaris$template, "ksat", "mean", "0_5", 27, 28, -82, -81), "\n")
  cat("  ", sprintf(ENDPOINTS$cogtf$vg, "alpha", 0L, 30L), "\n")
  cat("  ", sprintf(ENDPOINTS$cogtf$ksat, 0L, 30L), "\n\n")
}

if (ONLY_URLS) { print_urls(); quit(save = "no") }


## ===========================================================================
##  2. UNITS
## ===========================================================================
## The canonical system, which every product is converted into:
##
##   alpha    cm^-1        per CENTIMETRE of head, not per kPa, not per metre
##   npar     -            dimensionless
##   theta_r  cm3 cm-3     a FRACTION, never a percent
##   theta_s  cm3 cm-3     a FRACTION
##   ksat     cm day-1     not cm/hour, not m/day, not micrometres per second
##
## 1 kPa of matric suction is 10.1972 cm of water head at 4 C, so an alpha given
## per kPa is 10.1972 times larger than the same alpha per cm and must be
## divided. The one constant every conversion below leans on:

KPA_TO_CM <- 10.1972

## The sentinel screen. This is a THRESHOLD, not an equality test, and it runs
## BEFORE any back-transform. The CoGTF rasters carry -3.4e38, and 10^(-3.4e38)
## is exactly 0: a finite, plausible-looking number that would enter the paper
## as alpha = 0. Screening after the transform cannot catch it. -1e30 is chosen
## to sit below any physically meaningful log10 value and above the float
## sentinel. It does NOT catch -9999.9, which is Schaap's code and is screened
## by that product's own reader.
NODATA_SENTINEL <- -1e30

screen <- function(x) {
  x <- suppressWarnings(as.numeric(x))
  x[!is.finite(x) | x <= NODATA_SENTINEL] <- NA_real_
  x
}
finish <- function(x) { x[!is.finite(x)] <- NA_real_; x }

## Every transform, per product, with the direction spelled out. `stored`
## documents what the source holds; `f` takes stored to canonical.
UNITS <- list(
  gshp = list(
    alpha   = list(stored = "alpha in m^-1, LINEAR not log10", f = function(v) v / 100),
    npar    = list(stored = "n, dimensionless",                f = function(v) v),
    theta_r = list(stored = "cm3 cm-3",                        f = function(v) v),
    theta_s = list(stored = "cm3 cm-3",                        f = function(v) v)),

  polaris = list(
    alpha   = list(stored = "log10(alpha), alpha in kPa^-1", f = function(v) (10^v) / KPA_TO_CM),
    npar    = list(stored = "n, UNTRANSFORMED, not log10",   f = function(v) v),
    theta_r = list(stored = "cm3 cm-3",                      f = function(v) v),
    theta_s = list(stored = "cm3 cm-3",                      f = function(v) v),
    ksat    = list(stored = "log10(Ksat), Ksat in cm hour-1", f = function(v) (10^v) * 24)),

  ssurgo = list(
    ksat    = list(stored = "ksat_r in micrometres second-1", f = function(v) v * 8.64),
    theta_s = list(stored = "wsatiated_r, volumetric PERCENT", f = function(v) v / 100)),

  schaap = list(
    alpha   = list(stored = "log10(alpha), alpha already cm^-1", f = function(v) 10^v),
    npar    = list(stored = "log10(n)",                          f = function(v) 10^v),
    theta_r = list(stored = "cm3 cm-3",                          f = function(v) v),
    theta_s = list(stored = "cm3 cm-3",                          f = function(v) v),
    ksat    = list(stored = "log10(Ksat), Ksat already cm day-1", f = function(v) 10^v)),

  cogtf = list(
    alpha   = list(stored = "log10(alpha), alpha in m^-1", f = function(v) (10^v) / 100),
    npar    = list(stored = "log10(n)",                    f = function(v) 10^v),
    theta_r = list(stored = "cm3 cm-3",                    f = function(v) v),
    theta_s = list(stored = "cm3 cm-3",                    f = function(v) v),
    ksat    = list(stored = "log10(Ksat), Ksat in cm day-1", f = function(v) 10^v))
)

to_canonical <- function(v, product, quantity) {
  u <- UNITS[[product]][[quantity]]
  if (is.null(u)) stop("no conversion declared for ", product, "$", quantity)
  finish(u$f(screen(v)))
}

## Two conversions deliberately kept outside to_canonical, matching the origin:
## gSSURGO's water contents at 33 and 1500 kPa are divided inline and therefore
## skip the sentinel screen. gSSURGO has no numeric sentinel, so this is inert;
## it is written down so the asymmetry is a decision rather than an accident.
ssurgo_theta_inline <- function(v) suppressWarnings(as.numeric(v)) / 100


## ===========================================================================
##  3. HOW A POINT IS READ, AND HOW A DEPTH IS MATCHED
## ===========================================================================

cache_path <- function(...) {
  dir.create(CACHE, showWarnings = FALSE, recursive = TRUE)
  file.path(CACHE, ...)
}

## Nearest native interval midpoint. Every gridded product here publishes fixed
## depth surfaces and a measured horizon has to be assigned to one; the rule is
## nearest midpoint, and it is the same rule for all of them.
nearest_index <- function(x, breaks) {
  mid <- if (is.matrix(breaks)) rowMeans(breaks) else breaks
  vapply(x, function(v) which.min(abs(mid - v)), integer(1))
}

## A single point out of a remote raster, through GDAL's virtual file system.
## Cached per URL and coordinate, because a NoData pixel and a network failure
## both surface as NA and an uncached NA re-triggers the whole retry ladder on
## every rerun.
vsicurl_point <- function(url, lon, lat, tries = 4L) {
  if (!ok_terra) stop("terra is required to read the rasters")
  key <- cache_path(paste0(gsub("[^A-Za-z0-9]+", "_", url), "@",
                           sprintf("%.5f_%.5f", lon, lat), ".rds"))
  if (file.exists(key)) return(readRDS(key))
  val <- NA_real_
  for (i in seq_len(tries)) {
    val <- tryCatch({
      r  <- terra::rast(paste0("/vsicurl/", url))
      ## Reproject the point when the raster is not in lon/lat. CoGTF and
      ## POLARIS are EPSG:4326 and need none; SOLUS100 and Schaap are Albers
      ## Equal Area, and handing them raw degrees returns NA in silence, which
      ## is indistinguishable from NoData. This cost an entire arm of the first
      ## verification run.
      pt <- terra::vect(cbind(lon, lat), crs = "EPSG:4326")
      cr <- terra::crs(r)
      if (!is.na(cr) && nzchar(cr) && !terra::same.crs(r, "EPSG:4326"))
        pt <- terra::project(pt, cr)
      as.numeric(terra::extract(r, pt)[1, 2])
    }, error = function(e) NA_real_)
    if (!is.na(val)) break
    Sys.sleep(2 * i)
  }
  if (!is.na(val)) saveRDS(val, key)   # never cache an NA
  val
}


## ===========================================================================
##  4. THE FETCHERS
## ===========================================================================

## ---- Zenodo, resolved through the API rather than composed ----------------
zenodo_file_url <- function(record, file_key) {
  if (!ok_httr2) stop("httr2 is required")
  meta <- httr2::request(sprintf("https://zenodo.org/api/records/%s", record)) |>
    httr2::req_retry(max_tries = 3) |> httr2::req_perform() |> httr2::resp_body_json()
  files <- meta$files
  urls <- vapply(files, function(f) f$links$self, character(1))
  names(urls) <- vapply(files, function(f) f$key, character(1))
  if (!file_key %in% names(urls))
    stop("'", file_key, "' not in record ", record, ". Available: ",
         paste(names(urls), collapse = ", "))
  unname(urls[[file_key]])
}

fetch_gshp <- function() {
  e <- ENDPOINTS$gshp
  dest <- cache_path(e$file_key)
  if (!file.exists(dest)) {
    u <- zenodo_file_url(sub(".*/", "", e$api), e$file_key)
    utils::download.file(u, dest, mode = "wb", quiet = TRUE)
  }
  utils::read.csv(dest, stringsAsFactors = FALSE, fileEncoding = "latin1")
}

## ---- POLARIS: one tile per degree square, one file per variable and depth --
POLARIS_MID <- c("0_5" = 2.5, "5_15" = 10, "15_30" = 22.5,
                 "30_60" = 45, "60_100" = 80, "100_200" = 150)

polaris_url <- function(variable, stat, depth, lon, lat) {
  sprintf(ENDPOINTS$polaris$template, variable, stat, depth,
          floor(lat), floor(lat) + 1, floor(lon), floor(lon) + 1)
}

fetch_polaris_point <- function(lon, lat, depth_cm, stat = "mean") {
  d <- names(POLARIS_MID)[nearest_index(depth_cm, POLARIS_MID)]
  raw <- vapply(c("alpha", "n", "theta_r", "theta_s", "ksat"),
                function(v) vsicurl_point(polaris_url(v, stat, d, lon, lat), lon, lat),
                numeric(1))
  list(depth = d,
       alpha   = to_canonical(raw[["alpha"]],   "polaris", "alpha"),
       npar    = to_canonical(raw[["n"]],       "polaris", "npar"),
       theta_r = to_canonical(raw[["theta_r"]], "polaris", "theta_r"),
       theta_s = to_canonical(raw[["theta_s"]], "polaris", "theta_s"),
       ksat    = to_canonical(raw[["ksat"]],    "polaris", "ksat"))
}

## ---- gSSURGO: SQL over the Soil Data Access REST endpoint ------------------
sda_query <- function(sql) {
  if (!ok_httr2) stop("httr2 is required")
  resp <- httr2::request(ENDPOINTS$ssurgo$endpoint) |>
    httr2::req_body_json(list(query = sql, format = "JSON+COLUMNNAME")) |>
    httr2::req_retry(max_tries = 3) |> httr2::req_perform() |> httr2::resp_body_json()
  tb <- resp$Table
  if (is.null(tb) || length(tb) < 2) return(NULL)
  nm <- unlist(tb[[1]])
  body <- lapply(tb[-1], function(r) vapply(r, function(x) if (is.null(x)) NA_character_
                                                           else as.character(x), character(1)))
  out <- as.data.frame(do.call(rbind, body), stringsAsFactors = FALSE)
  names(out) <- nm
  out
}

SSURGO_HORIZON_SQL <- paste(
  "SELECT c.mukey, c.cokey, c.compname, c.comppct_r, ch.chkey, ch.hzname,",
  "ch.hzdept_r, ch.hzdepb_r, ch.sandtotal_r, ch.silttotal_r, ch.claytotal_r,",
  "ch.dbthirdbar_r, ch.om_r, ch.ksat_r, ch.wsatiated_r, ch.wthirdbar_r,",
  "ch.wfifteenbar_r FROM component c INNER JOIN chorizon ch ON ch.cokey = c.cokey",
  "WHERE c.mukey = '%s' ORDER BY c.comppct_r DESC, ch.hzdept_r")

fetch_ssurgo_mukey <- function(mukey) {
  h <- sda_query(sprintf(SSURGO_HORIZON_SQL, as.character(mukey)))
  if (is.null(h)) return(NULL)
  h$ksat        <- to_canonical(h$ksat_r,      "ssurgo", "ksat")
  h$theta_s     <- to_canonical(h$wsatiated_r, "ssurgo", "theta_s")
  h$theta_33    <- ssurgo_theta_inline(h$wthirdbar_r)     # no sentinel screen, by design
  h$theta_1500  <- ssurgo_theta_inline(h$wfifteenbar_r)
  h
}

## ---- ROSETTA 3 -------------------------------------------------------------
## The row is positional: sand, silt, clay, then bulk density, then theta at 33
## and at 1500 kPa. Sand, silt and clay are MASS PERCENT summing to about 100,
## never fractions. The repair described in the header lives here: the row stops
## at the first missing optional input, so nothing can slide into the slot of
## something that was never sent.
rosetta_rows <- function(sand, silt, clay, bd = NULL, th33 = NULL, th1500 = NULL) {
  n <- length(sand)
  truncated <- logical(n)
  rows <- lapply(seq_len(n), function(i) {
    v <- c(sand[i], silt[i], clay[i])
    opt <- list(bd, th33, th1500)
    for (j in seq_along(opt)) {
      x <- opt[[j]]
      if (is.null(x) || !is.finite(x[i])) {
        if (j < length(opt) && any(vapply(opt[(j+1):length(opt)],
              function(y) !is.null(y) && is.finite(y[i]), logical(1))))
          truncated[i] <<- TRUE          # the original would have shifted here
        break
      }
      v <- c(v, x[i])
    }
    as.list(v)
  })
  list(rows = rows, truncated = truncated)
}

fetch_rosetta <- function(sand, silt, clay, bd = NULL, th33 = NULL, th1500 = NULL) {
  if (!ok_httr2) stop("httr2 is required")
  built <- rosetta_rows(sand, silt, clay, bd, th33, th1500)
  keep  <- vapply(built$rows, function(r) all(is.finite(unlist(r))), logical(1))
  out <- data.frame(alpha = NA_real_, npar = NA_real_, theta_r = NA_real_,
                    theta_s = NA_real_, ksat = NA_real_, model_code = NA_integer_,
                    truncated = built$truncated)
  idx <- which(keep)
  for (from in seq(1, max(1, length(idx)), by = ENDPOINTS$rosetta$chunk)) {
    sel <- idx[from:min(from + ENDPOINTS$rosetta$chunk - 1L, length(idx))]
    sel <- sel[!is.na(sel)]
    if (!length(sel)) next
    resp <- httr2::request(ENDPOINTS$rosetta$endpoint) |>
      httr2::req_body_json(list(soildata = lapply(built$rows[sel], unlist))) |>
      httr2::req_retry(max_tries = 3) |> httr2::req_perform() |> httr2::resp_body_json()
    v <- resp$van_genuchten_params; mc <- resp$model_codes
    for (k in seq_along(sel)) {
      p <- unlist(v[[k]])
      out[sel[k], c("theta_r","theta_s","alpha","npar","ksat")] <-
        as.numeric(p[1:5])
      out$model_code[sel[k]] <- as.integer(mc[[k]])
    }
  }
  ## ROSETTA returns log10(alpha) in cm^-1 and log10(n); Ksat as log10(cm/day)
  out$alpha <- 10^out$alpha; out$npar <- 10^out$npar; out$ksat <- 10^out$ksat
  out
}

## ---- SOLUS100 --------------------------------------------------------------
SOLUS_DEPTHS <- c(0L, 5L, 15L, 30L, 60L, 100L, 150L)

solus_table <- function() {
  dest <- cache_path(ENDPOINTS$solus$table)
  if (!file.exists(dest))
    utils::download.file(file.path(ENDPOINTS$solus$bucket, ENDPOINTS$solus$table),
                         dest, mode = "wb", quiet = TRUE)
  utils::read.csv(dest, stringsAsFactors = FALSE)
}

solus_url <- function(property, depth, suffix = "p")
  sprintf(ENDPOINTS$solus$template, ENDPOINTS$solus$bucket, property, depth, suffix)

## The repaired NoData screen. 255 is NoData only where the raster is Byte; on a
## UInt16 layer it is a legitimate value and the origin's blanket screen deleted
## it. `is_byte` is read from the layer table rather than assumed.
solus_screen <- function(raw, is_byte) {
  bad <- !is.finite(raw) | raw <= NODATA_SENTINEL | raw == 65535
  if (isTRUE(is_byte)) bad <- bad | raw == 255
  raw[bad] <- NA_real_
  raw
}

## The layer table's columns are lower case (property, depth, filetype, scalar)
## and it carries NO datatype column, so whether 255 is NoData or data has to be
## read from the raster itself. terra::datatype() is the authority.
solus_is_byte <- function(url) {
  key <- cache_path(paste0("dtype_", gsub("[^A-Za-z0-9]+", "_", basename(url)), ".rds"))
  if (file.exists(key)) return(readRDS(key))
  v <- tryCatch(grepl("INT1U|Byte", terra::datatype(terra::rast(paste0("/vsicurl/", url)))[1],
                      ignore.case = TRUE), error = function(e) NA)
  if (!is.na(v)) saveRDS(v, key)
  isTRUE(v)
}

fetch_solus_point <- function(lon, lat, depth_cm, properties, tbl = solus_table()) {
  d <- SOLUS_DEPTHS[nearest_index(depth_cm, SOLUS_DEPTHS)]
  vapply(properties, function(q) {
    row <- tbl[tbl$property == q & tbl$filetype == "prediction" &
               (is.na(tbl$depth) | tbl$depth == d), ]
    if (!nrow(row)) row <- tbl[tbl$property == q & tbl$filetype == "prediction", ]
    sc  <- if (nrow(row)) as.numeric(row$scalar[1]) else 1
    u   <- solus_url(q, d)
    raw <- vsicurl_point(u, lon, lat)
    solus_screen(raw, solus_is_byte(u)) / sc          # the scalar is a DIVISOR
  }, numeric(1))
}

## ---- Schaap et al. (2024) --------------------------------------------------
## Schaap publishes seven SURFACES, not intervals, so the horizon midpoint is
## matched to the nearest surface and never to an interval midpoint. Getting
## this wrong is silent and expensive: midpoints {2.5, 10, 22.5, 45, 80, 150,
## 200} reproduce only 3,102 of the 6,008 stored layer assignments; these
## reproduce all 6,008.
SCHAAP_SURF <- c(L1 = 0, L2 = 5, L3 = 15, L4 = 30, L5 = 60, L6 = 100, L7 = 200)

schaap_url <- function(layer) sprintf(ENDPOINTS$schaap$template,
                                      ENDPOINTS$schaap$vg_files[[layer]])

## -9999.9 is the documented NoData and is screened on the STORED scale, before
## the back-transform: read as log10 it returns exactly 0, which is finite and
## looks like a value. The literal threshold is -9999, not -9999.9.
schaap_screen <- function(raw) { raw[!is.finite(raw) | raw <= -9999] <- NA_real_; raw }

## The Schaap rasters carry all five van Genuchten parameters as five BANDS of
## one GeoTIFF at 100 m, in a projected CRS rather than lon/lat, so the point has
## to be reprojected before extraction. Band order is theta_r, theta_s, alpha,
## n, Ksat, matching the parameter order everywhere else in this script.
fetch_schaap_params <- function(lon, lat, depth_cm) {
  if (!ok_terra) stop("terra is required")
  L <- names(SCHAAP_SURF)[nearest_index(depth_cm, SCHAAP_SURF)]
  u <- schaap_url(L)
  key <- cache_path(paste0("schaap_", L, "@", sprintf("%.5f_%.5f", lon, lat), ".rds"))
  raw <- if (file.exists(key)) readRDS(key) else {
    v <- tryCatch({
      r  <- terra::rast(paste0("/vsicurl/", u))
      pt <- terra::vect(cbind(lon, lat), crs = "EPSG:4326")
      if (!is.na(terra::crs(r)) && nzchar(terra::crs(r))) pt <- terra::project(pt, terra::crs(r))
      as.numeric(terra::extract(r, pt)[1, -1])
    }, error = function(e) rep(NA_real_, 5))
    if (any(is.finite(v))) saveRDS(v, key)
    v
  }
  raw <- schaap_screen(raw)
  list(layer = L,
       theta_r = to_canonical(raw[1], "schaap", "theta_r"),
       theta_s = to_canonical(raw[2], "schaap", "theta_s"),
       alpha   = to_canonical(raw[3], "schaap", "alpha"),
       npar    = to_canonical(raw[4], "schaap", "npar"),
       ksat    = to_canonical(raw[5], "schaap", "ksat"))
}

## ---- CoGTF -----------------------------------------------------------------
cogtf_url <- function(param, depth_cm) {
  stopifnot(depth_cm %in% ENDPOINTS$cogtf$depths)
  if (param == "ksat") sprintf(ENDPOINTS$cogtf$ksat, depth_cm, depth_cm)
  else                 sprintf(ENDPOINTS$cogtf$vg, param, depth_cm, depth_cm)
}

fetch_cogtf_point <- function(lon, lat, depth_cm) {
  d <- ENDPOINTS$cogtf$depths[nearest_index(depth_cm, ENDPOINTS$cogtf$depths)]
  q <- c(alpha = "alpha", npar = "n", theta_r = "thetar", theta_s = "thetas", ksat = "ksat")
  out <- vapply(names(q), function(k)
    to_canonical(vsicurl_point(cogtf_url(q[[k]], d), lon, lat), "cogtf", k), numeric(1))
  c(depth_cm = d, out)
}


## ===========================================================================
##  5. VERIFICATION
## ===========================================================================
## The point of the script. Compare what the endpoints return now against the
## 76 product columns stored in data/raw_curves_florida.rds, on a sample of
## layers, and report agreement column by column.
##
## Three kinds of disagreement, and only one of them is a bug:
##   EXPECTED   the two repairs in the header. solus_soc and solus_cec7 should
##              gain values where the origin had NA; nothing else should move.
##   DRIFT      a product released a new version since the extraction. POLARIS
##              v1.0 and the two Zenodo records are pinned, so this should not
##              happen for them; SOLUS100 and gSSURGO are living services.
##              gSSURGO in particular is refreshed annually and WILL drift.
##   DEFECT     anything else.

verify <- function(n_sample = 8L, seed = 20260728L, arms = NULL) {
  f <- file.path(D, "data/raw_curves_florida.rds")
  if (!file.exists(f)) { cat("  nothing to verify against\n"); return(invisible(NULL)) }
  stored <- readRDS(f)
  set.seed(seed)
  s <- stored[sample(nrow(stored), min(n_sample, nrow(stored))), ]
  cat("\n", strrep("-", 78), "\n", sep = "")
  cat(sprintf("VERIFICATION against %d of %d stored layers\n", nrow(s), nrow(stored)))
  cat(strrep("-", 78), "\n\n", sep = "")

  PARAMS <- c("alpha", "npar", "theta_r", "theta_s", "ksat")
  acc <- list()
  add <- function(col, stored_v, got_v) {
    acc[[col]] <<- rbind(acc[[col]], data.frame(stored = stored_v, got = got_v))
  }

  for (i in seq_len(nrow(s))) {
    lon <- as.numeric(s$lon[i]); lat <- as.numeric(s$lat[i])
    dep <- mean(c(as.numeric(s$hzn_top[i]), as.numeric(s$hzn_bot[i])))
    if (!is.finite(lon) || !is.finite(lat) || !is.finite(dep)) next

    if (is.null(arms) || "cogtf" %in% arms) {
      g <- tryCatch(fetch_cogtf_point(lon, lat, dep), error = function(e) NULL)
      if (!is.null(g)) for (q in PARAMS)
        add(paste0("cogtf_", q), suppressWarnings(as.numeric(s[[paste0("cogtf_", q)]][i])),
            unname(g[[q]]))
    }
    if (is.null(arms) || "polaris" %in% arms) {
      g <- tryCatch(fetch_polaris_point(lon, lat, dep), error = function(e) NULL)
      if (!is.null(g)) for (q in PARAMS)
        add(paste0("polaris_", q), suppressWarnings(as.numeric(s[[paste0("polaris_", q)]][i])),
            g[[q]])
    }
    if (is.null(arms) || "schaap" %in% arms) {
      g <- tryCatch(fetch_schaap_params(lon, lat, dep), error = function(e) NULL)
      if (!is.null(g)) for (q in PARAMS)
        add(paste0("schaap_", q), suppressWarnings(as.numeric(s[[paste0("schaap_", q)]][i])),
            g[[q]])
    }
    if (is.null(arms) || "solus" %in% arms) {
      props <- c("sandtotal", "silttotal", "claytotal", "dbovendry")
      g <- tryCatch(fetch_solus_point(lon, lat, dep, props), error = function(e) NULL)
      if (!is.null(g)) for (q in props)
        add(paste0("solus_", q), suppressWarnings(as.numeric(s[[paste0("solus_", q)]][i])),
            unname(g[[q]]))
    }
  }

  ## ROSETTA is one call for the whole sample, not one per layer
  if (is.null(arms) || "rosetta" %in% arms) {
    g <- tryCatch(fetch_rosetta(suppressWarnings(as.numeric(s$sand)),
                                suppressWarnings(as.numeric(s$silt)),
                                suppressWarnings(as.numeric(s$clay))),
                  error = function(e) NULL)
    if (!is.null(g)) for (q in PARAMS)
      acc[[paste0("rosetta_", q)]] <- data.frame(
        stored = suppressWarnings(as.numeric(s[[paste0("rosetta_", q)]])), got = g[[q]])
  }

  if (!length(acc)) { cat("  nothing could be fetched; check the network\n"); return(invisible(NULL)) }
  cat(sprintf("  %-20s %5s %7s %14s %s\n", "column", "n", "agree", "max |diff|", "verdict"))
  out <- NULL
  for (col in names(acc)) {
    a <- acc[[col]]; a <- a[is.finite(a$stored) & is.finite(a$got), ]
    if (!nrow(a)) { cat(sprintf("  %-20s %5s\n", col, "none")); next }
    d <- abs(a$stored - a$got)
    rel <- d / pmax(abs(a$stored), 1e-12)
    n_ok <- sum(rel < 1e-9)
    ## The Schaap rasters carry an UNDOCUMENTED sentinel of stored 0, which the
    ## origin does not catch: read as log10 it back-transforms to exactly 1 for
    ## alpha, n and Ksat and to 0 for the two water contents. This script reads
    ## through terra, which honours the raster's declared NoData tag and returns
    ## NA instead, so those rows disagree BY DESIGN and the disagreement is the
    ## repair. Fingerprint in the stored object: alpha == 1 on 771 rows, n == 1
    ## on 1,160, theta_s == 0 on 647. None of the 1,160 survives the physical
    ## parameter screen, so the paper's numbers are untouched either way.
    sentinel <- grepl("^schaap", col) &
      ((grepl("alpha|npar|ksat", col) & a$stored == 1) |
       (grepl("theta", col) & a$stored == 0))
    v <- if (n_ok == nrow(a)) "exact" else
         if (grepl("^ssurgo", col)) "drift expected" else
         if (all(rel[!sentinel] < 1e-9)) "exact off-sentinel" else "DIVERGES"
    cat(sprintf("  %-20s %5d %7s %14.3e %s\n", col, nrow(a),
                paste0(n_ok, "/", nrow(a)), max(d), v))
    out <- rbind(out, data.frame(column = col, n = nrow(a), agree = n_ok,
                                 max_abs_diff = max(d), verdict = v))
  }
  cat("\n  Exact means every fetched value matches the stored one to a relative\n")
  cat("  1e-9. \"Exact off-sentinel\" means the only disagreements are rows where\n")
  cat("  the origin let an undocumented stored zero through as a value and this\n")
  cat("  script returns NA; that is the repair, not a failure. gSSURGO is not\n")
  cat("  fetched: it is reissued annually and would drift by design.\n")
  saveRDS(out, file.path(D, "data/acquisition_verification.rds"))
  cat("\nwritten: data/acquisition_verification.rds\n")
  invisible(out)
}


## ---- the check that needs no network --------------------------------------
## Coverage and depth assignment are pure functions of the stored object and of
## the rules above, so they can be checked without fetching anything. A
## disagreement here is a defect in this script, not drift in a product.

FINGERPRINT <- list(
  ksat_finite = c(cogtf = 5844L, polaris = 5993L, rosetta = 5880L,
                  ssurgo = 5947L, schaap = 5894L, solus_rosetta = 5834L),
  schaap_status = c(ok = 5894L, nodata = 114L))

fingerprint <- function() {
  f <- file.path(D, "data/raw_curves_florida.rds")
  if (!file.exists(f)) return(invisible(NULL))
  r <- readRDS(f)
  cat("\n", strrep("-", 78), "\n", sep = "")
  cat("STRUCTURAL CHECK, no network\n")
  cat(strrep("-", 78), "\n\n", sep = "")
  say <- function(lbl, got, want)
    cat(sprintf("  %-30s %-14s %s\n", lbl, paste(got, collapse = " x "),
                if (isTRUE(all.equal(got, want))) "ok" else
                  paste("EXPECTED", paste(want, collapse = " "))))

  say("rows x cols", c(nrow(r), ncol(r)), c(6008L, 123L))
  for (q in names(FINGERPRINT$ksat_finite))
    say(paste0(q, "_ksat finite"),
        sum(is.finite(suppressWarnings(as.numeric(r[[paste0(q, "_ksat")]])))),
        FINGERPRINT$ksat_finite[[q]])
  st <- table(r$schaap_status)
  say("schaap_status ok / nodata", as.integer(st[c("ok", "nodata")]),
      unname(FINGERPRINT$schaap_status))

  ## every nearest-depth rule, re-derived from the horizon midpoint alone
  d  <- (suppressWarnings(as.numeric(r$hzn_top)) +
         suppressWarnings(as.numeric(r$hzn_bot))) / 2
  ok <- is.finite(d)
  agree <- function(pred, stored) sum(pred == stored, na.rm = TRUE)
  say("schaap_layer reproduced",
      agree(names(SCHAAP_SURF)[nearest_index(d[ok], SCHAAP_SURF)], r$schaap_layer[ok]),
      sum(ok & !is.na(r$schaap_layer)))
  say("polaris_depth reproduced",
      agree(names(POLARIS_MID)[nearest_index(d[ok], POLARIS_MID)], r$polaris_depth[ok]),
      sum(ok & !is.na(r$polaris_depth)))
  say("cogtf_depth_cm reproduced",
      agree(ENDPOINTS$cogtf$depths[nearest_index(d[ok], ENDPOINTS$cogtf$depths)],
            suppressWarnings(as.numeric(r$cogtf_depth_cm[ok]))),
      sum(ok & !is.na(r$cogtf_depth_cm)))
  say("solus_depth_cm reproduced",
      agree(SOLUS_DEPTHS[nearest_index(d[ok], SOLUS_DEPTHS)],
            suppressWarnings(as.numeric(r$solus_depth_cm[ok]))),
      sum(ok & !is.na(r$solus_depth_cm)))
  cat("\n  gSSURGO is deliberately absent from this block: it is the one arm that\n")
  cat("  does not match by nearest depth. It joins on a coordinate string, then by\n")
  cat("  half-open horizon containment, then takes the dominant component. It is\n")
  cat("  also the one arm guaranteed not to reproduce, because SSURGO is reissued\n")
  cat("  annually and nothing here pins the survey vintage.\n")
  invisible(NULL)
}


## ===========================================================================
##  6. THE MANIFEST
## ===========================================================================
## What a reader needs and the paper could not supply: every endpoint, with the
## date it was last exercised from this machine.

write_manifest <- function() {
  rows <- do.call(rbind, lapply(names(ENDPOINTS), function(k) {
    e <- ENDPOINTS[[k]]
    u <- c(e$api, e$endpoint, e$template, e$bucket, e$vg)
    a <- ACCESS[[k]]
    data.frame(source = k, what = e$what, endpoint = u[1],
               accessed = if (is.null(a)) NA_character_ else a$date,
               accessed_is_inferred = TRUE,
               inference_basis = if (is.null(a)) NA_character_ else a$basis,
               note = e$note, stringsAsFactors = FALSE)
  }))
  rows$manifest_written_on <- format(Sys.Date())
  saveRDS(rows, file.path(D, "data/acquisition_manifest.rds"))
  cat("\nwritten: data/acquisition_manifest.rds\n")
  print(rows[, c("source", "endpoint")], right = FALSE)
}


## ===========================================================================
##  RUN
## ===========================================================================
print_urls()
fingerprint()
write_manifest()
if (DO_FETCH) verify() else
  cat("\nStructural check only. Add --fetch to re-read the live rasters and\n",
      "compare them against the stored values.\n", sep = "")
cat("\nThis script names the endpoints and checks the stored values against them.\n")
cat("It verifies the object; it does not regenerate it.\n\n")
