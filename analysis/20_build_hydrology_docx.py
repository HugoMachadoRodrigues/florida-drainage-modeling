#!/usr/bin/env python3
"""Build the Hydrology (MDPI) submission from the same source as the VZJ one.

The manuscript is written once, in manuscript/manuscript.md. This script
derives the MDPI version from it deterministically, so the two never drift on a
number or a sentence. Only what MDPI asks for and VZJ does not is authored
separately, in two small files:

  manuscript/hydrology_frontmatter.md  the 200-word abstract and the keywords
  manuscript/hydrology_references.json  the reference list in MDPI style, keyed so
                                  each entry can be matched to its citations

What the derivation does, in order:
  1. drops the VZJ-only elements: running title, Core Ideas, the abbreviation
     list at the top, the Plain Language Summary
  2. two authors, Hugo Rodrigues and Golmar Golmohammadi, one shared
     affiliation, Golmohammadi corresponding
  3. "Fig. N" becomes "Figure N", headings take title case, Materials and
     Methods gets the AI disclosure MDPI wants inside that section
  4. figures and tables are placed at first mention, then every author-year
     citation is replaced by [n] in order of first appearance, tables and
     captions included, and the reference list is emitted in that order
  5. MDPI back matter: Supplementary Materials, Author Contributions, Funding,
     Data Availability Statement, Conflicts of Interest, Abbreviations
  6. pandoc renders the body against the journal template for its styles, and
     the result is spliced into the template's own front-matter shell, with
     equations wrapped in the template's numbered-equation table, tables reset
     to MDPI three-line form, images carried across, every bookmark removed

Usage: python3 analysis/20_build_hydrology_docx.py
"""

import json
import os
import re
import shutil
import subprocess
import sys
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "manuscript" / "manuscript.md"
SUPP_SRC = ROOT / "manuscript" / "supplement.md"
FRONT = ROOT / "manuscript" / "hydrology_frontmatter.md"
REFS = ROOT / "manuscript" / "hydrology_references.json"
TPL_DOT = ROOT / "manuscript" / "hydrology-template.dot"
FIGDIR = ROOT / "figures"
BUILD = ROOT / "manuscript" / "build_hydrology"
OUT = ROOT / "manuscript" / "Hydrology_manuscript_Hugo_Golmar.docx"
OUT_SUPP = ROOT / "manuscript" / "Hydrology_supplement_Hugo_Golmar.docx"
PKG = ROOT / "submission_hydrology"

# Two authors sharing one affiliation; Golmohammadi corresponds, as in the VZJ
# version. MDPI wants full first and last names, every author's e-mail in the
# affiliation line, and the corresponding address repeated below it.
AUTHORS = [("Hugo Rodrigues", "H.R.", "rodrigues.h@ufl.edu", False),
           ("Golmar Golmohammadi", "G.G.", "g.golmohammadi@ufl.edu", True)]
AUTHOR = " and ".join(a[0] for a in AUTHORS)
AFFIL = ("Range Cattle Research and Education Center, Institute of Food and "
         "Agricultural Sciences, University of Florida, 3401 Experiment Station, "
         "Ona, FL 33865, USA")
EMAIL = next(a[2] for a in AUTHORS if a[3])
ARTICLE_TYPE = "Article"

FIG_FILES = {
    1: "studyarea_map.png", 2: "fig1_retention_bias.png", 3: "fig2_bh_horizon.png",
    4: "fig3_agreement_vs_discrimination.png", 5: "fig4_discrimination.png",
    6: "variograms.png", 7: "kriged_maps.png", 8: "fig5_target_family.png",
    9: "fig6_filter_sweep.png",
}
SUPP_FIGS = {"FIGURES1IMAGE": "studyarea_cellsweep.png"}

# MDPI body column: A4, 720 twips margins, 2608 twips indent for the sidebar
# column, which leaves 7858 twips = 5.46 in for text, tables and figures.
TEXT_W_TWIPS = 7858
TEXT_W_IN = 5.46
EMBED_PX = 2600

SENT_REF = "⟦REF⟧"
SENT_TFOOT = "⟦TFOOT⟧"
SENT_BACK = "⟦BACK⟧"

EM = "—"

# ------------------------------------------------------------------ markdown

def die(msg):
    sys.exit(f"20_build_hydrology_docx: {msg}")


def embed_copy(png):
    if not png.exists():
        return None
    from PIL import Image
    im = Image.open(png)
    if im.width <= EMBED_PX:
        return png
    h = round(im.height * EMBED_PX / im.width)
    out = BUILD / f"embed_{png.name}"
    im.convert("RGB").resize((EMBED_PX, h), Image.LANCZOS).save(out)
    return out


# articles, prepositions and conjunctions stay lowercase in a title; verbs,
# pronouns and adverbs do not, so "Is", "Are", "Its", "How", "Not" are capitalised
SMALL = {"a", "an", "the", "of", "in", "on", "at", "to", "for", "and", "or", "nor",
         "from", "with", "as", "by", "than", "into", "under", "over", "upon", "vs",
         "via", "but", "per", "against"}


def title_case(s):
    """MDPI heading case. Leaves markup, symbols and mixed-case tokens alone."""
    words = s.split(" ")
    out = []
    for i, w in enumerate(words):
        core = w.strip("*_~^(),:;")
        if not core or any(c.isdigit() for c in core) or core[1:] != core[1:].lower():
            out.append(w); continue
        if i > 0 and core.lower() in SMALL:
            out.append(w.lower()); continue
        # capitalise the first alphabetic character, keeping any markup prefix,
        # and the letter after each hyphen: Water-Release, Near-Saturated
        j = next((k for k, c in enumerate(w) if c.isalpha()), None)
        if j is not None:
            w = w[:j] + w[j].upper() + w[j+1:]
        w = re.sub(r"-([a-z])", lambda m: "-" + m.group(1).upper(), w)
        out.append(w)
    return " ".join(out)


def split_blocks(text, header, pattern):
    if header not in text:
        return text, {}
    head, tail = text.split(header, 1)
    rest = ""
    if "\n---\n" in tail:
        tail, rest = tail.split("\n---\n", 1)
    blocks = {}
    for para in re.split(r"\n(?=\*\*(?:Fig\.|Figure|Table))", tail):
        m = re.match(pattern, para.strip())
        if m:
            blocks[int(m.group(1))] = para.strip()
    return head + ("\n---\n" + rest if rest else ""), blocks


def insert_at_first_mention(text, blocks, cite, label):
    """Each block goes at its first in-text mention, unless the source carries
    an explicit marker such as <!-- place: Table 3 -->, in which case it goes
    there and the mention rule is skipped for it. The marker exists because a
    forward reference can pull a table above the section that defines its
    columns: Table 3 was cited from Section 2.2 and landed before Table 2 and
    before the criteria of Section 2.5 that its caption relies on."""
    placed, out = set(), []
    marker = re.compile(r"<!--\s*place:\s*(Figure|Fig\.|Table)\s+(\d+)\s*-->")
    for para in text.split("\n\n"):
        m = marker.fullmatch(para.strip())
        if m and m.group(1).startswith(label[:3]) and int(m.group(2)) in blocks:
            n = int(m.group(2))
            if n not in placed:
                out.append(blocks[n]); placed.add(n)
            continue
        out.append(para)
        for n in sorted(blocks):
            if n in placed or re.match(r"\*\*(Figure|Fig\.|Table) ?\d", para.strip()):
                continue
            # only an item that carries its own marker is exempt from the rule;
            # an earlier version also skipped every item cited after any marker,
            # which sent Figures 2 to 9 and Table 4 to the end of the document
            if re.search(cite % n, para) and \
                    not re.search(rf"<!--\s*place:\s*{label[:3]}\w*\s+{n}\s*-->", text):
                out.append(blocks[n]); placed.add(n)
    for n in sorted(blocks):
        if n not in placed:
            print(f"  WARNING: no in-text mention of {label} {n}; appending")
            out.append(blocks[n])
    return "\n\n".join(out)


