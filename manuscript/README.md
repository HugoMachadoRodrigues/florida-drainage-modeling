# Manuscript

`paper2_vzj_draft.md` — complete draft for *Vadose Zone Journal*, Original
Article. Element order follows the ACSESS Style Manual ch. 1 and the current VZJ
article requirements, both verified July 2026. The style template is Schaap et
al. (2024), VZJ 23(6):e20377 — which is also one of the six products evaluated,
a fact the draft states plainly.

Every number comes from `../scripts/paper2_analysis.R` and
`../scripts/paper2_figures.R`. Figures are in `../figures/` as PDF (submission)
and PNG at 300 dpi. Figure width is 180 mm, the VZJ two-column size.

## House rules already applied

- Title 11 words (VZJ limit is 12).
- Abstract a single unstructured paragraph, ~235 words (limit 250), **with no
  reference, figure or table citations**, which the Style Manual forbids.
- Plain Language Summary under the 1000-character limit.
- Core Ideas: five bullets, each under 115 characters. Note that Core Ideas is
  now legacy — the current VZJ element list has Plain Language Summary and no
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

1. **Verify each series' subgroup and complete family name** against the
   Official Series Descriptions. The Style Manual requires soils named to at
   least the subgroup; the draft currently names the great groups (Alaquods,
   Alorthods) and the series.
2. **Acknowledgments, funding, AI Declaration and Supplemental Material** are
   placeholders.
3. **Data Availability** needs the repository URL and an archive DOI.
4. **The ROSETTA 3 model member** was not retained in the archived extraction.
   Schaap et al. (2024) name R3H3 explicitly and a reviewer will ask. Either
   re-run retaining the model code or keep the stated omission.
5. **Author order and affiliations** are provisional and are the PI's call.
6. **Consider the Data Article track.** VZJ has a formal designation for papers
   whose claim rests on code and derived data; it requires an external public
   archive with a top-level README.md naming creator, year, title, version,
   repository, file descriptions, licence, citation and instructions. This paper
   fits it.
7. **Two people to expect as reviewers.** Marcel Schaap is an author of one of
   the six products and the style template; Binayak Mohanty was the handling
   Associate Editor for that paper.

## One framing sentence that had to be corrected

An earlier draft described the spodic horizon as a low-conductivity barrier.
Lambert and Hole (1971), the earliest measurement of ortstein hydraulic
properties, found it *more* permeable than the overlying profile when wet and
less as it dried, with retention up to 40% higher. The draft now says what the
measurements say: occluded coarse porosity, elevated retention, a displaced
air-entry point — not a uniform barrier.

## Word export

`Machado_Golmohammadi_VZJ_submission.docx` — built by
`../scripts/build_docx.py`, which is a rebuild rather than a hand edit: change
the markdown, re-run the script.

What the script does beyond format conversion:

- **Redistributes tables and figures into the body at first mention**, which the
  Style Manual requires at submission. Table 1 lands in §2.2, Figures 1–5 and
  Tables 2–5 through §3. A mention of "Figure 1b" counts as the first mention of
  Figure 1.
- **Rewrites HTML sub/superscripts** as pandoc markup so they become real Word
  sub/superscripts rather than literal tags.
- **Patches the package** for the three things pandoc does not emit: double
  spacing, continuous line numbering, and a centred page-number footer. All three
  are VZJ submission requirements.
- **Sets US Letter with 1-inch margins** explicitly rather than inheriting.
- **Single-spaces tables at 9 pt** via the `Compact` style. At double-spaced
  11 pt every numeric column in these five tables wraps.
- **Black headings.** Pandoc's default theme colour reads as decoration.
- Fixes two pandoc outputs that fail schema validation: over-long `w:nsid`
  values in `numbering.xml`, and images declared only by `Override` with no
  `Default` extension in `[Content_Types].xml`.

Verified: `validate.py` reports **All validations PASSED**; 32 pages, 1.31 MB
against the 10 MB limit. Figures embed at 180 mm, the VZJ two-column width.

Equations convert to native Word equation objects, so they are editable in Word
rather than images.
