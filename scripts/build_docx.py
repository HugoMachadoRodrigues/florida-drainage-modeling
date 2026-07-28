#!/usr/bin/env python3
"""Build the Vadose Zone Journal submission .docx from the markdown draft.

VZJ requires an MS Word file, double-spaced, with page numbers and line numbers,
and at submission "review-quality figures with captions should be placed into the
main text document at first mention" (ACSESS Style Manual ch. 1). Tables likewise.

So this script does more than a format conversion:

  1. lifts the Tables and Figure-captions sections out of the back matter and
     re-inserts each block immediately after the paragraph that first mentions it
  2. rewrites HTML sub/superscripts as pandoc markup so they survive as real
     Word sub/superscripts rather than literal tags
  3. runs pandoc to get OMML equations and native Word tables
  4. patches the resulting package for double spacing, continuous line numbers
     and a page-number footer, none of which pandoc emits

Usage: python3 scripts/build_docx.py
"""

import re
import shutil
import subprocess
import sys
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "manuscript" / "paper2_vzj_v2.md"
FIGDIR = ROOT / "figures"
BUILD = ROOT / "manuscript" / "build"
OUT = ROOT / "manuscript" / "Machado_Golmohammadi_VZJ_submission.docx"

FIG_FILES = {
    1: "fig1_retention_bias.png",
    2: "fig2_horizon_bias.png",
    3: "fig3_band_contributions.png",
    4: "fig4_discrimination.png",
    5: "fig5_dispersion.png",
}
FIG_WIDTH_MM = 180          # VZJ two-column figure width


# --------------------------------------------------------------- markdown prep

def split_sections(md):
    """Return (body, {fig_no: caption_md}, {tbl_no: block_md})."""
    # Everything from the "## Figure captions" heading onward is back matter that
    # gets redistributed into the body.
    i = md.index("## Figure captions")
    body, tail = md[:i], md[i:]
    # drop the trailing '---' separator that preceded the heading
    body = re.sub(r"\n---\s*\n\s*$", "\n", body)

    j = tail.index("## Tables")
    figpart, tblpart = tail[:j], tail[j:]

    figs = {}
    for m in re.finditer(r"(\*\*Figure (\d)\.\*\*.*?)(?=\n\*\*Figure \d\.\*\*|\Z)",
                         figpart, re.S):
        figs[int(m.group(2))] = m.group(1).strip()

    tbls = {}
    for m in re.finditer(r"(\*\*Table (\d)\.\*\*.*?)(?=\n\*\*Table \d\.\*\*|\Z)",
                         tblpart, re.S):
        tbls[int(m.group(2))] = m.group(1).strip()

    return body, figs, tbls


def paragraph_end(text, pos):
    """Index just past the blank line that ends the paragraph containing pos."""
    nxt = text.find("\n\n", pos)
    return len(text) if nxt == -1 else nxt + 2


def redistribute(body, figs, tbls):
    """Place each figure and table after the paragraph first mentioning it."""
    # Collect (position, block) so a paragraph mentioning both Table 3 and
    # Figure 3 gets them in numeric order, and insert from the end backwards so
    # earlier offsets stay valid.
    items = []
    for n, cap in sorted(figs.items()):
        fig = FIGDIR / FIG_FILES[n]
        blk = (f"![]({fig.as_posix()}){{width={FIG_WIDTH_MM}mm}}\n\n{cap}")
        items.append((rf"Figure {n}", blk, ("fig", n)))
    for n, blk in sorted(tbls.items()):
        items.append((rf"Table {n}", blk, ("tbl", n)))

    placed = []
    for label, blk, key in items:
        m = re.search(rf"\b{label}(?![0-9])", body)
        if not m:
            print(f"  WARNING: no in-text mention of {label}; appending", file=sys.stderr)
            placed.append((len(body), blk, key))
            continue
        placed.append((paragraph_end(body, m.start()), blk, key))

    # tables before figures at the same anchor, then numeric order
    placed.sort(key=lambda t: (t[0], 0 if t[2][0] == "tbl" else 1, t[2][1]))
    out = body
    for pos, blk, _ in reversed(placed):
        out = out[:pos] + blk + "\n\n" + out[pos:]
    return out