def tag_table_block(block):
    """Caption, pipe table, then any note paragraphs, which MDPI sets as a
    table footer. Notes are tagged so the XML pass can find them."""
    paras = block.split("\n\n")
    out = []
    for p in paras:
        s = p.strip()
        if s.startswith("|") or s.startswith("**Table"):
            out.append(p)
        else:
            out.append(SENT_TFOOT + s)
    return "\n\n".join(out)


# ------------------------------------------------------------------ citations

MULTI = ("Soil Science Division Staff", "Soil Survey Staff", "R Core Team",
         "Van Looy", "Zakizadeh Abkenar", "van Genuchten")

CITE_PART = re.compile(
    r"^(?:e\.g\.,?\s*|see\s+)?"
    r"(?P<auth>[A-Za-z][\w\-']*(?:\s+[A-Za-z][\w\-']+){0,4}?)"
    r"(?P<etal>\s+et\s+al\.)?"
    r"(?:\s+(?:&|and)\s+[A-Z][\w\-']+)?"
    r",?\s+(?P<year>(?:19|20)\d\d[a-z]?|n\.d\.)"
    r"(?:,\s*(?:19|20)\d\d)?$", re.S)

PAREN_CITE = re.compile(
    r"\(([^()]*?\b(?:(?:19|20)\d\d[a-z]?|n\.d\.)[^()]*?)\)", re.S)

NARRATIVE = re.compile(
    r"(?P<auth>[A-Z][\w\-']+(?:\s+[A-Za-z][\w\-']+){0,3}?)"
    r"(?P<tail>\s+et\s+al\.|\s+and\s+[A-Z][\w\-']+)?"
    r"\s+\((?P<year>(?:19|20)\d\d[a-z]?|n\.d\.)\)")


def norm_key(auth, year):
    """The surname is the last token before the year, et al. or the ampersand,
    which survives leading words such as "(see Skaggs, 1980)" or "(the
    Nash-Sutcliffe efficiency of Gupta et al., 2009)". Multiword names are
    matched anywhere in the phrase."""
    auth = re.sub(r"\s+", " ", auth).strip()
    low = auth.lower()
    for m in MULTI:
        if m.lower() in low:
            return f"{m}|{year}"
    return f"{auth.split(' ')[-1]}|{year}"


class Numberer:
    def __init__(self, refs):
        self.refs = refs
        self.by_key = {}
        for i, r in enumerate(refs):
            self.by_key.setdefault(r["key"], i)
            # tolerate case differences in multiword keys
            self.by_key.setdefault(r["key"].lower(), i)
        self.order = []          # ref indices in order of first citation
        self.unmatched = []

    def number(self, key):
        i = self.by_key.get(key, self.by_key.get(key.lower()))
        if i is None:
            self.unmatched.append(key); return None
        if i not in self.order:
            self.order.append(i)
        return self.order.index(i) + 1

    @staticmethod
    def fmt(nums):
        nums = sorted(set(nums))
        runs, start, prev = [], nums[0], nums[0]
        for n in nums[1:]:
            if n == prev + 1:
                prev = n; continue
            runs.append((start, prev)); start = prev = n
        runs.append((start, prev))
        parts = []
        for a, b in runs:
            if b - a >= 2: parts.append(f"{a}–{b}")
            elif b == a + 1: parts.append(f"{a},{b}")
            else: parts.append(str(a))
        return "[" + ",".join(parts) + "]"

    def paren(self, m):
        inner = m.group(1)
        parts = [p.strip() for p in inner.split(";")]
        nums, keep = [], []
        for p in parts:
            q = re.sub(r"\s+", " ", p)
            cm = CITE_PART.match(q)
            if cm:
                n = self.number(norm_key(cm.group("auth"), cm.group("year")))
                if n: nums.append(n); continue
            keep.append(p)
        if not nums:
            return m.group(0)
        tag = self.fmt(nums)
        if keep:
            return "(" + "; ".join(keep) + ") " + tag
        return tag

    def narrative(self, m):
        n = self.number(norm_key(m.group("auth"), m.group("year")))
        if n is None:
            return m.group(0)
        return f"{m.group('auth')}{m.group('tail') or ''} [{n}]"

    def apply(self, text):
        # MDPI numbers the list in order of first appearance, so the two citation
        # forms must be numbered in ONE left-to-right pass. Substituting every
        # parenthetical first and the narrative ones after, which is what this
        # did until 14 October 2026, pushed every narrative-only citation to the
        # end of the list: Schaap et al., Xiao et al. and Cressie and Hawkins
        # came out 40, 41 and 42 while appearing before 25 other references, and
        # 17 of 42 entries carried a number that did not match their rank.
        #
        # At each position take whichever form matches first. A narrative match
        # starts at its author and therefore before the parenthetical match on
        # the same year, so it wins any overlap and consumes the whole citation.
        out, pos = [], 0
        while True:
            mp = PAREN_CITE.search(text, pos)
            mn = NARRATIVE.search(text, pos)
            if mp is None and mn is None:
                out.append(text[pos:]); break
            if mn is not None and (mp is None or mn.start() <= mp.start()):
                m, handler = mn, self.narrative
            else:
                m, handler = mp, self.paren
            out.append(text[pos:m.start()]); out.append(handler(m)); pos = m.end()
        return "".join(out)


# ------------------------------------------------------------------ assembly

def read_front():
    t = FRONT.read_text()
    if "PLACEHOLDER" in t and not os.environ.get("FDM_HYDRO_DRAFT"):
        die(f"{FRONT.name} still holds placeholders")
    sec = {}
    # Hydrology asks for no Highlights: the word appears nowhere in its
    # instructions, its front matter is title, authors, affiliations, abstract
    # and keywords, and its Word template carries no Highlights section. The
    # four bullets the Remote Sensing build required were dropped with it.
    for name in ("Abstract", "Keywords"):
        m = re.search(r"^# " + name + r"\n(.*?)(?=^# |\Z)", t, re.S | re.M)
        if not m: die(f"{FRONT.name} lacks '# {name}'")
        sec[name] = m.group(1).strip()
    words = len(sec["Abstract"].split())          # whitespace-delimited, as Word counts
    if words > 200: die(f"abstract is {words} words; MDPI allows 200")
    kw = [k.strip() for k in sec["Keywords"].split(";") if k.strip()]
    if not (3 <= len(kw) <= 10): die("keywords: three to ten")
    sec["kw"] = kw
    return sec


