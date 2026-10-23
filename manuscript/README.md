# Manuscript

`manuscript.md`: the complete draft, and the single source every built
document comes from. The file keeps its name from the Vadose Zone Journal round
it was written for; the live target is *Hydrology* (MDPI), an Article, and the
Vadose Zone Journal build was retired on 14 October 2026. Element order now
follows the MDPI template, whose own front and back matter the builder fills.

Every number comes from the twenty-two scripts driven by `../run_all.R`; see
`../docs/14-frozen-results.md`, which has authority over this text.

There are nine figures, all in the manuscript and all PNG at
600 dpi and in no other format. `../figures/README.md` maps each file to the
script that draws it.

## What the Hydrology build applies

Verified on the journal's instructions page on 14 October 2026: abstract about
200 words maximum in a single paragraph, three to ten keywords, **no
Highlights** (Hydrology asks for none, unlike Remote Sensing), graphics in the
main text after the paragraph of first citation, figures at preferably no less
than 600 dpi supplied in one zip archive, and two sentences required verbatim in
the cover letter. The builder checks the first three and the em-dash rule at
build time and refuses rather than warns.

## House rules of the retired Vadose Zone Journal build

Kept for the record. The build they describe was retired on 14 October 2026 and
the ACSESS element order, the Core Ideas block and the Plain Language Summary
are all dropped from the Hydrology version; the source still carries them
because it is shared.


- Title 11 words (VZJ limit is 12).
- Abstract a single unstructured paragraph, ~235 words (limit 250), **with no
  reference, figure or table citations**, which the Style Manual forbids.
- Plain Language Summary under the 1000-character limit.
- Core Ideas: five bullets, each under 115 characters. Note that Core Ideas is
  now legacy, the current VZJ element list has Plain Language Summary and no
  Core Ideas field, and most 2026 VZJ articles carry none. Keep or drop.
- Abbreviations list alphabetical, and every abbreviation also spelled out at
  first mention in each table and figure caption, as required.
- Back matter in the Style Manual order: Supplemental Material, AI Declaration,
  Data Availability, Author Contributions, Acknowledgments, Conflict of
  Interest, References, figure captions, tables.
- Section 4 is titled **Conclusions**, not "Summary and Conclusions": the Style
  Manual disallows a separate summary section.
- No footnotes (not allowed).
- SI units, parentheses not square brackets, negative exponents not solidus.
- APA 7th author–year references.

## Before submission

Two of the original seven items are closed; see the git history for what changed.

**Closed, the ROSETTA 3 model member.** The interface was re-queried and the
returned model code archived (`data/rosetta3_model_codes.csv`). The standalone
ROSETTA 3 arm ran as **R3H2**, texture only, on 582 of 586 spodic horizons,
because measured bulk density is absent; the SOLUS100 arm ran as **R3H3** on
588 of 588. The re-query reproduced the archived parameters exactly for both.
Named in Table 1 and Section 2.2.

**Closed: soil taxonomy.** All 67 series were resolved against their Official
Series Descriptions (`data/series_taxonomy.csv`). By great group the 589 spodic
horizons are Alaquods 393, Alorthods 130, Quartzipsamments 40, Psammaquents 12,
Endoaqualfs 7, Argiaquolls 2, Haplosaprists 1, so 88.8% sit in Spodosol series,
not 100%, and the manuscript no longer says "294 Florida Spodosol profiles".
Eight series carry the `ortstein` family modifier (48 horizons, 8.1%), which
makes cementation a taxonomic fact for those and is now stated as such.

**Prepared, awaiting a decision.** The Data Article archive is built in
`../archive/` and the Supplemental Material and AI Declaration statements are
drafted in the manuscript. See `DEPOSIT.md`.

**Still yours.** The repository and DOI, the funding and acknowledgments, the
final AI declaration wording, and author order. `DEPOSIT.md` gives the routes
and the exact placeholders to fill.

## Word export

`Hydrology_manuscript_Hugo_Golmar.docx` and the cover letter are
built by `../analysis/20_build_hydrology_docx.py`, which then gathers them with
the thirteen figure files, a zip of the figures and a manifest into
`../submission_hydrology/`. Every one is a rebuild rather than a hand edit:
change the markdown, re-run the script, or run `run_all()` and get the whole
chain.

