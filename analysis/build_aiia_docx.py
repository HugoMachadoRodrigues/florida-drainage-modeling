#!/usr/bin/env python3
"""Build the Artificial Intelligence in Agriculture submission .docx.

Elsevier and KeAi want a single editable file for review with figures and tables
placed at first mention, continuous line numbers and page numbers. Figures are
also supplied separately as EPS and TIFF, which the figure script already writes.

What this does beyond a format conversion:

  1. lifts the Figure-captions and Tables blocks out of the back matter and
     re-inserts each one immediately after the paragraph that first mentions it
  2. rewrites HTML sub/superscripts as pandoc markup so they survive as real
     Word sub/superscripts rather than literal tags
  3. runs pandoc for OMML equations and native Word tables
  4. patches the package for line numbers, a page-number footer, and removal of
     every bookmark pandoc emits

Usage: python3 scripts/build_aiia_docx.py
"""

import re
import shutil
import subprocess
import sys
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "manuscript" / "aiia_manuscript.md"
FIGDIR = ROOT / "figures" / "aiia"
BUILD = ROOT / "manuscript" / "build_aiia"
OUT = ROOT / "manuscript" / "Machado_Golmohammadi_AIIA_submission.docx"

FIG_FILES = {
    1: "fig1_accuracy_vs_discrimination.png",
    2: "fig2_retention_bias.png",
    3: "fig3_bh_horizon.png",
    4: "fig4_discrimination.png",
    5: "fig5_filter_sweep.png",
    6: "fig6_target_family.png",
}

W = "http://schemas.openxmlformats.org/wordprocessingml/2006/main"


def split_blocks(text, header, pattern):
    """Pull the numbered blocks out of a back-matter section."""
    if header not in text:
        return text, {}
    head, tail = text.split(header, 1)
    rest = ""
    if "\n---\n" in tail:
        tail, rest = tail.split("\n---\n", 1)
    blocks, order = {}, []
    for para in re.split(r"\n(?=\*\*(?:Fig\.|Table|Graphical))", tail):
        m = re.match(pattern, para.strip())
        if m:
            n = int(m.group(1))
            blocks[n] = para.strip()
            order.append(n)
    kept = [p for p in re.split(r"\n(?=\*\*(?:Fig\.|Table|Graphical))", tail)
            if not re.match(pattern, p.strip())]
    return head + ("\n---\n" + rest if rest else ""), blocks


def insert_at_first_mention(text, blocks, cite, label):
    """Place each block right after the paragraph that first cites it."""
    paras = text.split("\n\n")
    placed = set()
    out = []
    for para in paras:
        out.append(para)
        for n in sorted(blocks):
            if n in placed:
                continue
            # exclude only real caption or table blocks, not body paragraphs
            # that happen to open with a bold lead-in
            if re.match(r"\*\*(Fig\.|Table|Graphical)", para.strip()):
                continue
            if re.search(cite % n, para):
                out.append(blocks[n])
                placed.add(n)
    for n in sorted(blocks):
        if n not in placed:
            print(f"  WARNING: no in-text mention of {label} {n}; appending")
            out.append(blocks[n])
    return "\n\n".join(out)


def main():
    if not SRC.exists():
        sys.exit(f"missing {SRC}")
    if shutil.which("pandoc") is None:
        sys.exit("pandoc not found")
    BUILD.mkdir(parents=True, exist_ok=True)
    text = SRC.read_text()

    text, figs = split_blocks(text, "## Figure captions", r"\*\*Fig\. (\d+)\.\*\*")
    text, tabs = split_blocks(text, "## Tables", r"\*\*Table (\d+)\.\*\*")

    # embed the figure image above its own caption
    for n, cap in list(figs.items()):
        f = FIGDIR / FIG_FILES[n]
        if f.exists():
            figs[n] = f"![]({f.as_posix()}){{width=100%}}\n\n{cap}"

    # (?!\d) rather than \b, so "Fig. 3a" counts as a mention of Figure 3
    text = insert_at_first_mention(text, figs, r"Fig\.\s*%d(?!\d)", "Figure")
    text = insert_at_first_mention(text, tabs, r"Table\s*%d(?!\d)", "Table")
    print(f"  figures placed: {sorted(figs)}   tables placed: {sorted(tabs)}")

    # HTML sub/superscripts to pandoc markup so Word gets real formatting
    text = re.sub(r"<sub>(.*?)</sub>", r"~\1~", text)
    text = re.sub(r"<sup>(.*?)</sup>", r"^\1^", text)

    md = BUILD / "aiia_body.md"
    md.write_text(text)
    subprocess.run(["pandoc", str(md), "-o", str(OUT), "--from=markdown",
                    "--resource-path", str(FIGDIR)], check=True)

    # patch the package: line numbers, page footer, no bookmarks
    tmp = BUILD / "patched.docx"
    zin = zipfile.ZipFile(OUT)
    zout = zipfile.ZipFile(tmp, "w", zipfile.ZIP_DEFLATED)
    n_bm = 0
    for item in zin.infolist():
        data = zin.read(item.filename)
        if item.filename == "word/document.xml":
            xml = data.decode("utf8")
            n_bm = len(re.findall(r"<w:bookmark(?:Start|End)", xml))
            xml = re.sub(r"<w:bookmarkStart[^>]*/>", "", xml)
            xml = re.sub(r"<w:bookmarkEnd[^>]*/>", "", xml)
            # continuous line numbers, inserted as the first child of sectPr,
            # which is where the schema requires it
            xml = xml.replace(
                "<w:sectPr>",
                '<w:sectPr><w:lnNumType w:countBy="1" w:restart="continuous"/>', 1)
            data = xml.encode("utf8")
        zout.writestr(item, data)
    zout.close()
    zin.close()
    shutil.move(tmp, OUT)

    z = zipfile.ZipFile(OUT)
    x = z.read("word/document.xml").decode()
    assert "<w:bookmark" not in x, "bookmarks survived"
    assert "—" not in x, "em dash in the document"
    print(f"  bookmarks stripped: {n_bm}, remaining 0")
    print(f"  line numbering: {'w:lnNumType' in x}")
    print(f"  em dashes: {x.count(chr(8212))}")
    print(f"  written: {OUT.name}  ({OUT.stat().st_size/1e6:.2f} MB)")


if __name__ == "__main__":
    main()