def derive_markdown():
    t = SRC.read_text()
    title = re.search(r"^# (.+)$", t, re.M).group(1).strip()

    body = t[t.index("## 1. Introduction"):t.index("## Supplemental Material")]
    back = t[t.index("## Supplemental Material"):t.index("## References")]
    tail = t[t.index("## Figure captions"):]

    # Fig. -> Figure, everywhere the journal will see it
    def figs(s):
        s = re.sub(r"\bFigs\.\s*", "Figures ", s)
        s = re.sub(r"\bFig\.\s*", "Figure ", s)
        return s
    body, tail = figs(body), figs(tail)

    # headings: MDPI capitalisation
    body = body.replace("## 2. Materials and methods", "## 2. Materials and Methods")
    body = re.sub(r"^(#{2,3} \d+(?:\.\d+)*\.? )(.+)$",
                  lambda m: m.group(1) + title_case(m.group(2)), body, flags=re.M)

    # Single author. "We" is acceptable in MDPI single-author papers, but where it
    # names a decision it reads oddly in the singular. Numbers untouched.
    # The Remote Sensing build turned six first-person sentences impersonal
    # because that version had one author. This one has two, so the source's own
    # "we" and "our" are correct and the list is empty; it is kept so the
    # mechanism is visible if a future single-author version needs it again.
    SINGLE_AUTHOR_VOICE = [
        ("Our hypothesis was that agreement in regional central tendency would not",
         "The hypothesis was that agreement in regional central tendency would not"),
        ("We use *D*~1~ as a shallow-drainage diagnostic expressed directly in water-table depth,",
         "*D*~1~ is used as a shallow-drainage diagnostic expressed directly in water-table depth,"),
        ("We\ntherefore refer throughout to the **reference** *D*~1~, or to\nmeasurement-derived *D*~1~, and never to an observed *D*~1~.",
         "The\nquantity is therefore referred to throughout as the **reference** *D*~1~, or as\nmeasurement-derived *D*~1~, and never as an observed *D*~1~."),
        ("We report this discretization as observed and do not attribute it to a mechanism.",
         "This discretization is reported as observed and is not attributed to a mechanism."),
        ("so we report the change without treating either estimate as superseding the other.",
         "so the change is reported without treating either estimate as superseding the other."),
        ("We report it as an exception rather than absorb it:",
         "It is reported as an exception rather than absorbed:"),
    ]
    VOICE = []
    for a, b in VOICE:
        pat = re.compile(r"\s+".join(re.escape(w) for w in a.split()))
        if not pat.search(body):
            die(f"voice edit anchor not found: {a[:50]!r}")
        body = pat.sub(b.replace("\\", "\\\\"), body, count=1)
    del SINGLE_AUTHOR_VOICE

    # What the covariates are. The body never says it, and this journal's
    # readers need to see it on the first page. One sentence, after the sentence
    # that introduces the covariate-driven products; every citation is already in
    # the list, and the covariate families named are those the four source
    # products document: terrain from digital elevation models, satellite-derived
    # land-surface layers, gridded climate and land cover.
    anchor = "environmental covariates across continents (Gupta et al., 2022b; Nauman et al., 2024)."
    apat = re.compile(r"\s+".join(re.escape(w) for w in anchor.split()))
    if not apat.search(body):
        die("Introduction anchor for the covariate sentence not found")
    # Product by product, and only what each source states: POLARIS rests on 30 m
    # elevation and airborne radiometrics; SoilGrids+ on terrain, MODIS and Landsat
    # layers, climate, land cover, geology and legacy soil maps; CoGTF on 1 km
    # terrain, climate, vegetation and soil covariates; SOLUS100 on covariate
    # stacks joined to soil survey data, which is as far as its paper goes.
    body = apat.sub(lambda m: m.group(0) + (
        " Those covariates are geospatial layers, many of which are remotely sensed or\n"
        "derived from remotely sensed data: 30 m\n"
        "elevation and airborne radiometric estimates of uranium, thorium and potassium\n"
        "for POLARIS (Chaney et al., 2019); terrain attributes, MODIS and Landsat\n"
        "layers, gridded climate, land cover, geology and legacy soil maps for the\n"
        "SoilGrids+ maps behind Schaap et al. (Ramcharan et al., 2018); terrain,\n"
        "climate, vegetation and soil covariates at 1 km for CoGTF (Gupta et al.,\n"
        "2022b); and environmental covariate stacks joined to soil survey data for\n"
        "SOLUS100 (Nauman et al., 2024)."), body, count=1)

    # Ordered lists in the body (the three criteria, the three additions to the
    # protocol) become numbered paragraphs. Pandoc would set them as list items
    # with its own numbering, which the template has no style for, and which
    # pandoc itself would render outside the sidebar column. Escaping the
    # marker keeps the number as text and lets each item take the body style.
    body = re.sub(r"\n   (?=\S)", "\n", body)          # unindent continuation lines
    body = re.sub(r"\n+(\d+)\. (\*\*)", r"\n\n\1\\. \2", body)

    # the AI disclosure belongs inside Materials and Methods for MDPI
    ai = ("During the preparation of this work the authors used Grammarly to check "
          "grammar and improve the readability of the text. After using this tool "
          "the authors reviewed and edited the content as needed and take full "
          "responsibility for the content of the published article. No generative "
          "AI or AI-assisted tool was used to create or alter any figure, image, "
          "datum or result.")
    i = body.index("## 3. Results")
    body = body[:i].rstrip("\n") + "\n\n" + ai + "\n\n" + body[i:]

    # figures and tables, placed at first mention
    _, figblocks = split_blocks(tail, "## Figure captions", r"\*\*Figure (\d+)\.\*\*")
    _, tabblocks = split_blocks(tail, "## Tables", r"\*\*Table (\d+)\.\*\*")
    if sorted(figblocks) != list(range(1, len(FIG_FILES) + 1)):
        die(f"figure captions found: {sorted(figblocks)}")
    for n, cap in list(figblocks.items()):
        f = embed_copy(FIGDIR / FIG_FILES[n])
        if f is None: die(f"figure {n}: {FIG_FILES[n]} missing")
        figblocks[n] = f"![]({f.relative_to(ROOT).as_posix()}){{width={TEXT_W_IN}in}}\n\n{cap}"
    for n, blk in list(tabblocks.items()):
        tabblocks[n] = tag_table_block(blk)
    body = insert_at_first_mention(body, figblocks, r"Figure\s*%d(?!\d)", "Figure")
    body = insert_at_first_mention(body, tabblocks, r"Table\s*%d(?!\d)", "Table")

    # back matter, MDPI form. The Data Availability text is kept whole; the
    # supplement description is compressed to the MDPI list form.
    das = re.search(r"## Data Availability Statement\n\n(.*?)(?=\n## )", back, re.S).group(1).strip()
    das = das.replace("corresponding author", "author")
    supp = ("The following supporting information can be downloaded at the "
            "article page: Text S1, derivation of the efficiency identity, the "
            "calibration condition and the per-product diagnostic; Figure S1, "
            "spodic occurrence of Figure 1b on nine grids; Tables S1 to S13, the "
            "parameter screen counts, the retention bias under five population "
            "definitions, the depth-band attribution, both saturation references "
            "with the robust-scale, trimming and discreteness sensitivity, the "
            "depth and release-threshold families with their texture controls, "
            "the sweep across 19 population definitions, the component-clustered "
            "band with the cross-validated recalibration, the reliability of the "
            "reference, the constants defining the evaluated population, and both "
            "evaluation stages restated in the metrics of the prior functional "
            "evaluations. The Materials and Methods section is self-contained; the "
            "supplement extends the sensitivity analyses.")
    # The split is the one the Vadose Zone Journal version states, in the
    # initials form MDPI uses.
    contrib = ("Conceptualization, H.R. and G.G.; methodology, H.R.; software, "
               "H.R.; formal analysis, H.R.; investigation, H.R.; data curation, "
               "H.R.; visualization, H.R.; writing, original draft, H.R.; "
               "writing, review and editing, H.R. and G.G.; project "
               "administration, G.G.; resources, G.G.; supervision, G.G. All "
               "authors have read and agreed to the published version of the "
               "manuscript.")
    backmd = "\n\n".join([
        f"{SENT_BACK}**Supplementary Materials:** {supp}",
        f"{SENT_BACK}**Author Contributions:** {contrib}",
        f"{SENT_BACK}**Funding:** This research received no external funding.",
        f"{SENT_BACK}**Data Availability Statement:** {das}",
        f"{SENT_BACK}**Conflicts of Interest:** The authors declare no conflicts of interest.",
    ])

    # abbreviations, from the list VZJ carries at the top
    abbr = re.search(r"## Abbreviations\n\n(.*?)\n\n## ", t, re.S).group(1)
    abbr = re.sub(r"\s+", " ", abbr)
    rows = []
    for item in abbr.split(";"):
        k, v = item.split(",", 1)
        rows.append((k.strip(), v.strip().rstrip(".")))
    abbrmd = ("## Abbreviations\n\nThe following abbreviations are used in this manuscript:\n\n"
              "| | |\n|---|---|\n" + "\n".join(f"| {k} | {v} |" for k, v in rows))

    return title, body, backmd, abbrmd


