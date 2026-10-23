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
| [`manuscript/manuscript.md`](manuscript/manuscript.md) | the manuscript. Edit this, never the .docx |
| `submission_hydrology/Hydrology_manuscript_Hugo_Golmar.docx` | the submission file, generated from the Hydrology template |
| [`docs/14-frozen-results.md`](docs/14-frozen-results.md) | **the contract.** Every number the manuscript may assert, with its script, population, sampling unit and interval, the sentence it licenses and the sentence it forbids |
| [`manuscript/tables.md`](manuscript/tables.md) | the fourteen computed tables of the article, generated end to end by script |
| `submission_hydrology/` | the same paper fitted to the *Hydrology* (MDPI) template, derived from the same source by `analysis/20_build_hydrology_docx.py`. Derived; rebuild rather than edit |

If a number in the manuscript disagrees with `docs/14`, the manuscript is wrong.

## Reproducing the manuscript

**Open `florida-drainage-modeling.Rproj`.** That sets the working directory,
points `FDM_ROOT` at the repository, and reports on startup whether anything is
missing. Then:

```r
source("run_all.R")
run_all(dry = TRUE)   # see the plan, touch nothing
run_all()             # about six and a half minutes end to end, all 22 steps
```

`run_all()` takes `to =` to stop after a named step, `only =` to run one, and
`docs = FALSE` to skip the document build. It reports which step failed and how
to rerun it alone.

To drive it by hand instead, run from the repository root, in the order below,
which is the order `run_all()` uses. The number in front of each script roughly
follows the chain, with two exceptions written out here: `21` and `22`, added on
23 October 2026 at the co-author's review, run after `14` and before the figures,
and `15` is numbered where it belongs in the argument and must run after `18`.
Run them as listed and the dependencies are satisfied:

```bash
Rscript analysis/01_final_sandy_analysis.R          # the population, retention bias per head
Rscript analysis/02_screen_and_d1.R                 # parameter screen, D1, both saturation references
Rscript analysis/03_population_sensitivity.R        # filter sweep, unrestricted population
Rscript analysis/04_target_family.R                 # V(30/60/90/120), measured-texture control
Rscript analysis/05_release_threshold.R             # D_q at 0.5, 1, 2 and 5 cm
Rscript analysis/06_band_and_recalibration.R        # sup-t band, cross-validated recalibration
Rscript analysis/07_efficiency_ceiling.R            # the identity and the per-product ceiling
Rscript analysis/08_dispersion_and_reference.R      # robust scales, trimming, common support
Rscript analysis/09_reference_reliability.R         # reliability of the reference, ICC by series
Rscript analysis/10_verify_bh_vs_e.R                # the Bh against E contrast
Rscript analysis/11_shape_mediation.R               # the P60 shape adjustment
Rscript analysis/12_where_the_error_sits.R          # depth-band attribution and horizon-to-profile coupling
Rscript analysis/13_functional_evaluation_metrics.R # IMD, MRE, class shares
Rscript analysis/14_spatial_structure.R             # variograms and nested model (Figure 6)
Rscript analysis/21_reference_construction.R        # D1 against a reference from fitted curves
Rscript analysis/22_out_of_sample_benchmarks.R      # kriging, texture and series benchmarks
Rscript analysis/16_figures.R                       # Figures 2 to 5, 7, 8
Rscript analysis/17_study_area_figures.R            # Figure 1, inventory, sample cascade
Rscript analysis/18_study_area_sensitivity.R        # Figure 9, the CELL sweep
Rscript analysis/15_tables.R                        # the fourteen computed tables; after 18
Rscript analysis/19_record_environment.R            # docs/environment.md
python3 analysis/20_build_hydrology_docx.py        # every document, into submission_hydrology/
```

Step `20` is the only one that writes a document. It reads the same
`manuscript/manuscript.md`, so no number can differ between the two
versions, and takes what MDPI asks for and the ACSESS template does not from
two small files: `manuscript/hydrology_frontmatter.md` (the 200-word abstract
and the keywords) and `manuscript/hydrology_references.json` (the list in MDPI
style, keyed so each entry matches its citations). Everything else, the
numbered citations in order of appearance, the title case, the MDPI back
matter, the equation numbering and the template's own front-matter shell, is
derived. `manuscript/hydrology-template.dot` is the journal's template as
downloaded, on 14 October 2026; its running head already reads
"Hydrology 2026, 13", and the build asserts that rather than patching it.

Hydrology asks for no Highlights, so the four bullets the *Remote Sensing*
build required are gone with it; `manuscript/remotesensing-template.dot` stays
for the record of that round.

`analysis/00_acquire_products.R` sits outside the chain and is numbered 00
because it comes before all of it: it names the endpoint of every product and
checks the stored values against them. It is not part of a rebuild, since a full
fetch moves gigabytes.

**Only four of those orderings are forced**, and the rest is convention:
`01` defines the population, so everything follows it; `02` writes
`data/d1_corrected.rds`, which everything downstream propagates; `04` must
precede `05`, which reads its measured texture covariates; and `15` must follow
every script whose object it tabulates, which includes `18`: it reads
`data/study_area_sensitivity.rds`, so `15` runs after `18` and not at its
numbered position. Scripts `16` to `18` only read stored objects and write
figures, so those three can be run in any order among themselves. Run one of
them inside RStudio and each figure appears in the Plots pane before it is
written.

