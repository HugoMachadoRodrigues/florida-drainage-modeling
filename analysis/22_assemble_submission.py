#!/usr/bin/env python3
"""Gather everything the journal has to be given into one folder, and say what
each file is for.

Until now the deliverables were scattered: the manuscript .docx in manuscript/,
the supplement only as markdown, the figures in figures/ under working names,
and nothing anywhere saying which of them the submission system actually wants.
This builds submission/ from the current state of the repository and writes a
manifest beside them.

Nothing here is authored. Every file is copied from what the build scripts
produced, so running this after a rebuild is always safe and running it before
one will fail loudly on the missing file rather than ship a stale copy.

Usage: python3 analysis/22_assemble_submission.py
"""

import shutil
import sys
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "submission"

# Every figure is PNG at 600 dpi and nothing else. PNG is lossless, so nothing is
# given up against TIFF, and it is the one format a reader can open straight from
# the repository. Each entry names the script that draws it, because a figure
# nobody can regenerate is not reproducible whatever format it ships in.
FIGS = {
    1: ("studyarea_map", "The evaluated population, spodic occurrence, Bh depth and texture",
        "analysis/17_study_area_figures.R"),
    2: ("fig1_retention_bias", "Water retention and prediction bias at ten heads",
        "analysis/16_figures.R"),
    3: ("fig2_bh_horizon", "The spodic Bh horizon against the E horizon above it",
        "analysis/16_figures.R"),
    4: ("fig3_agreement_vs_discrimination", "Regional agreement against discrimination",
        "analysis/16_figures.R"),
    5: ("fig4_discrimination", "Predicted against reference D1, one panel per product",
        "analysis/16_figures.R"),
    6: ("variograms", "Semi-variograms of the water-release depth",
        "analysis/14_spatial_structure.R"),
    7: ("kriged_maps", "Ordinary kriging of the water-release depth over Florida",
        "analysis/14_spatial_structure.R"),
    8: ("fig5_target_family", "The depth family of targets and its texture control",
        "analysis/16_figures.R"),
    9: ("fig6_filter_sweep", "Trimmed dispersion ratio across the population sweep",
        "analysis/16_figures.R"),
}

# supplied with the supplement, not the manuscript
SUPP_FIGS = {
    "S1": ("studyarea_cellsweep", "Spodic occurrence redrawn on nine grids",
           "analysis/18_study_area_sensitivity.R"),
}

DOCS = [
    ("manuscript/Machado_Golmohammadi_VZJ_submission.docx",
     "Machado_Golmohammadi_VZJ_manuscript.docx",
     "Main document. Text, references, figure captions, Tables 1 to 4, figures "
     "placed at first mention. Continuous line numbers, no bookmarks."),
    ("manuscript/Machado_Golmohammadi_VZJ_supplement.docx",
     "Machado_Golmohammadi_VZJ_supplement.docx",
     "Supplemental material, uploaded as a separate file: Supplementary Text S1, "
     "Supplementary Tables S1 to S13 and Supplementary Figure S1."),
]


def check_docx(p):
    """A .docx we ship must carry no bookmarks and no em dashes."""
    x = zipfile.ZipFile(p).read("word/document.xml").decode()
    return ("<w:bookmark" not in x, "—" not in x)


# R's png(res = 600) sets the pixel dimensions but writes no pHYs chunk, so the
# file itself declares no resolution and a journal's checker reads it as unknown.
# The manifest used to assert the figure for it anyway. Stamp the copy the journal receives,
# then read the value back out of it, so the manifest reports a measurement.
DPI = 600

def stamp_dpi(path):
    """Write the resolution into the PNG and return (width_px, height_px, dpi_read)."""
    try:
        from PIL import Image
    except ImportError:
        with Image.open(path) as im:
            pass
        return None
    with Image.open(path) as im:
        w, h = im.size
        im.save(path, "PNG", dpi=(DPI, DPI))
    with Image.open(path) as im:
        got = im.info.get("dpi")
    if not got:
        sys.exit(f"{path.name}: resolution was stamped but does not read back")
    return w, h, f"{round(got[0])} dpi"


