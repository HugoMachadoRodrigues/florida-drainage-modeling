## Loaded automatically when the project is opened, and by any Rscript run from
## the project root. Its only job is to make the working directory explicit and
## to say, once, what is missing.
##
## Every analysis script resolves its paths from FDM_ROOT and falls back to the
## working directory, so setting it here means a script also runs correctly if
## you change directory mid-session or source it from elsewhere.

local({
  root <- normalizePath(".", mustWork = FALSE)
  Sys.setenv(FDM_ROOT = root)

  if (!interactive()) return(invisible(NULL))

  need_r  <- c("maps")                       # everything else is base R
  miss_r  <- need_r[!vapply(need_r, requireNamespace, logical(1), quietly = TRUE)]
  need_x  <- c(pandoc = "the document builder",
               python3 = "the document builder",
               soffice = "the document builder, for the supplement page count")
  need_py <- c(PIL = "downsampling the embedded figures and stamping their dpi",
               pypdf = "counting the supplement's pages")
  miss_py <- if (nzchar(Sys.which("python3")))
    need_py[vapply(names(need_py), function(m)
      system2("python3", c("-I", "-c", shQuote(paste0("import ", m))),
              stdout = FALSE, stderr = FALSE) != 0L, logical(1))] else character()
  miss_x  <- need_x[!nzchar(Sys.which(names(need_x)))]

  hdr <- function(s) cat("\n", s, "\n", strrep("-", nchar(s)), "\n", sep = "")
  hdr("florida-drainage-modeling")
  cat("Evaluation of six soil hydraulic products against water-release depth\n")
  cat("in Florida sands. Rodrigues and Golmohammadi, Hydrology (MDPI).\n")
  cat("\nroot   ", root, "\n", sep = "")
  cat("R      ", R.version.string, "\n", sep = "")

  if (length(miss_r))
    cat("\nMISSING R PACKAGES: ", paste(miss_r, collapse = ", "),
        "\n  install.packages(c(", paste0('"', miss_r, '"', collapse = ", "), "))\n", sep = "")
  if (length(miss_x))
    cat("\nMISSING COMMAND LINE TOOLS, only needed for the listed step:\n",
        paste0("  ", names(miss_x), "  ", miss_x, collapse = "\n"), "\n", sep = "")
  if (length(miss_py))
    cat("\nMISSING PYTHON PACKAGES, only needed by the document builder:\n",
        paste0("  ", names(miss_py), "  ", miss_py, collapse = "\n"),
        ## PIL is the import name; the distribution is pillow.
        "\n  python3 -m pip install ",
        paste(ifelse(names(miss_py) == "PIL", "pillow", names(miss_py)), collapse = " "),
        "\n", sep = "")
  if (!length(miss_r) && !length(miss_x) && !length(miss_py))
    cat("\nall dependencies present\n")

  cat("\nto reproduce everything:  source(\"run_all.R\")")
  cat("\nto see the plan first:    source(\"run_all.R\"); run_all(dry = TRUE)\n\n")
})