def build_markdown(front, refs):
    title, body, backmd, abbrmd = derive_markdown()
    num = Numberer(refs)
    body = num.apply(body)
    backmd = num.apply(backmd)
    if num.unmatched:
        die("citations with no reference entry: " + ", ".join(sorted(set(num.unmatched))))
    reflist = "\n\n".join(f"{SENT_REF}{refs[i]['mdpi']}" for i in num.order)
    uncited = [refs[i]["key"] for i in range(len(refs)) if i not in num.order]
    if uncited:
        print(f"  NOTE: {len(uncited)} reference(s) never cited and therefore dropped: {uncited}")
    md = "\n\n".join([body.strip(), backmd, abbrmd, "## References", reflist])
    return title, md, num


# ----------------------------------------------------------------- docx pass

W = "http://schemas.openxmlformats.org/wordprocessingml/2006/main"


def esc(s):
    return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")


def runs_from_inline(md, base_rpr=""):
    """Minimal inline markdown to runs: **bold**, *italic*, ~sub~, ^sup^."""
    out = []
    tokens = re.split(r"(\*\*.+?\*\*|\*.+?\*|~[^~]+?~|\^[^^]+?\^)", md)
    for tk in tokens:
        if not tk: continue
        rpr = base_rpr
        if tk.startswith("**"): tk = tk[2:-2]; rpr += "<w:b/>"
        elif tk.startswith("*"): tk = tk[1:-1]; rpr += "<w:i/>"
        elif tk.startswith("~"): tk = tk[1:-1]; rpr += '<w:vertAlign w:val="subscript"/>'
        elif tk.startswith("^"): tk = tk[1:-1]; rpr += '<w:vertAlign w:val="superscript"/>'
        out.append(f"<w:r><w:rPr>{rpr}</w:rPr><w:t xml:space=\"preserve\">{esc(tk)}</w:t></w:r>")
    return "".join(out)


def set_para_runs(pxml, runs_xml):
    """Keep the paragraph's pPr, replace everything after it."""
    m = re.match(r"(<w:p\b[^>]*>)(<w:pPr>.*?</w:pPr>)?", pxml, re.S)
    head = m.group(1) + (m.group(2) or "")
    return head + runs_xml + "</w:p>"


def para_text(pxml):
    return re.sub(r"<[^>]+>", "", pxml).replace("&amp;", "&").replace("&lt;", "<").replace("&gt;", ">")


def body_children(xml):
    body = re.search(r"<w:body>(.*)</w:body>", xml, re.S).group(1)
    # top-level children: p, tbl, sectPr
    kids, i = [], 0
    while i < len(body):
        m = re.match(r"\s*<w:(p|tbl|sectPr)\b", body[i:])
        if not m:
            i += 1; continue
        tag = m.group(1)
        start = i + m.start()
        if tag == "p" and body[start:].startswith("<w:p/>"):
            kids.append(("p", "<w:p/>")); i = start + 6; continue
        # find matching close for nested tags of the same name
        depth, j = 0, start
        pat = re.compile(rf"<w:{tag}\b[^>]*?(/>|>)|</w:{tag}>")
        while True:
            mm = pat.search(body, j)
            if not mm: die("unbalanced XML in body")
            if mm.group(0).startswith("</"):
                depth -= 1
            elif not mm.group(0).endswith("/>"):
                depth += 1
            j = mm.end()
            if depth == 0: break
        kids.append((tag, body[start:j])); i = j
    return kids


# The source uses "## " for sections and "### " for subsections (level 1 is the
# title, which the template shell supplies), so pandoc's levels sit one deeper
# than MDPI's: Heading2 is a section heading.
PANDOC_STYLE = {
    "Heading1": "MDPI21heading1", "Heading2": "MDPI21heading1", "Heading3": "MDPI22heading2",
    "Heading4": "MDPI23heading3",
    "BodyText": "MDPI31text", "FirstParagraph": "MDPI31text", "Compact": "MDPI42tablebody",
    "Figure": "MDPI52figure", "Caption": "MDPI51figurecaption", "SourceCode": "MDPI31text",
}
BACK_LABELS = ("Supplementary Materials:", "Author Contributions:", "Funding:",
               "Data Availability Statement:", "Conflicts of Interest:")


def restyle(pxml, style):
    if "<w:pStyle" in pxml:
        return re.sub(r'<w:pStyle w:val="[^"]+"\s*/>', f'<w:pStyle w:val="{style}"/>', pxml, count=1)
    if "<w:pPr>" in pxml:
        return pxml.replace("<w:pPr>", f'<w:pPr><w:pStyle w:val="{style}"/>', 1)
    return re.sub(r"(<w:p\b[^>]*>)", rf'\1<w:pPr><w:pStyle w:val="{style}"/></w:pPr>', pxml, 1)


def strip_num(pxml):
    return re.sub(r"<w:numPr>.*?</w:numPr>", "", pxml, flags=re.S)


def strip_sentinel(pxml, s):
    return pxml.replace(esc(s), "").replace(s, "")


EQ_TABLE = ('<w:tbl><w:tblPr><w:tblW w:w="7859" w:type="dxa"/><w:tblInd w:w="2608" w:type="dxa"/><w:bidiVisual w:val="0"/>'
            '<w:tblCellMar><w:left w:w="0" w:type="dxa"/><w:right w:w="0" w:type="dxa"/></w:tblCellMar>'
            '<w:tblLook w:val="04A0" w:firstRow="1" w:lastRow="0" w:firstColumn="1" w:lastColumn="0" w:noHBand="0" w:noVBand="1"/>'
            '</w:tblPr><w:tblGrid><w:gridCol w:w="7428"/><w:gridCol w:w="431"/></w:tblGrid><w:tr>'
            '<w:tc><w:tcPr><w:tcW w:w="7428" w:type="dxa"/></w:tcPr>{eq}</w:tc>'
            '<w:tc><w:tcPr><w:tcW w:w="431" w:type="dxa"/><w:vAlign w:val="center"/></w:tcPr>'
            '<w:p><w:pPr><w:pStyle w:val="MDPI3aequationnumber"/></w:pPr><w:r><w:t>({n})</w:t></w:r></w:p>'
            '</w:tc></w:tr></w:tbl>')

