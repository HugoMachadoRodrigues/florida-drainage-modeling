# Figures

Every figure here is **PNG at 600 dpi** and is written in no other format. PNG is
lossless, so nothing is given up against TIFF, and it is the one format that
opens from a repository page without a converter. EPS and TIFF were dropped at
revision 7; the scripts delete any stale copy they find, so a leftover file in
the working tree cannot be mistaken for a current one.

Nothing in this directory is edited by hand. Each file is written by the script
named beside it, and `run_all()` from the repository root regenerates the whole
set in about six minutes.

## Manuscript

| Figure | File | Drawn by |
|---|---|---|
| 1 | `studyarea_map.png` | `analysis/17_study_area_figures.R` |
| 2 | `fig1_retention_bias.png` | `analysis/16_figures.R` |
| 3 | `fig2_bh_horizon.png` | `analysis/16_figures.R` |
| 4 | `fig3_agreement_vs_discrimination.png` | `analysis/16_figures.R` |
| 5 | `fig4_discrimination.png` | `analysis/16_figures.R` |
| 6 | `variograms.png` | `analysis/14_spatial_structure.R` |
| 7 | `fig5_target_family.png` | `analysis/16_figures.R` |
| 8 | `fig6_filter_sweep.png` | `analysis/16_figures.R` |
| 9 | `studyarea_cellsweep.png` | `analysis/18_study_area_sensitivity.R` |

The kriged maps that were Figure 7 were removed on 23 October 2026 at the
co-author's review, and the figures after them moved up one. Figures 4 and 8
read the out-of-sample benchmarks of `analysis/22_out_of_sample_benchmarks.R`.

The file stems are the names the figures had before they were renumbered, and
they are deliberately unchanged. `analysis/20_build_hydrology_docx.py` keys on
them twice, for the embedded copies and for the package, and renaming a stem breaks
figure placement without failing the build.

## Not submitted

| File | Drawn by | What it is |
|---|---|---|
| `graphical_abstract.png` | `analysis/16_figures.R` | Optional, not cited in the text |
| `studyarea_inventory.png` | `analysis/17_study_area_figures.R` | Coverage per product, pairwise overlap, coverage patterns, common support |
| `studyarea_flow.png` | `analysis/17_study_area_figures.R` | The sample cascade from 6,008 layers to the evaluated set |

The last two are working figures. They are kept because they answer the two
questions a reader of Figure 1 asks next, and either could be promoted into the
article without regenerating anything.

## Regenerating one figure

```
Rscript -e 'source("run_all.R"); run_all(only = "figures")'
```

`figures` draws 2 to 5, 7 and 8 plus the graphical abstract, `studyarea` draws 1
and the two working figures, `spatial` draws 6, and `cellsweep` draws 9. Each script also prints its
figures to the RStudio Plots pane before writing them, so they can be inspected
without opening the files.

## Resolution

600 dpi is set once per script, in the constant `DPI` in the two study-area
scripts and in `14_spatial_structure.R`, and in the `dpi` argument of `render()`
in `analysis/16_figures.R`. It was 500 until 14 October 2026, which met the
ACSESS requirement; MDPI asks for 600.

The `.docx` builder does **not** embed these files directly: at 600 dpi the nine
manuscript figures alone would carry the document past the journal's 10 MB
limit. The builder downsamples a copy into `manuscript/build_hydrology/` and embeds
that. The files here are the archival copies and the ones the journal is given.
