## Reproduce the whole paper, in the order the steps depend on one another.
##
##   source("run_all.R")            defines run_all() and prints how to use it
##   run_all()                      runs everything
##   run_all(dry = TRUE)            prints the plan and touches nothing
##   run_all(to = "figures")        stops after the named step
##   run_all(only = "tables")       runs one step
##   run_all(docs = FALSE)          skips the document build, running R only
##
## The order matters in seven places and nowhere else:
##   final_sandy_analysis  ->  everything, it defines the population
##   screen_and_d1         ->  everything propagated, it writes d1_corrected.rds
##   target_family         ->  release_threshold, which reads its texture covariates,
##                             and the benchmarks, which read the same covariates
##   population_sensitivity -> the benchmarks, which check their sweep against it,
##                             and the figures, which draw the sweep
##   benchmarks            ->  the figures and the computed tables, which draw and
##                             tabulate the benchmarks (Figures 4 and 8, Tables 4 and 18)
##   reference_construction -> the computed tables (Table 12f)
##   study_area_sensitivity -> the computed tables, which read its cell sweep
## and the table step must come after every script that writes an object it
## reads. It sat fourteenth until 14 October 2026, three places ahead of the
## cell sweep it reads, so every run until then built the supplement from the
## previous run's object. No number moved, because that object was stable, but
## the promise on the line above was not being kept.
##
## analysis/_shared.R is sourced by the steps that need it and is not a step
## itself: the leading underscore marks a library. It carries the parameter
## screen, the column assembly, V(d) and D_q, each written once.
##
## Provenance sits outside this chain, in analysis/00_acquire_products.R, which
## names the endpoint of every product and checks the stored values against them.
## It is not a step here because a full fetch moves gigabytes and takes hours:
##   Rscript analysis/00_acquire_products.R --urls     every endpoint, no network
##   Rscript analysis/00_acquire_products.R --verify   check the cache
##
## Timings on a 2026 laptop: the whole chain is about five minutes,
## of which reference_reliability is about three, because it integrates the
## reference 500 times over 578 profiles. It parallelises over replicates, so
## that step is core-bound. The benchmarks take about forty seconds, most of it
## the kriging repeated across the 19 population definitions; no other step
## takes longer than half a minute.

STEPS <- list(
  list(id = "population",   cmd = "analysis/01_final_sandy_analysis.R",
       what = "the population and the retention bias at each measured head"),
  list(id = "d1",           cmd = "analysis/02_screen_and_d1.R",
       what = "parameter screen, D1 on both saturation references, dbNSE"),
  list(id = "sensitivity",  cmd = "analysis/03_population_sensitivity.R",
       what = "filter sweep, unrestricted population, stratum demeaning"),
  list(id = "targets",      cmd = "analysis/04_target_family.R",
       what = "V(30/60/90/120) with the measured-texture control"),
  list(id = "thresholds",   cmd = "analysis/05_release_threshold.R",
       what = "D_q at 0.5, 1, 2 and 5 cm, on one fixed sample per product"),
  list(id = "band",         cmd = "analysis/06_band_and_recalibration.R",
       what = "component-clustered sup-t band, cross-validated recalibration"),
  list(id = "ceiling",      cmd = "analysis/07_efficiency_ceiling.R",
       what = "the identity, the per-product ceiling, the calibration diagnostic"),
  list(id = "dispersion",   cmd = "analysis/08_dispersion_and_reference.R",
       what = "robust scales, trimming, both references, common support"),
  list(id = "reliability",  cmd = "analysis/09_reference_reliability.R",
       what = "reliability of the reference, ICC by soil series"),
  list(id = "bh",           cmd = "analysis/10_verify_bh_vs_e.R",
       what = "the Bh against E contrast, all three quantities"),
  list(id = "shape",        cmd = "analysis/11_shape_mediation.R",
       what = "the P60 shape adjustment behind the Bh residual"),
  list(id = "bands",        cmd = "analysis/12_where_the_error_sits.R",
       what = "the 0 to 30 cm depth-band attribution"),
  list(id = "twostage",     cmd = "analysis/13_functional_evaluation_metrics.R",
       what = "IMD, MRE, class shares and the variogram, as the prior studies"),
  list(id = "spatial",      cmd = "analysis/14_spatial_structure.R",
       what = "Figure 6: variograms and the nested model"),
  list(id = "reference",    cmd = "analysis/21_reference_construction.R",
       what = "D1 against a reference built from fitted van Genuchten curves"),
  list(id = "benchmarks",   cmd = "analysis/22_out_of_sample_benchmarks.R",
       what = "cross-validated kriging, texture and series benchmarks"),
  list(id = "figures",      cmd = "analysis/16_figures.R",
       what = "figures 2 to 5, 7 and 8, plus the graphical abstract"),
  list(id = "studyarea",    cmd = "analysis/17_study_area_figures.R",
       what = "Figure 1, plus the inventory and the sample cascade"),
  list(id = "cellsweep",    cmd = "analysis/18_study_area_sensitivity.R",
       what = "whether Fig. 1b depends on CELL and MIN_IN_CELL (Table 8; no longer a figure)"),
  list(id = "revision1",    cmd = "analysis/23_revision_round1.R",
       what = "the analyses requested at the first round of review at Hydrology"),
  list(id = "tables",       cmd = "analysis/15_tables.R",
       what = "the computed tables of the article"),
  list(id = "environment",  cmd = "analysis/19_record_environment.R",
       what = "docs/environment.md, the R version and platform of record"),
  list(id = "docx",         cmd = "analysis/20_build_hydrology_docx.py", doc = TRUE,
       what = "the manuscript and the cover letter, into submission_hydrology/")
)

