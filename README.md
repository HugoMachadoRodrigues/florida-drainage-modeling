# Do published soil hydraulic products carry site-level information?

Six published soil hydraulic property products, five of them machine-learning
models, evaluated against 6,008 measured Florida water-retention curves and
propagated to the water-table depth that releases 1 cm of water.

The finding is that regional agreement, dispersion and discrimination are
separable properties of a learned spatial product, and that the products tested
here have the first without the other two. One neural network reproduces the
regional median release depth to 2.5 cm while placing 98% of profiles inside a
4.2 cm window, where the same profiles span 42.0 cm measured, and while carrying
no more information than predicting the population mean at every site.

## Start here

| file | what it is |
|---|---|
| [`manuscript/vzj_manuscript.md`](manuscript/vzj_manuscript.md) | the manuscript. Edit this, never the .docx |
| `manuscript/Machado_Golmohammadi_VZJ_submission.docx` | the submission file, generated from the ACSESS template |
| [`docs/14-frozen-results.md`](docs/14-frozen-results.md) | **the contract.** Every number the manuscript may assert, with its script, population, sampling unit and interval, the sentence it licenses and the sentence it forbids |
| [`manuscript/vzj_supplement.md`](manuscript/vzj_supplement.md) | the supplement, Text S1 and Tables S1 to S9, generated end to end by script |
| `submission/` | everything the journal is given, with a manifest. Derived; rebuild rather than edit |

If a number in the manuscript disagrees with `docs/14`, the manuscript is wrong.

## Reproducing the manuscript

**Open `florida-drainage-modeling.Rproj`.** That sets the working directory,
points `FDM_ROOT` at the repository, and reports on startup whether anything is
missing. Then:

```r
source("run_all.R")
run_all(dry = TRUE)   # see the plan, touch nothing
run_all()             # about twenty minutes end to end
```

`run_all()` takes `to =` to stop after a named step, `only =` to run one, and
`docs = FALSE` to skip the two Word builds. It reports which step failed and how
to rerun it alone.

To drive it by hand instead, run from the repository root, in this order:

```bash
Rscript analysis/final_sandy_analysis.R
Rscript analysis/screen_and_d1.R
Rscript analysis/population_sensitivity.R
Rscript analysis/target_family.R
Rscript analysis/release_threshold.R
Rscript analysis/band_and_recalibration.R
Rscript analysis/efficiency_ceiling.R
Rscript analysis/dispersion_and_reference.R
Rscript analysis/verify_bh_vs_e.R
Rscript analysis/shape_mediation.R
Rscript analysis/where_the_error_sits.R
Rscript analysis/reference_reliability.R
Rscript analysis/vzj_supplement.R
Rscript analysis/figures.R
python3 analysis/build_vzj_docx.py
python3 analysis/build_vzj_supplement_docx.py
python3 analysis/assemble_submission.py
Rscript analysis/record_environment.R
```

`analysis/study_area_figures.R` is separate from that sequence. It draws the
study area, the sample inventory and the sample cascade into
`figures/studyarea_*.tif` at 500 dpi, reads only stored objects, and writes
nothing the manuscript depends on, so it can be run at any time. Run it inside
RStudio and each figure appears in the Plots pane before it is written. It is
written linearly rather than through helper functions, and every constant that
decides what is drawn is in one block at the top.

Every script resolves paths from `FDM_ROOT`, defaulting to the working
directory, so the sequence runs in any clone provided you start at its root.
Set `FDM_ROOT` if you need to run from elsewhere.

The last three build the two Word files on the ACSESS template and gather them
with the figures into `submission/`, which is what the journal is given. That
directory is derived: never edit anything in it, rebuild instead.

In order: population and retention bias; parameter screen, *D*₁ and both
saturation references; the filter sweep and unrestricted population; the depth
family of targets with its texture control; the release-threshold family with the
same control; the component-clustered simultaneous band and the cross-validated
recalibration; the per-product efficiency ceiling; the robust-scale, trimming,
saturation-reference and common-support checks; the Bh against E contrast;
the shape adjustment behind the Bh residual; depth-band attribution; Text S1 and
supplementary tables S1 to S9; six figures as EPS and TIFF; the two submission
documents built on the ACSESS template; and the environment of record.

