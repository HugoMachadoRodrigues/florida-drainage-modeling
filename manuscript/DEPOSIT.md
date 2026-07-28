# Deposit checklist

The archive is built in `../archive/` — code, derived data, figures, a top-level
`README.md` carrying the fields the ACSESS Data Article guidance requires
(creator, year, title, version, repository, description of archive and files,
licensing, citation, instructions for use), and `MANIFEST.txt` with a SHA-256
for every file. 8.3 MB, 21 files.

## What still needs a human

**The repository and DOI.** Three routes, in the order I would try them:

1. **Zenodo.** Free, no size problem at this scale, and it integrates with a
   GitHub release: connect the repository, cut a tagged release, and Zenodo
   mints a version DOI plus a concept DOI that always resolves to the latest.
   Cite the version DOI in the paper. Works with a private repository only if
   you make it public at release, so decide that first.
2. **A University of Florida repository.** Check with UF Libraries whether the
   institutional repository mints DOIs for data and what the deposit terms are.
   Preferable if UF or the funder requires institutional deposit.
3. **Figshare.** What Schaap et al. (2024) used for the companion VZJ paper
   (`arizona.figshare.com`), so there is precedent in this exact venue.

Whichever is chosen, fill the three placeholders: the `## External repository`
and `## Citation` blocks in `archive/README.md`, and the Data Availability
Statement in the manuscript.

**The Data Article designation.** VZJ allows any article type to be submitted as
a Data Article when it is accompanied by a code-and-data archive. This paper
qualifies and the archive is already in the required shape. It is a submission-
time choice, not a rewrite.

**Acknowledgments and funding.** Follow the per-author attribution Schaap et al.
(2024) use rather than a lumped statement. The Florida Cattle Enhancement Board
award "Mitigation strategies for groundwater quality improvement in grazing
lands of Florida" ($56,707, G. Golmohammadi) is on the public record and belongs
here if it supported this work; any other award numbers are yours to supply.

**The AI declaration.** A draft is in the manuscript. Check the wording against
the current ACSESS and Wiley generative-AI policies before submitting, and edit
it to match what was actually used.

**Author order and affiliations.** The PI's call.