def demote_html_scripts(md):
    """<sub>x</sub> -> ~x~ and <sup>x</sup> -> ^x^ (pandoc native)."""
    md = re.sub(r"<sub>(.*?)</sub>", lambda m: "~" + m.group(1).replace(" ", r"\ ") + "~",
                md, flags=re.S)
    md = re.sub(r"<sup>(.*?)</sup>", lambda m: "^" + m.group(1).replace(" ", r"\ ") + "^",
                md, flags=re.S)
    return md


def strip_editorial_notes(md):
    """Remove the 'Prepared for' block and the markdown section rules."""
    md = re.sub(r"\*Prepared for\* Vadose Zone Journal.*?\n\n", "", md, flags=re.S,
                count=1)
    # standalone '---' renders as a black rule across the page; the journal
    # separates sections by heading, not by rule
    return re.sub(r"^---\s*$\n?", "", md, flags=re.M)


# ------------------------------------------------------------- package patches

SECTPR_EXTRAS = (
    '<w:lnNumType w:countBy="1" w:restart="continuous" w:distance="360"/>'
)

FOOTER_XML = """<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<w:ftr xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">
<w:p><w:pPr><w:jc w:val="center"/></w:pPr>
<w:fldSimple w:instr=" PAGE "><w:r><w:t>1</w:t></w:r></w:fldSimple>
</w:p></w:ftr>
"""


