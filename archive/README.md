# Archive

What the closed arms of this project left behind. **Nothing here is read by any
step of `run_all()`**, and no number in the manuscript, the supplement or
`docs/14-frozen-results.md` depends on a file in this directory. It is kept
because the research log in `docs/` cites these files by path, and a log whose
citations do not resolve is not a record.

Created 14 October 2026, when the material was moved out of `data/` and `docs/`.
Every tracked file was moved with `git mv`, so its history is intact: use
`git log --follow archive/<path>`.

---

## `superseded-run/`

The earlier run of the paper that is now
"Evaluation of six soil hydraulic products against water-release depth in
Florida sands". `docs/13-paper2-skeleton.md` is its one-page skeleton, written
when the working title was still about a cemented spodic horizon, and
`docs/12-preregistration.md` pre-registers the two design decisions it rested
on.

| file | what it is | cited by |
|---|---|---|
| `paper2_results.rds` | 6.2 MB, the full result object of that run | nothing |
| `paper2_allprofiles.rds` | the per-profile table behind it | nothing |
| `paper2_tables.rds` | its assembled tables | nothing |
| `paper2_shares.rds` | its variance shares | nothing |
| `shape_vs_magnitude.csv` | the measurement that forced the first design decision | `docs/12`, `docs/13` |
| `shape_three_way.csv` | its three-way breakdown | `docs/13` |
| `partition_eligible.rds` | the eligibility partition of that run | nothing |

The scripts that wrote them were deleted with the earlier `archive/` on 6 August
2026 and are readable in the history: `paper2_analysis.R` lines 146 and 263 wrote
the results and the tables, `paper2_figures.R:175` the shares,
`paper2_allprofiles.R:110`, `supplemental_tables.R:233` the partition, and
`shape_vs_magnitude.R` lines 130 and 243 the two CSV files. `git show
a748d76^:archive/code/paper2_analysis.R` and the sibling paths under
`archive/vzj/` reach them. The tables and the shares objects disagree on the same
partition because two different scripts wrote them, not because one supersedes
the other.

The numbered chain in `analysis/` supersedes all of it. Where a quantity here
and a quantity in `docs/14` disagree, `docs/14` is right by construction: it is
the contract, and these files predate it.

## `field-scale/`

The drainage-simulation arm the project opened with, and closed. The question
was whether the source of soil hydraulic data changes what a drainage model
predicts in Florida; the geometry and drainage-flux screen in
`docs/10-geometry-screen.md` invalidated the 68-well field design, and the arm
never produced a paper.

| file | what it is | cited by |
|---|---|---|
| `florida_well_geometry.csv` | re-derived well drainage geometry, 27 July 2026 | `docs/10` |
| `florida_well_landcover.csv` | land cover at each well | `docs/10` |
| `florida_field_sites.csv` | the candidate field sites; its `spacing_m` is superseded | `docs/10`, `08-field-scale-design.md` |
| `florida_streamgages.csv` | the streamgage inventory | `docs/02-data-inventory.md` |
| `03-drainmod-file-spec.md` | the DRAINMOD input and output file specification | `docs/07` |
| `04-swatdrain.md` | SWATDRAIN, the watershed-scale option | `docs/01`, `docs/06` |
| `05-required-inputs.md` | what either model would have required | `docs/04`, `docs/06` |
| `08-field-scale-design.md` | the statewide field-scale design | `docs/10` |

The scripts that produced three of these four CSV files were removed from the
working tree on 6 August 2026 under the policy in the main README, and are in the
history: `well_geometry.R:210`, `land_cover.R:77` and `derive_field_sites.R:47`,
reachable as `git show a748d76^:archive/field-design/well_geometry.R`.

`florida_streamgages.csv` is the exception: no commit in this repository contains
a script that writes it, and the same holds for `data/series_taxonomy.csv` and
`data/rosetta3_model_codes.csv`. Those three are the real exceptions to the
claim in Section 2.7 of the manuscript that every derived quantity has a
producing script; all three are acquisition byproducts rather than results, and
no number in the paper rests on the first two.

DRAINMOD itself is licensed software of NC State University. No file from any
installation is in this repository, here or anywhere else in it.

## `revisions/`

The reviewer rounds, as received. None is tracked by git: `*.docx` is ignored,
which is why these survived every reorganization in the working tree alone.

- `aug-05-panel/`, five documents dated 5 to 7 August 2026. The round the main
  README describes as the five-reviewer panel, after which the paper moved from
  Artificial Intelligence in Agriculture and became a soil physics paper.
- `aug-12-rounds/`, three documents dated 12 August 2026, `Revision_1` to
  `Revision_3`. These are the critiques of the Vadose Zone Journal text; each
  was assessed point by point and the accepted corrections are in the history
  from 12 August onward.

Later critiques, including the four rounds on the Remote Sensing build between
1 and 2 September 2026, arrived in conversation and were never files.

## `literature/`

`applsci-13-09252.pdf`, the one publisher PDF kept on disk. Ignored by git:
publisher PDFs are not redistributed from this repository, they are cited in
`REFERENCES.md`.

## `revisions/oct-23-golmohammadi/`

The co-author's review of the 15 October 2026 build, and what went back to her.

| file | what it is |
|---|---|
| `GG_comments_2026-10-23.docx` | her annotated copy, seven comments, exactly as received |
| `Hydrology_manuscript_as_reviewed_2026-10-15.docx` | the build she annotated, without her comments |
| `Hydrology_manuscript_tracked_changes_2026-10-23.docx` | the revised build as tracked changes against her copy, author Hugo Rodrigues, with a reply under each of her comments |
| `replies_to_comments.json` | the text of those replies |

The tracked file was made by Word's own Compare Documents (her copy as the
original, the rebuilt manuscript as the revised one) and then given the replies,
so nothing in it was edited by hand. Rejecting every change reproduces her copy
word for word; accepting every change in Word reproduces the rebuilt manuscript.
The decisions the review produced open `docs/14-frozen-results.md`.
