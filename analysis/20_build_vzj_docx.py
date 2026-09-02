#!/usr/bin/env python3
"""Build the Vadose Zone Journal submission .docx from the ACSESS template.

The template supplies the styles; pandoc's --reference-doc takes them and applies
them to our headings, body text and tables, so the output carries the journal's
own formatting rather than pandoc's defaults.

Beyond a format conversion this script:

  1. lifts the Figure-captions and Tables blocks out of the back matter and
     re-inserts each one immediately after the paragraph that first mentions it,
     which is what the ACSESS style guide asks for at submission
  2. rewrites the pandoc sub/superscript markup so Word gets real formatting
  3. patches the package for continuous line numbers and removes every bookmark
     pandoc emits

Usage: python3 analysis/20_build_vzj_docx.py
"""

import re
import shutil
import subprocess
import sys
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "manuscript" / "vzj_manuscript.md"
TPL = ROOT / "manuscript" / "Journal Template-Non-Standard NSE-VZJ-TPPJ-CFTM_en_US.docx"
FIGDIR = ROOT / "figures"
BUILD = ROOT / "manuscript" / "build_vzj"
HEADER_XML = ('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>\n'
              '<w:hdr xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">'
              '<w:p/></w:hdr>')

OUT = ROOT / "manuscript" / "Machado_Golmohammadi_VZJ_submission.docx"

FIG_FILES = {
    1: "studyarea_map.png",
    2: "fig1_retention_bias.png",
    3: "fig2_bh_horizon.png",
    4: "fig3_agreement_vs_discrimination.png",
    5: "fig4_discrimination.png",
    6: "variograms.png",
    7: "kriged_maps.png",
    8: "fig5_target_family.png",
    9: "fig6_filter_sweep.png",
}

# figures/ holds PNG at 500 dpi and nothing else. Those are the archival copies
# and the files the journal is given. Embedding them at full size would push the
# .docx past the 10 MB limit on its own, so each is downsampled into the build
# directory first and the repository copy is never touched. What ships as a
# figure file and what Word shows inline are two different things.
EMBED_PX = 2600


def embed_copy(png):
    """A copy of `png` narrow enough to embed, or None if the figure is missing."""
    if not png.exists():
        return None
    from PIL import Image
    im = Image.open(png)
    if im.width <= EMBED_PX:
        return png
    h = round(im.height * EMBED_PX / im.width)
    out = BUILD / f"embed_{png.name}"
    BUILD.mkdir(parents=True, exist_ok=True)
    im.convert("RGB").resize((EMBED_PX, h), Image.LANCZOS).save(out)
    return out


def split_blocks(text, header, pattern):
    if header not in text:
        return text, {}
    head, tail = text.split(header, 1)
    rest = ""
    if "\n---\n" in tail:
        tail, rest = tail.split("\n---\n", 1)
    blocks = {}
    for para in re.split(r"\n(?=\*\*(?:Fig\.|Table))", tail):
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


# Pandoc names its paragraph styles Heading1, BodyText, Compact and so on. The
# ACSESS template names the same things H1, ParaText and TableBody. Nothing
# matched, so --reference-doc supplied the journal's fonts and none of its
# formatting: every heading rendered as body text, and Compact, used once per
# table cell, fell back to the document default of 1.15 line spacing with 10 pt
# after. Two thousand of those turned the supplement into 148 pages.
STYLE_MAP = {
    "Heading1": "H1", "Heading2": "H2", "Heading3": "H3", "Heading4": "H4",
    "BodyText": "ParaText", "FirstParagraph": "ParaText",
    "Compact": "TableBody", "SourceCode": "FlushLeft",
}


def remap_styles(xml):
    for a, b in STYLE_MAP.items():
        xml = xml.replace(f'<w:pStyle w:val="{a}"/>', f'<w:pStyle w:val="{b}"/>')
        xml = xml.replace(f'<w:pStyle w:val="{a}" />', f'<w:pStyle w:val="{b}"/>')
    return xml