def patch_package(docx_path):
    work = BUILD / "unpacked"
    if work.exists():
        shutil.rmtree(work)
    work.mkdir(parents=True)
    with zipfile.ZipFile(docx_path) as z:
        z.extractall(work)

    doc = work / "word" / "document.xml"
    xml = doc.read_text(encoding="utf-8")

    # Strip Word bookmarks. pandoc wraps every heading in a bookmarkStart /
    # bookmarkEnd pair; they are invisible on the page but populate Word's
    # bookmark list and navigation pane, which makes a hand-written document
    # look machine-generated.
    xml = re.sub(r'<w:bookmarkStart[^>]*/>', '', xml)
    xml = re.sub(r'<w:bookmarkEnd[^>]*/>', '', xml)

    # The children of w:sectPr are schema-ordered: headerReference,
    # footerReference, footnotePr, endnotePr, type, pgSz, pgMar, paperSrc,
    # pgBorders, lnNumType, pgNumType, cols... So the footer reference goes at
    # the front and the line numbering after the page setup, not both at the end.
    k = xml.rfind("<w:sectPr")
    if k == -1:
        raise SystemExit("no sectPr found in document.xml")
    open_end = xml.index(">", k) + 1
    close = xml.index("</w:sectPr>", k)
    head, inner = xml[:open_end], xml[open_end:close]

    if "footerReference" not in inner:
        inner = '<w:footerReference w:type="default" r:id="rIdFtr1"/>' + inner
    if "w:pgSz" not in inner:
        # US Letter, 1 inch margins; stated explicitly rather than inherited
        inner += ('<w:pgSz w:w="12240" w:h="15840"/>'
                  '<w:pgMar w:top="1440" w:right="1440" w:bottom="1440" '
                  'w:left="1440" w:header="720" w:footer="720" w:gutter="0"/>')
    if "w:lnNumType" not in inner:
        inner += SECTPR_EXTRAS
    xml = head + inner + xml[close:]
    doc.write_text(xml, encoding="utf-8")

    (work / "word" / "footer1.xml").write_text(FOOTER_XML, encoding="utf-8")

    num = work / "word" / "numbering.xml"
    if num.exists():
        n = num.read_text(encoding="utf-8")
        n = re.sub(r'(<w:nsid w:val=")([0-9A-Fa-f]+)(")',
                   lambda m: m.group(1) + m.group(2)[-8:].rjust(8, "0") + m.group(3), n)
        num.write_text(n, encoding="utf-8")

    rels = work / "word" / "_rels" / "document.xml.rels"
    r = rels.read_text(encoding="utf-8")
    if "footer1.xml" not in r:
        r = r.replace(
            "</Relationships>",
            '<Relationship Id="rIdFtr1" '
            'Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/footer" '
            'Target="footer1.xml"/></Relationships>')
        rels.write_text(r, encoding="utf-8")

    ct = work / "[Content_Types].xml"
    c = ct.read_text(encoding="utf-8")
    # pandoc declares each image with an Override, which is valid but leaves no
    # Default for the extension; add one so the package is unambiguous
    if 'Extension="png"' not in c:
        c = c.replace('<Default Extension="xml"',
                      '<Default Extension="png" ContentType="image/png"/>'
                      '<Default Extension="xml"', 1)
        ct.write_text(c, encoding="utf-8")
    if "footer1.xml" not in c:
        c = c.replace(
            "</Types>",
            '<Override PartName="/word/footer1.xml" '
            'ContentType="application/vnd.openxmlformats-officedocument'
            '.wordprocessingml.footer+xml"/></Types>')
        ct.write_text(c, encoding="utf-8")

    # Double spacing on the document default paragraph. pandoc's default
    # styles.xml already carries a w:spacing in pPrDefault, and w:pPr enforces
    # child order, so replace that element rather than inserting a second one.
    st = work / "word" / "styles.xml"
    s = st.read_text(encoding="utf-8")
    spacing = '<w:spacing w:after="160" w:line="480" w:lineRule="auto"/>'
    m = re.search(r"(<w:pPrDefault>\s*<w:pPr>)(.*?)(</w:pPr>)", s, re.S)
    if m:
        inner = m.group(2)
        if "<w:spacing" in inner:
            inner = re.sub(r"<w:spacing[^/>]*/>", spacing, inner, count=1)
        else:
            inner = spacing + inner
        s = s[:m.start()] + m.group(1) + inner + m.group(3) + s[m.end():]
    else:
        s = s.replace("<w:docDefaults>",
                      "<w:docDefaults><w:pPrDefault><w:pPr>" + spacing +
                      "</w:pPr></w:pPrDefault>", 1)
    st.write_text(s, encoding="utf-8")

    # Tables: single-spaced 9 pt. Pandoc puts every table paragraph in the
    # "Compact" style, so redefining that style reaches all of them without
    # touching document.xml. A double-spaced 11 pt table wraps every numeric
    # column in these five.
    compact = re.search(r'<w:style [^>]*w:styleId="Compact".*?</w:style>', s_styles := st.read_text(encoding="utf-8"), re.S)
    tbl_fmt = ('<w:pPr><w:spacing w:line="240" w:lineRule="auto" w:before="20" '
               'w:after="20"/></w:pPr><w:rPr><w:sz w:val="18"/>'
               '<w:szCs w:val="18"/></w:rPr>')
    if compact:
        blk = compact.group(0)
        new = re.sub(r"<w:pPr>.*?</w:pPr>", "", blk, flags=re.S)
        new = re.sub(r"<w:rPr>.*?</w:rPr>", "", new, flags=re.S)
        new = new.replace("</w:style>", tbl_fmt + "</w:style>")
        s_styles = s_styles.replace(blk, new)
    else:
        s_styles = s_styles.replace(
            "</w:styles>",
            '<w:style w:type="paragraph" w:customStyle="1" w:styleId="Compact">'
            '<w:name w:val="Compact"/>' + tbl_fmt + "</w:style></w:styles>")

    # Headings: pandoc's default theme colour is a blue that reads as decoration
    # in a manuscript. Journal copy is black.
    s_styles = re.sub(r'<w:color w:themeColor="accent1" w:themeShade="BF" w:val="0F4761" ?/>',
                      '<w:color w:val="000000"/>', s_styles)
    st.write_text(s_styles, encoding="utf-8")

    if OUT.exists():
        OUT.unlink()
    subprocess.run(["zip", "-Xrq", str(OUT), "."], cwd=work, check=True)


# --------------------------------------------------------------------- driver

def main():
    BUILD.mkdir(parents=True, exist_ok=True)
    md = SRC.read_text(encoding="utf-8")
    body, figs, tbls = split_sections(md)
    print(f"  figures found: {sorted(figs)}   tables found: {sorted(tbls)}")
    body = redistribute(body, figs, tbls)
    body = demote_html_scripts(body)
    body = strip_editorial_notes(body)

    prepped = BUILD / "prepped.md"
    prepped.write_text(body, encoding="utf-8")

    raw = BUILD / "raw.docx"
    subprocess.run([
        "pandoc", str(prepped), "-f",
        "markdown+tex_math_dollars+pipe_tables+superscript+subscript",
        "-o", str(raw), "--standalone", "--dpi=300",
        "--resource-path", str(ROOT),
    ], check=True)

    patch_package(raw)
    size = OUT.stat().st_size / 1e6
    print(f"  written: {OUT.name}  ({size:.2f} MB, VZJ limit 10 MB)")
    if size > 10:
        print("  WARNING: over the 10 MB submission limit", file=sys.stderr)


if __name__ == "__main__":
    main()