Every script resolves paths from `FDM_ROOT`, defaulting to the working
directory, so the sequence runs in any clone provided you start at its root.
Set `FDM_ROOT` if you need to run from elsewhere.

The last one builds the manuscript and the cover letter on the
Hydrology template and gathers them with the figures into
`submission_hydrology/`, which is what the journal is given. That directory is
derived: never edit anything in it, rebuild instead.

`analysis/checks/` holds the supporting verification cited in `docs/14`:
comparability controls for the spodic stratum, the horizon-effect test, the
cross-scale coupling test and the vertical compensation index. They carry no
number because they are not on the path above: no figure in the manuscript
depends on rerunning them.

`analysis/_shared.R` is sourced, never run. Files whose name begins with an
underscore are libraries, not steps, which is why it has no number and why
`run_all()` does not list it. It holds the four pieces of arithmetic the
manuscript describes once and the scripts used to implement eight times: the
physical parameter screen of Section 2.5, the assembly of a profile into a 1 cm
column, the drained volume *V*(*d*), and the level set *D*q. If the manuscript
states a rule once, that file implements it once.

It was introduced by replacing each copy in turn and requiring every object under
`data/` to come back byte for byte identical. All thirty did, and so did every
figure.

Three scripts in `analysis/` carry no number, and they are not all alike.

`d1_distribution_shape.R` is live. It writes nothing; it is the diagnostic
behind the statement that gSSURGO's matching standard deviation is carried by
its tails, and it reads `data/d1_corrected.rds` like everything else.

`d1_sensitivity.R` and `d1_full_and_dispersion.R` are **superseded and refuse to
run**. Both carry the nearest-horizon extrapolation that `02` now rejects, and
both work on the 579-profile population the zero-thickness guard retired. They
are kept because they document how the analysis got here, and because
`d1_full_and_dispersion.R` holds the equivalence check that pinned the
vectorised integrator against the pre-vectorised one. To run either for the
record, set `FDM_ALLOW_LEGACY=1`.

That pair is the reason step `12` had to move. It read
`data/d1_all_eligible.rds`, written by `d1_full_and_dispersion.R`, and because
that script sits outside `run_all()` its output did not follow the guard: every
other step held 578 profiles while that object still held 579. Step `12` now
reads `data/d1_corrected.rds`, the object of record from step `02`. The two
agree on every profile except the one the guard corrected.

## Layout

| directory | contents | on the remote? |
|---|---|---|
| `analysis/` | everything that produces a number in the manuscript | yes |
| `manuscript/` | the current submission and its source | yes |
| `figures/` | every figure as PNG at 600 dpi, with the script that draws it | yes |
| `data/` | the measured extract and the derived per-profile and per-layer results | yes |
| `data-raw/` | the per-point cache of product queries, rebuilt by `analysis/00` | no |
| `docs/` | the contract, and the record of how the design was arrived at | yes |
| `archive/` | the closed arms: see its own [README](archive/README.md) | data and notes only |
| `submission_hydrology/` | the Hydrology package | no, derived |

Superseded **text and code** are not carried in this repository. The version
written for Artificial Intelligence in Agriculture, the earlier Vadose Zone
Journal draft it replaced, and the scripts of the field-scale arm were removed on
6 August 2026 and are recoverable from the history rather than from a directory;
`git show a748d76^:archive/` lists them. That is why the citations of
`../scripts/*.R` in [`docs/10`](docs/10-geometry-screen.md),
[`docs/12`](docs/12-preregistration.md) and
[`docs/13`](docs/13-paper2-skeleton.md) do not resolve in the working tree.

What the closed arms left behind as **data and design notes** is kept, under
[`archive/`](archive/README.md), because the research log cites those files by
path: the superseded run of this paper, the 68-well field design that the
geometry screen in `docs/10` invalidated, and the DRAINMOD and SWATDRAIN
specifications. Nothing under `archive/` is read by any step of `run_all()`.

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
answered by a 19-setting filter sweep in which the out-of-sample map benchmark
holds a trimmed dispersion ratio of 0.48 to 0.59 while the texture-driven arms
collapse; the second rested on a false premise
about storage precision.

## Companion repositories

| repository | role |
|---|---|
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

Target journal is **Hydrology** (MDPI), two authors, Golmohammadi
corresponding. The paper moved to Artificial Intelligence in Agriculture first,
then to Vadose Zone Journal after two audit rounds and a five-reviewer panel
left it substantially a soil physics paper, then to Remote Sensing in September
2026 and to Hydrology in October. The Vadose Zone Journal build was retired on
14 October 2026 and is in the history. What made it a soil physics paper: the
efficiency decomposition is Murphy (1988) and Gupta et al. (2009), the target
family and texture control are soil physics, and one of the six products
evaluated was itself published in VZJ. Soil science is absent from the AIIA
stated scope, which was a standing desk-rejection risk. The superseded version is
in the history, not in the working tree.