def main():
    for f in (SRC, TPL):
        if not f.exists():
            sys.exit(f"missing {f}")
    if shutil.which("pandoc") is None:
        sys.exit("pandoc not found")
    BUILD.mkdir(parents=True, exist_ok=True)
    text = SRC.read_text()

    text, figs = split_blocks(text, "## Figure captions", r"\*\*Fig\. (\d+)\.\*\*")
    text, tabs = split_blocks(text, "## Tables", r"\*\*Table (\d+)\.\*\*")

    # Everything below assumes the captions and FIG_FILES agree. When they do not,
    # say which one is wrong rather than raising KeyError from a dict lookup, or
    # worse, dropping a figure without a word. All three checks are cheap and each
    # has a distinct cause: a new caption nobody mapped, a mapping nobody cites,
    # and a numbering gap that means a caption was lost in an edit.
    if not figs:
        sys.exit("no figure captions found under '## Figure captions'")
    if not tabs:
        sys.exit("no tables found under '## Tables'")
    unmapped = sorted(set(figs) - set(FIG_FILES))
    if unmapped:
        sys.exit(f"figure {unmapped} has a caption but no FIG_FILES entry: add the "
                 f"file it should embed")
    orphan = sorted(set(FIG_FILES) - set(figs))
    if orphan:
        sys.exit(f"FIG_FILES maps figure {orphan} but the manuscript has no caption "
                 f"for it: remove the entry or restore the caption")
    if sorted(figs) != list(range(1, max(figs) + 1)):
        sys.exit(f"figure captions are not a run from 1: found {sorted(figs)}")
    if sorted(tabs) != list(range(1, max(tabs) + 1)):
        sys.exit(f"table captions are not a run from 1: found {sorted(tabs)}")

    for n, cap in list(figs.items()):
        f = embed_copy(FIGDIR / FIG_FILES[n])
        if f is not None:
            figs[n] = f"![]({f.as_posix()}){{width=100%}}\n\n{cap}"
        else:
            print(f"  WARNING figure {n} has no image file: {FIG_FILES[n]}")
    text = insert_at_first_mention(text, figs, r"Fig\.\s*%d(?!\d)", "Figure")
    text = insert_at_first_mention(text, tabs, r"Table\s*%d(?!\d)", "Table")
    print(f"  figures placed: {sorted(figs)}   tables placed: {sorted(tabs)}")

    md = BUILD / "vzj_body.md"
    md.write_text(text)
    subprocess.run(["pandoc", str(md), "-o", str(OUT), "--from=markdown",
                    "--reference-doc", str(TPL),
                    "--resource-path", str(FIGDIR)], check=True)

    tmp = BUILD / "patched.docx"
    zin = zipfile.ZipFile(OUT)
    zout = zipfile.ZipFile(tmp, "w", zipfile.ZIP_DEFLATED)
    n_bm = 0
    n_hdr = 0
    for item in zin.infolist():
        data = zin.read(item.filename)
        if item.filename.startswith("word/header") and item.filename.endswith(".xml"):
            # the ACSESS template ships a running head reading "Journal:
            # AGROJNL:Agronomy Journal ... Manuscript: aj-2017-08-0123-a",
            # which pandoc copies onto every page of the output
            data = HEADER_XML.encode("utf8"); n_hdr += 1
        if item.filename == "word/document.xml":
            xml = data.decode("utf8")
            xml = remap_styles(xml)
            n_bm = len(re.findall(r"<w:bookmark(?:Start|End)", xml))
            xml = re.sub(r"<w:bookmarkStart[^>]*/>", "", xml)
            xml = re.sub(r"<w:bookmarkEnd[^>]*/>", "", xml)
            xml = xml.replace(
                "<w:sectPr>",
                '<w:sectPr><w:lnNumType w:countBy="1" w:restart="continuous"/>', 1)
            # Pandoc writes tables with a FIXED layout and column widths taken
            # from the width of the markdown source columns, which is why a cell
            # holding a sentence renders one broken word per line. Autofit lets
            # Word size the columns from what is actually in them.
            xml = xml.replace('<w:tblLayout w:type="fixed" />',
                              '<w:tblLayout w:type="autofit"/>')
            xml = xml.replace('<w:tblLayout w:type="fixed"/>',
                              '<w:tblLayout w:type="autofit"/>')
            data = xml.encode("utf8")
        if item.filename == "word/styles.xml":
            # ACSESS asks for a double-spaced manuscript. The template's own body
            # style is single, so it is overridden here, as is the document
            # default that anything unstyled falls back to. Table cells keep the
            # template's single spacing: a double-spaced seven-column table is
            # exactly the unreadable object the journal is trying to avoid.
            xml = data.decode("utf8")
            xml = re.sub(r'(<w:docDefaults>.*?)<w:spacing[^/>]*/>',
                         r'\1<w:spacing w:after="0" w:line="480" w:lineRule="auto"/>',
                         xml, count=1, flags=re.S)
            xml = re.sub(r'(<w:style [^>]*w:styleId="ParaText".*?)<w:spacing[^/>]*/>',
                         r'\1<w:spacing w:before="0" w:after="0" w:line="480" w:lineRule="auto"/>',
                         xml, count=1, flags=re.S)
            data = xml.encode("utf8")
        zout.writestr(item, data)
    zout.close()
    zin.close()
    shutil.move(tmp, OUT)

    x = zipfile.ZipFile(OUT).read("word/document.xml").decode()
    assert "<w:bookmark" not in x, "bookmarks survived"
    assert "—" not in x, "em dash in the document"
    print(f"  template headers blanked: {n_hdr}")
    print(f"  bookmarks stripped: {n_bm}, remaining 0")
    print(f"  line numbering: {'w:lnNumType' in x}   em dashes: {x.count(chr(8212))}")
    print(f"  written: {OUT.name}  ({OUT.stat().st_size/1e6:.2f} MB)")


if __name__ == "__main__":
    main()