MDPI_TBLPR = ('<w:tblPr><w:tblW w:w="7857" w:type="dxa"/><w:tblInd w:w="2608" w:type="dxa"/><w:bidiVisual w:val="0"/>'
              '<w:tblBorders><w:top w:val="single" w:sz="8" w:space="0" w:color="auto"/>'
              '<w:bottom w:val="single" w:sz="8" w:space="0" w:color="auto"/></w:tblBorders>'
              '<w:tblLayout w:type="autofit"/>'
              '<w:tblCellMar><w:left w:w="40" w:type="dxa"/><w:right w:w="40" w:type="dxa"/></w:tblCellMar>'
              '<w:tblLook w:val="04A0" w:firstRow="1" w:lastRow="0" w:firstColumn="1" w:lastColumn="0" w:noHBand="0" w:noVBand="1"/>'
              '</w:tblPr>')


def mdpi_table(txml, plain=False):
    """Three-line table: rule above, rule under the header, rule below."""
    txml = re.sub(r"<w:tblPr>.*?</w:tblPr>", MDPI_TBLPR, txml, count=1, flags=re.S)
    rows = re.findall(r"<w:tr\b.*?</w:tr>", txml, re.S)
    new_rows = []
    for ri, r in enumerate(rows):
        r = re.sub(r'<w:pStyle w:val="[^"]+"\s*/>', '<w:pStyle w:val="MDPI42tablebody"/>', r)
        r = re.sub(r"<w:tcPr>.*?</w:tcPr>", "<w:tcPr><w:vAlign w:val=\"center\"/></w:tcPr>", r, flags=re.S)
        if plain:
            r = r.replace('<w:pStyle w:val="MDPI42tablebody"/>', '<w:pStyle w:val="MDPI42tablebody"/><w:jc w:val="left"/>')
        if ri == 0 and not plain:
            r = r.replace('<w:tcPr><w:vAlign w:val="center"/></w:tcPr>',
                          '<w:tcPr><w:tcBorders><w:bottom w:val="single" w:sz="4" w:space="0" w:color="auto"/></w:tcBorders><w:vAlign w:val="center"/></w:tcPr>')
            r = re.sub(r"<w:r>(<w:rPr>)?", lambda m: "<w:r><w:rPr><w:b/>" + ("" if m.group(1) else "</w:rPr>"), r)
            r = r.replace("<w:rPr><w:b/></w:rPr><w:rPr>", "<w:rPr><w:b/>")
        new_rows.append(r)
    head = txml[:txml.index("<w:tr")]
    return head + "".join(new_rows) + "</w:tbl>"


def transform_body(kids, n_eq_start=1):
    """Restyle pandoc's body for MDPI and wrap equations; returns new XML string."""
    out, eq = [], n_eq_start - 1
    after_eq = False
    for tag, x in kids:
        if tag == "sectPr":
            continue
        if tag == "tbl":
            plain = "Abbreviations" in "".join(o[:200] for o in out[-3:])
            out.append(mdpi_table(x, plain=plain)); after_eq = False
            continue
        x = strip_num(x)
        st = re.search(r'<w:pStyle w:val="([^"]+)"', x)
        stv = st.group(1) if st else ""
        txt = para_text(x).strip()
        if "<m:oMathPara" in x or "<m:oMath" in x and not txt:
            eq += 1
            x = restyle(x, "MDPI39equation")
            out.append(EQ_TABLE.format(eq=x, n=eq)); after_eq = True
            continue
        if "<w:drawing" in x:
            x = restyle(x, "MDPI52figure")
        elif stv == "Caption" and not txt:
            continue
        elif txt.startswith(SENT_REF):
            x = restyle(strip_sentinel(x, SENT_REF), "MDPI81references")
        elif txt.startswith(SENT_TFOOT):
            x = restyle(strip_sentinel(x, SENT_TFOOT), "MDPI43tablefooter")
        elif txt.startswith(SENT_BACK):
            x = restyle(strip_sentinel(x, SENT_BACK), "MDPI62backmatter")
        elif re.match(r"Figure \d+\.", txt) and "<w:b/>" in x[:400]:
            x = restyle(x, "MDPI51figurecaption")
        elif re.match(r"Table \d+\.", txt) and "<w:b/>" in x[:400]:
            x = restyle(x, "MDPI41tablecaption")
        elif stv in PANDOC_STYLE:
            x = restyle(x, PANDOC_STYLE[stv])
            if after_eq and PANDOC_STYLE[stv] == "MDPI31text":
                x = restyle(x, "MDPI32textnoindent")
        elif not st and txt:
            x = restyle(x, "MDPI31text")
        after_eq = False
        out.append(x)
    return "".join(out), eq


def fill_front(tpl_xml, title, front):
    kids = body_children(tpl_xml)
    paras = [(i, k) for i, k in enumerate(kids)]
    def find(text_start, style=None):
        for i, (tag, x) in paras:
            if tag != "p": continue
            t = para_text(x).strip()
            if t.startswith(text_start) and (style is None or f'w:val="{style}"' in x):
                return i
        die(f"template paragraph not found: {text_start!r}")

    def set_text(i, md, bold_label=None):
        tag, x = kids[i]
        runs = (runs_from_inline(f"**{bold_label}**") if bold_label else "") + runs_from_inline(md)
        kids[i] = (tag, set_para_runs(x, runs))

    set_text(find("Type of the Paper"), ARTICLE_TYPE)
    set_text(find("Title", "MDPI12title"), title_case(title))
    # Both authors carry the same affiliation marker, and the asterisk goes on
    # the corresponding one only.
    # The marker is one superscript token per author: "1" for a plain author,
    # "1,*" for the corresponding one. Splitting it into ^1,^ then *^ loses the
    # asterisk, because the inline parser reads the second ^ as a closing mark.
    byline = " and ".join(f"{a[0]} ^1,*^" if a[3] else f"{a[0]} ^1^" for a in AUTHORS)
    set_text(find("Firstname Lastname"), byline)
    i_aff1 = find("1Affiliation 1"); i_aff2 = find("2Affiliation 2"); i_corr = find("*Correspondence")
    mails = "; ".join(f"{a[2]} ({a[1]})" for a in AUTHORS)
    set_text(i_aff1, f"^1^ {AFFIL}; {mails}")
    kids[i_aff2] = ("drop", "")
    set_text(i_corr, f"^*^ Correspondence: {EMAIL}")
    set_text(find("A single paragraph of about 200 words"), front["Abstract"])
    set_text(find("Keywords:"), "; ".join(front["kw"]), bold_label="Keywords: ")
    # the "Copyright: © 2025" sidebar cell stays; editorial staff fill the rest
    i0 = find("0. How to Use This Template")
    i_disc = find("Disclaimer/Publisher")
    head = "".join(x for tag, x in kids[:i0] if tag != "drop")
    tail = "".join(x for tag, x in kids[i_disc:])
    return head, tail