What the script does beyond format conversion:

- **Redistributes tables and figures into the body at first mention**, which the
  Style Manual requires at submission. Figure 1 lands in §2.1, Table 1 in §2.2,
  and Figures 2 to 7 with Tables 2 to 4 through §3. The mention it looks for is
  `Fig. N`, so "Fig. 1b" counts as the first mention of Figure 1 but "Figure 1"
  does not: write figure references the way the rest of the body writes them, or
  the figure is appended to the end instead of placed.
- **Rewrites HTML sub/superscripts** as pandoc markup so they become real Word
  sub/superscripts rather than literal tags.
- **Remaps pandoc's style names onto the template's.** Pandoc emits `Heading1`,
  `BodyText` and `Compact`; the MDPI template defines `MDPI21heading1`,
  `MDPI31text` and `MDPI42tablebody`. Until this was fixed no journal style was ever applied, and
  `Compact` fell back to the document default, which is what turned the
  supplement into 148 pages. Table cells keep the template's single spacing: at
  double-spaced 11 pt every numeric column in these four tables wraps.
- **Black headings.** Pandoc's default theme colour reads as decoration.
- Fixes two pandoc outputs that fail schema validation: over-long `w:nsid`
  values in `numbering.xml`, and images declared only by `Override` with no
  `Default` extension in `[Content_Types].xml`.

Verified at the last build: manuscript **27 pages, 6.02 MB**; supplement **22
pages, 1.52 MB**, and the whole package 28.7 MB against MDPI's 120 MB ceiling.
Both carry zero bookmarks and zero em dashes, the manuscript embeds all nine
figures and the supplement one. Page counts come from a LibreOffice render, not from `docProps/app.xml`,
which pandoc leaves at the template's stale values.

Equations convert to native Word equation objects, so they are editable in Word
rather than images.

## Revisions

Numbered as in `../docs/14-frozen-results.md`, which has authority over the text.
Each entry says what changed and why, so that a number appearing in one revision
and not the next can be traced rather than guessed at.

| # | What changed |
|---|---|
| 1 | Terminology and notation fixed. Regional agreement separated from accuracy. |
| 2 | Scoping rules added: six places where a claim over-scoped past the five products under test. |
| 3 | Title stopped calling the target "measured": only the water contents were measured. |
| 4 | The Bh result was inverted and corrected. Depth bands stopped mixing saturation references. |
| 5 | Pandoc style identifiers remapped onto the template. The supplement fell from 148 pages to 16. |
| 6 | The study-area map entered as Figure 1; the six previous figures became 2 to 7. Population constants defended. |
| 7 | Every figure became PNG at 500 dpi. The grid sweep entered the supplement as Figure S1. |
| 8 | Both evaluation stages restated in the metrics of Nasta et al. (2021) and Dhungel et al. (2025). Section 3.5, on spatial structure, is new. |
| 11 | The co-author's review, 23 October 2026: four products under test, gSSURGO and CoGTF reported apart; CoGTF never used as evidence; out-of-sample benchmarks (`22`) in its place; the kriged maps and their figure withdrawn; a reference from fitted van Genuchten curves (`21`); Introduction and Conclusions rebuilt around *D*~1~ and the E-to-Bh result. The version she annotated, and the one returned to her with tracked changes, are in `../archive/revisions/oct-23-golmohammadi/`. |

## Hydrology (MDPI) version

`Hydrology_manuscript_Hugo_Golmar.docx` and
`Hydrology_supplement_Hugo_Golmar.docx` are built by
`analysis/20_build_hydrology_docx.py` from `manuscript.md`, not from a
second source. Two authors, Hugo Rodrigues and Golmar Golmohammadi, one shared
affiliation, Golmohammadi corresponding. What is authored for that version
alone lives in `hydrology_frontmatter.md` and `hydrology_references.json`; both
are checked at build time (abstract at most 200 words, three to ten keywords,
every citation matched to an entry, no em dash). The build refuses to run while
either still holds a placeholder.

The paper was fitted to *Remote Sensing* first, in September 2026, and moved
here in October. That round is in the history: it required Highlights, which
Hydrology does not, and it was single-authored.
