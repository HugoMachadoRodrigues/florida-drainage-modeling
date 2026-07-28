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

**The Data Article designation.** The guidance is at
sciencesocieties.org/publications/journals/author-resources/vzj-instructions/reproducible-research.
Any VZJ article type may be submitted as a Data Article when accompanied by a
code-and-data archive. This paper qualifies and the archive is already in the
required shape. It is a submission-time choice, not a rewrite.

**One thing to know about supplemental material.** It undergoes peer review but
is **not** copy-edited: Wiley states supporting information "will not be
copyedited, checked, or changed from its original format", and you do not see it
at proof stage. Whatever is submitted is what publishes. Individual files should
stay under 10 MB.

**Acknowledgments and funding.** Follow the per-author attribution Schaap et al.
(2024) use rather than a lumped statement. The Florida Cattle Enhancement Board
award "Mitigation strategies for groundwater quality improvement in grazing
lands of Florida" ($56,707, G. Golmohammadi) is on the public record and belongs
here if it supported this work; any other award numbers are yours to supply.

**The AI declaration.** A draft is in the manuscript. Check the wording against
the current ACSESS and Wiley generative-AI policies before submitting, and edit
it to match what was actually used.

**Author order and affiliations.** The PI's call.