def merge_images(pandoc_docx, tpl_zip_names, body_xml, pandoc_rels):
    """Carry pandoc's images into the template package with fresh rIds."""
    media, rels_add = {}, []
    z = zipfile.ZipFile(pandoc_docx)
    for rel in re.findall(r"<Relationship [^>]*/>", pandoc_rels):
        if "/image" not in rel:
            continue
        rid = re.search(r'Id="([^"]+)"', rel).group(1)
        target = re.search(r'Target="([^"]+)"', rel).group(1)
        newid = f"rIdHY{len(rels_add)+1}"
        newname = f"media/hy_{Path(target).name}"
        media["word/" + newname] = z.read("word/" + target)
        rels_add.append(f'<Relationship Id="{newid}" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/image" Target="{newname}"/>')
        body_xml = body_xml.replace(f'r:embed="{rid}"', f'r:embed="{newid}"')
    return media, rels_add, body_xml


def build_main(front, refs):
    BUILD.mkdir(parents=True, exist_ok=True)
    tpl = BUILD / "hydrology_template.docx"
    shutil.copy2(TPL_DOT, tpl)
    title, md, num = build_markdown(front, refs)
    (BUILD / "hydrology_body.md").write_text(md)
    pan = BUILD / "hydrology_pandoc.docx"
    subprocess.run(["pandoc", str(BUILD / "hydrology_body.md"), "-o", str(pan), "--from=markdown",
                    "--reference-doc", str(tpl), "--resource-path",
                    f"{FIGDIR}:{ROOT}"], check=True)

    zp = zipfile.ZipFile(pan)
    pdoc = zp.read("word/document.xml").decode("utf8")
    prels = zp.read("word/_rels/document.xml.rels").decode("utf8")
    body_xml, n_eq = transform_body(body_children(pdoc))

    zt = zipfile.ZipFile(tpl)
    tdoc = zt.read("word/document.xml").decode("utf8")
    head, tail = fill_front(tdoc, title, front)
    media, rels_add, body_xml = merge_images(pan, zt.namelist(), body_xml, prels)

    pre = tdoc[:tdoc.index("<w:body>") + len("<w:body>")]
    new_doc = pre + head + body_xml + tail + "</w:body></w:document>"
    # the template's section properties carry <w:bidi/>, a right-to-left flag
    # that mirrors every table lacking its own direction: equation numbers came
    # out on the left and table columns in reverse order. MDPI documents are
    # left-to-right; drop it, and say so on each table as well.
    new_doc = re.sub(r"<w:bidi\s*/>", "", new_doc)
    new_doc = re.sub(r"<w:bookmarkStart[^>]*/>", "", new_doc)
    new_doc = re.sub(r"<w:bookmarkEnd[^>]*/>", "", new_doc)
    # pandoc's math namespace declarations must exist on the root
    root = re.search(r"<w:document[^>]*>", new_doc).group(0)
    for ns, uri in (("m", "http://schemas.openxmlformats.org/officeDocument/2006/math"),
                    ("wp", "http://schemas.openxmlformats.org/drawingml/2006/wordprocessingDrawing"),
                    ("a", "http://schemas.openxmlformats.org/drawingml/2006/main"),
                    ("pic", "http://schemas.openxmlformats.org/drawingml/2006/picture")):
        if f'xmlns:{ns}=' not in root:
            new_doc = new_doc.replace(root, root[:-1] + f' xmlns:{ns}="{uri}">', 1)
            root = re.search(r"<w:document[^>]*>", new_doc).group(0)

    tmp = BUILD / "hydrology_out.docx"
    zo = zipfile.ZipFile(tmp, "w", zipfile.ZIP_DEFLATED)
    for item in zt.infolist():
        data = zt.read(item.filename)
        if item.filename == "word/document.xml":
            data = new_doc.encode("utf8")
        if item.filename.startswith("word/header") or item.filename.startswith("word/footer") \
                or item.filename == "word/document.xml":
            # The Hydrology template as downloaded already reads "Hydrology
            # 2026, 13, x" in the running head and footer and "© 2026" in the
            # sidebar, so the year and volume patch the Remote Sensing build
            # needed does not apply and must not run: it would move a correct
            # year. Asserted rather than assumed.
            x = data.decode("utf8")
            if item.filename.startswith("word/header") and "FOR PEER REVIEW" in x:
                if "Hydrology 2026" not in re.sub(r"<[^>]+>", "", x).replace("  ", " "):
                    die("running head is not 'Hydrology 2026': check the template vintage")
            data = x.encode("utf8")
        elif item.filename == "word/_rels/document.xml.rels":
            x = data.decode("utf8")
            data = x.replace("</Relationships>", "".join(rels_add) + "</Relationships>").encode("utf8")
        elif item.filename == "[Content_Types].xml":
            x = data.decode("utf8")
            # the journal ships its template as a .dot, whose main part is typed
            # as a Word template. This is a document, and is typed as one.
            x = x.replace("wordprocessingml.template.main+xml", "wordprocessingml.document.main+xml")
            if 'Extension="png"' not in x:
                x = x.replace("</Types>", '<Default Extension="png" ContentType="image/png"/></Types>')
            data = x.encode("utf8")
        zo.writestr(item, data)
    for name, data in media.items():
        zo.writestr(name, data)
    zo.close(); zt.close(); zp.close()
    shutil.move(tmp, OUT)

    x = zipfile.ZipFile(OUT).read("word/document.xml").decode()
    t = para_text(x)
    assert "<w:bookmark" not in x, "bookmarks survived"
    assert EM not in x, "em dash in the document"
    assert "PLACEHOLDER" not in x or os.environ.get("FDM_HYDRO_DRAFT")
    leftover = re.findall(r"\((?:[A-Z][a-z]+ et al\.|[A-Z][a-z]+(?: (?:&|and) [A-Z][a-z]+)?), (?:19|20)\d\d[a-z]?", t)
    assert not leftover, f"author-year citations survived: {leftover[:5]}"
    assert "Fig." not in t, "'Fig.' survived"
    print(f"  references cited: {len(num.order)} of {len(refs)}   equations numbered: {n_eq}")
    print(f"  figures: {x.count('<w:drawing')}   tables: {x.count('<w:tbl>')}   em dashes: {x.count(EM)}")
    print(f"  written: {OUT.name}  ({OUT.stat().st_size/1e6:.2f} MB)")
    return num