def main():
    missing = [s for s, _, _ in DOCS if not (ROOT / s).exists()]
    for stem, _, _ in list(FIGS.values()) + list(SUPP_FIGS.values()):
        if not (ROOT / "figures" / (stem + ".png")).exists():
            missing.append(f"figures/{stem}.png")
    if missing:
        sys.exit("build these first, they are missing:\n  " + "\n  ".join(missing))

    if OUT.exists():
        shutil.rmtree(OUT)
    OUT.mkdir()

    rows = []
    dpi_rows = []
    for src, dst, why in DOCS:
        shutil.copy2(ROOT / src, OUT / dst)
        nobm, noem = check_docx(OUT / dst)
        assert nobm and noem, f"{dst} carries bookmarks or em dashes"
        rows.append((dst, f"{(OUT / dst).stat().st_size/1e6:.2f} MB", why))

    for n, (stem, why, script) in FIGS.items():
        dst = f"Figure{n}.png"
        shutil.copy2(ROOT / "figures" / (stem + ".png"), OUT / dst)
        dpi_rows.append((dst, *stamp_dpi(OUT / dst)))
        rows.append((dst, f"{(OUT / dst).stat().st_size/1e6:.2f} MB",
                     f"{why}. Drawn by `{script}`"))  # size read after stamping

    for n, (stem, why, script) in SUPP_FIGS.items():
        dst = f"Figure{n}.png"
        shutil.copy2(ROOT / "figures" / (stem + ".png"), OUT / dst)
        dpi_rows.append((dst, *stamp_dpi(OUT / dst)))
        rows.append((dst, f"{(OUT / dst).stat().st_size/1e6:.2f} MB",
                     f"Supplemental. {why}. Drawn by `{script}`"))

    ga = ROOT / "figures" / "graphical_abstract.png"
    if ga.exists():
        shutil.copy2(ga, OUT / "GraphicalAbstract.png")
        dpi_rows.append(("GraphicalAbstract.png", *stamp_dpi(OUT / "GraphicalAbstract.png")))
        rows.append(("GraphicalAbstract.png", f"{(OUT / 'GraphicalAbstract.png').stat().st_size/1e6:.2f} MB",
                     "Optional graphical abstract, not cited in the text. "
                     "Drawn by `analysis/16_figures.R`"))

    man = OUT / "MANIFEST.md"
    with man.open("w") as f:
        f.write("# Submission manifest\n\n")
        f.write("Evaluation of six soil hydraulic products against water-release depth in Florida sands\n\n")
        f.write("H. R. Machado and G. Golmohammadi, Vadose Zone Journal\n\n")
        f.write("Generated by `analysis/22_assemble_submission.py`. Do not edit any file\n")
        f.write("here: edit the source and rebuild, or the copy goes stale.\n\n")
        f.write("| File | Size | What it is |\n|---|---|---|\n")
        for a, b, c in rows:
            f.write(f"| `{a}` | {b} | {c} |\n")
        f.write("\n## Formatting\n\n")
        f.write("The manuscript is double-spaced with continuous line numbers and\n")
        f.write("page numbers, on the ACSESS template's own styles. Table cells keep\n")
        f.write("the template's single spacing: a double-spaced seven-column table is\n")
        f.write("the unreadable object the requirement exists to prevent. The\n")
        f.write("supplement is landscape and single-spaced, and its front page states\n")
        f.write("its own page count.\n\n")
        f.write("## Figures\n\n")
        f.write("Every figure is PNG and is supplied in no other format. PNG is\n")
        f.write("lossless, so nothing is given up against TIFF, and it is the one\n")
        f.write("format a reader can open straight from the repository.\n\n")
        f.write("Each file below carries its own resolution, stamped and then read\n")
        f.write("back from the file rather than asserted:\n\n")
        f.write("| File | Pixels | Resolution |\n|---|---|---|\n")
        for name, wpx, hpx, dpi in dpi_rows:
            f.write(f"| `{name}` | {wpx} x {hpx} | {dpi} |\n")
        f.write("\nThe drawing scripts declare Helvetica in every device call. That\n")
        f.write("is a property of the scripts, named for each figure in the table\n")
        f.write("above, not something this manifest verifies.\n\n")
        f.write("Figure S1 belongs to the supplement rather than the manuscript. It\n")
        f.write("is listed here because it is uploaded as a figure file like the rest.\n\n")
        f.write("Each figure names the script that draws it in the table above, and\n")
        f.write("every one of those scripts is in the repository named in the Data\n")
        f.write("Availability Statement.\n\n")
        f.write("If production asks for vector rather than raster, add `postscript()`\n")
        f.write("beside the `png()` call in the script named for that figure.\n\n")
        f.write("## What is NOT here, and why\n\n")
        f.write("The analysis code and the derived quantities are not supplemental\n")
        f.write("files. They are in the repository named in the Data Availability\n")
        f.write("Statement, together with the harmonised GSHP Florida extract. If the\n")
        f.write("journal requires code as a supplemental upload instead, archive\n")
        f.write("`analysis/`, `docs/` and `data/` and add it here. The licence terms\n")
        f.write("of the redistributed measurements are stated in the Data Availability\n")
        f.write("Statement, which is where that question belongs.\n")

    print(f"  written: {OUT}")
    for a, b, _ in rows:
        print(f"    {a:44s} {b}")
    print(f"    {'MANIFEST.md':44s} {man.stat().st_size/1e3:.1f} kB")


if __name__ == "__main__":
    main()
