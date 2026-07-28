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

Two of the original seven items are closed; see the git history for what changed.

**Closed — the ROSETTA 3 model member.** The interface was re-queried and the
returned model code archived (`data/rosetta3_model_codes.csv`). The standalone
ROSETTA 3 arm ran as **R3H2**, texture only, on 582 of 586 spodic horizons,
because measured bulk density is absent; the SOLUS100 arm ran as **R3H3** on
588 of 588. The re-query reproduced the archived parameters exactly for both.
Named in Table 1 and Section 2.2.

**Closed — soil taxonomy.** All 67 series were resolved against their Official
Series Descriptions (`data/series_taxonomy.csv`). By great group the 589 spodic
horizons are Alaquods 393, Alorthods 130, Quartzipsamments 40, Psammaquents 12,
Endoaqualfs 7, Argiaquolls 2, Haplosaprists 1 — so 88.8% sit in Spodosol series,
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