`target_family.R` must run before `release_threshold.R`, which reads its measured
texture covariates, and both before `vzj_supplement.R`.


`analysis/checks/` holds the supporting verification cited in `docs/14`:
comparability controls for the spodic stratum, the horizon-effect test, the
cross-scale coupling test and the vertical compensation index. They are not on
the path above because no number in the manuscript depends on rerunning them.

## Layout

| directory | contents | on the remote? |
|---|---|---|
| `analysis/` | everything that produces a number in the manuscript | yes |
| `manuscript/` | the current submission and its source | yes |
| `figures/` | six figures as EPS, LZW TIFF at 500 dpi and PNG | yes |
| `data/` | derived per-profile and per-layer results | yes |
| `docs/` | the contract, and the record of how the design was arrived at | yes |
| `archive/` | superseded work, kept for provenance | yes |
| `submission/` | the two Word files, six figures as EPS and TIFF, and a manifest | no, derived |
| `drainmod/` | the simulation arm, see its own [README](drainmod/README.md) | probes only |
| `literature/` | publisher PDFs, cited in `REFERENCES.md` | no |

`archive/` holds the version written for Artificial Intelligence in Agriculture,
an earlier Vadose Zone Journal draft it had replaced, the 68-well field design
that the geometry screen in [`docs/10`](docs/10-geometry-screen.md) invalidated,
and the earlier proposals. Nothing there is current.

## How the results were audited

The headline results were extreme enough to warrant an independent check. Two
adversarial rounds were run: six auditors each attacking a distinct failure
hypothesis, then refuters whose task was to overturn what the auditors found.

The integrator survived. An independently written rebuild reproduced
`data/d1_all_eligible.rds` at exactly 0.000e+00 on all 579 profiles, matched
analytic solutions, and was grid-converged. Four real defects were established
and fixed, all upstream of the integration: a permissive parameter guard, an
asymmetric saturation reference, nodata sentinels reported as valid by their own
status field, and a missing test of whether any product beats a constant.

Two alarming allegations did **not** survive refutation and are recorded in the
withdrawal list of `docs/14`: that the whole result is an artefact of restricting
the population by texture, and that the gSSURGO fit is unidentified. The first is
answered by a 19-setting filter sweep in which the covariate-driven benchmark is
flat while the texture-driven arms collapse; the second rested on a false premise
about storage precision.

## Companion repositories

| repository | role |
|---|---|
| `hydroPed` | Paper 1, the seven-product benchmark against measured Florida data |
| `hzPTF` | whether horizon designation improves water-retention prediction |
| `drainmodR` | writes DRAINMOD and SWATDRAIN inputs from measured curves |

## Licensing note

DRAINMOD is licensed software of NC State University and is neither redistributed
nor reverse engineered here. No file from any DRAINMOD installation is committed.
Publisher PDFs are not redistributed either; they are cited in `REFERENCES.md`.

`data/final_sandy_set.rds` and `data/raw_curves_florida.rds` contain the
harmonised Florida extract of the GSHP database, which Gupta et al. publish at
<https://doi.org/10.5281/zenodo.6640246> under CC BY 4.0. Redistributing it here
with attribution is what that licence permits, and the Data Availability
Statement says so. An earlier version of that statement claimed the measured data
were not redistributed, which was false of this repository.

## Status

**The repository stays private until the paper is accepted.** That is a settled
decision, not an open question. The Data Availability Statement says the code and
the derived quantities are available from the corresponding author until then,
and public at this URL on acceptance. A reviewer suggested depositing with a DOI
instead; that was declined. Do not raise either again.

Target journal is **Vadose Zone Journal**, formatted to the ACSESS template. The
paper moved there from Artificial Intelligence in Agriculture after two audit
rounds and a five-reviewer panel left it substantially a soil physics paper: the
efficiency decomposition is Murphy (1988) and Gupta et al. (2009), the target
family and texture control are soil physics, and one of the six products
evaluated was itself published in VZJ. Soil science is absent from the AIIA
stated scope, which was a standing desk-rejection risk. The superseded version is
in `archive/aiia/`.