def build_supplement(num, refs):
    """The supplement on the same template styles, landscape, with citations
    renumbered against the main list."""
    tpl = BUILD / "hydrology_template.docx"
    t = SUPP_SRC.read_text()
    t = t.replace("Hugo Rodrigues and Golmar Golmohammadi", AUTHOR)
    t = t.replace("Vadose Zone Journal", "Hydrology")
    t = re.sub(r"\bFigs\.\s*", "Figures ", t); t = re.sub(r"\bFig\.\s*", "Figure ", t)
    t = num.apply(t)
    if num.unmatched:
        die("supplement cites something not in the main list: " + ", ".join(set(num.unmatched)))

    # The front page states what the supplement contains, and those counts are
    # filled from what is actually in it. They were written by hand until
    # revision 7, by which point the line claimed nine tables and no figures
    # against a document holding ten and one. Until 14 October 2026 the filling
    # lived in 21_build_vzj_supplement_docx.py; retiring that script took the
    # substitution with it and left the four placeholders to ship verbatim, so
    # it is here now.
    #
    # Refuse rather than rebuild when the placeholders are already resolved. The
    # failure mode is silent: a second run finds nothing to fill and the front
    # page keeps whatever the previous build wrote. Perturbing the source to
    # "99 pages" and rebuilding once shipped a 24-page supplement whose cover
    # said 99, with every assert passing.
    n_figs = 0
    for marker, stem in SUPP_FIGS.items():
        f = embed_copy(FIGDIR / stem)
        t = t.replace(marker, f"![]({f.relative_to(ROOT).as_posix()}){{width=9in}}")
        n_figs += 1

    # The front page states what the supplement contains, and those counts come
    # from what is actually in it. They were written by hand until revision 7,
    # by which point the line claimed nine tables and no figures against a
    # document holding ten and one.
    #
    # The figure count is the number of markers substituted just above, not a
    # count of captions. Reading the captions put the count behind a cosmetic
    # rewrite: "Fig." becomes "Figure " for MDPI style eight lines earlier, and
    # the caption 15_supplement.R writes is "**Fig. S1.**", so a regex on
    # "**Figure Sn.**" matched only as a side effect of that rewrite. Changing
    # the caption's full stop to a colon, or moving the style rewrite, silently
    # gave nought figures, which is the revision-7 claim reproduced by machine.
    def plural(n, word):
        return f"{n} {word}" if n == 1 else f"{n} {word}s"
    n_text = len(re.findall(r"^## Supplementary Text (S\d+)", t, re.M))
    n_tabs = len(re.findall(r"^## Supplementary Table (S\d+)", t, re.M))
    for n, what in ((n_text, "text section"), (n_tabs, "table"), (n_figs, "figure")):
        if n == 0:
            die(f"the supplement counted no {what}: the count is wrong, or the "
                f"supplement is. Neither ships.")
    counts = {"TEXTCOUNTPLACEHOLDER": plural(n_text, "text section"),
              "TABLECOUNTPLACEHOLDER": plural(n_tabs, "table"),
              "FIGURECOUNTPLACEHOLDER": plural(n_figs, "figure")}
    for ph, val in counts.items():
        t = t.replace(ph, val)
    print("  supplement contents: " + ", ".join(counts.values()))
    note = ("Reference numbers refer to the reference list of the main article.\n\n")
    t = re.sub(r"(\n\n)", r"\1" + note, t, count=1)
    (BUILD / "hydrology_supplement.md").write_text(t)
    pan = BUILD / "hydrology_supp_pandoc.docx"
    subprocess.run(["pandoc", str(BUILD / "hydrology_supplement.md"), "-o", str(pan), "--from=markdown",
                    "--reference-doc", str(tpl), "--resource-path",
                    f"{FIGDIR}:{ROOT}"], check=True)
    # keep pandoc's package (it carries the template styles); restyle, landscape, no indent
    tmp = BUILD / "hydrology_supp_out.docx"
    zin = zipfile.ZipFile(pan); zo = zipfile.ZipFile(tmp, "w", zipfile.ZIP_DEFLATED)
    for item in zin.infolist():
        data = zin.read(item.filename)
        if item.filename == "word/document.xml":
            x = data.decode("utf8")
            # pandoc writes 'w:val="Compact" />' with a space; match either form,
            # or 2,500 table cells fall back to body-text spacing and the
            # supplement runs to 137 pages instead of 24
            for a, b in {"Heading1": "MDPI21heading1", "Heading2": "MDPI22heading2",
                         "Heading3": "MDPI23heading3", "Compact": "MDPI42tablebody",
                         "BodyText": "Normal", "FirstParagraph": "Normal"}.items():
                x = re.sub(rf'<w:pStyle w:val="{a}"\s*/>', f'<w:pStyle w:val="{b}"/>', x)
            x = re.sub(r"<w:bidi\s*/>", "", x)
            x = x.replace("<w:tblPr>", '<w:tblPr><w:bidiVisual w:val="0"/>')
            x = re.sub(r"<w:bookmark(?:Start|End)[^>]*/>", "", x)
            x = re.sub(r'<w:pgSz[^/]*/>', '<w:pgSz w:w="16838" w:h="11906" w:orient="landscape"/>', x)
            x = re.sub(r'<w:pgMar[^/]*/>', '<w:pgMar w:top="1134" w:right="1134" w:bottom="1134" w:left="1134" w:header="708" w:footer="708" w:gutter="0"/>', x)
            x = re.sub(r'<w:tblLayout w:type="fixed"\s*/>', '<w:tblLayout w:type="autofit"/>', x)
            data = x.encode("utf8")
        if item.filename == "word/styles.xml":
            # the MDPI heading styles carry the 2608 sidebar indent; not wanted here
            x = data.decode("utf8")
            x = re.sub(r'(<w:style [^>]*w:styleId="MDPI2[123]heading[123]".*?)<w:ind w:left="2608"/>', r"\1", x, flags=re.S)
            data = x.encode("utf8")
        if item.filename.startswith("word/header") or item.filename.startswith("word/footer"):
            data = ('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
                    f'<w:{"hdr" if "header" in item.filename else "ftr"} xmlns:w="{W}"><w:p/></w:{"hdr" if "header" in item.filename else "ftr"}>').encode("utf8")
        zo.writestr(item, data)
    zo.close(); zin.close()
    shutil.move(tmp, OUT_SUPP)
    # The page count is the one count that cannot be known before rendering, so
    # it is filled in the rendered document and written back into the tracked
    # markdown, which is what a reader of the repository sees.
    # The page count is the one count that cannot be known before the render, so
    # it is filled in the rendered document. It is NOT written back into
    # manuscript/supplement.md: that file is a generated source and keeping the
    # placeholders in it is what lets a clean checkout rebuild. Writing the
    # resolved line back, as this did between the two commits of 14 October
    # 2026, made the committed source already-resolved, so the build refused on
    # a fresh clone and a tracked file was mutated by every build.
    pages = count_pages(OUT_SUPP)          # preflight guarantees LibreOffice
    pages = f"{pages} page" if pages == 1 else f"{pages} pages"
    z = zipfile.ZipFile(OUT_SUPP); items = {i.filename: z.read(i.filename) for i in z.infolist()}; z.close()
    for k in list(items):
        if k.startswith("word/") and k.endswith(".xml"):
            items[k] = items[k].decode("utf8").replace("PAGECOUNTPLACEHOLDER pages", str(pages)).encode("utf8")
    zo = zipfile.ZipFile(OUT_SUPP, "w", zipfile.ZIP_DEFLATED)
    for k, v in items.items(): zo.writestr(k, v)
    zo.close()
    print(f"  supplement: {pages}")
    # Every part, not only the body: a placeholder in a footnote escaped a check
    # that read word/document.xml alone.
    z = zipfile.ZipFile(OUT_SUPP)
    for k in z.namelist():
        if k.startswith("word/") and k.endswith(".xml") and "PLACEHOLDER" in z.read(k).decode("utf8", "replace"):
            die(f"the supplement shipped an unfilled placeholder in {k}")
    x = z.read("word/document.xml").decode()
    assert EM not in x and "<w:bookmark" not in x
    print(f"  written: {OUT_SUPP.name}  ({OUT_SUPP.stat().st_size/1e6:.2f} MB)")


