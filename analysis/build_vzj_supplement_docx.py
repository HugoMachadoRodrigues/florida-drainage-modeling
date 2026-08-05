#!/usr/bin/env python3
"""Build the supplemental material .docx from the ACSESS template.

The supplement had existed only as markdown, which is not something a journal
can accept. ACSESS asks for supplemental material as a single file, uploaded
separately from the manuscript, with its own title block and its items numbered
S1, S2 and so on. That is what this produces.

It differs from build_vzj_docx.py in three ways: there are no figures to place,
there are no tables to hoist to a first mention because every table here IS the
section, and there is no line numbering, which the journal asks for on the
manuscript and not on the supplement.

The two invariants are the same and are asserted, not hoped for: no bookmarks,
because pandoc emits one per heading and the authors asked for none, and no em
dashes anywhere.

Usage: python3 analysis/build_vzj_supplement_docx.py
"""

import re
import shutil
import subprocess
import sys
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "manuscript" / "vzj_supplement.md"
TPL = ROOT / "manuscript" / "Journal Template-Non-Standard NSE-VZJ-TPPJ-CFTM_en_US.docx"
BUILD = ROOT / "manuscript" / "build_vzj"
HEADER_XML = ('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>\n'
              '<w:hdr xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">'
              '<w:p/></w:hdr>')

OUT = ROOT / "manuscript" / "Machado_Golmohammadi_VZJ_supplement.docx"


def main():
    for f in (SRC, TPL):
        if not f.exists():
            sys.exit(f"missing {f}")
    if shutil.which("pandoc") is None:
        sys.exit("pandoc not found")
    BUILD.mkdir(parents=True, exist_ok=True)

    text = SRC.read_text()
    n_tables = len(re.findall(r"^## Supplementary Table (S\d+)", text, re.M))
    n_text = len(re.findall(r"^## Supplementary Text (S\d+)", text, re.M))

    md = BUILD / "vzj_supplement_body.md"
    md.write_text(text)
    subprocess.run(["pandoc", str(md), "-o", str(OUT), "--from=markdown",
                    "--reference-doc", str(TPL)], check=True)

    tmp = BUILD / "supp_patched.docx"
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
            n_bm = len(re.findall(r"<w:bookmark(?:Start|End)", xml))
            xml = re.sub(r"<w:bookmarkStart[^>]*/>", "", xml)
            xml = re.sub(r"<w:bookmarkEnd[^>]*/>", "", xml)
            # Landscape. Supplementary Table S2 is twelve columns wide and S4 ten;
            # on a portrait page those wrap to one character per line.
            xml = re.sub(r'<w:pgSz[^/>]*/>',
                         '<w:pgSz w:w="15840" w:h="12240" w:orient="landscape"/>', xml)
            data = xml.encode("utf8")
        zout.writestr(item, data)
    zout.close()
    zin.close()
    shutil.move(tmp, OUT)

    x = zipfile.ZipFile(OUT).read("word/document.xml").decode()
    assert "<w:bookmark" not in x, "bookmarks survived"
    assert "—" not in x, "em dash in the document"
    print(f"  Text sections: {n_text}   Tables: {n_tables}")
    print(f"  template headers blanked: {n_hdr}")
    print(f"  bookmarks stripped: {n_bm}, remaining 0   em dashes: {x.count(chr(8212))}")
    print(f"  written: {OUT.name}  ({OUT.stat().st_size/1e6:.2f} MB)")


if __name__ == "__main__":
    main()
