# Do published soil hydraulic products carry site-level information?

Six published soil hydraulic property products, five of them machine-learning
models, evaluated against 6,008 measured Florida water-retention curves and
propagated to the water-table depth that releases 1 cm of water.

The finding is that accuracy, dispersion and discrimination are separable
properties of a learned spatial product, and that the products tested here have
the first without the other two. One neural network reproduces the regional
median release depth to 2.5 cm while placing 98% of profiles inside a 3.7 cm
window, where the same profiles span 42.0 cm measured, and while carrying no more
information than predicting the population mean at every site.

## Start here

| file | what it is |
|---|---|
| [`manuscript/aiia_manuscript.md`](manuscript/aiia_manuscript.md) | the manuscript. Edit this, never the .docx |
| `manuscript/Machado_Golmohammadi_AIIA_submission.docx` | the submission file, generated |
| [`docs/14-frozen-results.md`](docs/14-frozen-results.md) | **the contract.** Every number the manuscript may assert, with its script, population, sampling unit and interval, the sentence it licenses and the sentence it forbids |

If a number in the manuscript disagrees with `docs/14`, the manuscript is wrong.

## Reproducing the manuscript

Run from the repository root, in this order:

```bash
Rscript analysis/final_sandy_analysis.R
Rscript analysis/aiia_corrections.R
Rscript analysis/aiia_disclosure.R
Rscript analysis/verify_bh_vs_e.R
Rscript analysis/where_the_error_sits.R
Rscript analysis/aiia_supplement.R
Rscript analysis/aiia_figures.R
python3 analysis/build_aiia_docx.py
```

In order: population and retention bias; parameter screen, *D*₁ and both
saturation references; the filter sweep and unrestricted population; the Bh
against E contrast; depth-band attribution; supplementary tables S1 to S6; six
figures as EPS and TIFF; and the submission .docx.

`analysis/checks/` holds the supporting verification cited in `docs/14`:
comparability controls for the spodic stratum, the horizon-effect test, the
cross-scale coupling test and the vertical compensation index. They are not on
the path above because no number in the manuscript depends on rerunning them.

## Layout

| directory | contents | on the remote? |
|---|---|---|
| `analysis/` | everything that produces a number in the manuscript | yes |
| `manuscript/` | the current submission and its source | yes |
| `figures/aiia/` | six figures as EPS, LZW TIFF at 500 dpi and PNG | yes |
| `data/` | derived per-profile and per-layer results | yes |
| `docs/` | the contract, and the record of how the design was arrived at | yes |
| `archive/` | superseded work, kept for provenance | yes |
| `drainmod/` | the simulation arm, see its own [README](drainmod/README.md) | probes only |
| `literature/` | publisher PDFs, cited in `REFERENCES.md` | no |

`archive/` holds the Vadose Zone Journal version this paper replaced, the 68-well
field design that the geometry screen in [`docs/10`](docs/10-geometry-screen.md)
invalidated, and the earlier proposals. Nothing there is current.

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

## Status

Manuscript drafted, audited and corrected. Outstanding before submission: the
USD 1,000 article processing charge, and the scope question, since soil science
is not named in the journal's stated scope and the paper is framed as an
evaluation of machine-learning predictions.