def count_pages(docx):
    # main() has already refused the build if neither is present.
    soffice = shutil.which("soffice") or shutil.which("libreoffice")
    import tempfile
    with tempfile.TemporaryDirectory() as td:
        subprocess.run([soffice, "--headless", "--convert-to", "pdf", "--outdir", td, str(docx)],
                       check=True, capture_output=True, timeout=300)
        pdfs = list(Path(td).glob("*.pdf"))
        if not pdfs: return None
        try:
            from pypdf import PdfReader
            return len(PdfReader(str(pdfs[0])).pages) or None
        except Exception:
            return len(re.findall(rb"/Type\s*/Page[^s]", pdfs[0].read_bytes())) or None


def stamp_dpi(path, dpi=600):
    from PIL import Image
    with Image.open(path) as im:
        w, h = im.size; im.save(path, "PNG", dpi=(dpi, dpi))
    with Image.open(path) as im:
        got = im.info.get("dpi")
    return w, h, round(got[0]) if got else None


COVER = ROOT / "manuscript" / "hydrology_cover_letter.md"


def build_cover():
    """The cover letter, as a plain .docx beside the manuscript. Same rules as
    everything else: no em dash, and it is rebuilt, never edited."""
    if not COVER.exists():
        print("  no cover letter source; skipped"); return None
    txt = COVER.read_text()
    if EM in txt: die("em dash in the cover letter")
    out = BUILD / "Hydrology_cover_letter_Hugo_Golmar.docx"
    subprocess.run(["pandoc", str(COVER), "-o", str(out), "--from=markdown"], check=True)
    x = zipfile.ZipFile(out).read("word/document.xml").decode()
    assert EM not in x
    print(f"  cover letter: {len(txt.split())} words, written: {out.name}")
    return out


def package():
    if PKG.exists(): shutil.rmtree(PKG)
    PKG.mkdir()
    rows = []
    cover = build_cover()
    if cover: shutil.copy2(cover, PKG / cover.name)
    for n, stem in FIG_FILES.items():
        dst = PKG / f"Figure{n}.png"; shutil.copy2(FIGDIR / stem, dst)
        rows.append((dst.name, *stamp_dpi(dst)))
    for stem in SUPP_FIGS.values():
        dst = PKG / "FigureS1.png"; shutil.copy2(FIGDIR / stem, dst)
        rows.append((dst.name, *stamp_dpi(dst)))
    shutil.copy2(OUT, PKG / OUT.name); shutil.copy2(OUT_SUPP, PKG / OUT_SUPP.name)
    # "File for Figures and Schemes must be provided during submission in a
    # single zip archive": the loose PNGs stay for our own record, the zip is
    # what the submission form takes.
    # Rendered by 16_figures.R and optional for Hydrology, but it was being
    # rendered and then silently dropped, so it travels with the package and the
    # manifest says it is optional. It is not in the figure zip, which is the
    # numbered figures the form takes.
    ga = FIGDIR / "graphical_abstract.png"
    if ga.exists():
        dst = PKG / "GraphicalAbstract.png"; shutil.copy2(ga, dst); stamp_dpi(dst)
    figzip = PKG / "Figures_Hugo_Golmar.zip"
    with zipfile.ZipFile(figzip, "w", zipfile.ZIP_DEFLATED) as z:
        for name, *_ in rows: z.write(PKG / name, name)
    with (PKG / "MANIFEST.md").open("w") as f:
        f.write("# Submission manifest, Hydrology (MDPI)\n\n")
        f.write(f"{AUTHOR}. Generated by `analysis/20_build_hydrology_docx.py` from "
                "`manuscript/manuscript.md`; do not edit any file here, rebuild instead.\n\n")
        f.write("| File | Size | What it is |\n|---|---|---|\n")
        what = {OUT.name: "the manuscript on the journal template", OUT_SUPP.name: "the supplement",
                "Hydrology_cover_letter_Hugo_Golmar.docx": "the cover letter",
                "Figures_Hugo_Golmar.zip": "every numbered figure in one archive, which is how the form takes them",
                "GraphicalAbstract.png": "the graphical abstract, optional for this journal"}
        for p in sorted(PKG.iterdir()):
            if p.name != "MANIFEST.md":
                f.write(f"| `{p.name}` | {p.stat().st_size/1e6:.2f} MB | {what.get(p.name, 'figure, full resolution')} |\n")
        f.write("\n## Figures\n\n| File | Pixels | Resolution |\n|---|---|---|\n")
        for name, w, h, dpi in rows:
            f.write(f"| `{name}` | {w} x {h} | {dpi} dpi |\n")
        f.write("\nFigures are embedded in the manuscript at reduced size for review and "
                "supplied here at full resolution for production.\n")
    print(f"  package: {PKG}  ({sum(p.stat().st_size for p in PKG.iterdir())/1e6:.1f} MB)")


def check_citation_order():
    """MDPI numbers the list in order of first appearance. Numbering ran in two
    global passes until 14 October 2026, which put every narrative-only citation
    at the end of the list and left 17 of 42 entries misnumbered. Nothing
    asserted the property, so the build shipped it. This asserts it."""
    body = (BUILD / "hydrology_body.md").read_text().split(SENT_REF)[0]
    seen = []
    for m in re.finditer(r"\[(\d+)(?:[–,](\d+))?\]", body):
        lo = int(m.group(1)); hi = int(m.group(2)) if m.group(2) else lo
        for n in range(lo, hi + 1):
            if n not in seen: seen.append(n)
    bad = [(i + 1, n) for i, n in enumerate(seen) if n != i + 1]
    if bad:
        die("the reference list is not in order of first appearance: "
            + ", ".join(f"rank {i} is [{n}]" for i, n in bad[:6]))
    print(f"  citation order: 1 to {len(seen)}, in order of first appearance")


def main():
    for f in (SRC, SUPP_SRC, FRONT, REFS, TPL_DOT):
        if not f.exists(): die(f"missing {f}")
    if shutil.which("pandoc") is None: die("pandoc not found")
    # LibreOffice is as required as pandoc: the supplement's front page states
    # its own page count and that is only knowable from a render. Without it the
    # build used to run to the end, fail the placeholder check and leave a
    # placeholder-bearing supplement at its delivery path.
    if shutil.which("soffice") is None and shutil.which("libreoffice") is None:
        die("LibreOffice not found: the supplement's page count cannot be rendered")
    for m in ("PIL", "pypdf"):
        try: __import__(m)
        except ImportError: die(f"the Python package {m} is not installed")
    # The supplement's four counts are filled from the markers and headings the
    # generator writes. If they are already resolved, something has rewritten
    # the generated source and the counts cannot be recomputed.
    missing = [p for p in ("PAGECOUNTPLACEHOLDER", "TEXTCOUNTPLACEHOLDER",
                           "TABLECOUNTPLACEHOLDER", "FIGURECOUNTPLACEHOLDER")
               if p not in SUPP_SRC.read_text()]
    if missing:
        die(f"{SUPP_SRC.name} has no {', '.join(missing)}: it is a generated "
            f"source and should still carry them.\n"
            f"Run  Rscript analysis/15_supplement.R  to regenerate it.")
    front = read_front()
    refs = json.loads(REFS.read_text())
    if any("FALLBACK" in (r.get("notes") or "") for r in refs):
        print("  WARNING: reference list is the APA fallback, not MDPI style")
    for r in refs:
        if EM in r["mdpi"]: die(f"em dash in reference {r['key']}")
    num = build_main(front, refs)
    build_supplement(Numberer(refs) if False else num, refs)
    check_citation_order()
    package()


if __name__ == "__main__":
    main()