run_all <- function(dry = FALSE, to = NULL, only = NULL, docs = TRUE, quiet = FALSE) {
  root <- Sys.getenv("FDM_ROOT", unset = normalizePath("."))
  sel <- STEPS
  if (!is.null(only)) sel <- Filter(function(s) s$id %in% only, sel)
  if (!is.null(to)) {
    ids <- vapply(sel, `[[`, "", "id")
    if (!to %in% ids) stop("no step called ", to, ". steps: ", paste(ids, collapse = ", "))
    sel <- sel[seq_len(which(ids == to))]
  }
  if (!docs) sel <- Filter(function(s) is.null(s$doc), sel)
  if (!length(sel)) stop("nothing selected")

  cat(sprintf("\n%-13s  %-62s %s\n", "step", "produces", "script"))
  cat(strrep("-", 118), "\n")
  for (s in sel) cat(sprintf("%-13s  %-62s %s\n", s$id, s$what, s$cmd))
  if (dry) { cat("\ndry run, nothing was executed\n"); return(invisible(sel)) }

  cat("\n")
  t0 <- proc.time()[3]; failed <- character(0); skipped <- character(0)
  for (s in sel) {
    ## The document step needs pandoc and PIL, which downsamples the embedded
    ## figures and stamps their dpi. It needed pypdf and LibreOffice too while
    ## there was a supplement whose front page stated its own page count; that
    ## went when the tables moved into the article on 15 October 2026. Testing
    ## pandoc alone, or testing the Python side only when python3 exists, made a
    ## clone report FAIL with a traceback where a SKIP was intended.
    miss <- if (!is.null(s$doc)) {
      have_py <- nzchar(Sys.which("python3"))
      want <- c(pandoc = !nzchar(Sys.which("pandoc")),
                python3 = !have_py)
      if (have_py)
        for (m in c("PIL"))
          want[m] <- system2("python3", c("-I", "-c", shQuote(paste0("import ", m))),
                             stdout = FALSE, stderr = FALSE) != 0L
      if (any(want)) paste(names(want)[want], collapse = ", ") else NULL
    } else NULL
    if (!is.null(miss)) miss <- paste(miss, "not installed")
    if (!is.null(miss)) {
      cat(sprintf("  SKIP  %-13s %s\n", s$id, miss))
      skipped <- c(skipped, s$id); next
    }
    t1 <- proc.time()[3]
    cmd <- if (grepl("[.]py$", s$cmd)) "python3" else "Rscript"
    out <- suppressWarnings(system2(cmd, file.path(root, s$cmd),
                                    stdout = TRUE, stderr = TRUE))
    st  <- attr(out, "status")
    ok  <- is.null(st) || identical(st, 0L)
    cat(sprintf("  %s  %-13s %6.1f s   %s\n", if (ok) "ok  " else "FAIL",
                s$id, proc.time()[3] - t1, s$cmd))
    if (!ok) {
      failed <- c(failed, s$id)
      cat(paste0("        ", utils::tail(out, 12), collapse = "\n"), "\n")
    } else if (!quiet && length(out)) {
      keep <- grep("^written:|^  written:", out, value = TRUE)
      if (length(keep)) cat(paste0("        ", keep, collapse = "\n"), "\n")
    }
  }
  cat(sprintf("\n%d of %d steps ran, %.1f min total\n",
              length(sel) - length(failed) - length(skipped), length(sel),
              (proc.time()[3]-t0)/60))
  if (length(failed)) {
    cat("FAILED: ", paste(failed, collapse = ", "), "\n")
    ## Not "rerun one with run_all(only = ...)": a step usually fails because
    ## something it reads is not there yet, and rerunning it alone reproduces
    ## the failure. The step's own message says what to run.
    cat("read the step's message above: it names what to run first.\n")
    ## A failed chain must be a failed command. This exited 0 until 14 October
    ## 2026, so nothing calling it could tell.
    if (!interactive()) quit(save = "no", status = 1L)
  } else if (length(skipped)) {
    cat("SKIPPED: ", paste(skipped, collapse = ", "), "\n")
    cat("the R chain is complete; the document was not built.\n")
  } else {
    cat("every number in the manuscript is now reproduced from the stored data.\n")
    cat("check it against docs/14-frozen-results.md, which has authority over the text.\n")
  }
  invisible(failed)
}

if (!interactive()) {
  a <- commandArgs(trailingOnly = TRUE)
  ## `Rscript run_all.R` with no argument printed nothing, ran nothing and
  ## exited 0, which reads as success. It now says what it takes.
  if (!length(a))
    cat("usage:  Rscript run_all.R --run | --dry\n",
        "        Rscript -e 'source(\"run_all.R\"); run_all()'\n", sep = "")
  else if ("--dry" %in% a || "--list" %in% a) run_all(dry = TRUE)
  else if ("--run" %in% a) run_all()
  else { cat("unknown argument: ", paste(a, collapse = " "), "\n", sep = ""); quit(save = "no", status = 2L) }
} else {
  cat("run_all() is defined.",
      "\n  run_all(dry = TRUE)   see the plan",
      "\n  run_all()             run everything, about five minutes",
      "\n  run_all(only = \"figures\")\n")
}
